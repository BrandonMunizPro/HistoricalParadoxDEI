extends RefCounted
## Stock Terrain3D data adapter: metre units and identity node transform.
var terrain_ref:WeakRef
var frame
var classify_land:Callable
var water_metres:Callable
var prepared_surface_binding={}
func _init(terrain,coordinate_frame,land_callback=Callable(),water_callback=Callable(),surface_binding={}):
	terrain_ref=weakref(terrain);frame=coordinate_frame;classify_land=land_callback;water_metres=water_callback
	prepared_surface_binding=surface_binding.duplicate(true)
func migration_binding():
	var binding=prepared_surface_binding.duplicate(true)
	binding["backend"]="terrain3d";binding["originRevision"]=frame.origin_revision
	return binding
func is_ready():
	var terrain=terrain_ref.get_ref()
	return terrain!=null and terrain.is_inside_tree() and terrain.data!=null and terrain.data.get_regions_active().size()>0 and terrain.transform==Transform3D.IDENTITY and terrain.global_transform==Transform3D.IDENTITY
func can_use_frame(candidate):return candidate.origin_lon==frame.origin_lon and candidate.origin_lat==frame.origin_lat
func sample_surface(lon,lat,include_normal=false):
	if not is_ready():return {"status":"unavailable","reason":"Terrain3D regions are not ready"}
	var terrain=terrain_ref.get_ref();var point=frame.geo_to_local(lon,lat)
	# Projection roundtrips can place an exact grid vertex a few nanometres on
	# the other side of a cell/region seam. Keep exact vertices deterministic.
	var spacing=float(terrain.vertex_spacing)
	for axis in [0,2]:
		var vertex=snappedf(point[axis],spacing)
		if abs(point[axis]-vertex)<.00001:point[axis]=vertex
	if not terrain.data.has_regionp(point):return {"status":"out_of_coverage","reason":"No imported Terrain3D region"}
	# get_height() is a raw grid-pixel query in 1.1. Surface sampling interpolates
	# surrounding vertices across region boundaries and respects control holes.
	var height=terrain.data.get_surface_height(point)
	if not is_finite(height):return {"status":"unavailable","reason":"Terrain3D height is not finite"}
	var kind="unknown"
	if classify_land.is_valid():
		var classification=classify_land.call(lon,lat)
		if classification is bool:kind="land" if classification else "water"
		elif classification is String and classification in ["land","water","unknown"]:kind=classification
	var normal=terrain.data.get_normal(point) if include_normal else null
	if include_normal and (not normal is Vector3 or not normal.is_finite()):return {"status":"unavailable","reason":"Native surface normal needs ready neighboring terrain"}
	return {"status":"ready","elevation_metres":height,"normal_local":normal,"land_or_water":kind}
func sample_water_surface(lon,lat):
	if not water_metres.is_valid():return {"status":"unavailable","reason":"No explicit water surface; terrain height is not water height"}
	return water_metres.call(lon,lat)
