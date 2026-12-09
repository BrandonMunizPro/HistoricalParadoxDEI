extends "res://native_region_map.gd"
func area_manifest_path():return "res://data/terrain3d/native-regions/levant-cyprus-parent-v2/manifest.json"
func area_origin():return [35.,34.5]
func city_terrain_manifest_path():return ""
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/kourion-cyprus-v1/manifest.json","res://data/terrain3d/native-regions/byblos-berytus-v1/manifest.json"]
func area_title():return "Levant and Cyprus"
func initial_view():inspect_rock()
func _ready():
	area_rect=Rect2(-307200,-204800,512000,409600);super._ready()
func create_original_details():return preload("res://native_levant_details.gd").new()
func set_pose(lon,lat,r,p,y,title):
	super.set_pose(lon,lat,r,p,y,title)
	if native_ready and surface_authority!=null:
		var sample=surface_authority.sample_surface(lon,lat)
		if sample.status=="ready":focus.y=maxf(0.,sample.elevation_metres);update_camera()

func update_camera():
	super.update_camera()
	if native_ready:
		var selected=native_terrain_at(focus);var close=distance<12000. and selected!=parent_terrain
		for t in patch_nodes:t.ocean_enabled=close and t==selected
		parent_terrain.ocean_enabled=not close
	if native_ready:
		for marker in marker_root.get_children():marker.pixel_size=clampf(distance*.00025,4.,80.)
func inspect_island():set_pose(34.5,34.8,430000.,62.,0.,"Levant and Cyprus - original regional terrain")
func visit_name(name):
	for r in marker_records:
		if r.name==name:set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement");return
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="LEVANT AND CYPRUS - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();info.text="Loading original Levant and Cyprus landscape...";box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Byblos - rocky coast",func():inspect_rock(false)],["Berytus coast - sand",func():inspect_beach(false)],["Cyprus - rocky coast",func():inspect_rock(true)],["Cyprus - sandy coast",func():inspect_beach(true)],["Byblos",func():visit_name("Byblos")],["Berytus",func():visit_name("Berytus")],["Kourion",func():visit_name("Kourion")],["Nea Paphos",func():visit_name("Nea Paphos")],["Tyre",func():visit_name("Tyre")],["Levant and Cyprus",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)

func inspect_rock(cyprus=false):inspect_shore(false,1 if cyprus else 0,32.885 if cyprus else 35.646,34.665 if cyprus else 34.121,"Cyprus - original rocky coast" if cyprus else "Byblos - original rocky coast")
func inspect_beach(cyprus=false):inspect_shore(true,1 if cyprus else 0,32.98 if cyprus else 35.50,34.62 if cyprus else 33.90,"Cyprus - original sandy shore" if cyprus else "Berytus - original sandy shore")
func inspect_shore(sandy,index,lon,lat,title):
	if not native_ready:return
	var target=frame.geo_to_local(lon,lat);var best=INF;var chosen=target;var angle=190.;var coast=preload("res://coast_catalog.gd").new()
	for point in patches[index].coastSamples:
		if point[2]<8. or point[2]>150. or point[4]<800.:continue
		if (sandy and point[3]<.6) or (not sandy and point[3]>.4):continue
		var seed=Vector3(point[0],0,point[1])
		if seed.distance_to(target)>18000.:continue
		for z in range(-64,65,8):
			for x in range(-64,65,8):
				var p=seed+Vector3(x,0,z);var t=native_terrain_at(p)
				if t!=patch_nodes[index]:continue
				var h=t.data.get_surface_height(p)
				if sandy:
					if h<.05 or h>12. or t.data.get_control_base_id(p)!=1 or t.data.get_control_auto(p) or t.data.get_control_blend(p)>.4:continue
				elif h<16. or h>120. or t.data.get_control_base_id(p)==1:continue
				var d=p.distance_squared_to(target)
				if d<best:
					var legacy=frame.local_to_legacy(p);var shore=coast.nearest(Vector2(legacy.x,legacy.z))
					if shore==null or shore.distance<.008 or shore.distance>.09:continue
					best=d;chosen=p;angle=rad_to_deg(atan2(-shore.normal.x,-shore.normal.y))
	assert(is_finite(best),"Actual original Levant/Cyprus rocky/sandy shore is required")
	var geo=frame.local_to_geo(chosen);set_pose(geo.lon,geo.lat,1100.,37. if sandy else 35.,angle,title)

