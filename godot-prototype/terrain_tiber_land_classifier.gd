extends RefCounted
## Private Tiber classifier: source raster plus the existing fixed coast index.
const Frame=preload("res://terrain_coordinate_frame.gd")
const Mask=preload("res://terrain_candidate_land_mask.gd")
var _base
var _cells={}
var _segments={}
var _binding={}
var last_error=""
func reject(reason):last_error=reason;return false
func capture(raster,catalog):
	if _base!=null:return reject("Classifier snapshot is single use")
	if catalog==null or catalog.get_script().resource_path!="res://coast_catalog.gd":return reject("Existing fixed coast catalog required")
	if "--coast-baseline" in OS.get_cmdline_user_args() or "--world-coast-baseline" in OS.get_cmdline_user_args():return reject("Source coast baseline mode requires a different classifier")
	var base=Mask.new()
	if not base.restore(raster.image_copy(),raster.binding()):return reject(base.last_error)
	var bounds=base.binding().workBounds
	if bounds.west<12.1 or bounds.east>12.85 or bounds.south<41.55 or bounds.north>42.1:return reject("Classifier is restricted to the Tiber candidate domain")
	var low=Vector2(INF,INF);var high=Vector2(-INF,-INF)
	for index in 33:
		var t=index/32.
		for geo in [Vector2(lerpf(bounds.west,bounds.east,t),bounds.south),Vector2(lerpf(bounds.west,bounds.east,t),bounds.north),Vector2(bounds.west,lerpf(bounds.south,bounds.north,t)),Vector2(bounds.east,lerpf(bounds.south,bounds.north,t))]:
			var projected=Frame.project_precise(geo.x,geo.y);var point=Vector2(projected[0],projected[1])
			low=low.min(point);high=high.max(point)
	var local=JSON.parse_string(FileAccess.get_file_as_string("res://data/coastal-focus/pellaro.json"))
	if not local is Dictionary or not local.get("bounds") is Array or local.bounds.size()!=4:return reject("Local coast policy bounds unavailable")
	var local_rect=Rect2(Vector2(local.bounds[0],local.bounds[1]),Vector2(local.bounds[2]-local.bounds[0],local.bounds[3]-local.bounds[1]))
	if Rect2(low,high-low).intersects(local_rect):return reject("Local coast override needs separate snapshot adaptation")
	var cells={};var segments={};var hashes={}
	for path in ["res://world.gd","res://northern_italy_world.gd","res://world_coast.gd","res://coast_catalog.gd","res://terrain_coordinate_frame.gd","res://terrain_candidate_land_mask.gd","res://terrain_tiber_land_classifier.gd","res://data/coastal-focus/pellaro.json","res://data/world-coasts/manifest.json","res://data/world-coasts/cells.bin","res://data/world-coasts/indices.bin"]:hashes[path]=FileAccess.get_sha256(path)
	hashes[base.binding().path]=base.binding().sha256
	# One complete index-cell guard around the sampled projected work bounds.
	for x in range(floori(low.x)-1,floori(high.x)+2):
		for z in range(floori(low.y)-1,floori(high.y)+2):
			var ids=catalog.ids_at(Vector2(x+.5,z+.5))
			if ids.is_empty():continue
			cells[Vector2i(x,z)]=ids.duplicate()
			for id in ids:
				if segments.has(id):continue
				var values=catalog.segment(id)
				if values.size()!=12:return reject("Malformed fixed coastal segment")
				for value in values:
					if not is_finite(value):return reject("Nonfinite coastal segment")
				if Vector2(values[0],values[1])==Vector2(values[2],values[3]):return reject("Degenerate coastal segment")
				segments[id]=values.duplicate()
				var chunk=id/int(catalog.manifest.chunkSize);var path="res://data/world-coasts/"+catalog.manifest.chunks[chunk].file
				if not hashes.has(path):hashes[path]=FileAccess.get_sha256(path)
	if cells.size()>16384 or segments.size()>200000:return reject("Coastal snapshot exceeds bounded candidate budget")
	_base=base;_cells=cells;_segments=segments
	_binding={"schemaVersion":1,"policyScope":"tiber-base-raster-plus-fixed-coast-clearance","raster":base.binding(),"sourceHashes":hashes,"cells":cells.size(),"segments":segments.size(),"privateOnly":true,"eligibleForPublication":false}
	return true if source_files_current() else reject("Captured classification source files changed")
func classify(lon,lat):
	if _base==null:return "unknown"
	var fallback=_base.classify(lon,lat)
	if fallback=="unknown":return fallback
	var projected=Frame.project_precise(lon,lat);var point=Vector2(projected[0],projected[1]);var result=null;var best=.22
	for id in _cells.get(Vector2i(floori(point.x),floori(point.y)),PackedInt32Array()):
		var s=_segments[id];var a=Vector2(s[0],s[1]);var b=Vector2(s[2],s[3]);var tangent=b-a
		var t=clamp((point-a).dot(tangent)/tangent.length_squared(),0.,1.);var delta=point-a-tangent*t;var d=delta.length()
		if d<best:best=d;result={"distance":d*sign(delta.dot(Vector2(s[4],s[5]))),"beach":s[8]}
	if result==null:return fallback
	return "land" if result.distance>lerp(.006,.035,float(result.beach)) else "water"
func source_files_current():
	if _base==null:return false
	for path in _binding.sourceHashes:
		if FileAccess.get_sha256(path)!=_binding.sourceHashes[path]:return false
	return true
func binding():return _binding.duplicate(true)
