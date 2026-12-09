extends "res://native_region_map.gd"
var original_lakes
func area_manifest_path():return "res://data/terrain3d/native-regions/anatolia-central-parent-v2/manifest.json"
func area_origin():return [33.,39.]
func city_terrain_manifest_path():return ""
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/ancyra-interior-v1/manifest.json"]
func area_title():return "Central Anatolia"
func initial_view():visit_name("Ancyra")
func _ready():
	original_lakes=preload("res://native_region_topology_lakes.gd").new("res://data/terrain3d/native-regions/anatolia-central-parent-v2/lakes.json");super._ready()
	if native_ready:
		original_lakes.exclude_ocean(parent_terrain.ocean_material)
		for terrain in patch_nodes:original_lakes.exclude_ocean(terrain.ocean_material)
func create_original_details():
	# Bootstrap hook runs before any detail client is constructed. Replace only
	# the unused empty private authority, then every client receives this one.
	assert(surface_authority.regions.is_empty() and surface_authority.subscribers.is_empty() and detail_world==null)
	surface_authority=preload("res://terrain_surface_authority.gd").new(frame)
	surface_authority.register_provider("native-anatolia-central-private-lakes-v1",preload("res://native_north_surface.gd").new(self,frame,original_lakes),true)
	return preload("res://native_anatolia_central_details.gd").new()
func set_pose(lon,lat,r,p,y,title):
	super.set_pose(lon,lat,r,p,y,title)
	if native_ready and surface_authority!=null:
		var sample=surface_authority.sample_surface(lon,lat)
		if sample.status=="ready":focus.y=maxf(0.,sample.elevation_metres);update_camera()

func update_camera():
	super.update_camera()
	if native_ready and native_terrain_at(focus)==patch_nodes[0]:patch_nodes[0].ocean_enabled=false;parent_terrain.ocean_enabled=false
	if native_ready:
		for marker in marker_root.get_children():marker.pixel_size=clampf(distance*.00025,4.,80.)
func inspect_island():set_pose(33.,39.,380000.,62.,0.,"Central Anatolia - original regional terrain")
func visit_name(name):
	for r in marker_records:
		if r.name==name:set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement");return
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="CENTRAL ANATOLIA - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();info.text="Loading original Central Anatolia landscape...";box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Ancyra",func():visit_name("Ancyra")],["Ancyra relief",inspect_relief],["Gordion",func():visit_name("Gordion")],["Pessinus",func():visit_name("Pessinus")],["Tyana",func():visit_name("Tyana")],["Original lakes",func():inspect_lake("")],["Lake islands",func():inspect_lake("source-lake-34-0")],["Central Anatolia",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)


func inspect_relief():set_pose(32.95,39.95,2600.,42.,35.,"Ancyra - original sourced relief")
func inspect_lake(id=""):
	for lake in original_lakes.records:
		if not id.is_empty() and lake.id!=id:continue
		var b=lake.boundsMetres;var center=Vector2((b[0]+b[2])*.5,(b[1]+b[3])*.5);var best=INF;var selected=center
		for y in range(1,20):
			for x in range(1,20):
				var p=Vector2(lerpf(b[0],b[2],x/20.),lerpf(b[1],b[3],y/20.))
				if original_lakes.at(p).get("id","")==lake.id and p.distance_squared_to(center)<best:best=p.distance_squared_to(center);selected=p
		assert(is_finite(best),"Original lake bookmark must be on water")
		var geo=frame.local_to_geo(Vector3(selected.x,0,selected.y));set_pose(geo.lon,geo.lat,maxf(20000.,maxf(b[2]-b[0],b[3]-b[1])*1.7),65.,0.,"Original inland water - "+lake.id);return
