extends "res://tools/campaign-native-owner-validate.gd"
## Same original world/camera/actors; isolate native draw and render bridge cost.
var render_drained=false
func render_fence():call_deferred("mark_render_drained")
func mark_render_drained():render_drained=true
func _initialize():call_deferred("run")
func measure(world,plugin,label):
	for i in 24:await process_frame
	var rows=[];var viewport=world.get_viewport().get_viewport_rid();var previous=Time.get_ticks_usec()
	for i in 48:
		await process_frame;await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec();var row={"frameMs":(now-previous)*.001,"processMs":Performance.get_monitor(Performance.TIME_PROCESS)*1000.,"cpuStages":world.previous_cpu_stages.duplicate(true),"drawCalls":world.get_viewport().get_render_info(Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME,Viewport.RENDER_INFO_TYPE_VISIBLE)};previous=now
		for kind in ["cpu","gpu"]:
			var method="viewport_get_measured_render_time_"+kind
			if RenderingServer.has_method(method):row[kind+"RenderMs"]=RenderingServer.call(method,viewport)
		if plugin.render_space!=null:row.bridgeMs=plugin.render_space.recent_ms[-1] if not plugin.render_space.recent_ms.is_empty() else 0.;row.bridgeStages=plugin.render_space.timings.duplicate(true)
		rows.append(row)
	var frames=[]
	for row in rows:frames.append(row.frameMs)
	frames.sort();var result={"id":label,"medianFrameMs":frames[frames.size()/2],"rows":rows,"cameraKm":world.camera.global_transform,"distanceKm":world.distance,"fineVisible":plugin.fine.visible,"coarseVisible":plugin.coarse.visible,"romaEnabled":plugin.roma.enabled,"bridgePresent":plugin.render_space!=null}
	await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(out+label+".png");print("POC_ROMA_PERFORMANCE ",label," median_ms=",result.medianFrameMs);return result
func run():
	out="res://evidence/terrain3d/poc-italy-roma-performance/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-italy-roma-performance.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot);var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Performance diagnostic loads the actual original campaign")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	deadline=Time.get_ticks_msec()+600000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	preload("res://campaign_terrain_review.gd").apply(world,{"id":"roma-performance","pose":[12.491258,41.889977,1.5,48.,70.]});var stable=0;deadline=Time.get_ticks_msec()+600000;var progress=Time.get_ticks_msec()+30000
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if world.is_settled() else 0
		if stable>=20:break
		if Time.get_ticks_msec()>progress:print("POC_ROMA_PERFORMANCE_WAIT scenery=",world.scenery.is_ready()," settlements=",world.settlements.is_ready());progress=Time.get_ticks_msec()+30000
	check(stable>=20,"Original producers settle before profiling")
	var camera=world.camera.get_instance_id();var state=world.settlements.building_system.model.encode();var viewport=world.get_viewport().get_viewport_rid()
	if RenderingServer.has_method("viewport_set_measure_render_time"):RenderingServer.call("viewport_set_measure_render_time",viewport,true)
	var records=[];records.append(await measure(world,plugin,"native-roma"))
	# Temporarily yield only Roma clipping/draw. Same original actors, material,
	# camera and adapter stay; this is a diagnostic, not an approved cutover.
	plugin.set_process(false);plugin.roma.enabled=false;plugin.coarse.visible=false;plugin.fine.visible=false;plugin.ownership_bindings.clear()
	records.append(await measure(world,plugin,"source-with-bridge"))
	check(not plugin.fine.visible and not plugin.coarse.visible and plugin.render_space!=null,"Source/bridge comparison actually hides native owners while retaining the adapter")
	# Restore the actual original source renderer in this disposable test world.
	# Native nodes must be hidden when the camera returns to kilometre rendering.
	await plugin.shutdown();plugin.coarse.visible=false;plugin.fine.visible=false
	records.append(await measure(world,plugin,"source-without-bridge"))
	check(not plugin.fine.visible and not plugin.coarse.visible and plugin.render_space==null,"Source baseline actually restores the original renderer without native owners")
	check(world.camera.get_instance_id()==camera and world.camera.current and absf(world.distance-1.5)<.0001,"Profiling retains the same original close camera")
	check(world.settlements.building_system.model.encode()==state,"Profiling leaves original development state unchanged")
	check(plugin.errors.is_empty(),"No native protocol errors during profiling")
	for file in hashes:check(FileAccess.get_sha256(file)==hashes[file],"Performance diagnostic source unchanged: "+file)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"records":records,"scope":"Performance diagnostic in one actual original campaign world at the same close Roma camera. Native, original Roma source with bridge, then restored source without bridge. Temporary native yield/shutdown only in disposable isolated-save test. Timings do not establish visual/feature/FPS acceptance, all zooms, whole Italy or approval."}
	world.set_process(false);world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	boot.free();await process_frame;await process_frame;RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
