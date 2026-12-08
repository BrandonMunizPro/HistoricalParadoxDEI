extends "res://sicily_native_detail_world.gd"
var city_layers=[]
func detail_manifest_path():return "res://data/terrain3d/native-regions/italy-central-presentation-v4/manifest.json"
func contains_river_point(p):
	var view=native_view()
	if view==null:return false
	var point=view.frame.geo_to_local(p[0],p[1]);return view.area_rect.has_point(Vector2(point.x,point.z))
func is_land(lon,lat,_surfaces=null):
	if terrain_surface_authority==null:return false
	var sample=terrain_surface_authority.sample_surface(lon,lat)
	return sample.status=="ready" and sample.land_or_water=="land"
func build_catana():pass
func prepare(view):
	super.prepare(view)
	if not prepared:return
	last_fine_active=false;last_etna_active=false
	for path in ["res://data/terrain3d/italy-details/roma-v3/manifest.json","res://data/terrain3d/italy-details/ostia-v1/manifest.json","res://data/terrain3d/italy-details/aricia-v1/manifest.json"]:
		var layer=preload("res://native_region_city.gd").new()
		if not layer.open_original(self,path):details_error=layer.last_error;push_error(details_error);prepared=false;return
		city_layers.append(layer)
		for town in town_root.get_children():
			if town.get_meta("source_record",{}).get("id","")==layer.manifest.settlementId:town.visible=false
	print("NATIVE_REGION_ORIGINAL_CITIES ",city_layers.size())
func _process(delta):
	super._process(delta)
	if not prepared:return
	for city in city_layers:city.actors.visible=distance<50.
	if is_instance_valid(native_view().detail_status):native_view().detail_status.text="Original regional landscape" if visible_detail_ready() else "Loading original landscape..."
