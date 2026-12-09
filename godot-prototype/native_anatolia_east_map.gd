extends "res://native_region_map.gd"
func area_manifest_path():return "res://data/terrain3d/native-regions/anatolia-east-parent-v2/manifest.json"
func area_origin():return [37.,39.]
func city_terrain_manifest_path():return ""
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/mazaka-erciyes-v1/manifest.json"]
func area_title():return "Eastern Anatolia"
func initial_view():visit_name("Mazaka")
func create_original_details():return preload("res://native_anatolia_east_details.gd").new()
func set_pose(lon,lat,r,p,y,title):
	super.set_pose(lon,lat,r,p,y,title)
	if native_ready and surface_authority!=null:
		var sample=surface_authority.sample_surface(lon,lat)
		if sample.status=="ready":focus.y=maxf(0.,sample.elevation_metres);update_camera()

func update_camera():
	super.update_camera()
	if native_ready:patch_nodes[0].ocean_enabled=false;parent_terrain.ocean_enabled=false
	if native_ready:
		for marker in marker_root.get_children():marker.pixel_size=clampf(distance*.00025,4.,80.)
func inspect_island():set_pose(37.,39.,380000.,62.,0.,"Eastern Anatolia - original regional terrain")
func visit_name(name):
	for r in marker_records:
		if r.name==name:set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement");return
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="EASTERN ANATOLIA - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();info.text="Loading original Eastern Anatolia landscape...";box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Mazaka",func():visit_name("Mazaka")],["Erciyes relief",inspect_relief],["Amaseia",func():visit_name("Amaseia")],["Tyana",func():visit_name("Tyana")],["Zeugma",func():visit_name("Zeugma")],["Samosata",func():visit_name("Samosata")],["Eastern Anatolia",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)


func inspect_relief():set_pose(35.447,38.531,16000.,42.,25.,"Erciyes - original sourced relief")
