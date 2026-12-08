extends "res://native_region_map.gd"
func area_manifest_path():return "res://data/terrain3d/native-regions/aegean-parent-v2/manifest.json"
func area_origin():return [25.,38.5]
func city_terrain_manifest_path():return ""
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/piraeus-attica-v1/manifest.json"]
func area_title():return "Aegean"
func initial_view():inspect_rock()
func create_original_details():return preload("res://native_aegean_details.gd").new()
func update_camera():
	super.update_camera()
	if native_ready:
		for marker in marker_root.get_children():marker.pixel_size=clampf(distance*.00025,4.,80.)
func inspect_island():set_pose(25.,38.5,380000.,62.,0.,"Aegean - original regional terrain")
func visit_name(name):
	for r in marker_records:
		if r.name==name:set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement");return
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="AEGEAN - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();info.text="Loading original Aegean landscape...";box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Piraeus - rocky coast",inspect_rock],["Attic sandy shore",inspect_beach],["Piraeus",func():visit_name("Piraeus")],["Athens",func():visit_name("Athens")],["Delos",func():visit_name("Delos")],["Chios",func():visit_name("Chios")],["Smyrna",func():visit_name("Smyrna")],["Aegean",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)

func inspect_rock():inspect_shore(false,23.644,37.933,"Piraeus - original rocky coast")
func inspect_beach():inspect_shore(true,23.775,37.81,"Attic coast - original sandy shore")
func inspect_shore(sandy,lon,lat,title):
	if not native_ready:return
	var target=frame.geo_to_local(lon,lat);var best=INF;var chosen=target;var angle=190.;var coast=preload("res://coast_catalog.gd").new()
	for point in patches[0].coastSamples:
		if point[2]<8. or point[2]>150. or point[4]<800.:continue
		if (sandy and point[3]<.6) or (not sandy and point[3]>.4):continue
		var seed=Vector3(point[0],0,point[1])
		if seed.distance_to(target)>18000.:continue
		for z in range(-64,65,8):
			for x in range(-64,65,8):
				var p=seed+Vector3(x,0,z);var t=native_terrain_at(p)
				if t!=patch_nodes[0]:continue
				var h=t.data.get_surface_height(p)
				if sandy:
					if h<.05 or h>12. or t.data.get_control_base_id(p)!=1 or t.data.get_control_auto(p) or t.data.get_control_blend(p)>.4:continue
				elif h<16. or h>120. or t.data.get_control_base_id(p)==1:continue
				var d=p.distance_squared_to(target)
				if d<best:
					var legacy=frame.local_to_legacy(p);var shore=coast.nearest(Vector2(legacy.x,legacy.z))
					if shore==null or shore.distance<.008 or shore.distance>.09:continue
					best=d;chosen=p;angle=rad_to_deg(atan2(-shore.normal.x,-shore.normal.y))
	assert(is_finite(best),"Actual original Attic rocky/sandy shore is required")
	var geo=frame.local_to_geo(chosen);set_pose(geo.lon,geo.lat,1100.,37. if sandy else 35.,angle,title)
