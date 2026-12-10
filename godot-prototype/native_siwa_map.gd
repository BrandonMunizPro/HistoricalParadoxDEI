extends "res://native_cyrenaica_map.gd"
func area_manifest_path():return "res://data/terrain3d/native-regions/siwa-east-parent-v2/manifest.json"
func area_origin():return [25.5,30.5]
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/siwa-oasis-v1/manifest.json","res://data/terrain3d/native-regions/antipyrgos-coast-v1/manifest.json"]
func area_title():return "Eastern Cyrenaica and Siwa"
func create_original_details():return preload("res://native_siwa_details.gd").new()
func initial_view():visit_name("Siwa")
func inspect_oasis():set_pose(25.5167,29.2,7000.,48.,25.,"Siwa - original oasis habitat")
func inspect_desert():set_pose(25.8,29.05,8000.,48.,25.,"Siwa - surrounding source desert")
func inspect_coast():visit_name("Antipyrgos")
func inspect_island():set_pose(25.5,30.5,450000.,62.,0.,"Eastern Cyrenaica and Siwa - regional terrain")
func update_camera():
	super.update_camera()
	if not native_ready:return
	var selected=native_terrain_at(focus);var close=distance<12000.
	for patch in patch_nodes:patch.ocean_enabled=close and selected==patch_nodes[0] and patch==selected
	parent_terrain.ocean_enabled=not close
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="EASTERN CYRENAICA AND SIWA - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Siwa",func():visit_name("Siwa")],["Siwa - oasis",inspect_oasis],["Surrounding source desert",inspect_desert],["Antipyrgos coast",inspect_coast],["Eastern Cyrenaica and Siwa",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)
