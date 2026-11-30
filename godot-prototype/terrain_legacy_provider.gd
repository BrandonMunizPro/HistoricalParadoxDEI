extends RefCounted
## Bind the existing *final visual* height function, not a lower-level DEM read.
## The integration owner must avoid recursively binding a service wrapper.
var height_km:Callable
var classify_land:Callable
var water_metres:Callable
func _init(height_callback:Callable,land_callback=Callable(),water_callback=Callable()):
	height_km=height_callback;classify_land=land_callback;water_metres=water_callback
func is_ready():return height_km.is_valid()
func can_use_frame(_frame):return true
func supports_legacy_placement():return true
func sample_surface(lon,lat,_include_normal=false):
	if not height_km.is_valid():return {"status":"unavailable","reason":"Legacy height owner was released"}
	var value=height_km.call(lon,lat)
	if not (value is float or value is int) or not is_finite(value):return {"status":"unavailable","reason":"Legacy surface has no finite height"}
	var kind="unknown"
	if classify_land.is_valid():kind="land" if classify_land.call(lon,lat) else "water"
	return {"status":"ready","elevation_metres":float(value)*1000.,"normal_local":null,"land_or_water":kind}
func sample_water_surface(lon,lat):
	if not water_metres.is_valid():return {"status":"unavailable","reason":"No explicit legacy water surface"}
	return water_metres.call(lon,lat)
