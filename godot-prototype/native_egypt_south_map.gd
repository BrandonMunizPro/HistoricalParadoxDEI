extends "res://native_egypt_map_v3.gd"
var original_lakes
var lake_navigation=false
var nubia_texture
func area_manifest_path():return "res://data/terrain3d/native-regions/egypt-south-parent-v2/manifest.json"
func area_origin():return [32.,25.5]
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/aswan-philae-v1/manifest.json","res://data/terrain3d/native-regions/thebes-nile-v1/manifest.json"]
func area_title():return "Southern Egypt"
func initial_view():visit_name("Thebes")
func _ready():
	original_lakes=preload("res://native_region_topology_lakes.gd").new("res://data/terrain3d/native-regions/egypt-south-parent-v2/lakes.json");super._ready()
func create_original_details():
	assert(surface_authority.regions.is_empty() and surface_authority.subscribers.is_empty() and detail_world==null)
	surface_authority=preload("res://terrain_surface_authority.gd").new(frame)
	surface_authority.register_provider("native-egypt-south-private-water-v1",preload("res://native_north_surface.gd").new(self,frame,original_lakes),true)
	return preload("res://native_egypt_south_details.gd").new()
func visit_name(name):lake_navigation=false;super.visit_name(name)
func inspect_nile():lake_navigation=false;set_pose(32.65,25.7167,5000.,48.,25.,"Thebes - Nile floodplain")
func inspect_desert():lake_navigation=false;set_pose(33.2,25.5,8000.,48.,25.,"Eastern desert")
func inspect_island():lake_navigation=false;set_pose(32.,25.5,450000.,62.,0.,"Southern Egypt - regional terrain")
func inspect_lake():
	var lake=original_lakes.records[0];var b=lake.boundsMetres;var center=Vector2((b[0]+b[2])*.5,(b[1]+b[3])*.5);var chosen=center;var best=INF
	for y in range(1,40):
		for x in range(1,40):
			var p=Vector2(lerpf(b[0],b[2],x/40.),lerpf(b[1],b[3],y/40.))
			if original_lakes.at(p).get("id","")==lake.id and p.distance_squared_to(center)<best:chosen=p;best=p.distance_squared_to(center)
	assert(is_finite(best));lake_navigation=true;var g=frame.local_to_geo(Vector3(chosen.x,0,chosen.y));set_pose(g.lon,g.lat,600000.,65.,0.,"Original southern lake and islands")
func update_camera():
	var active=area_rect
	if lake_navigation:area_rect=Rect2(-204800,-204800,409600,716800)
	super.update_camera();area_rect=active
	if native_ready:
		for t in patch_nodes:t.ocean_enabled=false
		parent_terrain.ocean_enabled=distance>12000.
func configure_ground(t,fine,landmark=false):
	super.configure_ground(t,fine,landmark)
	var previous=FileAccess.get_file_as_string("res://native_egypt_ground_v3.gdshaderinc");var code=t.material.shader_override.code;assert(code.count(previous)==1)
	code=code.replace(previous,preload("res://africa_regions.gd").shader_helpers()+FileAccess.get_file_as_string("res://native_egypt_south_ground.gdshaderinc"));var shader=Shader.new();shader.code=code;t.material.shader_override=shader
	if nubia_texture==null:nubia_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/africa_nubia/oases.png"))
	t.material.set_shader_param("south_nubia_oases",nubia_texture);return t
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="SOUTHERN EGYPT - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();info.text="Loading original Southern Egypt landscape...";box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Thebes",func():visit_name("Thebes")],["Thebes - Nile",inspect_nile],["Syene / Aswan",func():visit_name("Syene")],["Elephantine",func():visit_name("Elephantine")],["Philae",func():visit_name("Philae")],["Lake and islands",inspect_lake],["Eastern desert",inspect_desert],["Kharga",func():visit_name("Kharga")],["Southern Egypt",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)

