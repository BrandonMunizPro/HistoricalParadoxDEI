extends SceneTree
## Bounded diagnostic importer. Never publishes or writes versioned terrain.
const Frame=preload("res://terrain_coordinate_frame.gd")
const SPACING=8.0
const PIXELS=256
const REGION_METRES=2048.0
var frame
var output=""
func _initialize():call_deferred("run")
func write_json(name,value):
	FileAccess.open(output.path_join(name),FileAccess.WRITE).store_string(JSON.stringify(value,"  "))
func run():
	var tool_started=Time.get_ticks_usec()
	var args=OS.get_cmdline_user_args()
	var project_root=ProjectSettings.globalize_path("res://").get_base_dir().get_base_dir()
	output=project_root.path_join(".runtime/terrain3d/tiber-candidate")
	var pilot_path=project_root.path_join("docs/terrain3d/01-tiber-pilot.manifest.json")
	var pilot=JSON.parse_string(FileAccess.get_file_as_string(pilot_path))
	if not pilot is Dictionary:push_error("Pilot planning input missing");quit(1);return
	frame=Frame.new(pilot.renderingFrame.originLonLat[0],pilot.renderingFrame.originLonLat[1])
	var bounds=pilot.geographicExtent.bounds;var low=Vector2(INF,INF);var high=Vector2(-INF,-INF)
	# Densify geographic edges to cover the projected rectangle conservatively.
	for i in 65:
		var t=float(i)/64.
		for geo in [Vector2(lerp(bounds.west,bounds.east,t),bounds.south),Vector2(lerp(bounds.west,bounds.east,t),bounds.north),Vector2(bounds.west,lerp(bounds.south,bounds.north,t)),Vector2(bounds.east,lerp(bounds.south,bounds.north,t))]:
			var point=frame.geo_to_local(geo.x,geo.y);low=low.min(Vector2(point.x,point.z));high=high.max(Vector2(point.x,point.z))
	var first=Vector2i(floori(low.x/REGION_METRES)-1,floori(low.y/REGION_METRES)-1)
	var last=Vector2i(floori(high.x/REGION_METRES)+1,floori(high.y/REGION_METRES)+1)
	var count=(last.x-first.x+1)*(last.y-first.y+1);var samples=count*PIXELS*PIXELS
	var budget={"status":"candidate_budget_only","spacingMetres":SPACING,"regionPixels":PIXELS,"regionFirst":[first.x,first.y],"regionLast":[last.x,last.y],"regionCount":count,"heightSamples":samples,"rawHeightBytes":samples*4,"rawHeightControlColorBytes":samples*12,"transientImageBytes":PIXELS*PIXELS*4,"extraCpuGpuAllowanceBytes":samples*24,"frame":frame.snapshot(),"guardPolicy":"one complete native region outside projected proposed work bounds","acceptedTerrainRevision":null,"eligibleForPublication":false}
	DirAccess.make_dir_recursive_absolute(output);write_json("budget.json",budget)
	print("TIBER_CANDIDATE_BUDGET ",JSON.stringify(budget))
	if "--budget" in args:quit(0);return
	if "--max-regions=1" not in args or DisplayServer.get_name()=="headless" or "--building-test-no-save" not in args:
		printerr("Only --budget or desktop GPU --max-regions=1 --building-test-no-save is supported; no import performed.");quit(2);return
	var region_dir=output.path_join("regions")
	if DirAccess.dir_exists_absolute(region_dir):
		printerr("Candidate region directory already exists; refusing to overwrite it.");quit(2);return
	var world=load("res://world.tscn").instantiate();root.add_child(world);world.capture_done=true
	var started=Time.get_ticks_msec()
	while world.detail_loading.covering and Time.get_ticks_msec()-started<90000:await process_frame
	if world.detail_loading.covering:world.free();push_error("Campaign startup timed out");quit(1);return
	world.select_site("roma");world.focus=world.goal_focus;world.distance=1.5;world.goal_distance=1.5;world.queue_tiles()
	started=Time.get_ticks_msec();var stable=0
	while Time.get_ticks_msec()-started<90000:
		await process_frame;stable=stable+1 if world.is_settled() else 0
		if stable>=6:break
	world.set_process(false)
	if stable<6:world.free();push_error("Roma source did not settle");quit(1);return
	# Roma is the chosen frame origin, hence native region (0,0). Source
	# coverage is checked at every sample, not inferred from finite fallback.
	var tile=Vector2i.ZERO;var image=Image.create(PIXELS,PIXELS,false,Image.FORMAT_RF)
	var authority_before=world.terrain_surface_authority.snapshot();var bindings={pilot_path:FileAccess.get_sha256(pilot_path)}
	for file in DirAccess.get_files_at("res://"):
		if file.ends_with(".gd"):bindings["res://"+file]=FileAccess.get_sha256("res://"+file)
	bindings["res://tools/terrain3d-import-tiber-candidate.gd"]=FileAccess.get_sha256("res://tools/terrain3d-import-tiber-candidate.gd")
	bindings["res://data/regional/manifest.json"]=FileAccess.get_sha256("res://data/regional/manifest.json")
	bindings["res://"+world.regional_manifest.heights]=FileAccess.get_sha256("res://"+world.regional_manifest.heights)
	var descriptors={};var source_reveals={}
	for id in world.resident:
		var descriptor=world.resident[id].descriptor;descriptors[id]=descriptor
		source_reveals[id]=world.resident[id].get("reveal",0.)
		bindings["res://"+descriptor.heights]=FileAccess.get_sha256("res://"+descriptor.heights)
	var used={};var low_height=INF;var high_height=-INF;var failure=""
	var memory_before=OS.get_static_memory_usage();var sampling_start=Time.get_ticks_usec()
	for z in PIXELS:
		for x in PIXELS:
			var point=Vector3(x*SPACING,0,z*SPACING);var geo=frame.local_to_geo(point)
			var best=null;var area=INF
			for entry in world.resident.values():
				var descriptor=entry.descriptor;var b=descriptor.bounds;var size=(b.east-b.west)*(b.north-b.south)
				if descriptor.kind=="regional" and world.contains(b,geo.lon,geo.lat) and size<area:best=entry;area=size
			if best==null or best.heights.size()!=int(best.descriptor.width)*int(best.descriptor.height):failure="Missing fine-source descriptor or invalid source buffer";break
			var b=best.descriptor.bounds
			var sx=clampi(floori((geo.lon-b.west)/(b.east-b.west)*(best.descriptor.width-1)),0,best.descriptor.width-2)
			var sy=clampi(floori((b.north-geo.lat)/(b.north-b.south)*(best.descriptor.height-1)),0,best.descriptor.height-2)
			for offset in [0,1,best.descriptor.width,best.descriptor.width+1]:
				if not is_finite(best.heights[sy*best.descriptor.width+sx+offset]):failure="Nonfinite underlying fine-source height"
			if failure!="":break
			var height=world.terrain_surface_authority.sample_surface(geo.lon,geo.lat)
			if height.status!="ready":failure="Shared legacy source unavailable";break
			used[best.descriptor.id]=true;low_height=minf(low_height,height.elevation_metres);high_height=maxf(high_height,height.elevation_metres)
			image.set_pixel(x,z,Color(height.elevation_metres,0,0))
		if failure!="":break
		if z%8==0:await process_frame
	var sample_usec=Time.get_ticks_usec()-sampling_start
	if failure!="":world.free();push_error(failure);quit(1);return
	DirAccess.make_dir_recursive_absolute(region_dir)
	var terrain=Terrain3D.new();terrain.region_size=PIXELS;terrain.vertex_spacing=SPACING;terrain.data_directory=region_dir;terrain.collision_mode=0;root.add_child(terrain)
	var import_started=Time.get_ticks_usec()
	terrain.data.import_images([image,null,null],Vector3.ZERO);terrain.data.save_directory(region_dir)
	var import_usec=Time.get_ticks_usec()-import_started
	var files=DirAccess.get_files_at(region_dir);var region_hashes={};var disk_bytes=0
	for file in files:
		if file.ends_with(".res"):
			region_hashes[file]=FileAccess.get_sha256(region_dir.path_join(file));var handle=FileAccess.open(region_dir.path_join(file),FileAccess.READ);disk_bytes+=handle.get_length()
	terrain.free();await process_frame
	# Cold load in a new native owner; never reload active imported data in place.
	var cold=Terrain3D.new();cold.region_size=PIXELS;cold.vertex_spacing=SPACING;cold.data_directory=region_dir;cold.collision_mode=0;root.add_child(cold)
	var max_error=0.;var comparisons=0
	for z in range(0,PIXELS,16):
		for x in range(0,PIXELS,16):
			var point=Vector3(x*SPACING,0,z*SPACING);var measured=cold.data.get_height(point)
			if not is_finite(measured):failure="Cold-loaded native sample unavailable";break
			max_error=maxf(max_error,abs(measured-image.get_pixel(x,z).r));comparisons+=1
	if max_error>.001:failure="Cold-loaded terrain differs from captured source"
	if cold.data.get_regions_active().size()!=1 or region_hashes.size()!=1:failure="Bounded import must save and cold-load exactly one native region"
	if world.terrain_surface_authority.snapshot()!=authority_before:failure="Campaign authority changed during sampling"
	if world.resident.keys()!=descriptors.keys():failure="Source residency changed during sampling"
	for id in source_reveals:
		if not world.resident.has(id) or world.resident[id].get("reveal",0.)!=source_reveals[id]:failure="Source reveal state changed during sampling"
	var report={"status":"bounded_candidate_only","failure":failure,"passed":failure=="","region":[tile.x,tile.y],"regionCount":cold.data.get_regions_active().size(),"spacingMetres":SPACING,"samples":PIXELS*PIXELS,"sampleUsec":sample_usec,"fullSamplingExtrapolationSeconds":sample_usec*.000001*count,"memoryBeforeBytes":memory_before,"memoryAfterBytes":OS.get_static_memory_usage(),"memoryPeakBytes":OS.get_static_memory_peak_usage(),"diskBytes":disk_bytes,"sourceIds":used.keys(),"sourceDescriptors":descriptors,"sourceHashes":bindings,"regionHashes":region_hashes,"frame":frame.snapshot(),"sourceAuthority":authority_before,"coldComparisonCount":comparisons,"coldMaxHeightErrorMetres":max_error,"minimumMetres":low_height,"maximumMetres":high_height,"acceptedTerrainRevision":null,"landClassification":"unknown","fullExtentCovered":false,"seamsValidated":false,"eligibleForPublication":false,"scope":"One Roma-anchor native region sampled from settled shared derived legacy authority. No full-pilot coverage, contact parity, land/water or seam acceptance, live publication or user-save writes."}
	report["importAndSaveUsec"]=import_usec;report["totalWallUsec"]=Time.get_ticks_usec()-tool_started
	report["memoryAccounting"]="Godot tracked static CPU bytes only; GPU memory unmeasured"
	write_json("candidate-descriptor.json",report);print("TIBER_CANDIDATE_IMPORTED ",JSON.stringify(report))
	cold.free();world.queue_free()
	for i in 10:await process_frame
	quit(0 if failure=="" else 1)
