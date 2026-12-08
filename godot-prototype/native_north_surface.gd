extends "res://sicily_native_surface.gd"
var lakes
func _init(view,coordinates,water):super(view,coordinates);lakes=water
func sample_surface(lon,lat,include_normal=false):
	var sample=super.sample_surface(lon,lat,include_normal)
	if sample.status!="ready":return sample
	var p=frame.geo_to_local(lon,lat);var lake=lakes.at(Vector2(p.x,p.z))
	if not lake.is_empty():
		sample.ground_elevation_metres=sample.elevation_metres;sample.elevation_metres=lake.waterLevelMetres;sample.land_or_water="water";sample.normal_local=Vector3.UP if include_normal else null;sample.surface_kind="original-lake";sample.lake_id=lake.id
	return sample
func sample_water_surface(lon,lat):
	var p=frame.geo_to_local(lon,lat);var lake=lakes.at(Vector2(p.x,p.z))
	if not lake.is_empty():return {"status":"ready","elevation_metres":lake.waterLevelMetres,"lake_id":lake.id,"scope":"Unchanged original regional lake level; ripple normals do not displace the shore."}
	return super.sample_water_surface(lon,lat)
