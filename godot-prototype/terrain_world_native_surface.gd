extends RefCounted
## Private strategic-view adapter. Geographic service heights stay in metres.
## No campaign registry publication or local raster-contact certificate implied.
var view_ref:WeakRef
var frame
func _init(view,coordinates):view_ref=weakref(view);frame=coordinates
func is_ready():
	var view=view_ref.get_ref()
	return view!=null and is_instance_valid(view.terrain) and view.terrain.data!=null and not view.terrain.data.get_regions_active().is_empty()
func can_use_frame(coordinates):return coordinates.frame_id()==frame.frame_id()
func sample_surface(lon,lat,include_normal=false):
	if not is_ready():return {"status":"unavailable","reason":"Native view has no loaded surface"}
	var view=view_ref.get_ref();var point=frame.geo_to_local(lon,lat)/100.
	var detail=view.detail_for_point(point);var terrain=detail.terrain if detail!=null else view.terrain
	var height=terrain.data.get_surface_height(point)
	if not is_finite(height):return {"status":"out_of_coverage","reason":"No finite native view height"}
	if detail!=null:
		var shore=detail.coast.surface(point,height*100.)
		if shore.ready:return {"status":"ready","elevation_metres":shore.height,"normal_local":shore.normal if include_normal else null,"land_or_water":"land" if shore.land else "water"}
	var land=view.surface_material.land_at(lon,lat)
	if detail!=null:land=detail.coast.land_at(point,land)
	return {"status":"ready","elevation_metres":height*100.,"normal_local":terrain.data.get_normal(point) if include_normal else null,"land_or_water":"land" if land else "water"}
