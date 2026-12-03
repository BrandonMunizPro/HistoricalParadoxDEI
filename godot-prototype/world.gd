extends Node3D
## Renderer only. No campaign state or historical data is written by this project.
const RADIUS = 6371.0088
const ORIGIN = Vector2(13.5,41.5)
var terrain_surface_authority
var terrain_migration_registry
var terrain_coverage_guard
var native_campaign_viewport
var manifest = {}
var sites = []
var research = []
var settlements
var tiles = {}
var resident = {}
var desired = []
var base_material: ShaderMaterial
var water_material: ShaderMaterial
var material_loads=[]
var camera: Camera3D
var automation_input_locked=OS.get_cmdline_user_args().has("--automation-input-lock")
var sun: DirectionalLight3D
var target = Vector3.ZERO
var focus = Vector2(13.0,37.0)
var distance = 5200.0
var goal_distance = 5200.0
var yaw = 0.0
var pitch = 62.0
var view_pitch=62.0
var view_yaw=0.0
var strategic_camera
var goal_focus = Vector2(13.0,37.0)
var selected = ""
var markers = []
var actor_revision=preload("res://terrain_campaign_owner_revision.gd").new()
var actor_revision_set=preload("res://terrain_campaign_revision_set.gd").new()
func source_actor_revision():return actor_revision.revision()
var marker_root: Node3D
var vegetation_root: Node3D
var city_root: Node3D
var research_root: Node3D
var status: Label
var selection_label: Label
var search: LineEdit
var site_list: ItemList
var frame_times = []
var startup_ms = 0
var tick = 0.0
var started = Time.get_ticks_msec()
var capture_name = ""
var capture_frame = 0
var capture_dir = "res://evidence"
var capture_done = false
var research_enabled = false
var loading_ms = []
var ready_frame = 0
var hydrology = {}
var queue = []
var context_node: MeshInstance3D
var last_family = ""
var ui_panel: PanelContainer
var city_batches={}
var scene_environment: Environment
var last_frame_usec=0
var all_frame_times=[]
var initial_view="campaign"
var regional_river: MeshInstance3D
var river_signature=""
var regional_manifest={}
var regional_node: MeshInstance3D
var regional_heights=PackedFloat32Array()
var regional_land: Image
var regional_textures={}
var regional_active=false
var scenery
var strategic_regional_rivers: MeshInstance3D
var strategic_world_rivers: MeshInstance3D
var comparison_camera={}
var global_manifest={}
var global_textures={}
var global_land: Image
var global_ecology: Image
var presentation
var mesh_cache={}
var mesh_cache_building=false
var settled_frame_times=[]
var peak_frame_ms=0.0
var visual_settings={}
var water_time=0.0
var inland_water_material:ShaderMaterial
var inland_lake_node:MeshInstance3D
var nile_material:ShaderMaterial
var water_animation_enabled=true
var navigation=preload("res://navigation.gd").new()
var camera_path="production"
var resolved_view=""
var frame_stages=[]
var previous_cpu_stages={}
var stage_maxima={}
var boot_stages={}
var river_building=false
var river_profile={"maxChunkMs":0.0,"maxUploadMs":0.0,"completed":0,"cancelled":0}
var settled_gpu=[]
var settled_render_cpu=[]
var source_manifest={}
var terrain_shadow_enabled=true
var water_toggle: CheckButton
var navigation_trace={}
var landscape_quality
var ocean_renderer
var political_map
var detail_loading
# Project and direct-scene play both prepare assets. Camera-owning diagnostic
# scripts explicitly opt into preparation through campaign_boot when required.
var startup_preparation_requested=should_prepare_startup(OS.get_cmdline_args())
var terrain_mesh_resources={}
var terrain_mesh_order=[]
var terrain_mesh_bytes=0
var terrain_mesh_budget=96*1024*1024
var baseline_water_node
var streaming_metrics={"meshCacheHits":0,"meshCacheMisses":0,"meshCacheEvictions":0,"meshDecodeMs":0.,"meshCacheBytes":0}
static func should_prepare_startup(arguments):return not arguments.has("--script")

func read_json(p):
	return JSON.parse_string(FileAccess.get_file_as_string("res://"+p))

func project(lon,lat):
	var phi=deg_to_rad(lat)
	var phi0=deg_to_rad(ORIGIN.y)
	var dl=deg_to_rad(lon-ORIGIN.x)
	var c=acos(clamp(sin(phi0)*sin(phi)+cos(phi0)*cos(phi)*cos(dl),-1.0,1.0))
	var k=1.0 if c<1e-10 else c/sin(c)
	return Vector3(RADIUS*k*cos(phi)*sin(dl),0,-RADIUS*k*(cos(phi0)*sin(phi)-sin(phi0)*cos(phi)*cos(dl)))

func unproject(p):
	var east=p.x
	var north=-p.z
	var rho=sqrt(east*east+north*north)
	if rho<1e-8:return ORIGIN
	var c=rho/RADIUS
	var phi0=deg_to_rad(ORIGIN.y)
	var lat=asin(cos(c)*sin(phi0)+north*sin(c)*cos(phi0)/rho)
	var lon=deg_to_rad(ORIGIN.x)+atan2(east*sin(c),rho*cos(phi0)*cos(c)-north*sin(phi0)*sin(c))
	return Vector2(rad_to_deg(lon),rad_to_deg(lat))

func _ready():
	set_process(false)
	initialize_terrain_surface_service()
	visual_settings=read_json("data/visual-settings.json")
	strategic_camera=preload("res://strategic_camera.gd").new(visual_settings.camera)
	var presentation_mode=read_json("data/foundation-settings.json").rendering
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_vsync_mode(int(presentation_mode.vsync_mode))
	Engine.max_fps=int(presentation_mode.frame_cap)
	terrain_shadow_enabled=visual_settings.lighting.terrain_cast_shadows
	if not navigation.configure(read_json("data/production-views.json"),read_json("data/global-views.json")):
		push_error("Duplicate or invalid production navigation preset")
		get_tree().quit(1)
		return
	water_animation_enabled=not OS.get_cmdline_user_args().has("--static-water")
	manifest=read_json("data/world.json")
	sites=read_json("data/sites.json")
	research=read_json("data/research-locations.json").records
	hydrology=read_json("data/hydrology.json")
	for d in manifest.tiles:tiles[d.id]=d
	if FileAccess.file_exists("res://data/roma-terrain.json") and not OS.get_cmdline_user_args().has("--roma-landscape-baseline"):
		var roma_detail=read_json("data/roma-terrain.json");tiles[roma_detail.id]=roma_detail
	global_manifest=read_json("data/global/manifest.json")
	for d in global_manifest.tiles:tiles[d.id]=d
	if FileAccess.file_exists("res://data/native/manifest.json"):mesh_cache=read_json("data/native/manifest.json").entries
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):capture_name=arg.trim_prefix("--capture=")
		if arg.begins_with("--output="):capture_dir=arg.trim_prefix("--output=")
		if arg.begins_with("--view="):initial_view=arg.trim_prefix("--view=")
		if arg.begins_with("--source-manifest="):
			var source_path=arg.trim_prefix("--source-manifest=")
			if not FileAccess.file_exists(source_path):push_error("Missing evidence source manifest");get_tree().quit(1);return
			var loaded=JSON.parse_string(FileAccess.get_file_as_string(source_path))
			if not loaded is Dictionary or not loaded.has("sourceRevision"):push_error("Invalid evidence source manifest");get_tree().quit(1);return
			source_manifest=loaded
	if not source_manifest.is_empty():
		var repo=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
		for file in source_manifest.files:
			if file.kind=="code" and FileAccess.get_sha256(repo+"/"+file.path)!=file.sha256:
				push_error("Stale evidence source: "+file.path);get_tree().quit(1);return
	if capture_name!="":
		get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
		get_window().content_scale_size=Vector2i(1920,1080)
	if OS.get_cmdline_user_args().has("--match-baseline"):
		var baseline_folder="evidence/regional-before"
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--baseline-folder="):baseline_folder=arg.trim_prefix("--baseline-folder=")
		var baseline=baseline_folder+"/godot-"+capture_name+".json"
		if FileAccess.file_exists("res://"+baseline):comparison_camera=read_json(baseline).camera
	var boot_clock=Time.get_ticks_usec()
	political_map=preload("res://political_map.gd").new(self)
	set_meta("political_map",political_map)
	configure_environment()
	boot_clock=profile_stage("environment",boot_clock,boot_stages)
	make_material()
	boot_clock=profile_stage("materials",boot_clock,boot_stages)
	context_node=load_tile("context")
	make_regional_backdrop()
	boot_clock=profile_stage("base_meshes",boot_clock,boot_stages)
	scenery=preload("res://regional_scenery.gd").new(self)
	boot_clock=profile_stage("canopy_meshes",boot_clock,boot_stages)
	make_water()
	make_markers()
	settlements=preload("res://settlement_population.gd").new(self)
	make_ui()
	make_rivers()
	make_lakes()
	political_map.initialize_markers()
	if OS.get_cmdline_user_args().has("--landscape-quality"):
		landscape_quality=preload("res://landscape_quality.gd").new(self)
		set_meta("landscape_quality",landscape_quality)
		var detail=read_json("data/landscape-quality/aricia.json")
		tiles[detail.id]=detail
		if FileAccess.file_exists("res://data/landscape-quality/native.json"):mesh_cache[detail.mesh]=read_json("data/landscape-quality/native.json")
	profile_stage("water_ui_hydrology",boot_clock,boot_stages)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true)
	# A capture filename is not a navigation key. Screenshot tools set their own
	# camera after instantiation; --view always resolves the production registry.
	if not jump(initial_view):
		push_error("Unknown production view: "+initial_view)
		get_tree().quit(1)
		return
	startup_ms=Time.get_ticks_msec()-started
	if not OS.get_cmdline_user_args().has("--detail-loading-baseline") and DisplayServer.get_name()!="headless" and scenery.has_method("visible_pending_cells"):
		detail_loading=preload("res://detail_loading.gd").new();detail_loading.world=self;add_child(detail_loading)
	set_process(true)
	print("GEOGRAPHY_READY sites=",sites.size()," research=",research.size()," Catana=15.088142,37.502959 startup_ms=",startup_ms)
	if OS.get_cmdline_user_args().has("--validate"):
		validate_geography()
		get_tree().quit()
	elif OS.get_cmdline_user_args().has("--exercise"):
		Engine.max_fps=120
		exercise_navigation()

func configure_environment():
	var environment=Environment.new()
	scene_environment=environment
	environment.background_mode=Environment.BG_SKY
	var sky=Sky.new()
	var sky_mat=ProceduralSkyMaterial.new()
	sky_mat.sky_top_color=Color("526e83")
	sky_mat.sky_horizon_color=Color("b4c1bf")
	sky_mat.ground_horizon_color=Color("b4c1bf")
	sky_mat.ground_bottom_color=Color("344c50")
	sky.sky_material=sky_mat
	environment.sky=sky
	environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color=Color("b9cfdf")
	environment.ambient_light_energy=visual_settings.lighting.get("ambient_energy",.32)
	environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure=visual_settings.lighting.get("exposure",.94)
	environment.fog_enabled=true
	environment.fog_light_color=Color("adbdc0")
	environment.fog_light_energy=.7
	environment.fog_density=.00012
	environment.ssao_enabled=true
	environment.ssao_radius=.035
	environment.ssao_intensity=1.15
	var world_environment=WorldEnvironment.new()
	world_environment.environment=environment
	add_child(world_environment)
	sun=DirectionalLight3D.new()
	sun.light_color=Color("fff5e7")
	sun.light_energy=visual_settings.lighting.get("sun_energy",1.65)
	sun.light_specular=visual_settings.lighting.sun_specular
	sun.rotation_degrees=Vector3(-28,-48,0)
	sun.light_angular_distance=0.0
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=360.0
	sun.shadow_bias=.035
	sun.shadow_normal_bias=.8
	add_child(sun)
	camera=Camera3D.new()
	camera.fov=42
	camera.near=.01
	camera.far=40000
	add_child(camera)
	camera.current=true
	vegetation_root=Node3D.new()
	vegetation_root.name="InterpretiveVegetation"
	add_child(vegetation_root)
	city_root=Node3D.new()
	city_root.name="CatanaInterpretiveEnvironment"
	add_child(city_root)

func make_material():
	regional_manifest=read_json("data/regional/manifest.json")
	for item in ["land","ocean","shore","ecology"]:
		var load_begin=Time.get_ticks_usec()
		var image=Image.load_from_file("res://data/regional/"+item+".png")
		if item!="ecology":image.convert(Image.FORMAT_R8)
		if item=="land":regional_land=image
		regional_textures[item]=ImageTexture.create_from_image(image)
		material_loads.append({"resource":"regional/"+item,"cpuMs":(Time.get_ticks_usec()-load_begin)/1000.0})
	base_material=ShaderMaterial.new()
	base_material.shader=load("res://terrain.gdshader")
	if FileAccess.file_exists("res://data/roma-landscape-mask.png") and not OS.get_cmdline_user_args().has("--roma-landscape-baseline"):
		var roma_paint=Image.load_from_file("res://data/roma-landscape-mask.png");roma_paint.generate_mipmaps()
		base_material.set_shader_parameter("roma_landscape_mask",ImageTexture.create_from_image(roma_paint))
		for site in sites:
			if site.key=="roma":
				var p=project(site.lon,site.lat);base_material.set_shader_parameter("roma_landscape_rect",Vector4(p.x-1.65,p.z-1.65,3.3,3.3))
	var relief_image=Image.load_from_file("res://data/visual/relief.png")
	relief_image.generate_mipmaps()
	base_material.set_shader_parameter("strategic_relief",ImageTexture.create_from_image(relief_image))
	for key in visual_settings.terrain:base_material.set_shader_parameter(key,visual_settings.terrain[key])
	base_material.set_shader_parameter("relief_light_direction",sun.global_basis.z)
	base_material.set_shader_parameter("macro_color",load("res://data/surface.png"))
	base_material.set_shader_parameter("regional_land",regional_textures.land)
	base_material.set_shader_parameter("ecology",regional_textures.ecology)
	for item in ["land","ocean","shore","ecology"]:
		var load_begin=Time.get_ticks_usec()
		var image=Image.load_from_file("res://data/global/"+item+".png")
		if item!="ecology":image.convert(Image.FORMAT_R8)
		if item=="land":global_land=image
		if item=="ecology":global_ecology=image
		global_textures[item]=ImageTexture.create_from_image(image)
		material_loads.append({"resource":"global/"+item,"cpuMs":(Time.get_ticks_usec()-load_begin)/1000.0})
	base_material.set_shader_parameter("global_land",global_textures.land)
	base_material.set_shader_parameter("strategic_land",load("res://data/tiles/context-coast.png"))
	base_material.set_shader_parameter("global_ecology",global_textures.ecology)
	var foundation=read_json("data/foundation-settings.json")
	for item in [["foundation_ground","rocky-ground.jpg"],["foundation_normal","rocky-normal.jpg"]]:
		var image=Image.load_from_file("res://assets/foundation/"+item[1]);image.generate_mipmaps()
		base_material.set_shader_parameter(item[0],ImageTexture.create_from_image(image))
	for key in foundation.terrain:base_material.set_shader_parameter("foundation_"+key,foundation.terrain[key])
	presentation=preload("res://environment_rules.gd").new(self)
	var arid=presentation.settings.north_africa
	base_material.set_shader_parameter("na_scope_rules",Vector4(arid.scope_rules[0],arid.scope_rules[1],arid.scope_rules[2],arid.scope_rules[3]))
	base_material.set_shader_parameter("na_plain_rules",Vector4(arid.plain_rules[0],arid.plain_rules[1],arid.plain_rules[2],arid.plain_rules[3]))
	for field in ["alluvium_tint","sand_color"]:
		var v=arid[field];base_material.set_shader_parameter("na_"+field,Vector3(v[0],v[1],v[2]))
	base_material.set_shader_parameter("na_rock_strength",arid.rock_strength)
	base_material.set_shader_parameter("na_relief_contrast",arid.relief_contrast)
	base_material.set_shader_parameter("river_corridors",ImageTexture.create_from_image(presentation.rivers))
	var settings=presentation.settings
	var lr=settings.latitude_rules;var dr=settings.dry_river_rules
	base_material.set_shader_parameter("environment_latitude_rules",Vector4(lr[0],lr[1],lr[2],lr[3]))
	base_material.set_shader_parameter("environment_dry_river_rules",Vector4(dr[0],dr[1],dr[2],dr[3]))
	var cover=settings.families
	base_material.set_shader_parameter("environment_cover",Vector4(cover[0].ground_cover,cover[1].ground_cover,cover[2].ground_cover,cover[3].ground_cover))
	var fields=[];var full=PackedFloat32Array()
	for feature in settings.geology_fields:
		fields.append(Vector4(feature.center[0],feature.center[1],feature.radius_degrees,feature.minimum_elevation_km))
		full.append(feature.full_elevation_km)
	base_material.set_shader_parameter("geology_count",fields.size())
	while fields.size()<8:fields.append(Vector4.ZERO);full.append(1.0)
	base_material.set_shader_parameter("geology_fields",fields)
	base_material.set_shader_parameter("geology_full_elevation",full)
	for item in [["quality_rock","slice/limestone-scree"],["quality_ground","slice/mediterranean-ground"],["quality_mosaic","slice/mediterranean-mosaic"],["quality_temperate","environment/temperate-ground"],["quality_arid","environment/arid-ground"],["quality_alluvium","environment/alluvial-ground"]]:
		var load_begin=Time.get_ticks_usec()
		var image=Image.load_from_file("res://assets/"+item[1]+".png")
		image.generate_mipmaps()
		base_material.set_shader_parameter(item[0],ImageTexture.create_from_image(image))
		material_loads.append({"resource":item[1],"cpuMs":(Time.get_ticks_usec()-load_begin)/1000.0})
	if OS.get_cmdline_user_args().has("--diagnostic"):base_material.set_shader_parameter("debug_view",1)
	if OS.get_cmdline_user_args().has("--river-diagnostic"):base_material.set_shader_parameter("debug_view",2)

func mesh_fingerprint(p,parent_path=""):
	var paths=["res://"+p]
	if parent_path!="":paths.append_array([parent_path,parent_path.replace(".parent",".normal"),parent_path.replace(".parent",".pnormal")])
	var parts=["mesh-reader-1"]
	for file in paths:parts.append(FileAccess.get_sha256(file) if FileAccess.file_exists(file) else "missing")
	return "|".join(parts).sha256_text()

func mesh_from_file(p,parent_path=""):
	var cache_key=p+"|"+parent_path
	if not mesh_cache_building and terrain_mesh_resources.has(cache_key):
		terrain_mesh_order.erase(cache_key);terrain_mesh_order.append(cache_key);streaming_metrics.meshCacheHits+=1
		return terrain_mesh_resources[cache_key].mesh
	var decode_start=Time.get_ticks_usec();streaming_metrics.meshCacheMisses+=1
	if not mesh_cache_building and mesh_cache.has(p):
		var entry=mesh_cache[p]
		if FileAccess.file_exists(entry.path) and entry.hash==mesh_fingerprint(p,parent_path):return ResourceLoader.load(entry.path,"ArrayMesh",ResourceLoader.CACHE_MODE_IGNORE)
	var f=FileAccess.open("res://"+p,FileAccess.READ)
	var count=f.get_32()
	var indices=f.get_32()
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=f.get_buffer(count*12).to_float32_array().to_byte_array().to_vector3_array()
	arrays[Mesh.ARRAY_NORMAL]=f.get_buffer(count*12).to_float32_array().to_byte_array().to_vector3_array()
	var tangents=PackedFloat32Array()
	tangents.resize(count*4)
	for i in count:
		var n=arrays[Mesh.ARRAY_NORMAL][i]
		var t=Vector3(n.y,-n.x,0).normalized()
		tangents[i*4]=t.x
		tangents[i*4+1]=t.y
		tangents[i*4+2]=t.z
		tangents[i*4+3]=1.0
	arrays[Mesh.ARRAY_TANGENT]=tangents
	arrays[Mesh.ARRAY_TEX_UV]=f.get_buffer(count*8).to_vector2_array()
	arrays[Mesh.ARRAY_TEX_UV2]=f.get_buffer(count*8).to_vector2_array()
	var color_data=f.get_buffer(count*16).to_float32_array()
	var normals_path=parent_path.replace(".parent",".normal")
	var parent_normals_path=parent_path.replace(".parent",".pnormal")
	var parent_normals=PackedFloat32Array()
	if parent_path!="" and FileAccess.file_exists(normals_path):
		arrays[Mesh.ARRAY_NORMAL]=FileAccess.get_file_as_bytes(normals_path).to_vector3_array()
		parent_normals=FileAccess.get_file_as_bytes(parent_normals_path).to_float32_array()
	var colors=PackedColorArray()
	colors.resize(count)
	for i in count:
		var normal=Vector3(parent_normals[i*3],parent_normals[i*3+1],parent_normals[i*3+2]) if parent_normals.size()==count*3 else arrays[Mesh.ARRAY_NORMAL][i]
		colors[i]=Color(normal.x*.5+.5,normal.y*.5+.5,normal.z*.5+.5,1)
	arrays[Mesh.ARRAY_COLOR]=colors
	var parent_values=FileAccess.get_file_as_bytes(parent_path).to_float32_array() if parent_path!="" else PackedFloat32Array()
	var height_uv=PackedVector2Array()
	height_uv.resize(count)
	for i in count:height_uv[i]=Vector2(parent_values[i] if parent_values.size()==count else color_data[i*4],0)
	arrays[Mesh.ARRAY_TEX_UV2]=height_uv
	arrays[Mesh.ARRAY_INDEX]=f.get_buffer(indices*4).to_int32_array()
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var bytes=count*80+indices*4
	if not mesh_cache_building and bytes<=terrain_mesh_budget:
		while terrain_mesh_bytes+bytes>terrain_mesh_budget and not terrain_mesh_order.is_empty():
			var oldest=terrain_mesh_order.pop_front();terrain_mesh_bytes-=terrain_mesh_resources[oldest].bytes;terrain_mesh_resources.erase(oldest);streaming_metrics.meshCacheEvictions+=1
		terrain_mesh_resources[cache_key]={"mesh":mesh,"bytes":bytes};terrain_mesh_order.append(cache_key);terrain_mesh_bytes+=bytes
	streaming_metrics.meshDecodeMs+=(Time.get_ticks_usec()-decode_start)/1000.;streaming_metrics.meshCacheBytes=terrain_mesh_bytes
	return mesh

func geographical_baseline_ready():
	if context_node==null or context_node.mesh==null or regional_node==null or regional_node.mesh==null:return false
	if baseline_water_node==null or baseline_water_node.mesh==null:return false
	if get("eastern_surfaces")!=null:
		for surface in get("eastern_surfaces"):
			if surface.node==null or surface.node.mesh==null:return false
	return true

func load_tile(id):
	var begin=Time.get_ticks_usec()
	var d=tiles[id]
	var node=MeshInstance3D.new()
	node.name=id
	var parent_path="res://data/regional/"+id+".parent" if d.kind=="regional" else ("res://data/global/"+id+".parent" if d.kind=="world" else "")
	node.mesh=mesh_from_file(d.mesh,parent_path)
	var mat=base_material.duplicate()
	var coast_texture=regional_textures.land if d.kind=="regional" else global_textures.land
	mat.set_shader_parameter("coast",coast_texture)
	mat.set_shader_parameter("tile_bounds",Vector4(d.bounds.west,d.bounds.south,d.bounds.east,d.bounds.north))
	mat.set_shader_parameter("detail_strength",.32 if d.kind=="context" else 1.0)
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if d.kind=="regional" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	var heights=FileAccess.get_file_as_bytes("res://"+d.heights).to_float32_array()
	resident[id]={"node":node,"heights":heights,"descriptor":d,"mask":regional_land if d.kind=="regional" else global_land,"born":Time.get_ticks_msec(),"reveal":1.0 if id=="context" else 0.0}
	loading_ms.append((Time.get_ticks_usec()-begin)/1000.0)
	return node

func make_regional_backdrop():
	regional_heights=FileAccess.get_file_as_bytes("res://"+regional_manifest.heights).to_float32_array()
	regional_node=MeshInstance3D.new()
	regional_node.name="ItaliaSicilyContinuousTerrain"
	regional_node.mesh=mesh_from_file(regional_manifest.mesh)
	var mat=base_material.duplicate()
	mat.set_shader_parameter("tile_bounds",Vector4(6,35,20,49))
	mat.set_shader_parameter("neighbors",Vector4.ZERO)
	mat.set_shader_parameter("coast",regional_textures.land)
	regional_node.material_override=mat
	add_child(regional_node)

func regional_height(lon,lat):
	var n=int(regional_manifest.grid)
	var w=n+1
	var x=clamp((lon-6)*32,0.0,float(n)-.0001)
	var y=clamp((49-lat)*32,0.0,float(n)-.0001)
	var ix=int(x);var iy=int(y);var fx=x-ix;var fy=y-iy
	var a=regional_heights[iy*w+ix];var b=regional_heights[iy*w+ix+1]
	var c=regional_heights[(iy+1)*w+ix];var d=regional_heights[(iy+1)*w+ix+1]
	return a+(b-a)*fx+(c-a)*fy if fx+fy<1 else d+(c-d)*(1-fx)+(b-d)*(1-fy)

func contains(b,lon,lat):return lon>=b.west and lon<=b.east and lat>=b.south and lat<=b.north

func sample_entry(e,lon,lat):
	var d=e.descriptor
	var g=int(d.grid)
	var x=clamp((lon-d.bounds.west)/(d.bounds.east-d.bounds.west)*g,0.0,float(g)-.00001)
	var y=clamp((d.bounds.north-lat)/(d.bounds.north-d.bounds.south)*g,0.0,float(g)-.00001)
	var ix=int(x);var iy=int(y);var fx=x-ix;var fy=y-iy
	var a=mesh_vertex_height(e,ix,iy);var b=mesh_vertex_height(e,ix+1,iy)
	var c=mesh_vertex_height(e,ix,iy+1);var v=mesh_vertex_height(e,ix+1,iy+1)
	return a+(b-a)*fx+(c-a)*fy if fx+fy<1 else v+(c-v)*(1-fx)+(b-v)*(1-fy)

func mesh_vertex_height(e,gx,gy):
	var d=e.descriptor
	var b=d.bounds
	var x=float(gx)/d.grid*(d.width-1)
	var y=float(gy)/d.grid*(d.height-1)
	var ix=int(x)
	var iy=int(y)
	var jx=mini(ix+1,d.width-1)
	var jy=mini(iy+1,d.height-1)
	var values=e.heights
	var h=max(.001,lerp(lerp(values[iy*d.width+ix],values[iy*d.width+jx],x-ix),lerp(values[jy*d.width+ix],values[jy*d.width+jx],x-ix),y-iy)*.0015)
	if d.kind!="context":
		var u=float(gx)/d.grid;var v=float(gy)/d.grid
		var nx=e.get("neighbors",Vector4.ONE)
		var blend=1.0
		if nx.x<.5:blend=min(blend,u/.055)
		if nx.y<.5:blend=min(blend,(1-u)/.055)
		if nx.z<.5:blend=min(blend,v/.055)
		if nx.w<.5:blend=min(blend,(1-v)/.055)
		if clamp(blend,0.0,1.0)*e.reveal>=1.0:return h
		var lon=lerp(b.west,b.east,u);var lat=lerp(b.north,b.south,v)
		var parent=sample_entry(resident[d.parentId],lon,lat) if d.get("romaDetail",false) and resident.has(d.parentId) else (regional_height(lon,lat) if d.kind=="regional" else sample_entry(resident.context,lon,lat))
		h=lerp(parent,h,clamp(blend,0.0,1.0)*e.reveal)
	return h

func elevation(lon,lat):
	initialize_terrain_surface_service()
	var sample=terrain_surface_authority.sample_surface(lon,lat)
	return sample.elevation_metres*.001 if sample.status=="ready" else NAN

func initialize_terrain_surface_service():
	if terrain_surface_authority!=null:return
	var coordinates=preload("res://terrain_coordinate_frame.gd").new(ORIGIN.x,ORIGIN.y)
	terrain_surface_authority=preload("res://terrain_surface_authority.gd").new(coordinates)
	# Bind the virtual final legacy implementation, never the public wrapper.
	var provider=preload("res://terrain_legacy_provider.gd").new(Callable(self,"legacy_surface_elevation"))
	terrain_surface_authority.register_provider("campaign-legacy-v1",provider,true)
	terrain_migration_registry=preload("res://terrain_migration_registry.gd").new(terrain_surface_authority)

func terrain_publication_revision():
	return terrain_surface_authority.publication_revision if terrain_surface_authority!=null else 0
func create_native_campaign_viewport():
	initialize_terrain_surface_service()
	if is_instance_valid(native_campaign_viewport) and not native_campaign_viewport.is_queued_for_deletion():return native_campaign_viewport
	var candidate=preload("res://terrain_campaign_viewport.gd").new();add_child(candidate)
	if not candidate.configure(self):
		push_error(candidate.last_error);candidate.free();return null
	native_campaign_viewport=candidate;return candidate
func native_campaign_actor_sources():
	# Evaluate at refresh time: research and streamed scenery roots can appear
	# after the initial snapshot. Required systems may not be silently omitted.
	if settlements==null or settlements.visual_pipeline==null or settlements.building_system==null:return null
	var result={"settlement-markers":marker_root,"vegetation":vegetation_root,"settlement-population":settlements.root,"settlement-pipeline":settlements.visual_pipeline.root,"building-displays":settlements.building_system.root}
	for source in result.values():
		if not is_instance_valid(source):return null
	if is_instance_valid(city_root):result["city-environment"]=city_root
	if is_instance_valid(research_root):result["research-markers"]=research_root
	if political_map!=null and is_instance_valid(political_map.points):result["political-markers"]=political_map.points
	return result
func native_campaign_hydrology_sources():
	# Explicit source identities for private migration staging. Production owner
	# coverage remains unaccepted until river rebuilding/streaming is integrated.
	var result={"hydrology/lakes":inland_lake_node,"hydrology/strategic-world":strategic_world_rivers,"hydrology/strategic-regional":strategic_regional_rivers}
	for source in result.values():
		if not is_instance_valid(source):return null
	if river_building:return null
	if is_instance_valid(regional_river):result["hydrology/regional-ribbons"]=regional_river
	return result
func native_campaign_actor_revision():
	var status=native_campaign_actor_revision_status()
	return status.revision if status.get("productionCoverageAccepted",false) else -1
func native_campaign_actor_revision_status():
	var selected_sources=native_campaign_actor_sources();var registered={}
	if selected_sources==null:return actor_revision_set.sample(null,{})
	for group in selected_sources:
		var producers={"world":Callable(self,"source_actor_revision")}
		match group:
			"vegetation":
				if scenery!=null:producers["regional-scenery"]=Callable(scenery,"source_revision")
				else:producers["regional-scenery"]=Callable()
			"settlement-population":producers["settlement-population"]=Callable(settlements,"source_revision")
			"settlement-pipeline":producers["settlement-pipeline"]=Callable(settlements.visual_pipeline,"source_revision")
			"building-displays":producers["building-displays"]=Callable(settlements.building_system,"source_revision")
			"settlement-markers":producers["population-labels"]=Callable(settlements,"source_revision")
			"city-environment","research-markers","political-markers":pass
			_:continue
		if group in ["vegetation","city-environment","settlement-population","settlement-markers","political-markers"]:
			producers["political-map"]=Callable(political_map,"source_revision") if political_map!=null else Callable()
		registered[group]={"root":selected_sources[group],"producers":producers}
	var status=actor_revision_set.sample(selected_sources,registered)
	status["productionCoverageAccepted"]=false
	status["scope"]="Diagnostic explicit producer/root revisions; no automatic driver activation or certification of external/manual source writes"
	status["auditedObligations"]=["world marker/research/city/vegetation writes","regional scenery and population","visual pipeline/building/nested environment writes","political point/visibility/transparency writes","faction and northern-label marker suppression"]
	return status
func guard_native_footprint(point,size_km,yaw=0.):
	initialize_terrain_surface_service()
	if terrain_surface_authority.regions.is_empty():return {"status":"legacy"}
	if terrain_coverage_guard==null or terrain_coverage_guard.authority!=terrain_surface_authority:terrain_coverage_guard=preload("res://terrain_coverage_guard.gd").new(terrain_surface_authority)
	var geo=unproject(point);var center=terrain_surface_authority.frame.geo_to_local(geo.x,geo.y)
	var bounds=terrain_coverage_guard.extent(terrain_coverage_guard.corners(center,size_km*1000.,yaw))
	if not terrain_coverage_guard.needed(bounds):return {"status":"legacy"}
	return terrain_coverage_guard.footprint(geo.x,geo.y,size_km*1000.,yaw)
func terrain_sample_is_current(sample):
	if terrain_surface_authority==null or sample.get("publication_revision",-1)!=terrain_surface_authority.publication_revision:return false
	var provider=terrain_surface_authority.providers.get(sample.get("provider",""))
	return provider!=null and provider.is_ready() and provider.can_use_frame(terrain_surface_authority.frame)

func sample_placement_surface(lon,lat,legacy_policy:Callable):
	initialize_terrain_surface_service()
	var sample=terrain_surface_authority.sample_placement(lon,lat,legacy_policy)
	sample["height"]=sample.elevation_metres*.001 if sample.status=="ready" else NAN
	sample["land"]=sample.status=="ready" and sample.land_or_water=="land"
	return sample

func sample_placement_land(lon,lat,legacy_policy:Callable):
	initialize_terrain_surface_service()
	var sample=terrain_surface_authority.sample_placement_land(lon,lat,legacy_policy)
	return sample.status=="ready" and sample.land_or_water=="land"

func legacy_surface_elevation(lon,lat):
	var best=resident.context
	var area=100000.0
	for id in resident:
		var e=resident[id]
		var b=e.descriptor.bounds
		var size=(b.east-b.west)*(b.north-b.south)
		if contains(b,lon,lat) and size<area:best=e;area=size
	var in_region=regional_active and contains(regional_manifest.bounds,lon,lat)
	if in_region and best.descriptor.kind!="regional":return regional_height(lon,lat)
	return max(.001,sample_entry(best,lon,lat))

func is_land(lon,lat,_local_surfaces=null):
	if contains(regional_manifest.bounds,lon,lat):
		var x=clampi(roundi((lon-6)*512),0,7168)
		var y=clampi(roundi((49-lat)*512),0,7168)
		return regional_land.get_pixel(x,y).r>.5
	var x=clampi(roundi((lon+12)*128),0,11136)
	var y=clampi(roundi((62-lat)*128),0,6400)
	return global_land.get_pixel(x,y).r>.5

func make_water():
	water_material=ShaderMaterial.new()
	water_material.shader=load("res://water.gdshader")
	var ripples=Image.load_from_file("res://data/visual/water-ripples.png")
	ripples.generate_mipmaps()
	water_material.set_shader_parameter("ripple_normals",ImageTexture.create_from_image(ripples))
	water_material.set_shader_parameter("strategic_land",load("res://data/tiles/context-coast.png"))
	for key in visual_settings.water:
		var value=visual_settings.water[key]
		if value is Array:value=Vector3(value[0],value[1],value[2])
		water_material.set_shader_parameter(key,value)
	water_material.render_priority=-128
	water_material.set_shader_parameter("shore_mask",load("res://data/ocean-exclusion.png"))
	water_material.set_shader_parameter("regional_ocean",regional_textures.ocean)
	water_material.set_shader_parameter("regional_shore",regional_textures.shore)
	water_material.set_shader_parameter("regional_land",regional_textures.land)
	water_material.set_shader_parameter("global_land",global_textures.land)
	water_material.set_shader_parameter("global_ocean",global_textures.ocean)
	water_material.set_shader_parameter("global_shore",global_textures.shore)
	var water=MeshInstance3D.new();baseline_water_node=water
	var plane=PlaneMesh.new()
	plane.size=Vector2(40000,40000)
	water.mesh=plane
	water.position.y=0.0
	water.material_override=water_material
	water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	if not OS.get_cmdline_user_args().has("--legacy-ocean") and RenderingServer.get_current_rendering_method()=="forward_plus" and RenderingServer.get_rendering_device()!=null and read_json("data/ocean-settings.json").enabled:
		ocean_renderer=preload("res://ocean/ocean_controller.gd").new()
		add_child(ocean_renderer);ocean_renderer.setup(self,water,water_material)
		set_meta("ocean_renderer",ocean_renderer)

func set_water_animation(enabled):
	water_animation_enabled=enabled
	if water_toggle!=null:water_toggle.set_pressed_no_signal(enabled)
	water_material.set_shader_parameter("water_time",water_time)

func make_markers():
	actor_revision.begin()
	_make_markers_owned()
	actor_revision.end()
func _make_markers_owned():
	marker_root=Node3D.new()
	add_child(marker_root)
	for s in sites:
		var label=Label3D.new()
		label.text=s.name
		label.font_size=44
		label.outline_size=10
		label.modulate=Color("f3dfab")
		label.outline_modulate=Color("16252b")
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test=true
		marker_root.add_child(label)
		markers.append({"site":s,"label":label})

var campaign_ui
func make_ui():
	campaign_ui=preload("res://ui/campaign_ui.gd").new()
	add_child(campaign_ui)
	campaign_ui.setup(self)

func filter_sites(query):
	site_list.clear()
	for s in sites:
		if query.is_empty() or query.to_lower() in s.name.to_lower():
			site_list.add_item(s.name)
			site_list.set_item_metadata(site_list.item_count-1,s.key)

func select_list(index):select_site(site_list.get_item_metadata(index))

func select_site(key):
	if capture_name!="":return
	if has_meta("settlement_inspection"):remove_meta("settlement_inspection")
	for s in sites:
		if s.key==key:
			if campaign_ui!=null:campaign_ui.show_settlement(s)
			selected=key
			goal_focus=Vector2(s.lon,s.lat)
			goal_distance=12.0 if key=="catana" else 70.0
			selection_label.text="%s\n%.6f° E · %.6f° N\n%s" % [s.name,s.lon,s.lat,s.id]
			return

func jump(name):
	var view=navigation.resolve(name)
	if view.is_empty():return false
	if has_meta("settlement_inspection"):remove_meta("settlement_inspection")
	camera_path="production"
	resolved_view=name
	print("PRODUCTION_VIEW_RESOLVED ",name," distance=",view[2])
	goal_focus=Vector2(view[0],view[1])
	goal_distance=clamp(float(view[2]),visual_settings.camera.minimum_distance_km,visual_settings.camera.maximum_distance_km)
	pitch=view[3]
	yaw=view[4]
	if ready_frame==0 or capture_name!="":focus=goal_focus;distance=goal_distance
	queue_tiles()
	return true

func queue_tiles():
	var family="regional" if distance<1800 and focus.x>=6 and focus.x<=20 and focus.y>=35 and focus.y<=49 else "world"
	if distance>6000:family="context"
	var candidates=[]
	for id in tiles:
		var d=tiles[id]
		if d.get("romaDetail",false):
			var detail_focus=Vector2((d.bounds.west+d.bounds.east)*.5,(d.bounds.south+d.bounds.north)*.5)
			if distance>15 or focus.distance_to(detail_focus)>(.065 if id=="aricia-landscape" else .03):continue
		if d.kind!=family:continue
		var b=d.bounds
		var center=Vector2((b.west+b.east)*.5,(b.south+b.north)*.5)
		candidates.append({"id":id,"score":center.distance_squared_to(focus)})
	candidates.sort_custom(func(a,b):return a.score<b.score)
	var next=[]
	for item in candidates.slice(0,12):next.append(item.id)
	if next==desired:return
	desired=next
	queue=[]
	for id in desired:
		if not resident.has(id):queue.append(id)
	for id in resident.keys():
		if id!="context" and not desired.has(id):
			resident[id].node.queue_free()
			resident.erase(id)
	last_family=family
	update_coverage()

func update_coverage():
	var rectangles=PackedVector4Array()
	for id in resident:
		if id=="context":continue
		if resident[id].reveal<1.:continue
		var b=tiles[id].bounds
		rectangles.append(Vector4((b.west+12)/87,(62-b.north)/50,(b.east+12)/87,(62-b.south)/50))
	var count=rectangles.size()
	while rectangles.size()<12:rectangles.append(Vector4.ZERO)
	context_node.material_override.set_shader_parameter("children",rectangles)
	context_node.material_override.set_shader_parameter("child_count",count)
	var regional_rectangles=PackedVector4Array()
	for id in resident:
		if resident[id].descriptor.kind=="regional" and resident[id].reveal>=1.:
			var b=tiles[id].bounds
			regional_rectangles.append(Vector4((b.west+12)/87,(62-b.north)/50,(b.east+12)/87,(62-b.south)/50))
	var regional_count=regional_rectangles.size()
	while regional_rectangles.size()<12:regional_rectangles.append(Vector4.ZERO)
	if regional_node!=null:
		regional_node.material_override.set_shader_parameter("children",regional_rectangles)
		regional_node.material_override.set_shader_parameter("child_count",regional_count)
	if resident.has("N41E12"):
		var parent_material=resident.N41E12.node.material_override
		var detail_rects=PackedVector4Array()
		for id in resident:
			if not tiles[id].get("romaDetail",false):continue
			if resident[id].reveal<1.:continue
			var b=tiles[id].bounds
			detail_rects.append(Vector4((b.west+12)/87,(62-b.north)/50,(b.east+12)/87,(62-b.south)/50))
		parent_material.set_shader_parameter("child_count",detail_rects.size())
		parent_material.set_shader_parameter("coverage_overlap_km",0.0 if not detail_rects.is_empty() else visual_settings.terrain.get("coverage_overlap_km",.6))
		while detail_rects.size()<12:detail_rects.append(Vector4.ZERO)
		parent_material.set_shader_parameter("children",detail_rects)
	for id in resident:
		if id=="context":continue
		var b=tiles[id].bounds
		var nx=Vector4.ZERO
		for other in resident:
			if other==id or other=="context":continue
			var c=tiles[other].bounds
			if abs(c.east-b.west)<.0001 and c.south==b.south:nx.x=1
			if abs(c.west-b.east)<.0001 and c.south==b.south:nx.y=1
			if abs(c.south-b.north)<.0001 and c.west==b.west:nx.z=1
			if abs(c.north-b.south)<.0001 and c.west==b.west:nx.w=1
		resident[id]["neighbors"]=nx
		resident[id].node.material_override.set_shader_parameter("neighbors",nx)

func profile_stage(label,begin,stages):
	var end=Time.get_ticks_usec()
	stages[label]=(end-begin)/1000.0
	stage_maxima[label]=max(stage_maxima.get(label,0.0),stages[label])
	return end

func evidence_metadata():
	return {"sourceRevision":source_manifest.get("sourceRevision","diagnostic-unversioned"),"recordedAtUtc":Time.get_datetime_string_from_system(true)+"Z","baseCommit":source_manifest.get("baseCommit","")}

func is_settled():
	if settlements!=null and not settlements.is_ready():return false
	if not queue.is_empty() or not scenery.is_ready() or river_building:return false
	for id in resident:
		if resident[id].reveal<1:return false
	return true

func _process(delta):
	var cpu_clock=Time.get_ticks_usec()
	var stages={}
	if water_animation_enabled and not get_tree().paused and DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_MINIMIZED:
		water_time+=delta
		water_material.set_shader_parameter("water_time",water_time)
		if nile_material!=null:nile_material.set_shader_parameter("water_time",water_time)
		if inland_water_material!=null:inland_water_material.set_shader_parameter("water_time",water_time)
		if landscape_quality!=null:landscape_quality.freeze_water(water_time)
	var now_usec=Time.get_ticks_usec()
	var wall_ms=(now_usec-last_frame_usec)/1000.0 if last_frame_usec>0 else delta*1000.0
	last_frame_usec=now_usec
	if wall_ms>33.3:
		frame_stages.append({"frame":ready_frame,"wallMs":wall_ms,"previousCpuStagesMs":previous_cpu_stages.duplicate(),"renderCpuMs":RenderingServer.viewport_get_measured_render_time_cpu(get_viewport().get_viewport_rid()),"renderGpuMs":RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())})
		frame_stages.sort_custom(func(a,b):return a.wallMs>b.wallMs)
		if frame_stages.size()>40:frame_stages.pop_back()
	peak_frame_ms=max(peak_frame_ms,wall_ms)
	all_frame_times.append(wall_ms)
	if all_frame_times.size()>900:all_frame_times.pop_front()
	ready_frame+=1
	var dt=min(delta,.05)
	goal_focus=goal_focus.clamp(Vector2(-11.9,12.1),Vector2(74.9,61.9))
	var camera_aspect=get_viewport().get_visible_rect().size.x/max(1.,get_viewport().get_visible_rect().size.y)
	var camera_limit=strategic_camera.maximum_at(self,goal_focus,pitch,yaw,camera_aspect)
	goal_distance=clamp(goal_distance,minimum_camera_distance(),camera_limit)
	focus=focus.lerp(goal_focus,1.0-exp(-dt*9))
	# Vector2 is float32: easing can stall several ULPs short of its endpoint.
	if focus.distance_to(goal_focus)<.0001:focus=goal_focus
	var next_distance=lerp(distance,goal_distance,1.0-exp(-dt*9))
	var max_zoom_step=visual_settings.camera.max_zoom_step_fraction
	distance=clamp(next_distance,distance*(1.0-max_zoom_step),distance*(1.0+max_zoom_step))
	if capture_name!="":distance=goal_distance
	if not automation_input_locked and (detail_loading==null or not detail_loading.covering) and not (get_viewport().gui_get_focus_owner() is LineEdit) and capture_name=="" and (campaign_ui==null or not campaign_ui.blocks_camera()):
		var move=Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))-float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)))
		if move.length()>0:
			var p=project(goal_focus.x,goal_focus.y)
			var speed=max(.1,distance*.35)*dt
			p+=Vector3(move.x,0,-move.y).rotated(Vector3.UP,deg_to_rad(yaw))*speed
			goal_focus=unproject(p)
		if Input.is_physical_key_pressed(KEY_Q):yaw+=dt*40
		if Input.is_physical_key_pressed(KEY_E):yaw-=dt*40
	goal_focus.x=clamp(goal_focus.x,-12.0,75.0)
	goal_focus.y=clamp(goal_focus.y,12.0,62.0)
	target=project(focus.x,focus.y)
	target.y=elevation(focus.x,focus.y)
	var desired_pitch=strategic_camera.pitch_for(pitch,distance)
	view_pitch=lerp(view_pitch,desired_pitch,1.-exp(-dt*10.)) if ready_frame>1 else desired_pitch
	view_yaw=rad_to_deg(lerp_angle(deg_to_rad(view_yaw),deg_to_rad(yaw),1.-exp(-dt*10.))) if ready_frame>1 else yaw
	var offset=Vector3(0,sin(deg_to_rad(view_pitch)),cos(deg_to_rad(view_pitch))).rotated(Vector3.UP,deg_to_rad(view_yaw))*distance
	camera.position=target+offset
	# Kilometre units require a useful near plane on a 24-bit compatibility depth buffer.
	# A metre-scale near plane at regional zoom quantizes coastal ground into the sea.
	camera.near=max(.003,distance*.025)
	camera.far=max(500.0,distance*5+200)
	camera.look_at(target)
	if not comparison_camera.is_empty():
		var p=comparison_camera.position
		camera.position=Vector3(p[0],p[1],p[2])
		var direction=Vector3(0,sin(deg_to_rad(comparison_camera.pitch)),cos(deg_to_rad(comparison_camera.pitch))).rotated(Vector3.UP,deg_to_rad(comparison_camera.yaw))
		camera.look_at(camera.position-direction*comparison_camera.distance)
	water_material.set_shader_parameter("camera_distance",distance)
	if inland_water_material!=null:inland_water_material.set_shader_parameter("camera_distance",distance)
	if nile_material!=null:nile_material.set_shader_parameter("camera_distance",distance)
	sun.directional_shadow_max_distance=clamp(distance*1.6,3.0,360.0)
	regional_active=distance<3300
	regional_node.visible=regional_active
	regional_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if distance>8 and terrain_shadow_enabled else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	strategic_regional_rivers.visible=not regional_active
	strategic_world_rivers.visible=distance>=500
	var tuning=visual_settings.camera
	var material_detail=lerp(1.0,tuning.distant_material_weight,smoothstep(tuning.detail_near_km,tuning.detail_far_km,distance))
	context_node.material_override.set_shader_parameter("detail_strength",material_detail)
	context_node.material_override.set_shader_parameter("camera_distance",distance)
	regional_node.material_override.set_shader_parameter("detail_strength",material_detail)
	regional_node.material_override.set_shader_parameter("camera_distance",distance)
	for id in resident:
		resident[id].node.material_override.set_shader_parameter("clip_region",regional_active and resident[id].descriptor.kind!="regional")
		resident[id].node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if resident[id].descriptor.kind=="regional" and distance>8 and terrain_shadow_enabled else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var atmosphere=visual_settings.lighting
	scene_environment.fog_mode=Environment.FOG_MODE_DEPTH
	scene_environment.fog_density=atmosphere.fog_density
	scene_environment.fog_depth_begin=distance*atmosphere.fog_begin_fraction
	scene_environment.fog_depth_end=max(distance,atmosphere.fog_min_distance_km)*atmosphere.fog_end_fraction
	scene_environment.fog_depth_curve=atmosphere.fog_depth_curve
	var haze=atmosphere.fog_color
	scene_environment.fog_light_color=Color(haze[0],haze[1],haze[2])
	actor_revision.set_property(vegetation_root,"visible",distance<190 and (political_map==null or smoothstep(0.,.45,political_map.weight_at(distance))<1.))
	scene_environment.ssao_enabled=distance<18
	actor_revision.set_property(city_root,"visible",distance<20)
	cpu_clock=profile_stage("camera_materials",cpu_clock,stages)
	tick+=dt
	if tick>.4 or (detail_loading!=null and detail_loading.refresh_needed()):
		tick=0
		queue_tiles()
	if queue.size()>0:
		load_tile(queue.pop_front())
		update_coverage()
	cpu_clock=profile_stage("tile_upload",cpu_clock,stages)
	var coverage_changed=false
	for id in resident:
		if id=="context":continue
		var was_revealed=resident[id].reveal>=1.
		resident[id].reveal=clamp((Time.get_ticks_msec()-resident[id].born)/650.0,0.0,1.0)
		coverage_changed=coverage_changed or (not was_revealed and resident[id].reveal>=1.)
		resident[id].node.material_override.set_shader_parameter("reveal",resident[id].reveal)
		resident[id].node.material_override.set_shader_parameter("detail_strength",material_detail)
		resident[id].node.material_override.set_shader_parameter("camera_distance",distance)
	if coverage_changed:update_coverage()
	if queue.is_empty() and city_root.get_child_count()==0 and resident.has("N37E15") and resident.N37E15.reveal>=1.0:
		build_catana()
	cpu_clock=profile_stage("city",cpu_clock,stages)
	if queue.is_empty() and distance<500 and regional_active and not river_building:
		var signature=river_view_signature()
		var stable=true
		for id in resident:
			if resident[id].reveal<1:stable=false
		if signature!=river_signature and stable:
			river_signature=signature
			make_regional_rivers(signature)
	if regional_river!=null:regional_river.visible=distance<500
	cpu_clock=profile_stage("rivers",cpu_clock,stages)
	scenery.tick()
	settlements.tick()
	cpu_clock=profile_stage("scenery",cpu_clock,stages)
	var settled=is_settled()
	if settled:
		settled_frame_times.append(wall_ms)
		settled_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()))
		settled_render_cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(get_viewport().get_viewport_rid()))
	else:
		settled_frame_times.clear();settled_gpu.clear();settled_render_cpu.clear()
	if settled_frame_times.size()>300:settled_frame_times.pop_front()
	if settled_gpu.size()>300:settled_gpu.pop_front();settled_render_cpu.pop_front()
	update_markers()
	settlements.update_labels()
	political_map.update()
	cpu_clock=profile_stage("markers",cpu_clock,stages)
	if ready_frame>90:frame_times.append(wall_ms)
	if frame_times.size()>900:frame_times.pop_front()
	status.text="%d FPS   ·   %.1f km camera   ·   %d terrain tiles   ·   WASD geographic navigation" % [Engine.get_frames_per_second(),distance,resident.size()]
	profile_stage("ui",cpu_clock,stages)
	previous_cpu_stages=stages
	if capture_name!="" and ready_frame>600 and settled_frame_times.size()>=180 and not capture_done:
		capture_done=true
		capture()

func update_markers():
	var occupied=[]
	var political_weight=political_map.weight_at(distance) if political_map!=null else 0.
	var ordered=markers
	if political_weight>0.:
		ordered=markers.duplicate()
		ordered.sort_custom(func(a,b):
			var ap=0 if a.site.key==selected else (1 if a.site.key=="roma" else 2)
			var bp=0 if b.site.key==selected else (1 if b.site.key=="roma" else 2)
			return ap<bp if ap!=bp else a.site.id<b.site.id)
	for m in ordered:
		var s=m.site
		actor_revision.set_property(m.label,"position",Vector3(s.x,elevation(s.lon,s.lat)+max(.015,distance*.002),s.z))
		var marker_size=max(.0003,distance*.00025)
		if settlements!=null and settlements.roma_enabled and (s.key=="roma" or settlements.identity_models.has(s.key)) and distance<3.:marker_size=max(.00004,distance*.00025)
		actor_revision.set_property(m.label,"pixel_size",marker_size)
		actor_revision.set_property(m.label,"offset",Vector2(0.,political_weight*30.))
		var marker_visible=distance>8 or m.label.position.distance_to(target)<distance*1.2
		if camera.is_position_behind(m.label.position):marker_visible=false
		var screen=camera.unproject_position(m.label.position)
		var width=lerp(90.,max(60.,s.name.length()*7.5),political_weight)
		var rect=Rect2(screen-Vector2(lerp(38.,width*.5,political_weight),10),Vector2(width,25))
		var viewport_size=get_viewport().get_visible_rect().size
		if screen.x<20 or screen.x>viewport_size.x-20 or screen.y<20 or screen.y>viewport_size.y-20:marker_visible=false
		if campaign_ui!=null and campaign_ui.obscures_marker(screen):marker_visible=false
		for r in occupied:
			if rect.intersects(r):marker_visible=false
		var layout_visible=marker_visible
		if political_map!=null and not political_map.marker_allowed(s):marker_visible=false
		if has_method("uses_northern_labels") and call("uses_northern_labels") and get("cartographic_rollout").contains(Vector2(s.lon,s.lat)):marker_visible=false
		actor_revision.set_property(m.label,"visible",marker_visible)
		if layout_visible:occupied.append(rect)
		actor_revision.set_property(m.label,"modulate",Color("ffdc80") if s.key==selected else Color("f0e4c3"))

func _unhandled_input(event):
	if automation_input_locked or capture_name!="" or (detail_loading!=null and detail_loading.covering) or (campaign_ui!=null and is_instance_valid(campaign_ui.modal)):return
	if event is InputEventKey and event.pressed and event.keycode==KEY_HOME:jump("overview")
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:zoom_at(event.position,.85)
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:zoom_at(event.position,1.0/.85)
		if event.button_index==MOUSE_BUTTON_LEFT:
			var best=""
			var near=26.0
			for m in markers:
				if camera.is_position_behind(m.label.position):continue
				var d=camera.unproject_position(m.label.position).distance_to(event.position)
				if d<near:best=m.site.key;near=d
			if best!="":select_site(best)
	if event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_RIGHT:yaw-=event.relative.x*.22;pitch=clamp(pitch+event.relative.y*.18,8.0,89.0)
		if event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			var p=project(goal_focus.x,goal_focus.y)
			p+=Vector3(-event.relative.x,0,-event.relative.y).rotated(Vector3.UP,deg_to_rad(yaw))*distance*.0007
			goal_focus=unproject(p)

func minimum_camera_distance():
	var normal=float(visual_settings.camera.minimum_distance_km)
	if not has_meta("settlement_inspection"):return normal
	var inspection=get_meta("settlement_inspection")
	if goal_focus.distance_to(inspection.focus)>.004 or goal_distance>normal*1.25:
		remove_meta("settlement_inspection");return normal
	return min(normal,.12)
func zoom_at(screen,ratio):
	var next=clamp(goal_distance*ratio,minimum_camera_distance(),visual_settings.camera.maximum_distance_km)
	var ray=camera.project_ray_normal(screen)
	if ray.y<-.01:
		var origin=camera.project_ray_origin(screen)
		var hit=origin+ray*((target.y-origin.y)/ray.y)
		var center=project(goal_focus.x,goal_focus.y)
		goal_focus=unproject(center+(hit-target)*(1.0-next/goal_distance))
	goal_distance=next

func make_rivers():
	for regional in [false,true]:
		var mesh=ImmediateMesh.new()
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color("477f87")
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mesh.surface_begin(Mesh.PRIMITIVE_LINES,mat)
		for f in hydrology.rivers:
			var lines=f.geometry.coordinates if f.geometry.type=="MultiLineString" else [f.geometry.coordinates]
			for line in lines:
				for i in range(1,line.size()):
					var p0=line[i-1]
					if contains(regional_manifest.bounds,p0[0],p0[1])!=regional:continue
					for p in [line[i-1],line[i]]:
						var v=project(p[0],p[1]);v.y=elevation(p[0],p[1])+.025
						mesh.surface_add_vertex(v)
		mesh.surface_end()
		var node=MeshInstance3D.new()
		node.mesh=mesh
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		if regional:strategic_regional_rivers=node
		else:strategic_world_rivers=node

func make_lakes():
	var lakes=read_json("data/lakes.json")
	var regional_levels=read_json("data/regional/lake-levels.json")
	var mesh=ImmediateMesh.new()
	var mat=ShaderMaterial.new();mat.shader=load("res://inland_water.gdshader")
	inland_water_material=mat
	if ocean_renderer!=null:ocean_renderer.bind_inland_surface(mat)
	else:mat.set_shader_parameter("ripple_normals",water_material.get_shader_parameter("ripple_normals"))
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,mat)
	for lake in lakes:
		for index in lake.indices:
			var p=lake.vertices[index]
			mesh.surface_set_normal(Vector3.UP);mesh.surface_set_uv(Vector2(.5,0))
			mesh.surface_add_vertex(Vector3(p[0],regional_levels.get(str(lake.id),p[1]),p[2]))
	mesh.surface_end()
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	inland_lake_node=node

func river_view_signature():
	return str(resident.keys())+str(Vector2i(floori(focus.x),floori(focus.y)))+str(distance<presentation.settings.river_rendering.near_distance_km)

func make_regional_rivers(signature):
	# Original ribbons follow existing centreline data. Width is a visual convention,
	# not a historical bank survey. Resample against the active terrain surface.
	river_building=true
	var chunk_begin=Time.get_ticks_usec()
	var mesh=ImmediateMesh.new()
	var mat=inland_water_material
	var points=[]
	var arid_points=[]
	var landscape_points=[]
	var landscape_uv=[]
	var landscape_flow=[]
	for f in hydrology.rivers:
		var lines=f.geometry.coordinates if f.geometry.type=="MultiLineString" else [f.geometry.coordinates]
		for line in lines:
			var along=0.0
			var flow_sign=1.0
			if landscape_quality!=null and line.size()>1:
				flow_sign=1.0 if elevation(line[0][0],line[0][1])>=elevation(line[-1][0],line[-1][1]) else -1.0
			for i in range(1,line.size()):
				if Time.get_ticks_usec()-chunk_begin>2000:
					river_profile.maxChunkMs=max(river_profile.maxChunkMs,(Time.get_ticks_usec()-chunk_begin)/1000.0)
					await get_tree().process_frame
					if signature!=river_view_signature() or distance>=500:
						river_building=false;river_signature="";river_profile.cancelled+=1;return
					chunk_begin=Time.get_ticks_usec()
				var a=Vector2(line[i-1][0],line[i-1][1])
				var b=Vector2(line[i][0],line[i][1])
				var high_resolution_source=contains(regional_manifest.bounds,a.x,a.y)
				var projected=project(a.x,a.y)
				var segment_length=projected.distance_to(project(b.x,b.y))
				var segment_start=along
				along+=segment_length
				if projected.distance_to(target)>max(80.0,distance*1.5):continue
				var river_tuning=presentation.settings.river_rendering
				var spacing=river_tuning.near_sample_km if distance<river_tuning.near_distance_km else river_tuning.far_sample_km
				var roma_river=false
				if resident.has("roma-local"):
					var rb=tiles["roma-local"].bounds
					roma_river=max(a.x,b.x)>=rb.west and min(a.x,b.x)<=rb.east and max(a.y,b.y)>=rb.south and min(a.y,b.y)<=rb.north
					if roma_river:spacing=min(spacing,.02)
				var steps=max(1,int(projected.distance_to(project(b.x,b.y))/spacing))
				var width=.0225 if high_resolution_source else .075
				var prev=line[max(0,i-2)];var next=line[min(line.size()-1,i+1)]
				var side_a=preload("res://river_geometry.gd").bank_offset(project(prev[0],prev[1]),project(a.x,a.y),project(b.x,b.y),width)
				var side_b=preload("res://river_geometry.gd").bank_offset(project(a.x,a.y),project(b.x,b.y),project(next[0],next[1]),width)
				for j in steps:
					if Time.get_ticks_usec()-chunk_begin>2000:
						river_profile.maxChunkMs=max(river_profile.maxChunkMs,(Time.get_ticks_usec()-chunk_begin)/1000.0)
						await get_tree().process_frame
						if signature!=river_view_signature() or distance>=500:
							river_building=false;river_signature="";river_profile.cancelled+=1;return
						chunk_begin=Time.get_ticks_usec()
					var ga=a.lerp(b,float(j)/steps)
					var gb=a.lerp(b,float(j+1)/steps)
					if not is_land(ga.x,ga.y):continue
					var shape=preload("res://river_geometry.gd")
					var pa=shape.surface_point(project(prev[0],prev[1]),project(a.x,a.y),project(b.x,b.y),project(next[0],next[1]),float(j)/steps,width)
					var pb=shape.surface_point(project(prev[0],prev[1]),project(a.x,a.y),project(b.x,b.y),project(next[0],next[1]),float(j+1)/steps,width)
					var terrain_a=unproject(pa);var terrain_b=unproject(pb)
					pa.y=elevation(terrain_a.x,terrain_a.y)+.003;pb.y=elevation(terrain_b.x,terrain_b.y)+.003
					var sa=side_a.lerp(side_b,float(j)/steps);var sb=side_a.lerp(side_b,float(j+1)/steps)
					if roma_river:
						# The finer existing DEM needs bank-aware sampling; retain source XY/width.
						for bank in [-1.0,1.0]:
							var edge_a=unproject(pa+sa*bank);var edge_b=unproject(pb+sb*bank)
							pa.y=max(pa.y,elevation(edge_a.x,edge_a.y)+.003)
							pb.y=max(pb.y,elevation(edge_b.x,edge_b.y)+.003)
					var ribbon=[pa-sa,pa+sa,pb-sb,pa+sa,pb+sb,pb-sb]
					if landscape_quality!=null and ga.x>=12.27 and ga.x<=12.86 and ga.y>=41.60 and ga.y<=42.04:
						landscape_points.append_array(ribbon)
						var tangent=(pb-pa).normalized()*flow_sign
						var at_a=(segment_start+segment_length*float(j)/steps)*1000.*flow_sign
						var at_b=(segment_start+segment_length*float(j+1)/steps)*1000.*flow_sign
						landscape_uv.append_array([Vector2(0,at_a),Vector2(1,at_a),Vector2(0,at_b),Vector2(1,at_a),Vector2(1,at_b),Vector2(0,at_b)])
						for k in 6:landscape_flow.append(Color(tangent.x*.5+.5,tangent.z*.5+.5,0,1))
					elif presentation.north_africa(ga.x,ga.y)>.01:arid_points.append_array(ribbon)
					else:points.append_array(ribbon)
	river_profile.maxChunkMs=max(river_profile.maxChunkMs,(Time.get_ticks_usec()-chunk_begin)/1000.0)
	if points.is_empty() and arid_points.is_empty() and landscape_points.is_empty():
		if regional_river!=null:regional_river.queue_free();regional_river=null
		river_building=false;river_profile.completed+=1;return
	var upload_begin=Time.get_ticks_usec()
	if not landscape_points.is_empty():
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,landscape_quality.river)
		for i in landscape_points.size():
			mesh.surface_set_normal(Vector3.UP);mesh.surface_set_uv(landscape_uv[i]);mesh.surface_set_color(landscape_flow[i]);mesh.surface_add_vertex(landscape_points[i])
		mesh.surface_end()
	if not points.is_empty():
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,mat)
		var across=[0.0,1.0,0.0,1.0,1.0,0.0]
		for i in points.size():
			mesh.surface_set_normal(Vector3.UP);mesh.surface_set_uv(Vector2(across[i%6],0));mesh.surface_add_vertex(points[i])
		mesh.surface_end()
	if not arid_points.is_empty():
		if nile_material==null:
			nile_material=ShaderMaterial.new();nile_material.shader=load("res://inland_water.gdshader")
			if ocean_renderer!=null:ocean_renderer.bind_inland_surface(nile_material)
			else:nile_material.set_shader_parameter("ripple_normals",water_material.get_shader_parameter("ripple_normals"))
		var tuning=read_json("data/foundation-settings.json").river
		for key in ["roughness","specular"]:nile_material.set_shader_parameter("river_"+key,tuning[key])
		nile_material.set_shader_parameter("bank_fraction",tuning.bank_fraction)
		nile_material.set_shader_parameter("water_time",water_time)
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,nile_material)
		var across=[0.0,1.0,0.0,1.0,1.0,0.0]
		for i in arid_points.size():
			mesh.surface_set_normal(Vector3.UP);mesh.surface_set_uv(Vector2(across[i%6],0));mesh.surface_add_vertex(arid_points[i])
		mesh.surface_end()
	if regional_river!=null:regional_river.queue_free()
	regional_river=MeshInstance3D.new()
	regional_river.mesh=mesh
	regional_river.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(regional_river)
	river_profile.maxUploadMs=max(river_profile.maxUploadMs,(Time.get_ticks_usec()-upload_begin)/1000.0)
	river_profile.completed+=1
	river_building=false

func exercise_navigation():
	validate_geography()
	var checks=[]
	for view in ["overview","sicily","etna","catana"]:
		jump(view)
		await get_tree().create_timer(2.0).timeout
		assert(queue.is_empty())
		assert(resident.size()<=13)
		for m in markers:
			assert(abs(m.label.position.x-m.site.x)<.001)
			assert(abs(m.label.position.z-m.site.z)<.001)
		checks.append({"view":view,"residentTiles":resident.size(),"stableHorizontalAnchors":35})
	for geo in [Vector2(24,38),Vector2(30,27)]:
		goal_focus=geo;focus=geo;goal_distance=800.0;distance=800.0
		queue_tiles()
		await get_tree().create_timer(1.2).timeout
		assert(queue.is_empty() and resident.size()<=13)
	select_site("catana")
	assert(selected=="catana")
	assert(goal_focus.distance_to(Vector2(15.088142,37.502959))<.00001)
	var file=FileAccess.open("res://evidence/navigation-validation.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"worldTransitions":["Greece","Egypt"],"settlementSelection":"catana","maxResidentTiles":13,"passed":true},"  "))
	print("NAVIGATION_OK overview, Sicily, Etna, Catana, Greece, Egypt; stable approved anchors")
	get_tree().quit()

func toggle_research(enabled):
	actor_revision.begin()
	_toggle_research_owned(enabled)
	actor_revision.end()
func _toggle_research_owned(enabled):
	research_enabled=enabled
	if research_root!=null:actor_revision.retire(research_root)
	research_root=Node3D.new()
	add_child(research_root)
	if not enabled:return
	for r in research:
		var c=r.get("coordinates",null)
		if c==null or c.get("lon")==null or c.get("lat")==null:continue
		if not contains(manifest.bounds,c.lon,c.lat):continue
		var label=Label3D.new()
		label.text="·"
		label.modulate=Color("9ec8ba")
		label.pixel_size=2.0
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test=true
		label.position=project(c.lon,c.lat)+Vector3(0,elevation(c.lon,c.lat)+.02,0)
		research_root.add_child(label)

func material(color,roughness=.9):
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	mat.roughness=roughness
	return mat

func box_at(parent,pos,size,mat,angle=0.0):
	var key=str(mat.get_instance_id())
	if not city_batches.has(key):city_batches[key]={"material":mat,"transforms":[]}
	city_batches[key].transforms.append(Transform3D(Basis(Vector3.UP,angle).scaled(size),pos))

func build_catana():
	actor_revision.begin()
	_build_catana_owned()
	actor_revision.end()
func _build_catana_owned():
	var center=project(15.088142,37.502959)
	var stone=material("c6b791")
	var roof=material("91533a")
	roof.set_meta("roof",true)
	var road=material("b2a17e")
	var masonry=[stone,material("b4a68e"),material("aa9e86")]
	var tiles_roof=[roof,material("79533d"),material("a16e4d")]
	for mat in tiles_roof:mat.set_meta("roof",true)
	var rng=RandomNumberGenerator.new()
	rng.seed=278
	for i in 480:
		var col=i%24
		var row=i/24
		var p=center+Vector3((col-11.5)*.035+rng.randf_range(-.007,.007)+sin(row*.9)*.009,0,(row-9.5)*.035+rng.randf_range(-.006,.006))
		var delta=p-center
		if pow(delta.x/.44,2)+pow(delta.z/.36,2)>rng.randf_range(.82,1.12):continue
		if abs(delta.x)<.055 and abs(delta.z)<.045:continue
		if rng.randf()<smoothstep(.18,.43,delta.length())*.18:continue
		var geo=unproject(p)
		if not is_land(geo.x,geo.y):continue
		p.y=elevation(geo.x,geo.y)
		var size=Vector3(rng.randf_range(.012,.027),rng.randf_range(.009,.018),rng.randf_range(.014,.03))
		var variant=rng.randi_range(0,2)
		var angle=rng.randf_range(-.18,.18)
		box_at(city_root,p+Vector3(0,size.y*.5,0),size,masonry[variant],angle)
		box_at(city_root,p+Vector3(0,size.y+.002,0),Vector3(size.x*1.13,.008,size.z*1.13),tiles_roof[variant],angle)
	var h=elevation(15.088142,37.502959)
	box_at(city_root,center+Vector3(0,h+.004,0),Vector3(.075,.008,.045),stone)
	box_at(city_root,center+Vector3(0,h+.033,0),Vector3(.066,.009,.037),roof)
	for x in 8:
		for z in [-1,1]:box_at(city_root,center+Vector3((x-3.5)*.008,h+.018,z*.016),Vector3(.0025,.024,.0025),stone)
	for j in [-1,0,1]:
		box_at(city_root,center+Vector3(j*.18,h+.001,0),Vector3(.008,.001, .65),road)
	for key in city_batches:
		var batch=city_batches[key]
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		var mesh=PrismMesh.new() if batch.material.has_meta("roof") else BoxMesh.new()
		mesh.size=Vector3.ONE
		mesh.material=batch.material
		mm.mesh=mesh
		mm.instance_count=batch.transforms.size()
		for i in mm.instance_count:mm.set_instance_transform(i,batch.transforms[i])
		var node=MultiMeshInstance3D.new()
		node.multimesh=mm
		city_root.add_child(node)
	city_batches.clear()
	print("CATANA_SCENERY_READY buildings=",city_root.get_child_count()," interpretive=true")

func build_vegetation():
	actor_revision.begin()
	await _build_vegetation_owned()
	actor_revision.end()
func _build_vegetation_owned():
	var rng=RandomNumberGenerator.new()
	rng.seed=278101
	var mesh=SphereMesh.new()
	mesh.radius=.013
	mesh.height=.023
	mesh.radial_segments=6
	mesh.rings=3
	var mat=material("4b5e35")
	mat.vertex_color_use_as_albedo=true
	mesh.material=mat
	var batch={}
	var groves=[]
	for i in 85:groves.append(Vector2(rng.randf_range(14.78,15.22),rng.randf_range(37.45,37.99)))
	for i in 60000:
		if i%2000==0:await get_tree().process_frame
		var grove=groves[i%groves.size()]
		var lon=grove.x+rng.randfn(0,.009)
		var lat=grove.y+rng.randfn(0,.007)
		if not is_land(lon,lat):continue
		var h=elevation(lon,lat)
		if h<.1 or h>2.5:continue
		var patch=sin(lon*55+sin(lat*43))*cos(lat*81)
		if patch<-.1:continue
		var p=project(lon,lat)
		p.y=h+.014
		var key=Vector2i(floor(p.x/4),floor(p.z/4))
		if not batch.has(key):batch[key]=[]
		batch[key].append(p)
	for key in batch:
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=mesh
		mm.instance_count=batch[key].size()
		for i in mm.instance_count:
			var scale=rng.randf_range(.65,1.6)
			mm.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(scale,scale,scale)),batch[key][i]))
			mm.set_instance_color(i,Color(.62+rng.randf()*.25,.75+rng.randf()*.2,.55+rng.randf()*.2))
		var node=MultiMeshInstance3D.new()
		node.multimesh=mm
		node.visibility_range_end=120
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		vegetation_root.add_child(node)
	print("VEGETATION_READY batches=",batch.size())

func validate_geography():
	assert(sites.size()==35)
	assert(research.size()==687)
	var worst=0.0
	for s in sites:
		var p=project(s.lon,s.lat)
		assert(p.distance_to(Vector3(s.x,0,s.z))<.001)
		var back=unproject(p)
		worst=max(worst,back.distance_to(Vector2(s.lon,s.lat)))
	assert(worst<1e-5)
	print("VALIDATION_OK 35 stable identities; 687 retained records; projection roundtrip degrees=",worst)

func capture():
	# Hidden desktop windows may stop emitting frame_post_draw. Explicitly render the
	# final frame instead of leaving the automated capture suspended indefinitely.
	RenderingServer.force_draw()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(capture_dir))
	var path=capture_dir+"/godot-"+capture_name+".png"
	var save_error=get_viewport().get_texture().get_image().save_png(path)
	if save_error!=OK:
		push_error("Screenshot write failed: %s error=%s" % [path,save_error])
		get_tree().quit(1)
		return
	var sorted=frame_times.duplicate()
	sorted.sort()
	var mean=0.0
	for v in sorted:mean+=v
	mean/=max(1,sorted.size())
	var metrics={"view":capture_name,"engine":Engine.get_version_info(),"renderer":RenderingServer.get_video_adapter_name(),"resolution":get_viewport().get_visible_rect().size,"camera":{"focus":[focus.x,focus.y],"position":[camera.position.x,camera.position.y,camera.position.z],"distance":distance,"pitch":pitch,"yaw":yaw,"fov":42},"meanFrameMs":mean,"p95FrameMs":sorted[int(sorted.size()*.95)] if sorted.size()>0 else 0,"samples":sorted.size(),"staticMemoryBytes":OS.get_static_memory_usage(),"renderVideoMemoryBytes":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),"drawCalls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),"residentTiles":resident.keys(),"startupMs":startup_ms,"tileLoadMs":loading_ms,"sites":sites.size(),"research":research.size(),"historicalScenery":false}
	metrics["maxFrameMs"]=sorted[-1] if sorted.size()>0 else 0
	metrics["regionalTerrain"]={"active":regional_active,"backdropGrid":regional_manifest.grid,"parentHeightChannel":"float UV2.x","materialDetail":regional_node.material_override.get_shader_parameter("detail_strength"),"vegetationTiles":scenery.roots.size(),"localVegetationCells":scenery.local_roots.size(),"vegetationInstancesResident":scenery.resident_instances(),"renderFrames":ready_frame}
	metrics["startupAndStreamingMaxFrameMs"]=peak_frame_ms
	metrics["water"]={"animated":water_animation_enabled,"time":water_time,"settings":visual_settings.water}
	metrics["cameraPath"]=camera_path
	metrics["resolvedProductionView"]=resolved_view
	metrics["resolvedCameraDistanceKm"]=goal_distance
	metrics["frameStages"]={"bootMs":boot_stages,"maximumCpuStageMs":stage_maxima,"slowFrames":frame_stages}
	metrics["sceneryReadiness"]={"ready":scenery.is_ready(),"pending":scenery.pending_cells(),"instances":scenery.resident_instances()}
	metrics["sceneryComposition"]=scenery.resident_composition()
	metrics["sceneryWork"]=scenery.work_profile
	metrics["settlementPresentation"]=settlements.stats
	metrics["presentationMode"]={"reportedVsyncMode":DisplayServer.window_get_vsync_mode(),"frameCap":Engine.max_fps,"refreshHz":DisplayServer.screen_get_refresh_rate()}
	var climate=presentation.climate(focus.x,focus.y)
	var family=presentation.weights(focus.y,climate)
	metrics["environmentAtFocus"]={"sourceClimate":[climate.r,climate.g,climate.b,climate.a],"familyWeights":[family.x,family.y,family.z,family.w],"order":["Mediterranean","Temperate","Arid/steppe","River alluvium"]}
	metrics["riverWork"]=river_profile
	metrics["materialLoads"]=material_loads
	metrics["settledGpuStats"]=sample_stats(settled_gpu)
	metrics["settledRenderCpuStats"]=sample_stats(settled_render_cpu)
	metrics["evidence"]=evidence_metadata()
	metrics["navigationTrace"]=navigation_trace
	metrics["diagnosticFlags"]=Array(OS.get_cmdline_user_args()).filter(func(arg):return arg in ["--reference-shaders","--no-terrain-shadows","--no-overlap","--static-water","--no-settlement-visuals"])
	var steady=settled_frame_times.duplicate();steady.sort()
	var steady_mean=0.0
	for v in steady:steady_mean+=v
	metrics["settledFrameStats"]={"samples":steady.size(),"meanMs":steady_mean/max(1,steady.size()),"p95Ms":steady[int(steady.size()*.95)] if not steady.is_empty() else 0,"maxMs":steady[-1] if not steady.is_empty() else 0,"method":"Consecutive frames after terrain reveal and queued scenery work finish; up to 300 samples. Separate from the legacy first-90-excluded sample used for baseline comparison."}
	metrics["frameTimeSource"]="Wall-clock process-frame intervals; first 90 frames excluded from steady-state sample."
	var file=FileAccess.open(capture_dir+"/godot-"+capture_name+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(metrics,"  "))
	print("CAPTURE_SAVED ",path," mean_ms=",mean," tiles=",resident.size())
	get_tree().quit()

func sample_stats(values):
	var samples=values.duplicate();samples.sort()
	var total=0.0
	for value in samples:total+=value
	return {"samples":samples.size(),"meanMs":total/max(1,samples.size()),"p95Ms":samples[int(samples.size()*.95)] if not samples.is_empty() else 0.0}
