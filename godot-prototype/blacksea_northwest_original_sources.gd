extends "res://pontus_original_sources.gd"
## Original northeast frontier precedes central/Pontic sources north of 48 N.
var northeast={}
func configure(area):
	super.configure(area);northeast=load_original("europe_northeast")
	for path in ["res://data/europe_northeast/coverage.png","res://blacksea_northwest_original_sources.gd"]:fingerprint(path)
func northeast_scope(lon,lat):return preload("res://frontier_regions.gd").weight("europe_northeast",Vector2(lon,lat),null)
func height_metres(lon,lat):
	if scope(lon,lat)>.001:return super.height_metres(lon,lat)
	var weight=northeast_scope(lon,lat);var g=Vector2(lon,lat)
	if weight>.001:return lerpf(source_triangle(northeast,g,false),source_triangle(northeast,g,true),degree_edge(g)*weight)
	return super.height_metres(lon,lat)
func is_land(lon,lat):
	if scope(lon,lat)>.001:return super.is_land(lon,lat)
	if northeast_scope(lon,lat)>.001:return regional_land(northeast,lon,lat)
	return super.is_land(lon,lat)
