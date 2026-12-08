extends "res://native_region_map.gd"
var original_lakes
func area_manifest_path():return "res://data/terrain3d/native-regions/italy-adriatic-parent-v2/manifest.json"
func area_origin():return [15.7,42.7]
func city_terrain_manifest_path():return ""
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/adriatic-conero-v1/manifest.json"]
func area_title():return "Adriatic"
func initial_view():inspect_conero()
func _ready():
	original_lakes=preload("res://native_region_lakes.gd").new("res://data/terrain3d/native-regions/italy-adriatic-parent-v2/lakes.json");super._ready()
	if native_ready:
		original_lakes.exclude_ocean(parent_terrain.ocean_material)
		for terrain in patch_nodes:original_lakes.exclude_ocean(terrain.ocean_material)
func create_original_details():
	# Bootstrap hook runs before any detail client is constructed. Replace only
	# the unused empty private authority, then every client receives this one.
	assert(surface_authority.regions.is_empty() and surface_authority.subscribers.is_empty() and detail_world==null)
	surface_authority=preload("res://terrain_surface_authority.gd").new(frame)
	surface_authority.register_provider("native-adriatic-private-lakes-v1",preload("res://native_north_surface.gd").new(self,frame,original_lakes),true)
	return preload("res://native_adriatic_details.gd").new()
func set_pose(lon,lat,r,p,y,title):
	super.set_pose(lon,lat,r,p,y,title)
	if native_ready and surface_authority!=null:
		var sample=surface_authority.sample_surface(lon,lat)
		if sample.status=="ready":focus.y=maxf(0.,sample.elevation_metres);update_camera()
func inspect_conero():
	if not native_ready:return
	var target=frame.geo_to_local(13.60,43.56);var coast=preload("res://coast_catalog.gd").new();var best=INF;var chosen=target;var angle=190.
	for z in range(-1200,1201,24):
		for x in range(-1200,1201,24):
			var p=Vector3(snappedf(target.x+x,8.),0,snappedf(target.z+z,8.));var t=native_terrain_at(p);var h=t.data.get_surface_height(p)
			if h<16. or h>120. or t.data.get_control_base_id(p)==1:continue
			var legacy=frame.local_to_legacy(p);var shore=coast.nearest(Vector2(legacy.x,legacy.z))
			if shore==null or shore.distance<.015 or shore.distance>.09:continue
			var d=p.distance_squared_to(target)
			if d<best:best=d;chosen=p;angle=rad_to_deg(atan2(-shore.normal.x,-shore.normal.y))
	assert(is_finite(best),"A real raised original Conero coast is required")
	var geo=frame.local_to_geo(chosen);set_pose(geo.lon,geo.lat,1100.,35.,angle,"Conero - original rocky headland")
func update_camera():
	super.update_camera()
	if native_ready:
		for marker in marker_root.get_children():marker.pixel_size=clampf(distance*.00025,4.,80.)
func inspect_island():set_pose(15.7,42.7,380000.,62.,0.,"Adriatic - original regional terrain")
func visit_name(name):
	for r in marker_records:
		if r.name==name:set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement");return
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="ADRIATIC - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();info.text="Loading original Adriatic landscape...";box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Conero - rocky coast",inspect_conero],["Ancona",func():visit_name("Ancona")],["Alba Fucens",func():visit_name("Alba Fucens")],["Barium",func():visit_name("Barium")],["Salona",func():visit_name("Salona")],["Original inland waters",inspect_lake],["Adriatic",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)

func inspect_lake():
	for lake in original_lakes.records:
		var b=lake.boundsMetres
		for y in range(1,20):
			for x in range(1,20):
				var p=Vector2(lerpf(b[0],b[2],x/20.),lerpf(b[1],b[3],y/20.))
				if original_lakes.at(p).get("id","")==lake.id:
					var geo=frame.local_to_geo(Vector3(p.x,0,p.y));set_pose(geo.lon,geo.lat,16000.,50.,35.,"Original inland water - "+lake.id);return
