extends "res://thrace_original_sources.gd"
## Original island/central/Pontic frontier precedence, then Anatolian placement.
var pontic={}
func configure(area):
	super.configure(area);pontic=load_original("pontic_caucasus")
	pontic.coverage=Image.load_from_file("res://data/pontic_caucasus/coverage.png")
	for path in ["res://data/pontic_caucasus/coverage.png","res://pontus_original_sources.gd"]:fingerprint(path)
func pontic_scope(lon,lat):return preload("res://frontier_regions.gd").weight("pontic_caucasus",Vector2(lon,lat),null)
func height_metres(lon,lat):
	if scope(lon,lat)>.001:return super.height_metres(lon,lat)
	if central_scope(lon,lat)>.001:return super.height_metres(lon,lat)
	var weight=pontic_scope(lon,lat);var g=Vector2(lon,lat)
	if weight>.001:return lerpf(source_triangle(pontic,g,false),source_triangle(pontic,g,true),degree_edge(g)*weight)
	if rollout.anatolia_weight(g)>.001:return anatolia_height(g)
	return base_height(lon,lat)
func is_land(lon,lat):
	if scope(lon,lat)>.001 or central_scope(lon,lat)>.001:return super.is_land(lon,lat)
	if pontic_scope(lon,lat)>.001:return regional_land(pontic,lon,lat)
	return super.is_land(lon,lat)
