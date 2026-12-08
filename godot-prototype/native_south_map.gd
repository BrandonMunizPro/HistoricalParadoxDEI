extends "res://native_region_map.gd"
func area_manifest_path():return "res://data/terrain3d/native-regions/italy_south-v1/manifest.json"
func area_origin():return [16.,39.2]
func city_terrain_manifest_path():return ""
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/calabria-strait-v4/manifest.json"]
func create_original_details():return preload("res://native_south_details.gd").new()
func area_title():return "Southern Italy"
func initial_view():inspect_pellaro()
func inspect_pellaro():
	if not native_ready:return
	var target=frame.geo_to_local(15.644,38.024);var best=INF;var chosen=target
	for z in range(-160,161,8):
		for x in range(-160,161,8):
			var p=Vector3(snappedf(target.x+x,8.),0,snappedf(target.z+z,8.));var t=native_terrain_at(p);var h=t.data.get_surface_height(p)
			if h<.05 or h>12. or t.data.get_control_base_id(p)!=1 or t.data.get_control_auto(p) or t.data.get_control_blend(p)>.4:continue
			if p.distance_squared_to(target)<best:best=p.distance_squared_to(target);chosen=p
	assert(is_finite(best),"Original Pellaro native sandy shore is required")
	var geo=frame.local_to_geo(chosen);set_pose(geo.lon,geo.lat,1100.,37.,120.,"Pellaro - original sandy coastline")
func inspect_scilla():set_pose(15.7135,38.255,1000.,32.,235.,"Scilla - raised rocky coastline")
func inspect_rhegion():set_pose(15.647,38.112,6500.,45.,85.,"Rhegion - Strait of Messina coast")
func inspect_island():set_pose(16.,39.2,380000.,62.,0.,"Southern Italy - original regional terrain")
func visit_name(name):
	for record in marker_records:
		if record.name==name:set_pose(record.lon,record.lat,2200.,48.,35.,record.name+" - original settlement");return
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="SOUTHERN ITALY - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();info.text="Loading original Calabria coast...";box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Pellaro - sandy coast",inspect_pellaro],["Scilla - rocky coast",inspect_scilla],["Rhegion - the Strait",inspect_rhegion],["Messana",func():visit_name("Messana")],["Croton",func():visit_name("Croton")],["Locri Epizephyrii",func():visit_name("Locri Epizephyrii")],["Southern Italy",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(index):
		if index>0:
			var r=settlement_selector.get_item_metadata(index);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)
