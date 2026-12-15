extends Node3D
## Continuous metre-space substrate. Regional detail remains a separate layer;
## this private surface never publishes uncertified heights into gameplay.
const ROOT="res://data/terrain3d/continuous-base/v1/"
const Frame=preload("res://terrain_coordinate_frame.gd")
const Bridge=preload("res://terrain_campaign_camera.gd")
const Sources=preload("res://campaign_continuous_sources.gd")
const HALF=25600.
const CORE=22400.
const BLEND=3200.
var frame=Frame.new()
var staged_frame
var surface_authority
var bridge
var camera:Camera3D
var manifest={}
var heights=PackedFloat32Array()
var overview:MeshInstance3D
var overview_material:ShaderMaterial
var terrain
var worker:Thread
var sampler
var requested_anchor=Vector2(INF,INF)
var active_anchor=Vector2(INF,INF)
var base_ready=false
var closing=false
var cancelled=false
var mutex=Mutex.new()
var last_error=""
var completed_windows=0
var window_metrics=[]
var initialization_ms=0
var ecology:Texture2D
var mosaic:Texture2D
var marker_root:Node3D
func _ready():
	var started=Time.get_ticks_msec()
	if not FileAccess.file_exists(ROOT+"manifest.json"):last_error="Continuous terrain base is not built";return
	manifest=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	for path in manifest.sources:
		if FileAccess.get_sha256(path)!=manifest.sources[path]:last_error="Continuous source changed: "+path;push_error(last_error);return
	heights=FileAccess.get_file_as_bytes(ROOT+"overview-height.bin").to_float32_array()
	camera=Camera3D.new();camera.far=20000000.;add_child(camera);camera.current=true
	var env=WorldEnvironment.new();var settings=Environment.new();settings.background_mode=Environment.BG_SKY
	var sky=Sky.new();sky.sky_material=ProceduralSkyMaterial.new();settings.sky=sky;settings.ambient_light_source=Environment.AMBIENT_SOURCE_SKY
	settings.ambient_light_energy=.55;settings.tonemap_mode=Environment.TONE_MAPPER_FILMIC;settings.ssao_enabled=true;env.environment=settings;add_child(env)
	var sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-42,-30,0);sun.light_energy=1.15;sun.light_color=Color("fff0dc");sun.shadow_enabled=true;sun.directional_shadow_max_distance=6000.;add_child(sun)
	ecology=ImageTexture.create_from_image(Image.load_from_file("res://data/global/ecology.png"))
	var image=Image.load_from_file("res://assets/slice/mediterranean-mosaic.png");image.generate_mipmaps();mosaic=ImageTexture.create_from_image(image)
	overview=MeshInstance3D.new();overview.mesh=load(ROOT+"overview.res");add_child(overview)
	overview_material=ShaderMaterial.new();var shader=Shader.new()
	# The saved upward-normal overview uses counterclockwise triangles; Godot's
	# front-face convention is clockwise. Select its upper faces explicitly.
	shader.code="shader_type spatial;render_mode cull_front;uniform bool native_active=false;uniform float native_core=22400.;varying vec3 local_point;\n"+FileAccess.get_file_as_string("res://sicily_native_ground_detail.gdshaderinc")+"\nvoid vertex(){local_point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}\nvoid fragment(){if(native_active&&max(abs(local_point.x),abs(local_point.z))<native_core)discard;vec2 geo=sicily_detail_geo(local_point.xz*.001+sicily_detail_origin_km);vec3 eco=texture(sicily_detail_ecology,vec2((geo.x+12.)/87.,(62.-geo.y)/50.)).rgb;vec3 col=mix(vec3(.36,.42,.25),vec3(.65,.52,.32),eco.b);col=mix(col,vec3(.4,.39,.35),smoothstep(1200.,3500.,local_point.y));col=mix(col,vec3(.88,.9,.85),smoothstep(3200.,5200.,local_point.y));ALBEDO=sicily_campaign_ground(col,local_point,NORMAL);ROUGHNESS=1.;}"
	overview_material.shader=shader;bind_ground(overview_material,false);overview.material_override=overview_material
	surface_authority=preload("res://terrain_surface_authority.gd").new(frame)
	surface_authority.register_provider("continuous-substrate-private-v1",self,true);bridge=Bridge.new(surface_authority)
	# An empty native terrain also supplies the accepted plugin ocean at overview.
	terrain=make_terrain();base_ready=true
	marker_root=Node3D.new();marker_root.name="OriginalApprovedCampaignLabels";add_child(marker_root)
	var records=JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-presentation.json")).records
	for record in records:
		if not record.approved:continue
		var label=Label3D.new();label.text=record.name;label.set_meta("sourceId",record.id);label.set_meta("sourceRecord",record.duplicate(true))
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED;label.no_depth_test=true;label.fixed_size=true;label.pixel_size=.001;label.font_size=22;label.modulate=Color("ffe0a0");label.outline_size=5;marker_root.add_child(label)
	refresh_labels()
	initialization_ms=Time.get_ticks_msec()-started
func refresh_labels():
	for label in marker_root.get_children():
		var record=label.get_meta("sourceRecord");var sample=surface_authority.sample_surface(record.lon,record.lat)
		label.visible=sample.status=="ready"
		if label.visible:label.position=frame.geo_to_local(record.lon,record.lat,sample.elevation_metres+50.)
func bind_ground(material,native):
	if native:
		material.set_shader_param("sicily_detail_origin_km",Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1]));material.set_shader_param("sicily_detail_ecology",ecology);material.set_shader_param("sicily_detail_mosaic",mosaic)
	else:
		material.set_shader_parameter("sicily_detail_origin_km",Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1]));material.set_shader_parameter("sicily_detail_ecology",ecology);material.set_shader_parameter("sicily_detail_mosaic",mosaic)
func make_terrain():
	var t=Terrain3D.new();t.name="ContinuousNativeGround";t.region_size=256;t.vertex_spacing=100.;t.mesh_size=64;t.mesh_lods=10;t.collision_mode=0;t.free_editor_textures=false
	t.material=load("res://demo/data/M_terrain.tres").duplicate(true);t.material.world_background=0;t.material.displacement_scale=0.
	var helper=preload("res://sicily_native_map.gd").new();t.assets=helper.make_assets();helper.free()
	t.ocean_enabled=true;t.ocean_vertex_spacing=100.;t.ocean_mesh_size=64;t.ocean_mesh_lods=10
	t.ocean_material=load("res://addons/terrain_3d/extras/shaders/M_ocean.tres").duplicate(true)
	var water_shader=Shader.new();water_shader.code=t.ocean_material.shader.code.replace("const float wave_distance = 512.;","const float wave_distance = 250000.;")
	t.ocean_material.shader=water_shader;t.ocean_material.set_shader_parameter("sea_level",0.);t.ocean_material.set_shader_parameter("ocean_scale",.01);t.ocean_material.set_shader_parameter("visible_depth",18.)
	add_child(t);t.set_camera(camera)
	var code=RenderingServer.shader_get_code(t.material.get_shader_rid())
	code=code.replace("void fragment() {",FileAccess.get_file_as_string("res://sicily_native_ground_detail.gdshaderinc")+"\nvoid fragment(){if(max(abs(v_vertex.x),abs(v_vertex.z))>=22400.)discard;")
	code=code.replace("ALBEDO = mat.albedo_height.rgb * color_map.rgb;","ALBEDO = sicily_campaign_ground(mat.albedo_height.rgb * color_map.rgb,v_vertex,w_normal);")
	var shader=Shader.new();shader.code=code;t.material.shader_override=shader;t.material.shader_override_enabled=true;t.material.show_checkered=false
	bind_ground(t.material,true);t.material.set_shader_param("auto_base_texture",0);t.material.set_shader_param("auto_overlay_texture",2)
	t.material.displacement_scale=0.
	return t
func overview_height(east:float,south:float):
	var size=manifest.overviewImageSize;var start=manifest.overviewStartMetres;var spacing=manifest.overviewSpacingMetres
	var x=(east-start[0])/spacing;var y=(south-start[1])/spacing;var ix=floori(x);var iy=floori(y);var w=int(size[0]);var h=int(size[1])
	if ix<0 or iy<0 or ix>=w-1 or iy>=h-1:return NAN
	var u=x-ix;var v=y-iy;var a=heights[iy*w+ix];var b=heights[iy*w+ix+1];var c=heights[(iy+1)*w+ix];var d=heights[(iy+1)*w+ix+1]
	return a+(b-a)*u+(c-a)*v if u+v<=1. else d+(c-d)*(1.-u)+(b-d)*(1.-v)
func request_window(lon,lat):
	if closing or not base_ready:return
	var projected=Frame.project_precise(lon,lat);var anchor=Vector2(snappedf(projected[0]*1000.,HALF),snappedf(projected[1]*1000.,HALF))
	if anchor==active_anchor or worker!=null:return
	requested_anchor=anchor;worker=Thread.new();var error=worker.start(build_window.bind(anchor))
	if error!=OK:worker=null;last_error="Native terrain worker could not start"
func is_cancelled():
	mutex.lock();var value=cancelled;mutex.unlock();return value
func build_window(anchor):
	var started=Time.get_ticks_msec()
	if sampler==null:sampler=Sources.new();sampler.configure_continuous(manifest.sourceSections)
	var data=PackedFloat32Array();var controls=PackedByteArray();data.resize(512*512);controls.resize(512*512*4)
	# Encoded auto bit is copied as bytes; no lossy float/NaN conversion.
	var auto_bytes=PackedInt32Array([int(Terrain3DUtil.enc_auto(true))]).to_byte_array()
	for y in 512:
		if is_cancelled():return {"cancelled":true}
		for x in 512:
			var east=float(anchor.x)-HALF+x*100.;var south=float(anchor.y)-HALF+y*100.
			var geo=Frame.unproject_precise(east*.001,south*.001);var height=sampler.ground_height(geo.lon,geo.lat)
			var edge=CORE-maxf(absf(-HALF+x*100.),absf(-HALF+y*100.));var weight=smoothstep(0.,BLEND,edge)
			var overview_h=overview_height(east,south);data[y*512+x]=lerpf(overview_h,height,weight)
			for byte in 4:controls[(y*512+x)*4+byte]=auto_bytes[byte] if height>=0. else 0
	return {"anchor":anchor,"heights":data.to_byte_array(),"controls":controls,"elapsedMs":Time.get_ticks_msec()-started}
func poll_worker():
	if worker==null or worker.is_alive():return
	var packet=worker.wait_to_finish();worker=null
	if closing or packet.get("cancelled",false):return
	var publication_started=Time.get_ticks_msec()
	var geo=Frame.unproject_precise(packet.anchor.x*.001,packet.anchor.y*.001)
	staged_frame=Frame.new(geo.lon,geo.lat,frame.origin_revision+1,"campaign-local")
	var next=make_terrain();next.ocean_enabled=false
	var maps:Array[Image]=[Image.create_from_data(512,512,false,Image.FORMAT_RF,packet.heights),Image.create_from_data(512,512,false,Image.FORMAT_RF,packet.controls),null]
	next.data.import_images(maps,Vector3(-HALF,0,-HALF))
	var old=terrain
	var committed=surface_authority.publish_frame(staged_frame,func():
		terrain=next;frame=staged_frame;active_anchor=packet.anchor
		overview.position=Vector3(-active_anchor.x,0,-active_anchor.y);bind_ground(overview_material,false);bind_ground(terrain.material,true)
		overview_material.set_shader_parameter("native_active",true);terrain.ocean_enabled=true;old.ocean_enabled=false;old.visible=false
		return true)
	if committed:
		old.free();completed_windows+=1
		refresh_labels()
		window_metrics.append({"anchor":[active_anchor.x,active_anchor.y],"workerMs":packet.elapsedMs,"publicationMs":Time.get_ticks_msec()-publication_started,"regions":terrain.data.get_regions_active().size()})
	else:next.free();last_error=surface_authority.last_error
	staged_frame=null
func synchronize(source,lon,lat,distance_km):
	if not base_ready:return false
	poll_worker()
	marker_root.visible=distance_km>12. and distance_km<2000.
	if distance_km<60.:request_window(lon,lat)
	return bridge.sync(source,camera)
func is_ready():return base_ready and not closing
func can_use_frame(candidate):return candidate.frame_id()==frame.frame_id() or (staged_frame!=null and candidate.frame_id()==staged_frame.frame_id())
func sample_surface(lon,lat,include_normal=false):
	if not is_ready() or not Sources.contains(manifest.bounds,lon,lat):return {"status":"out_of_coverage"}
	var p=frame.geo_to_local(lon,lat);var h:float;var normal=null
	if completed_windows>0 and maxf(absf(p.x),absf(p.z))<CORE and terrain.data.has_regionp(p):
		h=terrain.data.get_surface_height(p)
		if include_normal:normal=terrain.data.get_normal(p)
	else:
		var projected=Frame.project_precise(lon,lat);h=overview_height(projected[0]*1000.,projected[1]*1000.)
	if not is_finite(h):return {"status":"unavailable"}
	return {"status":"ready","elevation_metres":h,"land_or_water":"land" if h>=0. else "water","normal_local":normal}
func sample_water_surface(_lon,_lat):return {"status":"ready","elevation_metres":0.,"scope":"Nominal ocean datum only; no wave contact certificate"}
func prepare_close():
	closing=true;mutex.lock();cancelled=true;mutex.unlock()
	while worker!=null and worker.is_alive():await get_tree().process_frame
	if worker!=null:worker.wait_to_finish();worker=null
	base_ready=false
