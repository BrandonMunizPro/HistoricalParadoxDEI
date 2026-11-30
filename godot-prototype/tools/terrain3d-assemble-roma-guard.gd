extends SceneTree
## Cold private bundle assembly. Height-sampler seams are not visual acceptance.
const Mask=preload("res://terrain_candidate_land_mask.gd")
const PIXELS=256
const SPACING=8.
const METRES=2048.
var maps={}
var failures=[]
var checks=0
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func source_signature(text):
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
func grid(x,z):
	var key=Vector2i(floori(float(x)/PIXELS),floori(float(z)/PIXELS))
	return maps[key].get_pixel(posmod(x,PIXELS),posmod(z,PIXELS)).r if maps.has(key) else NAN
func expected(point):
	var x=float(point.x)/SPACING;var z=float(point.z)/SPACING;var ix=floori(x);var iz=floori(z)
	return lerpf(lerpf(grid(ix,iz),grid(ix+1,iz),x-ix),lerpf(grid(ix,iz+1),grid(ix+1,iz+1),x-ix),z-iz)
func run():
	var tag="roma-guard-v2"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--tag="):tag=arg.trim_prefix("--tag=")
	var regex=RegEx.new();regex.compile("^[a-z0-9][a-z0-9-]{0,47}$")
	if regex.search(tag)==null:quit(2);return
	var directory=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d/region-candidates/"+tag).simplify_path()
	var source_path=directory.path_join("source.json")
	if not FileAccess.file_exists(source_path):printerr("Source snapshot unavailable");quit(2);return
	var text=FileAccess.get_file_as_string(source_path);var source=JSON.parse_string(text)
	check(source is Dictionary and source.get("signature")==source_signature(text),"Frozen source signature matches the exact recorded input snapshot")
	if not failures.is_empty():quit(1);return
	for path in source.hashes:
		if not path is String or (not path.begins_with("res://") and path!="docs/terrain3d/01-tiber-pilot.manifest.json") or ".." in path.trim_prefix("res://").split("/"):check(false,"Unexpected source input path");continue
		var actual=path if path.begins_with("res://") else ProjectSettings.globalize_path("res://").path_join("../"+path).simplify_path()
		check(FileAccess.get_sha256(actual)==source.hashes[path],"Current source fingerprint retained: "+path)
	var entries=[]
	for x in [-1,0,1]:
		for z in [-1,0,1]:
			var tile_dir=directory.path_join("tile_%d_%d"%[x,z]);var descriptor=tile_dir.path_join("descriptor.json")
			if not FileAccess.file_exists(descriptor):check(false,"Missing completed guard tile: %d,%d"%[x,z]);continue
			var proof=JSON.parse_string(FileAccess.get_file_as_string(descriptor))
			check(proof is Dictionary and proof.get("passed")==true and proof.get("sourceSignature")==source.signature and proof.get("regionHashes") is Dictionary and proof.regionHashes.size()==1,"Tile is bound to the frozen source")
			if not proof is Dictionary or not proof.get("regionHashes") is Dictionary:continue
			check(proof.get("tile") is Array and proof.tile.size()==2 and proof.tile[0]==x and proof.tile[1]==z and proof.get("samples")==65536 and proof.get("coldComparisons")==256 and (proof.get("coldMaximumErrorMetres") is int or proof.get("coldMaximumErrorMetres") is float) and is_finite(proof.coldMaximumErrorMetres) and proof.coldMaximumErrorMetres<=.001,"Immutable tile record retains its exact sampling and cold validation proof")
			for name in proof.regionHashes:
				if not name is String or name.get_file()!=name or not name.begins_with("terrain3d") or not name.ends_with(".res"):check(false,"Unsafe native resource name");continue
				var path=tile_dir.path_join("regions").path_join(name)
				check(FileAccess.get_sha256(path)==proof.regionHashes[name],"Completed native region fingerprint retained")
				entries.append({"tile":Vector2i(x,z),"path":path,"name":name,"sha256":proof.regionHashes[name]})
	if not failures.is_empty():quit(1);return
	if "--verify-source" in OS.get_cmdline_user_args():print("ROMA_GUARD_SOURCE_VERIFIED ",entries.size());quit(0);return
	if DisplayServer.get_name()=="headless":printerr("Cold native bundle audit requires desktop GPU");quit(2);return
	var final=directory.path_join("bundle-v1")
	if DirAccess.dir_exists_absolute(final):printerr("Completed bundle exists; refusing to overwrite");quit(2);return
	var staging=directory.path_join("bundle-v1.staging-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]);var region_dir=staging.path_join("regions")
	DirAccess.make_dir_recursive_absolute(region_dir)
	var hashes={};var archived={}
	for entry in entries:
		check(not hashes.has(entry.name) and DirAccess.copy_absolute(ProjectSettings.globalize_path(entry.path),region_dir.path_join(entry.name))==OK,"Native region copies into a new private bundle")
		hashes[entry.name]=entry.sha256
		check(FileAccess.get_sha256(region_dir.path_join(entry.name))==entry.sha256,"Copied native region retains exact bytes")
		var resource=ResourceLoader.load(entry.path,"Terrain3DRegion",ResourceLoader.CACHE_MODE_IGNORE)
		check(resource!=null and resource.get_location()==entry.tile and resource.get_height_map().get_size()==Vector2i(PIXELS,PIXELS),"Cold source region location and dimensions match its tile")
		if resource!=null:maps[entry.tile]=resource.get_height_map().duplicate()
	# Preserve exact generation inputs, including code, before later adapter work.
	for path in source.hashes:
		var relative="res/"+path.trim_prefix("res://") if path.begins_with("res://") else "repo/"+path
		if ".." in relative.split("/"):check(false,"Unexpected source snapshot traversal");continue
		var actual=ProjectSettings.globalize_path(path) if path.begins_with("res://") else ProjectSettings.globalize_path("res://").path_join("../"+path).simplify_path()
		var target=staging.path_join("input-snapshot").path_join(relative)
		DirAccess.make_dir_recursive_absolute(target.get_base_dir())
		check(DirAccess.copy_absolute(actual,target)==OK and FileAccess.get_sha256(target)==source.hashes[path],"Generation input archived with its exact fingerprint")
		archived[path]={"file":"input-snapshot/"+relative,"sha256":source.hashes[path]}
	DirAccess.copy_absolute(source_path,staging.path_join("source.json"))
	if not failures.is_empty():quit(1);return
	var camera=Camera3D.new();root.add_child(camera);camera.position=Vector3(0,1500,1500);camera.look_at(Vector3.ZERO);camera.current=true
	var terrain=Terrain3D.new();terrain.region_size=PIXELS;terrain.vertex_spacing=SPACING;terrain.collision_mode=0;terrain.data_directory=region_dir;root.add_child(terrain)
	check(terrain.version=="1.1.0" and terrain.data.get_regions_active().size()==9,"Nine saved regions cold-load together under the reviewed native version")
	var vertices=0;var max_vertex=0.;var finite=true
	for tile in maps:
		for z in range(0,PIXELS,16):
			for x in range(0,PIXELS,16):
				var point=Vector3(tile.x*METRES+x*SPACING,0,tile.y*METRES+z*SPACING);var value=terrain.data.get_height(point)
				finite=finite and is_finite(value)
				if is_finite(value):max_vertex=maxf(max_vertex,abs(value-maps[tile].get_pixel(x,z).r))
				vertices+=1
	check(finite and max_vertex<=.001,"Combined native set retains all per-tile reference heights")
	var seams=0;var max_seam=0.;var normals=true;var worst={}
	for axis in [0,2]:
		for boundary in [0.,METRES]:
			for band in [-1,0,1]:
				for row in range(16,PIXELS,32):
					for delta in [-.02,0.,.02]:
						var point=Vector3(boundary+delta,0,band*METRES+row*SPACING) if axis==0 else Vector3(band*METRES+row*SPACING,0,boundary+delta)
						var value=terrain.data.get_surface_height(point);var wanted=expected(point)
						finite=finite and is_finite(value) and is_finite(wanted)
						if is_finite(value) and is_finite(wanted) and abs(value-wanted)>max_seam:
							max_seam=abs(value-wanted);worst={"point":[point.x,point.z],"actual":value,"expected":wanted,"axis":axis,"boundary":boundary,"delta":delta}
						normals=normals and terrain.data.get_normal(point).is_finite();seams+=1
	check(finite and max_seam<=.001 and normals,"Native height/normal sampling spans all twelve internal boundaries without missing or discontinuous data")
	terrain.free();camera.free();await process_frame
	for name in hashes:check(FileAccess.get_sha256(region_dir.path_join(name))==hashes[name],"Cold bundle audit does not rewrite saved native regions")
	var report={"schemaVersion":1,"passed":failures.is_empty(),"checks":checks,"failures":failures,"frame":source.frame,"sourceSignature":source.signature,"sourceSnapshotSha256":FileAccess.get_sha256(source_path),"regionHashes":hashes,"inputSnapshot":archived,"coldVertexComparisons":vertices,"maximumVertexErrorMetres":max_vertex,"heightSeamComparisons":seams,"maximumHeightSeamErrorMetres":max_seam,"heightSamplerSeamsPassed":finite and max_seam<=.001 and normals,"fullNeighborSeamsValidated":false,"fullPilotCoverage":false,"eligibleForPublication":false,"acceptedTerrainRevision":null,"validatorSha256":FileAccess.get_sha256("res://tools/terrain3d-assemble-roma-guard.gd"),"scope":"Private nine-region cold bundle and height-sampler boundaries. Not visual seams, production streaming, contacts, feature parity or cutover."}
	FileAccess.open(staging.path_join("bundle.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true))
	if report.passed:
		check(final.is_absolute_path() and staging.is_absolute_path() and final.to_lower().begins_with(directory.to_lower()+"/") and staging.to_lower().begins_with(directory.to_lower()+"/") and DirAccess.rename_absolute(staging,final)==OK,"Private verified bundle directory finalizes atomically")
	print("ROMA_GUARD_BUNDLE ",JSON.stringify({"passed":failures.is_empty(),"checks":checks,"vertices":vertices,"seamComparisons":seams,"maximumVertexErrorMetres":max_vertex,"maximumSeamErrorMetres":max_seam,"worstSeam":worst,"directory":final,"failures":failures}));quit(0 if failures.is_empty() else 1)
