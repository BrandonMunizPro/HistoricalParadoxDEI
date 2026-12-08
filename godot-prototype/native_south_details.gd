extends "res://sicily_native_detail_world.gd"
func detail_manifest_path():return "res://data/terrain3d/native-regions/italy-south-presentation-v4/manifest.json"
func contains_river_point(p):
	var view=native_view()
	if view==null:return false
	var point=view.frame.geo_to_local(p[0],p[1]);return view.area_rect.has_point(Vector2(point.x,point.z))
func is_land(lon,lat,_surfaces=null):
	if terrain_surface_authority==null:return false
	var sample=terrain_surface_authority.sample_surface(lon,lat)
	return sample.status=="ready" and sample.land_or_water=="land"
func prepare(view):
	super.prepare(view)
	last_fine_active=false;last_etna_active=false
func _process(delta):
	super._process(delta)
	if prepared and is_instance_valid(native_view().detail_status):native_view().detail_status.text="Original southern landscape" if visible_detail_ready() else "Loading original landscape..."
