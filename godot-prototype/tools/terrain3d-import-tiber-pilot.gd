extends "res://tools/terrain3d-import-roma-guard.gd"
## Full proposed pilot plus guards, immutable per-tile checkpoints. No cutover.
func pilot_tiles(pilot,frame):
	var bounds=pilot.geographicExtent.bounds;var low=Vector2(INF,INF);var high=Vector2(-INF,-INF)
	for index in 65:
		var t=float(index)/64.
		for geo in [Vector2(lerp(bounds.west,bounds.east,t),bounds.south),Vector2(lerp(bounds.west,bounds.east,t),bounds.north),Vector2(bounds.west,lerp(bounds.south,bounds.north,t)),Vector2(bounds.east,lerp(bounds.south,bounds.north,t))]:
			var p=frame.geo_to_local(geo.x,geo.y);low=low.min(Vector2(p.x,p.z));high=high.max(Vector2(p.x,p.z))
	var first=Vector2i(floori(low.x/METRES)-1,floori(low.y/METRES)-1)
	var last=Vector2i(floori(high.x/METRES)+1,floori(high.y/METRES)+1)
	var tiles=[]
	for x in range(first.x,last.x+1):
		for z in range(first.y,last.y+1):tiles.append(Vector2i(x,z))
	tiles.sort_custom(func(a,b):return a.length_squared()<b.length_squared() if a.length_squared()!=b.length_squared() else (a.x<b.x if a.x!=b.x else a.y<b.y))
	return {"tiles":tiles,"first":[first.x,first.y],"last":[last.x,last.y]}
func files_current(hashes):
	for path in hashes:
		if FileAccess.get_sha256(path)!=hashes[path]:return false
	return true
func archive_sources(hashes):
	var directory=output.path_join("source-inputs")
	if DirAccess.dir_exists_absolute(directory):return false
	DirAccess.make_dir_recursive_absolute(directory)
	var records={};var index=0
	for path in hashes:
		var name="%04d-%s"%[index,path.get_file()];var destination=directory.path_join(name)
		if DirAccess.copy_absolute(path,destination)!=OK or FileAccess.get_sha256(destination)!=hashes[path]:return false
		records[path]={"file":name,"sha256":hashes[path]};index+=1
	return write_json(directory.path_join("index.json"),records)
func run():
	var started=Time.get_ticks_usec();var args=OS.get_cmdline_user_args();var tag="tiber-pilot-v1";var limit=575
	for arg in args:
		if arg.begins_with("--tag="):tag=arg.trim_prefix("--tag=")
		if arg.begins_with("--limit="):
			var value=arg.trim_prefix("--limit=")
			if not value.is_valid_int():quit(2);return
			limit=int(value)
	var pattern=RegEx.new();pattern.compile("^[a-z0-9][a-z0-9-]{0,47}$")
	var pilot_path=ProjectSettings.globalize_path("res://").path_join("../docs/terrain3d/01-tiber-pilot.manifest.json").simplify_path()
	var pilot=JSON.parse_string(FileAccess.get_file_as_string(pilot_path))
	if not pilot is Dictionary or pattern.search(tag)==null:printerr("Pilot planning input and valid private tag required");quit(2);return
	var frame=Frame.new(pilot.renderingFrame.originLonLat[0],pilot.renderingFrame.originLonLat[1]);var plan=pilot_tiles(pilot,frame)
	if limit<1 or limit>plan.tiles.size():printerr("Limit must be within the proposed native tile census");quit(2);return
	var budget={"regionCount":plan.tiles.size(),"requested":limit,"first":plan.first,"last":plan.last,"spacingMetres":SPACING,"samples":plan.tiles.size()*PIXELS*PIXELS,"rawMapBytes":plan.tiles.size()*PIXELS*PIXELS*12,"extraCpuGpuAllowanceBytes":plan.tiles.size()*PIXELS*PIXELS*24,"eligibleForPublication":false}
	print("TIBER_PILOT_BUDGET ",JSON.stringify(budget))
	if "--budget" in args:quit(0);return
	if DisplayServer.get_name()=="headless" or "--building-test-no-save" not in args:printerr("Desktop GPU and disabled saving required");quit(2);return
	output=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d/region-candidates/"+tag).simplify_path()
	var resuming=DirAccess.dir_exists_absolute(output)
	if resuming and "--resume" not in args:printerr("Existing private output requires --resume; no files overwritten");quit(2);return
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
	# Disable all source processing after the same settled checkpoint used by the
	# guard importer. Native data save/cold-load needs no campaign rendering.
	world.process_mode=Node.PROCESS_MODE_DISABLED;root.disable_3d=true
	var hashes={};var files=DirAccess.get_files_at("res://");files.sort()
	for name in files:
		if name.ends_with(".gd"):hashes["res://"+name]=FileAccess.get_sha256("res://"+name)
	for path in [pilot_path,"res://tools/terrain3d-import-tiber-pilot.gd","res://tools/terrain3d-import-roma-guard.gd","res://data/regional/manifest.json","res://"+world.regional_manifest.heights]:hashes[path]=FileAccess.get_sha256(path)
	for entry in world.resident.values():hashes["res://"+entry.descriptor.heights]=FileAccess.get_sha256("res://"+entry.descriptor.heights)
	var source={"state":snapshot(world),"hashes":hashes,"frame":frame.snapshot(),"plan":budget.duplicate()};source.plan.erase("requested")
	source["signature"]=Mask.digest(JSON.stringify(source,"",true,true).to_utf8_buffer())
	if resuming:
		var prior=JSON.parse_string(FileAccess.get_file_as_string(output.path_join("source.json")))
		if not prior is Dictionary or prior.get("signature")!=source.signature:printerr("Frozen source changed; completed candidate retained");world.free();quit(2);return
	else:
		DirAccess.make_dir_recursive_absolute(output)
		if not archive_sources(hashes) or not write_json(output.path_join("source.json"),source):world.free();quit(1);return
	var reports=[];var samples=0
	for index in limit:
		# Recheck files at batch boundaries; source state/buffers are also checked
		# before and after every inherited tile save and independent cold reload.
		if index%16==0 and not files_current(hashes):failures.append("Frozen source files changed");break
		var tile=await save_tile(world,frame,plan.tiles[index],source);reports.append(tile)
		print("TIBER_PILOT_TILE ",JSON.stringify(tile))
		if not tile.passed:failures.append(tile.get("reason","Tile validation failed"));break
		samples+=int(tile.samples)
		if not write_json(output.path_join("progress.json"),{"completed":reports.size(),"requested":limit,"totalRequired":plan.tiles.size(),"sourceSignature":source.signature,"lastTile":tile,"samples":samples,"elapsedUsec":Time.get_ticks_usec()-started,"eligibleForPublication":false}):failures.append("Progress checkpoint write failed");break
	var unchanged=snapshot(world)==source.state and files_current(hashes)
	var result={"passed":failures.is_empty() and unchanged,"failures":failures,"requested":limit,"completed":reports.filter(func(row):return row.passed).size(),"required":plan.tiles.size(),"sourceSignature":source.signature,"sourceUnchanged":unchanged,"fullPilotHeightTilesGenerated":failures.is_empty() and reports.size()==plan.tiles.size(),"samples":samples,"elapsedUsec":Time.get_ticks_usec()-started,"acceptedTerrainRevision":null,"seamsValidated":false,"eligibleForPublication":false,"scope":"Immutable shared-source pilot height tiles with independent per-tile cold reload. No combined load, seam/contact/water/feature/streaming/performance acceptance or campaign publication."}
	var result_path=output.path_join("result-%d-%d.json"%[limit,Time.get_ticks_usec()]);write_json(result_path,result)
	result["resultPath"]=result_path;print("TIBER_PILOT_RESULT ",JSON.stringify(result));world.free()
	for index in 10:await process_frame
	quit(0 if result.passed else 1)
