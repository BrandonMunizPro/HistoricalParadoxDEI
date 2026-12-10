extends "res://native_egypt_map_v3.gd"
var nubia_texture
func area_manifest_path():return "res://data/terrain3d/native-regions/nubia-kush-parent-v2/manifest.json"
func area_origin():return [32.5,18.2]
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/kawa-nile-v1/manifest.json","res://data/terrain3d/native-regions/meroe-nile-v1/manifest.json"]
func area_title():return "Nubia and Kush"
func create_original_details():return preload("res://native_nubia_details.gd").new()
func initial_view():visit_name("Meroe")
func inspect_nile():set_pose(32.,18.55,6000.,48.,25.,"Kawa - original Nile and oasis habitat")
func inspect_desert():set_pose(32.5,18.2,9000.,48.,25.,"Nubian desert")
func inspect_island():set_pose(32.5,18.2,450000.,62.,0.,"Nubia and Kush - regional terrain")
func update_camera():
	super.update_camera()
	if not native_ready:return
	var detailed=distance<40000.;var rectangles=PackedVector4Array()
	if detailed:
		for patch in patches:
			var r=patch.ownershipRectMetres;rectangles.append(Vector4(r[0],r[1],r[2],r[3]))
	while rectangles.size()<4:rectangles.append(Vector4.ZERO)
	parent_terrain.material.set_shader_param("native_patch_rects",rectangles)
	for patch in patch_nodes:patch.visible=detailed;patch.ocean_enabled=false
	parent_terrain.ocean_enabled=distance>12000.
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="NUBIA AND KUSH - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Meroe",func():visit_name("Meroe")],["Kawa",func():visit_name("Kawa")],["Kawa - Nile",inspect_nile],["Musawwarat es-Sufra",func():visit_name("Musawwarat es-Sufra")],["Naqa",func():visit_name("Naqa")],["Nubian desert",inspect_desert],["Nubia and Kush",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)
func configure_ground(t,fine,landmark=false):
	super.configure_ground(t,fine,landmark)
	var previous=FileAccess.get_file_as_string("res://native_egypt_ground_v3.gdshaderinc");var code=t.material.shader_override.code;assert(code.count(previous)==1)
	code=code.replace(previous,preload("res://africa_regions.gd").shader_helpers()+FileAccess.get_file_as_string("res://native_egypt_south_ground.gdshaderinc"));var shader=Shader.new();shader.code=code;t.material.shader_override=shader
	if nubia_texture==null:nubia_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/africa_nubia/oases.png"))
	t.material.set_shader_param("south_nubia_oases",nubia_texture);return t
