extends SceneTree
## Nine immutable diagnostic tiles. Never replaces the saved Roma fixture.
const Frame=preload("res://terrain_coordinate_frame.gd")
const Mask=preload("res://terrain_candidate_land_mask.gd")
const PIXELS=256
const SPACING=8.
const METRES=2048.
var output=""
var failures=[]
func _initialize():call_deferred("run")
func write_json(path,value):
	var temporary=path+".tmp";var file=FileAccess.open(temporary,FileAccess.WRITE)
	if file==null:return false
	file.store_string(JSON.stringify(value,"  ",true,true));file.close()
	return DirAccess.rename_absolute(temporary,path)==OK
func snapshot(world):
	var rows={};var ids=world.resident.keys();ids.sort()
	for id in ids:
		var entry=world.resident[id];var neighbors=entry.get("neighbors",Vector4.ONE)
		rows[id]={"descriptor":entry.descriptor.duplicate(true),"reveal":entry.reveal,"neighbors":[neighbors.x,neighbors.y,neighbors.z,neighbors.w],"bufferSha256":Mask.digest(entry.heights.to_byte_array())}
	return {"authority":world.terrain_surface_authority.snapshot(),"sources":rows,"selectionOrder":world.resident.keys(),"distance":world.distance}
func save_tile(world,frame,tile,source):
	var directory=output.path_join("tile_%d_%d"%[tile.x,tile.y]);var descriptor_path=directory.path_join("descriptor.json")
	if FileAccess.file_exists(descriptor_path):
		var prior=JSON.parse_string(FileAccess.get_file_as_string(descriptor_path))
		if not prior is Dictionary or prior.get("passed")!=true or prior.get("sourceSignature")!=source.signature:return {"passed":false,"reason":"Prior tile source binding differs"}
		if not prior.get("tile") is Array or prior.tile.size()!=2 or prior.tile[0]!=tile.x or prior.tile[1]!=tile.y or prior.get("samples")!=PIXELS*PIXELS or prior.get("coldComparisons")!=256 or not prior.get("regionHashes") is Dictionary or prior.regionHashes.size()!=1:return {"passed":false,"reason":"Prior tile proof is incomplete"}
		if not (prior.get("coldMaximumErrorMetres") is int or prior.get("coldMaximumErrorMetres") is float) or not is_finite(prior.coldMaximumErrorMetres) or prior.coldMaximumErrorMetres>.001:return {"passed":false,"reason":"Prior cold reload proof failed"}
		for name in prior.regionHashes:
			if name.get_file()!=name or not name.begins_with("terrain3d") or not name.ends_with(".res"):return {"passed":false,"reason":"Invalid prior region filename"}
			if FileAccess.get_sha256(directory.path_join("regions").path_join(name))!=prior.regionHashes[name]:return {"passed":false,"reason":"Prior tile asset fingerprint differs"}
		var actual=[]
		for name in DirAccess.get_files_at(directory.path_join("regions")):
			if name.ends_with(".res"):actual.append(name)
		if actual.size()!=1:return {"passed":false,"reason":"Unexpected extra native region resources"}
		return prior
	if DirAccess.dir_exists_absolute(directory):return {"passed":false,"reason":"Incomplete tile directory retained; refusing to overwrite"}
	var image=Image.create(PIXELS,PIXELS,false,Image.FORMAT_RF);var used={};var started=Time.get_ticks_usec()
	var origin=Vector3(tile.x*METRES,0,tile.y*METRES)
	for z in PIXELS:
		for x in PIXELS:
			var geo=frame.local_to_geo(origin+Vector3(x*SPACING,0,z*SPACING));var best=null;var area=INF
			for entry in world.resident.values():
				var d=entry.descriptor;var b=d.bounds;var size=(b.east-b.west)*(b.north-b.south)
				if d.kind=="regional" and world.contains(b,geo.lon,geo.lat) and size<area:best=entry;area=size
			if best==null or best.heights.size()!=int(best.descriptor.width)*int(best.descriptor.height):return {"passed":false,"reason":"Missing delivered regional source coverage"}
			var d=best.descriptor;var b=d.bounds
			var sx=clampi(floori((geo.lon-b.west)/(b.east-b.west)*(d.width-1)),0,int(d.width)-2)
			var sy=clampi(floori((b.north-geo.lat)/(b.north-b.south)*(d.height-1)),0,int(d.height)-2)
			for offset in [0,1,int(d.width),int(d.width)+1]:
				if not is_finite(best.heights[sy*int(d.width)+sx+offset]):return {"passed":false,"reason":"Nonfinite underlying regional source"}
			var sample=world.terrain_surface_authority.sample_surface(geo.lon,geo.lat)
			if sample.status!="ready":return {"passed":false,"reason":"Shared source authority unavailable"}
			image.set_pixel(x,z,Color(sample.elevation_metres,0,0));used[d.id]=true
		if z%8==0:await process_frame
	var sample_usec=Time.get_ticks_usec()-started
	if snapshot(world)!=source.state:return {"passed":false,"reason":"Frozen source changed during sampling"}
	var staging=directory+".staging-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	var region_dir=staging.path_join("regions");DirAccess.make_dir_recursive_absolute(region_dir)
	var terrain=Terrain3D.new();terrain.region_size=PIXELS;terrain.vertex_spacing=SPACING;terrain.collision_mode=0;terrain.data_directory=region_dir;root.add_child(terrain)
	terrain.data.import_images([image,null,null],origin);terrain.data.save_directory(region_dir)
	var hashes={}
	for name in DirAccess.get_files_at(region_dir):
		if name.ends_with(".res"):hashes[name]=FileAccess.get_sha256(region_dir.path_join(name))
	terrain.free();await process_frame
	var cold=Terrain3D.new();cold.region_size=PIXELS;cold.vertex_spacing=SPACING;cold.collision_mode=0;cold.data_directory=region_dir;root.add_child(cold)
	var count=0;var max_error=0.;var finite=true
	for z in range(0,PIXELS,16):
		for x in range(0,PIXELS,16):
			var value=cold.data.get_height(origin+Vector3(x*SPACING,0,z*SPACING));finite=finite and is_finite(value)
			if is_finite(value):max_error=maxf(max_error,abs(value-image.get_pixel(x,z).r))
			count+=1
	var passed=finite and max_error<=.001 and cold.data.get_regions_active().size()==1 and hashes.size()==1 and snapshot(world)==source.state
	cold.free();await process_frame
	var report={"passed":passed,"tile":[tile.x,tile.y],"sourceSignature":source.signature,"regionHashes":hashes,"sourceIds":used.keys(),"samples":PIXELS*PIXELS,"sampleUsec":sample_usec,"coldComparisons":count,"coldMaximumErrorMetres":max_error,"acceptedTerrainRevision":null,"eligibleForPublication":false}
	if not write_json(staging.path_join("descriptor.json"),report):report.passed=false;report["reason"]="Cannot finalize tile descriptor"
	# Both absolute directory targets are generated children of this private
	# output root. Completed tile directories are never overwritten or moved.
	if report.passed:
		if not directory.is_absolute_path() or not staging.is_absolute_path() or not directory.to_lower().begins_with(output.to_lower()+"/") or not staging.to_lower().begins_with(output.to_lower()+"/") or DirAccess.dir_exists_absolute(directory) or DirAccess.rename_absolute(staging,directory)!=OK:
			report.passed=false;report["reason"]="Cannot atomically publish private tile directory"
	return report
func run():
	var args=OS.get_cmdline_user_args();var tag="roma-guard-v1";var limit=9
	for arg in args:
		if arg.begins_with("--tag="):tag=arg.trim_prefix("--tag=")
		if arg.begins_with("--limit="):
			var value=arg.trim_prefix("--limit=")
			if not value.is_valid_int():quit(2);return
			limit=int(value)
	var pattern=RegEx.new();pattern.compile("^[a-z0-9][a-z0-9-]{0,47}$")
	if pattern.search(tag)==null or limit<1 or limit>9:printerr("Valid private tag and limit 1..9 required");quit(2);return
	output=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d/region-candidates/"+tag).simplify_path()
	var tiles=[]
	for x in [-1,0,1]:
		for z in [-1,0,1]:tiles.append(Vector2i(x,z))
	tiles.sort_custom(func(a,b):return a.length_squared()<b.length_squared() if a.length_squared()!=b.length_squared() else (a.x<b.x if a.x!=b.x else a.y<b.y))
	if "--budget" in args:print("ROMA_GUARD_BUDGET ",JSON.stringify({"regions":limit,"samples":limit*PIXELS*PIXELS,"spacingMetres":SPACING,"rawMapBytes":limit*PIXELS*PIXELS*12,"eligibleForPublication":false}));quit(0);return
	if DisplayServer.get_name()=="headless" or "--building-test-no-save" not in args:printerr("Desktop GPU and disabled saving required");quit(2);return
	if DirAccess.dir_exists_absolute(output) and "--resume" not in args:printerr("Existing candidate requires explicit --resume; no files overwritten");quit(2);return
	var world=load("res://world.tscn").instantiate();root.add_child(world);world.capture_done=true
	var deadline=Time.get_ticks_msec()+90000
	while world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	if world.detail_loading.covering:world.free();quit(1);return
	world.select_site("roma");world.focus=world.goal_focus;world.distance=1.5;world.goal_distance=1.5;world.queue_tiles()
	deadline=Time.get_ticks_msec()+90000;var stable=0
	while Time.get_ticks_msec()<deadline:
		await process_frame;var ready=world.is_settled()
		for entry in world.resident.values():ready=ready and entry.reveal>=1.
		stable=stable+1 if ready else 0
		if stable>=6:break
	if stable<6:world.free();quit(1);return
	world.set_process(false)
	var pilot=JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/terrain3d/01-tiber-pilot.manifest.json").simplify_path()))
	var frame=Frame.new(pilot.renderingFrame.originLonLat[0],pilot.renderingFrame.originLonLat[1])
	var hashes={};var files=DirAccess.get_files_at("res://");files.sort()
	for name in files:
		if name.ends_with(".gd"):hashes["res://"+name]=FileAccess.get_sha256("res://"+name)
	hashes["res://tools/terrain3d-import-roma-guard.gd"]=FileAccess.get_sha256("res://tools/terrain3d-import-roma-guard.gd")
	hashes["docs/terrain3d/01-tiber-pilot.manifest.json"]=FileAccess.get_sha256(ProjectSettings.globalize_path("res://").path_join("../docs/terrain3d/01-tiber-pilot.manifest.json").simplify_path())
	for path in ["res://data/regional/manifest.json","res://"+world.regional_manifest.heights]:hashes[path]=FileAccess.get_sha256(path)
	for entry in world.resident.values():hashes["res://"+entry.descriptor.heights]=FileAccess.get_sha256("res://"+entry.descriptor.heights)
	var source={"state":snapshot(world),"hashes":hashes,"frame":frame.snapshot()}
	source["signature"]=Mask.digest(JSON.stringify(source,"",true,true).to_utf8_buffer())
	if FileAccess.file_exists(output.path_join("source.json")):
		var prior=JSON.parse_string(FileAccess.get_file_as_string(output.path_join("source.json")))
		if not prior is Dictionary or prior.get("signature")!=source.signature:printerr("Frozen source changed; old candidate retained unchanged");world.free();quit(2);return
	else:
		DirAccess.make_dir_recursive_absolute(output)
		if not write_json(output.path_join("source.json"),source):world.free();quit(1);return
	var reports=[]
	for index in limit:
		var report=await save_tile(world,frame,tiles[index],source);reports.append(report)
		print("ROMA_GUARD_TILE ",JSON.stringify(report))
		if not report.passed:failures.append(report.get("reason","Tile validation failed"));break
		write_json(output.path_join("progress.json"),{"completed":reports.size(),"requested":limit,"tiles":reports,"eligibleForPublication":false})
	var report={"passed":failures.is_empty(),"failures":failures,"requested":limit,"tiles":reports,"sourceSignature":source.signature,"sourceUnchanged":snapshot(world)==source.state,"acceptedTerrainRevision":null,"fullPilotCoverage":false,"seamsValidated":false,"eligibleForPublication":false,"scope":"Bounded immutable Roma guard tiles, frozen shared source, independent cold reloads. No versioned assets, full pilot adoption, streaming or save writes."}
	report.passed=report.passed and report.sourceUnchanged
	var result_path=output.path_join("result-%d-%d.json"%[limit,Time.get_ticks_usec()])
	write_json(result_path,report);report["resultPath"]=result_path;print("ROMA_GUARD_RESULT ",JSON.stringify(report));world.queue_free()
	for index in 20:await process_frame
	quit(0 if report.passed else 1)
