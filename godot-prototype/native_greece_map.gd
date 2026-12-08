extends "res://native_region_map.gd"
func area_manifest_path():return "res://data/terrain3d/native-regions/greece-west-parent-v2/manifest.json"
func area_origin():return [22.,38.5]
func city_terrain_manifest_path():return ""
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/patraic-gulf-v1/manifest.json"]
func area_title():return "Western Greece"
func initial_view():inspect_rock()
func create_original_details():return preload("res://native_greece_details.gd").new()
func inspect_rock():
	if not native_ready:return
	var target=frame.geo_to_local(21.662,38.353);var coast=preload("res://coast_catalog.gd").new();var best=INF;var chosen=target;var angle=190.
	for z in range(-1200,1201,24):
		for x in range(-1200,1201,24):
			var p=Vector3(snappedf(target.x+x,8.),0,snappedf(target.z+z,8.));var t=native_terrain_at(p);var h=t.data.get_surface_height(p)
			if h<16. or h>120. or t.data.get_control_base_id(p)==1:continue
			var legacy=frame.local_to_legacy(p);var shore=coast.nearest(Vector2(legacy.x,legacy.z))
			if shore==null or shore.distance<.015 or shore.distance>.09:continue
			var d=p.distance_squared_to(target)
			if d<best:best=d;chosen=p;angle=rad_to_deg(atan2(-shore.normal.x,-shore.normal.y))
	assert(is_finite(best),"A real raised original Patraic Gulf coast is required")
	var geo=frame.local_to_geo(chosen);set_pose(geo.lon,geo.lat,1100.,35.,angle,"Patraic Gulf - original rocky headland")
func update_camera():
	super.update_camera()
	if native_ready:
		for marker in marker_root.get_children():marker.pixel_size=clampf(distance*.00025,4.,80.)
func inspect_island():set_pose(22.,38.5,380000.,62.,0.,"Western Greece - original regional terrain")
func visit_name(name):
	for r in marker_records:
		if r.name==name:set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement");return
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="WESTERN GREECE - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();info.text="Loading original Western Greece landscape...";box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Patraic Gulf - rocky coast",inspect_rock],["Patraic Gulf - sandy shore",inspect_beach],["Patrae",func():visit_name("Patrae")],["Naupactus",func():visit_name("Naupactus")],["Corinth",func():visit_name("Corinth")],["Sparta",func():visit_name("Sparta")],["Western Greece",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)

func inspect_beach():
	if not native_ready:return
	var target=frame.geo_to_local(21.735,38.28);var best=INF;var chosen=target;var angle=190.;var coast=preload("res://coast_catalog.gd").new()
	for point in patches[0].coastSamples:
		if point[2]<8. or point[2]>100. or point[3]<.6 or point[4]<700.:continue
		var seed=Vector3(point[0],0,point[1])
		if seed.distance_to(target)>15000.:continue
		for z in range(-48,49,8):
			for x in range(-48,49,8):
				var p=seed+Vector3(x,0,z);var t=native_terrain_at(p);var h=t.data.get_surface_height(p)
				if h<.05 or h>12. or t.data.get_control_base_id(p)!=1 or t.data.get_control_auto(p) or t.data.get_control_blend(p)>.4:continue
				var d=p.distance_squared_to(target)
				if d<best:
					var legacy=frame.local_to_legacy(p);var shore=coast.nearest(Vector2(legacy.x,legacy.z))
					if shore==null or shore.distance<=0.:continue
					best=d;chosen=p;angle=rad_to_deg(atan2(-shore.normal.x,-shore.normal.y))
	assert(is_finite(best),"Original classified Patraic Gulf sand is required")
	var geo=frame.local_to_geo(chosen);set_pose(geo.lon,geo.lat,1100.,37.,angle,"Patraic Gulf - original sandy shore")
