extends SceneTree
## Capture the existing settled Roma presentation into a new read-only derivative.
var OUT="res://data/terrain3d/italy-details/roma-v3/"
var city_key="roma"
const Frame=preload("res://terrain_coordinate_frame.gd")
var adapter
var meshes={}
var geometry=[]
var instances=0
var foundation_mesh
var wall_mesh
func buffer_sha(data):
	var hash=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(data);return hash.finish().hex_encode()
func _initialize():call_deferred("run")
func clone_mesh(source):
	if source==null:return null
	if meshes.has(source.get_instance_id()):return meshes[source.get_instance_id()]
	var result=source.duplicate(false)
	for i in result.get_surface_count():
		var material=source.surface_get_material(i)
		if material!=null:
			var converted=adapter.adapt(material);assert(converted!=null,adapter.last_error);result.surface_set_material(i,converted)
	meshes[source.get_instance_id()]=result;return result
func copy_nodes(source,target):
	var node=null
	if source is MeshInstance3D and source.mesh!=null and source.is_visible_in_tree():
		node=MeshInstance3D.new();node.mesh=clone_mesh(source.mesh)
		for i in source.get_surface_override_material_count():
			var material=source.get_surface_override_material(i)
			if material!=null:node.set_surface_override_material(i,adapter.adapt(material))
	elif source is MultiMeshInstance3D and source.multimesh!=null and source.is_visible_in_tree() and source.multimesh.visible_instance_count!=0:
		node=MultiMeshInstance3D.new();node.multimesh=source.multimesh.duplicate(false);node.multimesh.mesh=clone_mesh(source.multimesh.mesh)
		instances+=source.multimesh.instance_count
	if node!=null:
		node.name="OriginalPart"+str(geometry.size());node.transform=source.global_transform;node.cast_shadow=source.cast_shadow
		if source.material_override!=null:node.material_override=adapter.adapt(source.material_override)
		if source.material_overlay!=null:node.material_overlay=adapter.adapt(source.material_overlay)
		target.add_child(node);node.owner=target
		geometry.append({"sourcePath":str(source.get_path()),"class":source.get_class(),"instances":source.multimesh.instance_count if source is MultiMeshInstance3D else 0,"bufferSha256":buffer_sha(source.multimesh.buffer.to_byte_array()) if source is MultiMeshInstance3D else "","foundation":source is MeshInstance3D and source.mesh==foundation_mesh,"wall":source is MeshInstance3D and source.mesh==wall_mesh})
	for child in source.get_children():copy_nodes(child,target)
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--city="):city_key=arg.trim_prefix("--city=")
	if not city_key in ["roma","ostia","aricia"]:printerr("Unknown authorized city derivative");quit(2);return
	if city_key!="roma":OUT="res://data/terrain3d/italy-details/"+city_key+"-v1/"
	if FileAccess.file_exists(OUT+"manifest.json"):printerr("Roma derivative already exists; retain it or use a new version");quit(2);return
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world);world.capture_done=true
	world.select_site(city_key);world.focus=world.goal_focus;world.distance=1.5;world.goal_distance=1.5;world.queue_tiles()
	var stable=0;var deadline=Time.get_ticks_msec()+240000
	while Time.get_ticks_msec()<deadline:
		await process_frame;RenderingServer.force_draw();stable=stable+1 if world.is_settled() else 0
		if stable>=6:break
	if stable<6:push_error("Original Roma did not settle");world.free();quit(1);return
	world.set_process(false)
	var site=world.sites.filter(func(s):return s.key==city_key)[0]
	var frame=Frame.new(13.,42.)
	adapter=preload("res://terrain_campaign_materials.gd").new(frame)
	var original=world.settlements.nodes.get(site.id)
	if original==null:push_error("Original Roma actor root missing");world.free();quit(1);return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"))
	if city_key=="roma":
		foundation_mesh=world.settlements.roma_visual.terrain_meshes[1].mesh
		wall_mesh=world.settlements.roma_visual.landscape.assets[0].mesh
	var actors=Node3D.new();actors.name="OriginalRomaPresentation";copy_nodes(original,actors)
	if geometry.size()!=actors.get_child_count() or geometry.size()<(10 if city_key=="roma" else 1):push_error("Incomplete actor census; refuse derivative");actors.free();world.free();quit(1);return
	# The reviewed adapter emits metres. This view represents 100 m/render-unit.
	# Only its injected world-coordinate conversions need rescaling. Source local
	# vertex/UV units and every original instance transform remain unchanged.
	for shader in adapter.shaders.values():
		shader.code=shader.code.replace("MODEL_MATRIX[3].xz*.001+native_frame_origin_km","MODEL_MATRIX[3].xz*.1+native_frame_origin_km").replace("(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz*.001+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y)","(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz*.1+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y)")
		shader.code=shader.code.replace("world_center.x*.001+native_frame_origin_km.x","world_center.x*.1+native_frame_origin_km.x").replace("world_center.z*.001+native_frame_origin_km.y","world_center.z*.1+native_frame_origin_km.y").replace("native_frame_origin_km.y)*13.)*.12","native_frame_origin_km.y)*13.)*.0012")
	if not adapter.last_error.is_empty():push_error(adapter.last_error);actors.free();world.free();quit(1);return
	var packed=PackedScene.new();assert(packed.pack(actors)==OK);assert(ResourceSaver.save(packed,OUT+"actors.scn",ResourceSaver.FLAG_COMPRESS)==OK)
	var coarse=Terrain3D.new();coarse.region_size=256;coarse.vertex_spacing=16.;coarse.collision_mode=0;coarse.free_editor_textures=false;coarse.data_directory="res://data/terrain3d/world-areas/v1/italy/regions";root.add_child(coarse);coarse.visible=false
	var center=frame.geo_to_local(site.lon,site.lat)/100.;var spacing=.25
	var start=Vector2(floorf((center.x-25.)/64.)*64.,floorf((center.z-25.)/64.)*64.)
	var width=int(ceilf((center.x+25.-start.x)/64.))*256;var height=int(ceilf((center.z+25.-start.y)/64.))*256
	var image=Image.create(width,height,false,Image.FORMAT_RF)
	var max_delta=0.
	for z in height:
		for x in width:
			var point=Vector3(start.x+x*spacing,0,start.y+z*spacing);var geo=frame.local_to_geo(point*100.)
			var raw=world.elevation(geo.lon,geo.lat)*10.;var parent=coarse.data.get_surface_height(point)
			var edge=maxf(0.,minf(minf(x,width-1-x),minf(z,height-1-z))-1.)*25.
			var value=lerpf(parent,raw,smoothstep(0.,500.,edge));image.set_pixel(x,z,Color(value,0,0))
			max_delta=maxf(max_delta,absf(raw-parent)*100.)
		if z%16==0:await process_frame
	var fine=Terrain3D.new();fine.region_size=256;fine.vertex_spacing=spacing;fine.collision_mode=0;fine.free_editor_textures=false;fine.data_directory=OUT+"regions";root.add_child(fine);fine.visible=false
	var maps:Array[Image]=[image,null,null];fine.data.import_images(maps,Vector3(start.x,0,start.y));fine.data.save_directory(OUT+"regions")
	var hashes={}
	for name in DirAccess.get_files_at(OUT+"regions"):
		if name.ends_with(".res"):hashes[name]=FileAccess.get_sha256(OUT+"regions/"+name)
	var report={"schemaVersion":1,"status":"original_roma_visual_derivative","regionCutover":false,"settlementId":site.id,"key":site.key,"lon":site.lon,"lat":site.lat,"frameOriginLonLat":[13.,42.],"metresPerRenderUnit":100.,"sourceDistanceKm":1.5,"actorScene":OUT+"actors.scn","actorSha256":FileAccess.get_sha256(OUT+"actors.scn"),"geometry":geometry,"instances":instances,"sourceContacts":original.get_child(0).get_meta("contacts",[]) if original.get_child_count()>0 else [],"nativeDirectory":OUT+"regions","nativeHashes":hashes,"spacingRenderUnits":spacing,"effectiveSpacingMetres":25.,"startRenderUnits":[start.x,start.y],"imageSize":[width,height],"edgeBlendMetres":500.,"maxSourceVsCoarseMetres":max_delta,"sources":{},"scope":"Frozen original Roma visible actor layout with reviewed local/foliage materials and 25 m source-sampled native terrain. 500 m perimeter blend. Visual derivative only, no live contact or campaign publication acceptance."}
	var encoded=[]
	for contact in report.sourceContacts:
		var item=contact.duplicate(true);item.center=[contact.center.x,contact.center.y,contact.center.z];encoded.append(item)
	report.sourceContacts=encoded
	report.status="original_"+city_key+"_visual_derivative"
	report.scope="Frozen original "+city_key+" visible actor layout and 25 m source-sampled native terrain; 500 m perimeter blend. Visual derivative only, no harbor, live contact or campaign publication acceptance."
	for path in ["res://data/sites.json","res://data/settlement-presentation.json","res://roma_settlement.gd","res://roma_landscape.gd","res://terrain_campaign_materials.gd","res://data/terrain3d/actor-material-review.json"]:report.sources[path]=FileAccess.get_sha256(path)
	FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true))
	print("ROMA_DETAIL_BUILT ",JSON.stringify({"parts":geometry.size(),"instances":instances,"tiles":hashes.size(),"maximumParentDifferenceMetres":max_delta}));actors.free();fine.free();coarse.free();world.free();quit()
