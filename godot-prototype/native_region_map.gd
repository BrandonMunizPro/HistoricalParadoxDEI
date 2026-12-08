extends "res://sicily_native_map.gd"
## The accepted native Sicily pipeline, extended through bounded original regions.
const AREA="res://data/terrain3d/native-regions/italy_central-v1/manifest.json"
const DETAILS="res://data/terrain3d/native-regions/italy-central-details-v2/manifest.json"
const OSTIA="res://data/terrain3d/native-regions/ostia-native-coast-v2/manifest.json"
var area_rect=Rect2(-204800,-204800,409600,409600)
var patches=[]
var patch_nodes=[]
var building_patch=-1
func area_manifest_path():return AREA
func area_origin():return [13.5,41.5]
func city_terrain_manifest_path():return DETAILS
func fine_manifest_paths():return [OSTIA]
func create_original_details():return preload("res://native_region_details.gd").new()
func initial_view():visit_key("roma")
func area_title():return "Italy"
func load_manifest(path):
	if not FileAccess.file_exists(path):last_error="Regional terrain is not built: "+path;return {}
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	if data.metresPerRenderUnit!=1. or data.frameOriginLonLat!=area_origin():last_error="Regional native frame mismatch";return {}
	for name in data.nativeHashes:
		if FileAccess.get_sha256(data.nativeDirectory+"/"+name)!=data.nativeHashes[name]:last_error="Regional native terrain changed";return {}
	for source in data.sources:
		if FileAccess.get_sha256(source)!=data.sources[source]:last_error="Regional original source changed: "+source;return {}
	return data
func configure_ground(t,_fine,_landmark=false):
	var code=RenderingServer.shader_get_code(t.material.get_shader_rid())
	var clip="uniform vec4 native_patch_rects[4];\nuniform int native_patch_index=-1;\nvoid fragment(){\n"
	clip+="for(int i=0;i<4;i++){vec4 r=native_patch_rects[i];vec2 edge=min(v_vertex.xz-r.xy,r.xy+r.zw-v_vertex.xz);bool inside=min(edge.x,edge.y)>=0.;if(native_patch_index==i&&!inside)discard;if(native_patch_index<0&&min(edge.x,edge.y)>250.)discard;if(native_patch_index>i&&inside)discard;}\n"
	code=code.replace("void fragment() {",FileAccess.get_file_as_string("res://sicily_native_ground_detail.gdshaderinc")+"\n"+clip)
	code=code.replace("ALBEDO = mat.albedo_height.rgb * color_map.rgb;","ALBEDO = sicily_campaign_ground(mat.albedo_height.rgb * color_map.rgb,v_vertex,w_normal);")
	var shader=Shader.new();shader.code=code;t.material.shader_override=shader;t.material.shader_override_enabled=true;t.material.show_checkered=false
	var rectangles=PackedVector4Array()
	for patch in patches:
		var r=patch.ownershipRectMetres;rectangles.append(Vector4(r[0],r[1],r[2],r[3]))
	while rectangles.size()<4:rectangles.append(Vector4.ZERO)
	t.material.set_shader_param("native_patch_rects",rectangles);t.material.set_shader_param("native_patch_index",building_patch)
	t.material.set_shader_param("sicily_detail_origin_km",Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1]))
	if campaign_ecology==null:campaign_ecology=ImageTexture.create_from_image(Image.load_from_file("res://data/global/ecology.png"))
	t.material.set_shader_param("sicily_detail_ecology",campaign_ecology)
	if campaign_mosaic==null:
		var image=Image.load_from_file("res://assets/slice/mediterranean-mosaic.png");image.generate_mipmaps();campaign_mosaic=ImageTexture.create_from_image(image)
	t.material.set_shader_param("sicily_detail_mosaic",campaign_mosaic);t.material.set_shader_param("auto_base_texture",0);t.material.set_shader_param("auto_overlay_texture",2)
	t.material.displacement_scale=0.;return t
func _ready():
	var origin=area_origin();frame=preload("res://terrain_coordinate_frame.gd").new(origin[0],origin[1]);fine_active=false;etna_active=false
	if get_window()==get_tree().root:
		standalone_window=true;previous_auto_quit=get_tree().auto_accept_quit;get_tree().auto_accept_quit=false;previous_window_title=get_window().title
		get_window().title=area_title()+" - Terrain3D regional landscape";get_window().close_requested.connect(close_application)
	make_ui();parent_manifest=load_manifest(area_manifest_path())
	if parent_manifest.is_empty():info.text=last_error;return
	if not city_terrain_manifest_path().is_empty():
		var detail_manifest=JSON.parse_string(FileAccess.get_file_as_string(city_terrain_manifest_path()))
		for source in detail_manifest.sources:
			if FileAccess.get_sha256(source)!=detail_manifest.sources[source]:last_error="Regional fine source changed: "+source;info.text=last_error;return
		patches=detail_manifest.patches.duplicate(true)
	for path in fine_manifest_paths():
		var fine=load_manifest(path)
		if fine.is_empty():info.text=last_error;return
		patches.push_front(fine)
	assert(patches.size()<=4,"Bounded regional patch budget")
	for patch in patches:
		for name in patch.nativeHashes:
			if FileAccess.get_sha256(patch.nativeDirectory+"/"+name)!=patch.nativeHashes[name]:last_error="Regional fine terrain changed";info.text=last_error;return
	camera=Camera3D.new();camera.fov=42.;camera.near=.5;camera.far=2000000.;add_child(camera);camera.current=true
	var env=WorldEnvironment.new();var settings=Environment.new();settings.background_mode=Environment.BG_SKY
	var sky=Sky.new();sky.sky_material=ProceduralSkyMaterial.new();settings.sky=sky;settings.ambient_light_source=Environment.AMBIENT_SOURCE_SKY;settings.ambient_light_energy=.55
	settings.tonemap_mode=Environment.TONE_MAPPER_FILMIC;settings.ssao_enabled=true;env.environment=settings;add_child(env)
	var sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-42,-30,0);sun.light_energy=1.15;sun.light_color=Color("fff0dc");sun.shadow_enabled=true;sun.directional_shadow_max_distance=6000.;add_child(sun)
	parent_terrain=make_terrain(parent_manifest,false);terrain=parent_terrain
	for i in patches.size():
		building_patch=i;var patch=make_terrain(patches[i],false);patch.name=patches[i].id.capitalize()+"NativeMetreTerrain";patch.ocean_enabled=false;patch.mesh_size=64;patch.tessellation_level=0;patch_nodes.append(patch)
		if patches[i].has("shoreType"):configure_coast_ocean(patch,patches[i])
	building_patch=-1
	surface_authority=preload("res://terrain_surface_authority.gd").new(frame)
	surface_authority.register_provider("original-region-native-private-v1",preload("res://sicily_native_surface.gd").new(self,frame),true)
	marker_root=Node3D.new();marker_root.name="OriginalRegionalSettlementIdentities";add_child(marker_root);load_markers();native_ready=true
	initial_view()
	detail_world=create_original_details();add_child(detail_world);detail_world.prepare(self)
	if not detail_world.prepared:last_error=detail_world.details_error;detail_status.text=last_error;native_ready=false;return
	print("NATIVE_REGION_READY parent=",parent_terrain.data.get_regions_active().size()," fine_patches=",patch_nodes.size()," identities=",marker_records.size())
func configure_coast_ocean(patch,manifest):
	patch.mesh_size=96;patch.tessellation_level=2;patch.ocean_vertex_spacing=8.;patch.ocean_mesh_size=96;patch.ocean_mesh_lods=10
	var material=load(DEMO_WATER).duplicate(true);var code=material.shader.code
	var declarations="uniform sampler2D regional_shore_type:filter_linear,repeat_disable;\nuniform vec4 regional_shore_rect;\nfloat regional_sand(vec2 p){vec2 q=(p-regional_shore_rect.xy)/regional_shore_rect.zw;if(any(lessThan(q,vec2(0.)))||any(greaterThan(q,vec2(1.))))return 0.;return clamp(texture(regional_shore_type,q).r,0.,1.);}\n"
	code=code.replace("float hash(vec2 p) {",declarations+"\nfloat hash(vec2 p) {")
	code=code.replace("return h * 0.1 * height_scale;","return h * 0.1 * height_scale * mix(1.0, 0.15, regional_sand(pos));")
	code=code.replace("max(20., sea_level + v_vertex.y - terrain_position.y)","max(0.1, sea_level + v_vertex.y - terrain_position.y)")
	code=code.replace("shore_mask * foam_shore_intensity","shore_mask * mix(foam_shore_intensity, 2.6, regional_sand(UV))")
	var shader=Shader.new();shader.code=code;material.shader=shader;material.set_shader_parameter("regional_shore_type",load(manifest.shoreType))
	material.set_shader_parameter("regional_shore_rect",Vector4(manifest.startMetres[0],manifest.startMetres[1],manifest.imageSize[0]*manifest.spacingMetres,manifest.imageSize[1]*manifest.spacingMetres));material.set_shader_parameter("sea_level",0.);material.set_shader_parameter("visible_depth",18.);material.set_shader_parameter("depth_curve",.5);patch.ocean_material=material
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="ITALY - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();info.text="Loading original Italian terrain...";box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Roma",func():visit_key("roma")],["Ostia - city",func():visit_key("ostia")],["Ostia - native coast",func():set_pose(12.235,41.75,3000.,38.,95.,"Ostia - native coast")],["Aricia",func():visit_key("aricia")],["Neapolis",func():visit_key("neapolis")],["Central Italy",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(index):
		if index>0:
			var r=settlement_selector.get_item_metadata(index);set_pose(r.lon,r.lat,2500.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)
func load_markers():
	for record in JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-presentation.json")).records:
		var p=frame.geo_to_local(record.lon,record.lat)
		if not area_rect.has_point(Vector2(p.x,p.z)):continue
		marker_records.append(record.duplicate(true));settlement_selector.add_item(record.name);settlement_selector.set_item_metadata(settlement_selector.item_count-1,record)
		var label=Label3D.new();label.text=record.name;label.position=p;label.position.y=maxf(0.,native_terrain_at(p).data.get_surface_height(p))+300.;label.pixel_size=120.;label.billboard=BaseMaterial3D.BILLBOARD_ENABLED;label.no_depth_test=true;marker_root.add_child(label)
func visit_key(key):
	for record in marker_records:
		if record.get("key","")==key:set_pose(record.lon,record.lat,2500.,48.,25.,record.name+" - original city");return
func native_terrain_at(point):
	for i in patch_nodes.size():
		var r=patches[i].ownershipRectMetres
		if Rect2(r[0],r[1],r[2],r[3]).has_point(Vector2(point.x,point.z)):return patch_nodes[i]
	return parent_terrain
func inspect_island():set_pose(13.5,41.5,380000.,62.,0.,"Italy - Roma to Neapolis")
func set_pose(lon,lat,range_metres,pitch_degrees,yaw_degrees,title):
	if not native_ready:return
	focus=frame.geo_to_local(lon,lat);focus.y=maxf(0.,native_terrain_at(focus).data.get_surface_height(focus));distance=range_metres;pitch=pitch_degrees;yaw=yaw_degrees;review_title=title;update_camera()
func update_camera():
	if not native_ready:return
	focus.x=clampf(focus.x,area_rect.position.x+1000.,area_rect.end.x-1000.);focus.z=clampf(focus.z,area_rect.position.y+1000.,area_rect.end.y-1000.)
	var coast_near=distance<12000. and native_terrain_at(focus)==patch_nodes[0]
	patch_nodes[0].ocean_enabled=coast_near;parent_terrain.ocean_enabled=not coast_near
	var direction=Vector3(0,sin(deg_to_rad(pitch)),cos(deg_to_rad(pitch))).rotated(Vector3.UP,deg_to_rad(yaw))
	camera.position=focus+direction*distance;camera.look_at(focus);camera.near=maxf(.5,distance*.0005);camera.far=maxf(20000.,distance*4.)
	info.text=review_title
	for marker in marker_root.get_children():marker.visible=distance>15000.
