extends "res://native_region_map.gd"
var original_lakes
var alpine_height
var alpine_normals
func area_manifest_path():return "res://data/terrain3d/native-regions/italy-north-parent-v4/manifest.json"
func area_origin():return [10.5,44.5]
func city_terrain_manifest_path():return ""
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/liguria-v1/manifest.json"]
func area_title():return "Northern Italy"
func initial_view():inspect_portofino()
func _ready():
	original_lakes=preload("res://native_north_lakes.gd").new();super._ready()
func create_original_details():
	# Bootstrap hook runs before any detail client is constructed. Replace only
	# the unused empty private authority, then every client receives this one.
	assert(surface_authority.regions.is_empty() and surface_authority.subscribers.is_empty() and detail_world==null)
	surface_authority=preload("res://terrain_surface_authority.gd").new(frame)
	surface_authority.register_provider("native-north-private-lakes-v1",preload("res://native_north_surface.gd").new(self,frame,original_lakes),true)
	return preload("res://native_north_details.gd").new()
func configure_ground(t,fine,landmark=false):
	t=super.configure_ground(t,fine,landmark)
	var code=t.material.shader_override.code;var shader=Shader.new()
	code=code.replace("void fragment(){",FileAccess.get_file_as_string("res://alpine_surface.gdshaderinc")+"\nvoid fragment(){")
	code=code.replace("ALBEDO = sicily_campaign_ground(mat.albedo_height.rgb * color_map.rgb,v_vertex,w_normal);","ALBEDO = alpine_surface_color(sicily_campaign_ground(mat.albedo_height.rgb * color_map.rgb,v_vertex,w_normal),sicily_detail_geo(v_vertex.xz*.001+sicily_detail_origin_km));")
	shader.code=code;t.material.shader_override=shader
	var rectangles=PackedVector4Array()
	for patch in patches:
		var r=patch.ownershipRectMetres;rectangles.append(Vector4(r[0],r[1],r[2],r[3]))
	while rectangles.size()<4:rectangles.append(Vector4.ZERO)
	t.material.set_shader_param("native_patch_rects",rectangles);t.material.set_shader_param("native_patch_index",building_patch)
	t.material.set_shader_param("sicily_detail_origin_km",Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1]));t.material.set_shader_param("sicily_detail_ecology",campaign_ecology);t.material.set_shader_param("sicily_detail_mosaic",campaign_mosaic)
	if alpine_height==null:
		var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/alpine/manifest.json"));alpine_height=ImageTexture.create_from_image(Image.create_from_data(int(m.width),int(m.height),false,Image.FORMAT_RF,FileAccess.get_file_as_bytes("res://data/alpine/source-metres.bin")))
		var image=Image.load_from_file("res://data/alpine/normals.png");image.generate_mipmaps();alpine_normals=ImageTexture.create_from_image(image)
	t.material.set_shader_param("alpine_detail_enabled",true);t.material.set_shader_param("alpine_source_metres",alpine_height);t.material.set_shader_param("alpine_source_normals",alpine_normals);t.material.set_shader_param("auto_base_texture",0);t.material.set_shader_param("auto_overlay_texture",2)
	return t
func set_pose(lon,lat,r,p,y,title):
	super.set_pose(lon,lat,r,p,y,title)
	if native_ready and surface_authority!=null:
		var sample=surface_authority.sample_surface(lon,lat)
		if sample.status=="ready":focus.y=maxf(0.,sample.elevation_metres);update_camera()
func inspect_portofino():
	if not native_ready:return
	var target=frame.geo_to_local(9.210,44.303);var coast=preload("res://coast_catalog.gd").new();var best=INF;var chosen=target;var angle=190.
	for z in range(-1200,1201,24):
		for x in range(-1200,1201,24):
			var p=Vector3(snappedf(target.x+x,8.),0,snappedf(target.z+z,8.));var t=native_terrain_at(p);var h=t.data.get_surface_height(p)
			if h<16. or h>120. or t.data.get_control_base_id(p)==1:continue
			var legacy=frame.local_to_legacy(p);var shore=coast.nearest(Vector2(legacy.x,legacy.z))
			if shore==null or shore.distance<.015 or shore.distance>.09:continue
			var d=p.distance_squared_to(target)
			if d<best:best=d;chosen=p;angle=rad_to_deg(atan2(-shore.normal.x,-shore.normal.y))
	assert(is_finite(best),"A real raised original Portofino coast is required")
	var geo=frame.local_to_geo(chosen);set_pose(geo.lon,geo.lat,1100.,35.,angle,"Portofino - original rocky headland")
func inspect_camogli():set_pose(9.153,44.348,1800.,40.,245.,"Camogli - original Ligurian coast")
func inspect_garda():set_pose(10.65,45.65,55000.,52.,35.,"Lake Garda - original lake shape and water level")
func inspect_alps():set_pose(10.55,46.12,42000.,44.,180.,"Alps - original sourced relief and snow fields")
func update_camera():
	super.update_camera()
	if native_ready:
		for marker in marker_root.get_children():marker.pixel_size=clampf(distance*.00025,4.,80.)
func inspect_island():set_pose(10.5,44.5,380000.,62.,0.,"Northern Italy - original regional terrain")
func visit_name(name):
	for r in marker_records:
		if r.name==name:set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement");return
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="NORTHERN ITALY - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();info.text="Loading original northern landscape...";box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Portofino - rocky coast",inspect_portofino],["Camogli - Ligurian coast",inspect_camogli],["Genua",func():visit_name("Genua")],["Mediolanum",func():visit_name("Mediolanum")],["Ravenna",func():visit_name("Ravenna")],["Lake Garda",inspect_garda],["Alpine relief",inspect_alps],["Northern Italy",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)
