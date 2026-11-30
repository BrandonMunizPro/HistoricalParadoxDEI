extends RefCounted
## Immutable private cold-bundle reader. It grants no publication eligibility.
const Frame=preload("res://terrain_coordinate_frame.gd")
const Mask=preload("res://terrain_candidate_land_mask.gd")
var manifest={}
var manifest_path=""
var manifest_sha256=""
var data_directory=""
var frame
var surface_bounds={}
var _manifest_snapshot={}
var _bounds_snapshot={}
var last_error=""
func reject(reason):last_error=reason;return false
static func recorded_signature(text):
	var lines=[];var removed=0
	for line in text.split("\n"):
		if line.begins_with('  "signature":'):removed+=1
		else:lines.append(line)
	if removed!=1:return ""
	var compact="";var quoted=false;var escaped=false
	for character in "\n".join(lines):
		if quoted:
			compact+=character
			if escaped:escaped=false
			elif character=="\\":escaped=true
			elif character=='"':quoted=false
		elif character=='"':quoted=true;compact+=character
		elif character not in [" ","\r","\n","\t"]:compact+=character
	return Mask.digest(compact.to_utf8_buffer())
func load_private(path,expected_sha256):
	if frame!=null:return reject("Candidate bundle reader is single use")
	path=ProjectSettings.globalize_path(path).replace("\\","/").simplify_path()
	var allowed=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d/region-candidates").simplify_path()
	if not path.to_lower().begins_with(allowed.to_lower()+"/") or path.get_file()!="bundle.json" or path.get_base_dir().get_file()!="bundle-v1":return reject("Finalized private candidate bundle path required")
	if not expected_sha256 is String or expected_sha256.length()!=64 or FileAccess.get_sha256(path)!=expected_sha256:return reject("Candidate bundle descriptor fingerprint differs")
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or data.get("schemaVersion")!=1 or data.get("passed")!=true or data.get("eligibleForPublication")!=false or data.get("acceptedTerrainRevision")!=null:return reject("Unaccepted verified private bundle required")
	if data.get("heightSamplerSeamsPassed")!=true or data.get("coldVertexComparisons")!=2304 or data.get("heightSeamComparisons")!=288:return reject("Candidate cold/boundary proof is incomplete")
	for key in ["maximumVertexErrorMetres","maximumHeightSeamErrorMetres"]:
		if not (data.get(key) is int or data.get(key) is float) or not is_finite(data[key]) or data[key]<0. or data[key]>.001:return reject("Candidate height proof exceeds tolerance")
	if not data.get("frame") is Dictionary or not data.frame.get("originLonLat") is Array or data.frame.originLonLat.size()!=2:return reject("Candidate geographic frame missing")
	var origin=data.frame.originLonLat
	if not (origin[0] is int or origin[0] is float) or not (origin[1] is int or origin[1] is float) or not is_finite(origin[0]) or not is_finite(origin[1]) or abs(origin[0])>180. or abs(origin[1])>90.:return reject("Invalid candidate origin")
	if data.frame.get("units")!="metres" or data.frame.get("originRevision")!=0:return reject("Unexpected stored candidate frame units or revision")
	var candidate_frame=Frame.new(origin[0],origin[1])
	if candidate_frame.frame_id()!=data.frame.get("id"):return reject("Stored frame identity differs")
	if not data.get("regionHashes") is Dictionary or data.regionHashes.size()!=9 or not data.get("inputSnapshot") is Dictionary:return reject("Candidate region/input census incomplete")
	var directory=path.get_base_dir();var source_path=directory.path_join("source.json")
	if FileAccess.get_sha256(source_path)!=data.get("sourceSnapshotSha256"):return reject("Generation source descriptor changed")
	var source_text=FileAccess.get_file_as_string(source_path);var source=JSON.parse_string(source_text)
	if not source is Dictionary or source.get("signature")!=data.get("sourceSignature") or recorded_signature(source_text)!=data.sourceSignature or source.get("frame")!=data.frame:return reject("Generation snapshot identity differs")
	for input in data.inputSnapshot:
		var row=data.inputSnapshot[input]
		if not row is Dictionary or not row.get("file") is String or not row.file.begins_with("input-snapshot/") or ".." in row.file.split("/"):return reject("Invalid archived generation input")
		if not source.get("hashes") is Dictionary or source.hashes.get(input)!=row.get("sha256") or FileAccess.get_sha256(directory.path_join(row.file))!=row.sha256:return reject("Archived generation input changed: "+str(input))
	if data.inputSnapshot.size()!=source.hashes.size():return reject("Generation input archive is incomplete")
	if not data.inputSnapshot.has("res://terrain_coordinate_frame.gd") or FileAccess.get_sha256("res://terrain_coordinate_frame.gd")!=data.inputSnapshot["res://terrain_coordinate_frame.gd"].sha256:return reject("Runtime coordinate mapping differs from generated terrain")
	var locations={};var files=[]
	data_directory=directory.path_join("regions")
	for name in DirAccess.get_files_at(data_directory):
		if name.ends_with(".res"):files.append(name)
	if files.size()!=9:return reject("Unexpected candidate native resource count")
	for name in data.regionHashes:
		if not name is String or name.get_file()!=name or not name.begins_with("terrain3d") or not name.ends_with(".res") or FileAccess.get_sha256(data_directory.path_join(name))!=data.regionHashes[name]:return reject("Candidate native resource changed")
		var region=ResourceLoader.load(data_directory.path_join(name),"Terrain3DRegion",ResourceLoader.CACHE_MODE_IGNORE)
		if region==null or region.get_height_map().get_size()!=Vector2i(256,256):return reject("Candidate native region dimensions differ")
		var location=region.get_location()
		if locations.has(location) or location.x not in [-1,0,1] or location.y not in [-1,0,1]:return reject("Candidate native region location differs")
		locations[location]=true
	var bounds={"west":180.,"east":-180.,"south":90.,"north":-90.}
	for index in 33:
		var t=index/32.
		for point in [Vector3(lerpf(-2048.,4096.,t),0,-2048.),Vector3(lerpf(-2048.,4096.,t),0,4096.),Vector3(-2048.,0,lerpf(-2048.,4096.,t)),Vector3(4096.,0,lerpf(-2048.,4096.,t))]:
			var geo=candidate_frame.local_to_geo(point)
			bounds.west=minf(bounds.west,geo.lon);bounds.east=maxf(bounds.east,geo.lon);bounds.south=minf(bounds.south,geo.lat);bounds.north=maxf(bounds.north,geo.lat)
	manifest=data.duplicate(true);manifest_path=path;manifest_sha256=expected_sha256;frame=candidate_frame;surface_bounds=bounds
	_manifest_snapshot=manifest.duplicate(true);_bounds_snapshot=bounds.duplicate(true)
	return true
func current():
	if frame==null or FileAccess.get_sha256(manifest_path)!=manifest_sha256:return false
	if manifest!=_manifest_snapshot or surface_bounds!=_bounds_snapshot or frame.frame_id()!=_manifest_snapshot.frame.id or data_directory!=manifest_path.get_base_dir().path_join("regions"):return false
	for name in manifest.regionHashes:
		if FileAccess.get_sha256(data_directory.path_join(name))!=manifest.regionHashes[name]:return false
	return true
