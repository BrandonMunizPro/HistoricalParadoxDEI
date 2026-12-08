extends Node3D
signal return_requested
var reference_mode=false
const ROOT="res://data/terrain3d/sicily-native/"
const DEMO_GROUND="res://demo/data/M_terrain.tres"
const DEMO_WATER="res://addons/terrain_3d/extras/shaders/M_ocean.tres"
var terrain
var parent_terrain
var etna_terrain
var etna_manifest={}
var etna_rect=Rect2()
var etna_active=true
var camera:Camera3D
var surface_authority
var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854)
var parent_manifest={}
var fine_manifest={}
var fine_rect=Rect2(-4080,-4080,8160,8160)
var fine_active=true
var focus=Vector3.ZERO
var distance=1800.
var pitch=48.
var yaw=70.
var ocean_material:ShaderMaterial
var parent_ocean_material:ShaderMaterial
var marker_root:Node3D
var info:Label
var native_ready=false
var last_error=""
var review_title="Taormina - rocky coast"
var marker_records=[]
var beach_lon_lat=PackedFloat64Array([15.272,37.823])
var rock_lon_lat=PackedFloat64Array([15.3005,37.8505])
var rock_yaw=70.
var detail_world
var fullscreen_button:Button
var restore_window_mode=Window.MODE_MAXIMIZED
var native_closing=false
var settlement_selector:OptionButton
var campaign_ecology:Texture2D
var campaign_mosaic:Texture2D
var detail_status:Label
var standalone_window=false
var previous_auto_quit=true
var previous_window_title=""
func load_manifest(path):
	if not FileAccess.file_exists(path):last_error="Native Sicily terrain is not built: "+path;return {}
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	if data.metresPerRenderUnit!=1. or data.frameOriginLonLat!=[15.305,37.854]:last_error="Native Sicily geographic frame mismatch";return {}
	for name in data.nativeHashes:
		if FileAccess.get_sha256(data.nativeDirectory+"/"+name)!=data.nativeHashes[name]:last_error="Native Sicily terrain bytes changed";return {}
	for source in data.sources:
		if FileAccess.get_sha256(source)!=data.sources[source]:last_error="Native Sicily source changed: "+source;return {}
	return data
func make_assets():
	# Exact demo cliff/grass image content, normalized to a consistent GPU format.
	var assets=load("res://assets/terrain3d/terrain-assets.tres").duplicate(true)
	var sand=Terrain3DTextureAsset.new();sand.name="Sicily sand";sand.id=1;sand.uv_scale=.25
	var image=Image.load_from_file("res://assets/environment/arid-ground.png");image.convert(Image.FORMAT_RGBA8)
	image.resize(1024,1024,Image.INTERPOLATE_LANCZOS);image.generate_mipmaps();sand.albedo_texture=ImageTexture.create_from_image(image)
	var normal=Image.create(1024,1024,false,Image.FORMAT_RGBA8);normal.fill(Color(.5,.5,1.,.9));normal.generate_mipmaps();sand.normal_texture=ImageTexture.create_from_image(normal)
	assets.set_texture_asset(1,sand);return assets
func make_terrain(manifest,fine):
	var t=Terrain3D.new();t.name="Terrain3DSicilyFine" if fine else "Terrain3DSicilyParent"
	t.vertex_spacing=manifest.spacingMetres;t.mesh_size=96 if fine else 64;t.mesh_lods=10;t.tessellation_level=3 if fine else 0
	t.collision_mode=0;t.free_editor_textures=false;t.data_directory=manifest.nativeDirectory
	t.material=load(DEMO_GROUND).duplicate(true);t.material.world_background=0;t.material.displacement_scale=0.
	t.assets=make_assets();t.material.set_shader_param("auto_base_texture",0);t.material.set_shader_param("auto_overlay_texture",2)
	# Source world heights stay unchanged: no material-only height displacement.
	t.ocean_enabled=true
	if not fine:
		t.ocean_vertex_spacing=100.;t.ocean_mesh_size=64;t.ocean_mesh_lods=10
	if fine:
		ocean_material=load(DEMO_WATER).duplicate(true);ocean_material.set_shader_parameter("sea_level",0.)
		var water_shader=Shader.new();var code=ocean_material.shader.code
		var declarations="uniform sampler2D sicily_shore_type:filter_linear,repeat_disable;\nuniform vec4 sicily_shore_rect;\nfloat sicily_sand(vec2 p){vec2 q=(p-sicily_shore_rect.xy)/sicily_shore_rect.zw;if(any(lessThan(q,vec2(0.)))||any(greaterThan(q,vec2(1.))))return 0.;return clamp(texture(sicily_shore_type,q).r,0.,1.);}\n"
		code=code.replace("float hash(vec2 p) {",declarations+"\nfloat hash(vec2 p) {")
		# Keep full demo wave amplitude on rock. Reduce it only over the low
		# beach field so inshore waves wash the sand instead of flooding the flat.
		code=code.replace("return h * 0.1 * height_scale;","return h * 0.1 * height_scale * mix(1.0, 0.15, sicily_sand(pos));")
		code=code.replace("max(20., sea_level + v_vertex.y - terrain_position.y)","max(0.1, sea_level + v_vertex.y - terrain_position.y)")
		code=code.replace("shore_mask * foam_shore_intensity","shore_mask * mix(foam_shore_intensity, 2.6, sicily_sand(UV))")
		water_shader.code=code;ocean_material.shader=water_shader
		var start=manifest.startMetres;var dimensions=manifest.imageSize
		ocean_material.set_shader_parameter("sicily_shore_type",load(ROOT+"taormina-v7/water-shore-type.res"));ocean_material.set_shader_parameter("sicily_shore_rect",Vector4(start[0],start[1],dimensions[0]*manifest.spacingMetres,dimensions[1]*manifest.spacingMetres))
		t.ocean_material=ocean_material
	else:
		parent_ocean_material=load(DEMO_WATER).duplicate(true)
		# At island zoom, metre-sized demo ripples collapse below a pixel. Keep
		# native wave geometry and enlarge only the fragment normal detail domain.
		var distant_shader=Shader.new()
		var distant_code=parent_ocean_material.shader.code.replace("const float wave_distance = 512.;","const float wave_distance = 250000.;")
		distant_shader.code=distant_code;parent_ocean_material.shader=distant_shader
		parent_ocean_material.set_shader_parameter("ocean_scale",.01)
		parent_ocean_material.set_shader_parameter("sea_level",0.);t.ocean_material=parent_ocean_material
	add_child(t);t.set_camera(camera)
	t.ocean_material.set_shader_parameter("sea_level",0.)
	# This derivative's authored shelf reaches 80 m; match the optical range to
	# it rather than exposing the entire shelf through the demo's 256 m setting.
	t.ocean_material.set_shader_parameter("visible_depth",18.)
	t.ocean_material.set_shader_parameter("depth_curve",.5)
	return configure_ground(t,fine)
func make_landmark(manifest):
	var t=Terrain3D.new();t.name="Terrain3DSicilyEtna";t.vertex_spacing=manifest.spacingMetres;t.mesh_size=64;t.mesh_lods=10;t.tessellation_level=1
	t.collision_mode=0;t.free_editor_textures=false;t.data_directory=manifest.nativeDirectory;t.ocean_enabled=false
	t.material=load(DEMO_GROUND).duplicate(true);t.material.world_background=0;t.material.displacement_scale=0.;t.assets=make_assets()
	add_child(t);t.set_camera(camera);return configure_ground(t,false,true)
func configure_ground(t,fine,landmark=false):
	# Keep the complete native PBR pipeline; this adds ownership clipping only.
	var code=RenderingServer.shader_get_code(t.material.get_shader_rid())
	assert(code.count("void fragment() {")==1,"Installed native fragment changed")
	var clip="uniform bool sicily_fine_active=true;\nuniform vec4 sicily_fine_rect;\nvoid fragment() {\n bool in_fine=all(greaterThanEqual(v_vertex.xz,sicily_fine_rect.xy))&&all(lessThan(v_vertex.xz,sicily_fine_rect.xy+sicily_fine_rect.zw));\n"
	clip="uniform bool sicily_etna_active=true;\nuniform vec4 sicily_etna_rect;\n"+clip
	clip+="bool in_etna=all(greaterThanEqual(v_vertex.xz,sicily_etna_rect.xy))&&all(lessThan(v_vertex.xz,sicily_etna_rect.xy+sicily_etna_rect.zw));\n"
	# Coarse clipmap triangles can straddle the fine data edge and be culled.
	# Keep the parent beneath the kilometre-wide perimeter blend to cover them.
	clip+="vec2 etna_edge=min(v_vertex.xz-sicily_etna_rect.xy,sicily_etna_rect.xy+sicily_etna_rect.zw-v_vertex.xz);bool etna_core=in_etna&&min(etna_edge.x,etna_edge.y)>1000.0;\n"
	if landmark:clip+="if(!sicily_etna_active||!in_etna||(sicily_fine_active&&in_fine))discard;\n"
	elif fine:clip+="if(!sicily_fine_active||!in_fine)discard;\n"
	else:clip+="if((sicily_fine_active&&in_fine)||(sicily_etna_active&&etna_core))discard;\n"
	var albedo="ALBEDO = mat.albedo_height.rgb * color_map.rgb;"
	assert(code.count(albedo)==1,"Installed native albedo binding changed")
	code=code.replace(albedo,albedo+"\n ALBEDO=sicily_campaign_ground(ALBEDO,v_vertex,w_normal);")
	code=code.replace("void fragment() {",FileAccess.get_file_as_string("res://sicily_native_ground_detail.gdshaderinc")+"\n"+clip)
	var shader=Shader.new();shader.code=code
	t.material.shader_override=shader;t.material.shader_override_enabled=true;t.material.show_checkered=false
	t.material.set_shader_param("sicily_etna_rect",Vector4(etna_rect.position.x,etna_rect.position.y,etna_rect.size.x,etna_rect.size.y))
	t.material.set_shader_param("sicily_fine_rect",Vector4(fine_rect.position.x,fine_rect.position.y,fine_rect.size.x,fine_rect.size.y))
	t.material.set_shader_param("sicily_detail_origin_km",Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1]))
	if campaign_ecology==null:campaign_ecology=ImageTexture.create_from_image(Image.load_from_file("res://data/global/ecology.png"))
	t.material.set_shader_param("sicily_detail_ecology",campaign_ecology)
	if campaign_mosaic==null:
		var image=Image.load_from_file("res://assets/slice/mediterranean-mosaic.png");image.generate_mipmaps();campaign_mosaic=ImageTexture.create_from_image(image)
	t.material.set_shader_param("sicily_detail_mosaic",campaign_mosaic)
	var geology=JSON.parse_string(FileAccess.get_file_as_string("res://data/environment-presentation.json")).geology_fields[0]
	t.material.set_shader_param("sicily_volcanic_area",Vector4(geology.center[0],geology.center[1],geology.radius_degrees,geology.minimum_elevation_km))
	t.material.set_shader_param("sicily_volcanic_full_height",geology.full_elevation_km)
	# Native initialization/override rebuild restores serialized parameters.
	# Bind the normalized asset IDs after that rebuild, not on the detached node.
	t.material.set_shader_param("auto_base_texture",0);t.material.set_shader_param("auto_overlay_texture",2)
	t.material.displacement_scale=0.
	print("SICILY_NATIVE_MATERIAL fine=",fine," overlay=",t.material.get_shader_param("auto_overlay_texture")," displacement=",t.material.displacement_scale)
	return t
func _ready():
	if get_window()==get_tree().root:
		standalone_window=true;previous_auto_quit=get_tree().auto_accept_quit;get_tree().auto_accept_quit=false
		previous_window_title=get_window().title;get_window().title="Sicily - Terrain3D landscape"
		get_window().close_requested.connect(close_application)
	make_ui()
	parent_manifest=load_manifest(ROOT+"sicily-v2/manifest.json");fine_manifest=load_manifest(ROOT+"taormina-v7/manifest.json")
	etna_manifest=load_manifest(ROOT+"etna-v2/manifest.json")
	if parent_manifest.is_empty() or fine_manifest.is_empty() or etna_manifest.is_empty():info.text=last_error;return
	var start=fine_manifest.startMetres;var dimensions=fine_manifest.imageSize;var spacing=fine_manifest.spacingMetres
	fine_rect=Rect2(start[0]+spacing*2,start[1]+spacing*2,(dimensions[0]-4)*spacing,(dimensions[1]-4)*spacing)
	var es=etna_manifest.startMetres;var ew=etna_manifest.imageSize;var ep=etna_manifest.spacingMetres
	etna_rect=Rect2(es[0]+ep*2,es[1]+ep*2,(ew[0]-4)*ep,(ew[1]-4)*ep)
	camera=Camera3D.new();camera.fov=42.;camera.near=.5;camera.far=2000000.;add_child(camera);camera.current=true
	var env=WorldEnvironment.new();var settings=Environment.new();settings.background_mode=Environment.BG_SKY
	var sky=Sky.new();sky.sky_material=ProceduralSkyMaterial.new();settings.sky=sky
	settings.ambient_light_source=Environment.AMBIENT_SOURCE_SKY;settings.ambient_light_energy=.55
	settings.tonemap_mode=Environment.TONE_MAPPER_FILMIC;settings.ssao_enabled=true;env.environment=settings;add_child(env)
	var sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-42,-30,0);sun.light_energy=1.15;sun.light_color=Color("fff0dc");sun.shadow_enabled=true;sun.directional_shadow_max_distance=6000.;add_child(sun)
	parent_terrain=make_terrain(parent_manifest,false);terrain=make_terrain(fine_manifest,true);etna_terrain=make_landmark(etna_manifest)
	surface_authority=preload("res://terrain_surface_authority.gd").new(frame)
	surface_authority.register_provider("sicily-native-private-v1",preload("res://sicily_native_surface.gd").new(self,frame),true)
	marker_root=Node3D.new();marker_root.name="OriginalSicilySettlementIdentities";add_child(marker_root)
	load_markers();find_sandy_shore();find_rocky_shore();native_ready=true;inspect_rock()
	detail_world=preload("res://sicily_native_detail_world.gd").new();add_child(detail_world);detail_world.prepare(self)
	if not detail_world.prepared:last_error=detail_world.details_error;detail_status.text=last_error;native_ready=false;return
	print("SICILY_NATIVE_READY parent=",parent_terrain.data.get_regions_active().size()," fine=",terrain.data.get_regions_active().size()," native_ocean=",terrain.ocean_enabled)
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas)
	var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel)
	var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="SICILY - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button()
	get_window().size_changed.connect(refresh_window_button)
	info=Label.new();info.text="Loading Sicily terrain...";box.add_child(info)
	detail_status=Label.new();detail_status.text="Loading original landscape...";box.add_child(detail_status)
	for entry in [["Taormina - rocky coast",inspect_rock],["Giardini Naxos - sandy shore",inspect_beach],["Catana - original city",inspect_catana],["Etna - volcanic landscape",inspect_etna],["Whole Sicily",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	var towns=OptionButton.new();settlement_selector=towns;towns.name="OriginalSicilySettlementSelector";towns.add_item("Visit a Sicily settlement...");box.add_child(towns)
	towns.item_selected.connect(func(index):
		if index==0:return
		var record=towns.get_item_metadata(index)
		set_pose(record.lon,record.lat,2200.,48.,35.,record.name+" - original settlement layout"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: Sicily - F11: fullscreen\nEscape: leave fullscreen / return";box.add_child(controls)
func refresh_window_button():
	if is_inside_tree() and is_instance_valid(fullscreen_button):fullscreen_button.text="Windowed (F11)" if is_fullscreen() else "Fullscreen (F11)"
func is_fullscreen():
	var window=get_window()
	return window!=null and window.mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN]
func toggle_fullscreen():
	var window=get_window()
	if is_fullscreen():window.mode=restore_window_mode
	else:
		restore_window_mode=window.mode if window.mode in [Window.MODE_WINDOWED,Window.MODE_MAXIMIZED] else Window.MODE_MAXIMIZED
		window.mode=Window.MODE_FULLSCREEN
	refresh_window_button()
func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_F11:toggle_fullscreen();get_viewport().set_input_as_handled()
		elif event.keycode==KEY_ESCAPE and is_fullscreen():toggle_fullscreen();get_viewport().set_input_as_handled()
func load_markers():
	var records=JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-presentation.json")).records
	var mask=Image.load_from_file(ROOT+"sicily-original-land.png")
	for record in records:
		var x=roundi((record.lon-11.8)*512.);var y=roundi((38.6-record.lat)*512.)
		if x<0 or y<0 or x>=mask.get_width() or y>=mask.get_height():continue
		var inside=false
		for dy in range(-2,3):
			for dx in range(-2,3):
				if mask.get_pixel(clampi(x+dx,0,mask.get_width()-1),clampi(y+dy,0,mask.get_height()-1)).r>.5:inside=true
		if not inside:continue
		marker_records.append(record.duplicate(true));var label=Label3D.new();label.text=record.name
		settlement_selector.add_item(record.name);settlement_selector.set_item_metadata(settlement_selector.item_count-1,record.duplicate(true))
		label.position=frame.geo_to_local(record.lon,record.lat);label.set_meta("sourceId",record.id)
		var sample=surface_authority.sample_surface(record.lon,record.lat);label.position.y=maxf(0.,sample.get("elevation_metres",0.))+20.
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED;label.no_depth_test=true;label.fixed_size=true;label.pixel_size=.001;label.font_size=22
		label.modulate=Color("ffe0a0") if record.approved else Color("b7c5bd");label.outline_size=5
		label.render_priority=100;label.outline_render_priority=99;marker_root.add_child(label)
func find_sandy_shore():
	# Choose a real source-classified sandy land sample near the Naxos bay,
	# rather than label a rocky headland as the beach camera.
	var field=load(ROOT+"taormina-v7/shore-type.res").get_image()
	var start=fine_manifest.startMetres;var spacing=fine_manifest.spacingMetres
	var target=frame.geo_to_local(15.27,37.835);var center=Vector2i(roundi((target.x-start[0])/spacing),roundi((target.z-start[1])/spacing))
	var best=INF;var chosen=target
	for y in range(maxi(0,center.y-170),mini(field.get_height(),center.y+171),2):
		for x in range(maxi(0,center.x-170),mini(field.get_width(),center.x+171),2):
			if field.get_pixel(x,y).r<.8:continue
			var p=Vector3(start[0]+x*spacing,0,start[1]+y*spacing)
			var h=terrain.data.get_surface_height(p)
			if h<.05 or h>12. or terrain.data.get_control_auto(p) or terrain.data.get_control_base_id(p)!=1 or terrain.data.get_control_blend(p)>.4:continue
			var d=p.distance_squared_to(target)
			if d<best:best=d;chosen=p
	assert(is_finite(best),"A real source-classified sandy shore sample is required")
	var geo=frame.local_to_geo(chosen);beach_lon_lat=PackedFloat64Array([geo.lon,geo.lat])
	print("SICILY_SANDY_FOCUS ",beach_lon_lat)
func find_rocky_shore():
	var field=load(ROOT+"taormina-v7/shore-type.res").get_image()
	var catalog=preload("res://coast_catalog.gd").new()
	var target=frame.geo_to_local(15.3005,37.8505);var best=INF;var chosen=target
	for z in range(-3000,3001,32):
		for x in range(-3000,3001,32):
			var p=Vector3(snappedf(target.x+x,8.),0,snappedf(target.z+z,8.))
			var pixel=(Vector2(p.x,p.z)-Vector2(fine_manifest.startMetres[0],fine_manifest.startMetres[1]))/8.
			if field.get_pixelv(Vector2i(pixel)).r>.15:continue
			var h=terrain.data.get_surface_height(p)
			if h<12.:continue
			var legacy=frame.local_to_legacy(p);var shore=catalog.nearest(Vector2(legacy.x,legacy.z))
			if shore==null or shore.distance<.012 or shore.distance>.065:continue
			var d=p.distance_squared_to(target)
			if d<best:
				best=d;chosen=p;rock_yaw=rad_to_deg(atan2(-shore.normal.x,-shore.normal.y))
	assert(is_finite(best),"A real raised rocky shore is required")
	var geo=frame.local_to_geo(chosen);rock_lon_lat=PackedFloat64Array([geo.lon,geo.lat])
	print("SICILY_ROCKY_FOCUS ",rock_lon_lat)
func set_pose(lon,lat,range_metres,pitch_degrees,yaw_degrees,title):
	if not native_ready:return
	distance=range_metres;fine_active=distance<12000.;etna_active=distance<120000.
	focus=frame.geo_to_local(lon,lat);var t=native_terrain_at(focus)
	focus.y=maxf(0.,t.data.get_surface_height(focus));distance=range_metres;pitch=pitch_degrees;yaw=yaw_degrees;review_title=title;update_camera()
func native_terrain_at(point):
	var xz=Vector2(point.x,point.z)
	if fine_active and fine_rect.has_point(xz):return terrain
	if etna_active and is_instance_valid(etna_terrain) and etna_rect.has_point(xz):return etna_terrain
	return parent_terrain
func inspect_rock():set_pose(rock_lon_lat[0],rock_lon_lat[1],1400.,45.,rock_yaw,"Taormina - rocky coast")
func inspect_beach():set_pose(beach_lon_lat[0],beach_lon_lat[1],550.,38.,90.,"Giardini Naxos - sandy shore")
func inspect_island():set_pose(14.,37.55,440000.,62.,0.,"Sicily - native island terrain")
func inspect_catana():set_pose(15.088142,37.502959,2200.,47.,25.,"Catana - original city and landscape")
func inspect_etna():set_pose(15.,37.75,36000.,48.,75.,"Etna - volcanic landscape")
func update_camera():
	if not native_ready:return
	fine_active=distance<12000.;etna_active=distance<120000.;etna_terrain.visible=etna_active;terrain.visible=fine_active
	terrain.ocean_enabled=fine_active;parent_terrain.ocean_enabled=not fine_active
	for t in [terrain,parent_terrain,etna_terrain]:
		t.material.set_shader_param("sicily_fine_active",fine_active);t.material.set_shader_param("sicily_etna_active",etna_active)
	var direction=Vector3(0,sin(deg_to_rad(pitch)),cos(deg_to_rad(pitch))).rotated(Vector3.UP,deg_to_rad(yaw))
	camera.position=focus+direction*distance;camera.look_at(focus);camera.near=maxf(.5,distance*.0005);camera.far=maxf(20000.,distance*4.)
	info.text=review_title
	for marker in marker_root.get_children():marker.visible=distance>15000.
func _process(delta):
	if not native_ready:return
	var input=Vector2(Input.get_axis("ui_left","ui_right"),Input.get_axis("ui_up","ui_down"))
	input+=Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	if input!=Vector2.ZERO:focus+=Vector3(input.x,0,input.y).rotated(Vector3.UP,deg_to_rad(yaw))*distance*.45*delta;update_camera()
func _unhandled_input(event):
	if not native_ready:return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:distance=maxf(80.,distance*.9);update_camera()
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:distance=minf(600000.,distance/ .9);update_camera()
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):yaw-=event.relative.x*.25;pitch=clampf(pitch+event.relative.y*.2,12.,85.);update_camera()
	if event is InputEventKey and event.pressed:
		if event.keycode==KEY_ESCAPE:leave()
		if event.keycode==KEY_HOME:inspect_island()
func open_demo():
	var window=Window.new();window.title="Terrain3D - original demo reference";window.size=Vector2i(1280,800);window.own_world_3d=true;window.msaa_3d=Viewport.MSAA_4X;add_child(window)
	var demo=load("res://terrain3d_reference.tscn").instantiate();demo.return_requested.connect(window.queue_free);window.close_requested.connect(window.queue_free);window.add_child(demo);window.popup_centered()
func leave():
	if native_closing:return
	native_closing=true;await prepare_close()
	if return_requested.get_connections().is_empty():get_tree().change_scene_to_file("res://campaign_boot.tscn")
	else:return_requested.emit()
func prepare_close():
	if is_instance_valid(detail_world):await detail_world.shutdown()
func close_application():
	if native_closing:return
	native_closing=true;await prepare_close();get_tree().quit()
func _exit_tree():
	if standalone_window:
		get_tree().auto_accept_quit=previous_auto_quit;get_tree().root.title=previous_window_title
