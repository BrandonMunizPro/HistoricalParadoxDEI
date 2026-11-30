extends SceneTree
## Read-only comparison of actual campaign anchors with the saved Roma fixture.
const Authority=preload("res://terrain_surface_authority.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Native=preload("res://terrain3d_surface_provider.gd")
var failures=[]
func _initialize():call_deferred("run")
func run():
	if DisplayServer.get_name()=="headless" or "--building-test-no-save" not in OS.get_cmdline_user_args():
		printerr("Native contact census requires desktop GPU and --building-test-no-save; evidence unchanged.");quit(2);return
	var pilot_path=ProjectSettings.globalize_path("res://").path_join("../docs/terrain3d/01-tiber-pilot.manifest.json").simplify_path()
	var pilot=JSON.parse_string(FileAccess.get_file_as_string(pilot_path))
	var native_manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/roma/manifest.json"))
	if not pilot is Dictionary or not native_manifest is Dictionary:push_error("Missing census inputs");quit(1);return
	var world=load("res://world.tscn").instantiate();root.add_child(world);world.capture_done=true
	var started=Time.get_ticks_msec()
	while world.detail_loading.covering and Time.get_ticks_msec()-started<90000:await process_frame
	if world.detail_loading.covering:world.free();push_error("Census startup timed out");quit(1);return
	world.select_site("roma");world.focus=world.goal_focus;world.distance=1.5;world.goal_distance=1.5;world.queue_tiles()
	started=Time.get_ticks_msec();var stable=0
	while Time.get_ticks_msec()-started<90000:
		await process_frame
		stable=stable+1 if world.is_settled() else 0
		if stable>=6:break
	world.set_process(false)
	var live_before=world.terrain_surface_authority.snapshot().duplicate(true)
	var view=load("res://terrain3d_roma.tscn").instantiate();root.add_child(view);view.set_process(false)
	var frame=Frame.new(native_manifest.originLonLat[0],native_manifest.originLonLat[1])
	var service=Authority.new(frame)
	# No land callback: unknown classification is retained instead of claiming
	# that every covered ground point is buildable land.
	var native=Native.new(view.terrain,frame)
	service.register_provider("private-roma-saved-fixture",native,true)
	var requested={}
	for key in ["approvedIds","focusIds","presentationIds"]:
		for id in pilot.settlements.get(key,[]):requested[id]=true
	var bounds=pilot.geographicExtent.bounds
	var runtime={}
	for site in world.sites:
		runtime[site.id]=site
		if Authority.contains(bounds,site.lon,site.lat):requested[site.id]=true
	var rows=[];var counts={"ready":0,"out_of_coverage":0,"unavailable":0,"missing_runtime_anchor":0}
	var ids=requested.keys();ids.sort()
	for id in ids:
		if not runtime.has(id):
			rows.append({"id":id,"status":"missing_runtime_anchor"});counts.missing_runtime_anchor+=1;continue
		var site=runtime[id];var sampled=service.sample_surface(site.lon,site.lat,true)
		var legacy=world.elevation(site.lon,site.lat)*1000.
		var row={"id":site.id,"locationId":site.locationId,"key":site.key,"name":site.name,"lon":site.lon,"lat":site.lat,"focus":id in pilot.settlements.focusIds,"status":sampled.status,"native":sampled,"legacyHeightMetres":legacy if is_finite(legacy) else null,"heightDifferenceMetres":sampled.elevation_metres-legacy if sampled.status=="ready" and is_finite(legacy) else null}
		rows.append(row);counts[sampled.status]=counts.get(sampled.status,0)+1
	var bindings={"pilotPlanningInput":FileAccess.get_sha256(pilot_path)}
	for path in ["res://data/sites.json","res://world.gd","res://northern_italy_world.gd","res://terrain_surface_authority.gd","res://terrain_coordinate_frame.gd","res://terrain3d_surface_provider.gd","res://terrain3d_map_view.gd","res://terrain3d_roma.tscn","res://tools/terrain-native-contact-census.gd","res://data/terrain3d/roma/manifest.json","res://data/terrain3d/roma/height.exr"]:bindings[path]=FileAccess.get_sha256(path)
	var region_paths=DirAccess.get_files_at("res://data/terrain3d/roma/regions");region_paths.sort()
	var region_hashes={}
	for file in region_paths:
		if file.ends_with(".res"):region_hashes[file]=FileAccess.get_sha256("res://data/terrain3d/roma/regions/"+file)
	if stable<6:failures.append("Roma source did not settle")
	if not native.is_ready():failures.append("Saved native terrain unavailable")
	if region_hashes.is_empty():failures.append("No saved native region assets")
	if counts.missing_runtime_anchor>0:failures.append("Required IDs missing from runtime anchor census")
	var unchanged=live_before==world.terrain_surface_authority.snapshot()
	if not unchanged:failures.append("Live campaign terrain authority changed during diagnostic")
	var report={"auditCompleted":failures.is_empty(),"failures":failures,"scope":"Read-only actual campaign approved/focus/presentation anchor union and all runtime anchors inside proposed pilot bounds, compared with the saved local Roma Terrain3D fixture. Anchor samples only; not building/farm/vegetation contact parity, complete research census, publication eligibility or live cutover.","counts":counts,"anchors":rows,"bindings":bindings,"nativeBundle":{"regions":region_hashes,"sha256":JSON.stringify(region_hashes).sha256_text(),"acceptedTerrainRevision":null,"revisionStatus":"saved local fixture fingerprint only; no accepted campaign terrain revision","frame":frame.snapshot(),"regionCount":view.terrain.data.get_regions_active().size()},"liveAuthorityUnchanged":unchanged,"allRequiredAnchorsCovered":counts.out_of_coverage==0 and counts.unavailable==0 and counts.missing_runtime_anchor==0,"fullExtentCoverageValidated":false,"landClassificationValidated":false,"contactParity":false,"eligibleForPublication":false,"sourceViewSettled":stable>=6}
	report["sourceAuthorityBefore"]=live_before
	report["sourceAuthorityAfter"]=world.terrain_surface_authority.snapshot()
	report["nativeDiagnosticSceneAuthority"]=view.surface_authority.snapshot()
	report["engineVersion"]=Engine.get_version_info()
	FileAccess.open("res://evidence/terrain3d/native-contact-census.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("NATIVE_CONTACT_CENSUS ",JSON.stringify(report))
	view.free();world.queue_free()
	for index in 10:await process_frame
	quit(0 if failures.is_empty() else 1)
