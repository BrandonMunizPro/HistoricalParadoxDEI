extends Node
## Bounded asynchronous GPU fallback for shore/mask precision guards.
## Rasterizes original triangles and the same fragment mask as native water.
const Water=preload("res://native_hispania_south_water_render.gd")
const BATCH=256
const COLS=32
const MAX_CACHE=4096
var viewport:SubViewport
var camera:Camera3D
var actor:MultiMeshInstance3D
var cache={}
var pending={}
var inflight={}
var busy=false
var batches=0
var resolved=0
func key(p,height):return PackedFloat32Array([p.x,p.z,height]).to_byte_array().hex_encode()
func request(p,height):
	var id=key(p,height)
	if cache.has(id):return cache[id].duplicate(true)
	if not pending.has(id) and not inflight.has(id):
		if pending.size()>=MAX_CACHE:return {"status":"unavailable","reason":"gpu-query-capacity"}
		pending[id]={"point":p,"height":height}
	return {"status":"unavailable","reason":"gpu-query-pending"}
func invalidate():
	assert(not busy,"Wait for the active batch before changing source revision")
	cache.clear();pending.clear()
func _ready():
	viewport=SubViewport.new();viewport.size=Vector2i(COLS*8,ceili(float(BATCH)/COLS)*8);viewport.own_world_3d=true;viewport.msaa_3d=Viewport.MSAA_DISABLED;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(viewport)
	var environment=WorldEnvironment.new();var settings=Environment.new();settings.background_mode=Environment.BG_COLOR;settings.background_color=Color.BLACK;environment.environment=settings;viewport.add_child(environment)
	camera=Camera3D.new();camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=viewport.size.y;camera.near=.1;camera.far=200.;camera.position=Vector3(viewport.size.x*.5,viewport.size.y*.5,100.);viewport.add_child(camera);camera.current=true
	actor=MultiMeshInstance3D.new();actor.multimesh=MultiMesh.new();actor.multimesh.transform_format=MultiMesh.TRANSFORM_3D;actor.multimesh.use_custom_data=true;actor.multimesh.mesh=Water.source_mesh();actor.multimesh.custom_aabb=AABB(Vector3(-1,-1,-2),Vector3(viewport.size.x+2,viewport.size.y+2,4));viewport.add_child(actor)
	var code=Water.native_code();code=code.replace("shader_type spatial;","shader_type spatial;\nvarying flat float hs_lake;\nvarying flat float hs_ground;\nvarying flat float hs_level;\nvarying flat vec2 hs_query;\nvarying vec2 hs_native;\n")
	code=code.replace("void vertex(){","void vertex(){vec3 original_vertex=VERTEX;hs_native=original_vertex.xz;hs_level=original_vertex.y;hs_lake=COLOR.r;hs_query=INSTANCE_CUSTOM.xy;hs_ground=INSTANCE_CUSTOM.z;")
	code=code.replace("world_pos=vec3(UV2.x,VERTEX.y*.001,UV2.y);","world_pos=vec3(UV2.x,original_vertex.y*.001,UV2.y);vec2 slot=vec2(mod(INSTANCE_CUSTOM.w,32.),floor(INSTANCE_CUSTOM.w/32.))*8.+vec2(4.5);VERTEX=vec3(slot+vec2(original_vertex.x-hs_query.x,-original_vertex.z+hs_query.y)*.01,0.);")
	code=code.replace("void fragment(){","void fragment(){if(any(greaterThan(abs(hs_native-hs_query),vec2(350.))))discard;if(hs_ground>=hs_level)discard;");code=Water.tagged_code(code)
	var material=ShaderMaterial.new();var shader=Shader.new();shader.code=code;material.shader=shader;Water.bind_masks(material);actor.material_override=material
func _process(_delta):
	if not busy and not pending.is_empty():resolve_batch()
func resolve_batch():
	if busy or pending.is_empty():return
	busy=true;var ids=pending.keys().slice(0,BATCH);var jobs=[];actor.multimesh.instance_count=ids.size()
	for i in ids.size():
		var job=pending[ids[i]];jobs.append(job);pending.erase(ids[i]);inflight[ids[i]]=true;actor.multimesh.set_instance_transform(i,Transform3D.IDENTITY);actor.multimesh.set_instance_custom_data(i,Color(job.point.x,job.point.z,job.height,float(i)))
	for i in 4:await get_tree().process_frame
	RenderingServer.force_draw();var image=viewport.get_texture().get_image();var records=Water.ledger().lakes
	for i in ids.size():
		var pixel=camera.unproject_position(Vector3((i%COLS)*8.+4.5,(i/COLS)*8.+4.5,0.));var c=image.get_pixel(floori(pixel.x),floori(pixel.y));var lake=-1
		if c.b>.5 and c.r>.5 and c.g<.1:lake=0
		elif c.b>.5 and c.g>.5 and c.r<.1:lake=1
		var result={"status":"ready","classification":"ground","reason":"gpu-original-triangles-mask-or-native-depth"}
		if lake>=0:result={"status":"ready","classification":"water","lake_id":records[lake].id,"elevation_metres":records[lake].waterLevelMetres,"ground_elevation_metres":jobs[i].height,"reason":"gpu-original-triangles-mask-and-native-depth"}
		while cache.size()>=MAX_CACHE:cache.erase(cache.keys()[0])
		cache[ids[i]]=result;inflight.erase(ids[i]);resolved+=1
	actor.multimesh.instance_count=0;batches+=1;busy=false
func flush():
	while busy or not pending.is_empty():
		if busy:await get_tree().process_frame
		else:await resolve_batch()
