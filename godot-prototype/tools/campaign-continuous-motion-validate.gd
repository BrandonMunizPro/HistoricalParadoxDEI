extends SceneTree
var checks=0
var failures=[]
var out=""
var baseline=false
func _initialize():call_deferred("run")
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func pose(world,geo,range_km=2.):
	world.focus=geo;world.goal_focus=geo;world.distance=range_km;world.goal_distance=range_km
	world.view_pitch=48.;world.view_yaw=70.;world.pitch=48.;world.yaw=70.
	world.target=world.project(geo.x,geo.y);world.target.y=world.elevation(geo.x,geo.y)
	world.camera.position=world.target+Vector3(0,sin(deg_to_rad(48.)),cos(deg_to_rad(48.))).rotated(Vector3.UP,deg_to_rad(70.))*range_km
	world.camera.near=.003;world.camera.far=500.;world.camera.look_at(world.target)
func visible_plants(controller):
	if not is_instance_valid(controller.view):return 0
	var total=0
	for cell in controller.view.detail_world.scenery.local_roots.values():
		if cell.visible and cell.get_meta("ready",false):total+=int(cell.get_meta("plants",0))
	return total
func native_instances(controller):
	if not is_instance_valid(controller.view):return 0
	var trees=controller.view.detail_world.native_trees;var count=0
	for terrain in trees.terrains:
		if not is_instance_valid(terrain):continue
		for slot in trees.slots.values():
			if slot<terrain.assets.get_mesh_count():count+=terrain.assets.get_mesh_asset(slot).get_instance_count()
	return count
func aligned_instances(controller):
	var result={"visible":0,"partialVisible":0}
	for cell in controller.view.detail_world.scenery.local_roots.values():
		for node in cell.get_children():
			if node.get_meta("campaign_adapting",false) and node.visible:result.partialVisible+=1
			if cell.visible and node.visible and node.has_meta("native_sicily_adapted") and not node.get_meta("campaign_adapting",false):result.visible+=node.multimesh.instance_count
	return result
func run():
	baseline="--baseline" in OS.get_cmdline_user_args()
	out="res://evidence/terrain3d/continuous-motion/"+Time.get_datetime_string_from_system().replace(":","-")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1280,800);root.gui_disable_input=true
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false)
	world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	var original_visibility=world.visible;var original_prefetch=world.scenery.coarse_prefetch_km
	var model_id=world.settlements.building_system.model.get_instance_id();var camera_id=world.camera.get_instance_id()
	var controller_path="res://../.runtime/terrain3d/campaign-continuous-motion-baseline.gd" if baseline else "res://campaign_continuous_terrain.gd"
	var controller=load(controller_path).new();world.add_child(controller);controller.configure(world)
	RenderingServer.viewport_set_measure_render_time(controller.viewport.get_viewport_rid(),true)
	var start=Vector2(15.644,38.024);pose(world,start)
	var deadline=Time.get_ticks_msec()+150000
	while Time.get_ticks_msec()<deadline:
		await process_frame
		if controller.presented and controller.area_id=="south" and controller.view.detail_world.visible_detail_ready():break
	check(controller.presented and controller.area_id=="south","Initial detailed mainland view is ready")
	if not controller.presented:await controller.shutdown();finish({"scope":"Initialization failed"});return
	for warm in 12:await process_frame
	check(visible_plants(controller)>0,"Actual ready scenery contains vegetation")
	if baseline:check(native_instances(controller)>0,"Baseline native instancer has uploaded full source trees")
	else:check(controller.view.detail_world.native_trees.active_count<=96,"Campaign-distance native models respect the detail budget")
	var view_id=controller.view.get_instance_id();var plants_before=visible_plants(controller)
	RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"before.png")
	var intervals=[];var root_gpu=[];var native_gpu=[];var pending_frames=0;var barren_frames=0;var coverage_failures=0;var native_frames=0;var minimum_plants=plants_before
	var prior=Time.get_ticks_usec();var simulation_before=world.ready_frame;var cells_before=world.scenery.work_profile.cellsBuilt;var stages={}
	var minimum_aligned=aligned_instances(controller).visible;var partial_visible=0
	var destinations=[Vector2(15.654,38.047),Vector2(15.667,38.071),Vector2(15.675,38.089),start]
	for destination in destinations:
		var origin=world.focus
		for frame in 60:
			pose(world,origin.lerp(destination,float(frame+1)/60.));await process_frame
			var now=Time.get_ticks_usec();intervals.append((now-prior)/1000.);prior=now
			root_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
			native_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(controller.viewport.get_viewport_rid()))
			for key in world.previous_cpu_stages:
				if not stages.has(key):stages[key]=[]
				stages[key].append(world.previous_cpu_stages[key])
			if not controller.view.detail_world.visible_detail_ready():pending_frames+=1
			if not controller.camera_coverage_ready():coverage_failures+=1
			elif controller.base_presented:barren_frames+=1
			if controller.presented:native_frames+=1
			minimum_plants=mini(minimum_plants,visible_plants(controller))
			var aligned=aligned_instances(controller);minimum_aligned=mini(minimum_aligned,aligned.visible);partial_visible+=aligned.partialVisible
		RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"move-"+str(destinations.find(destination))+".png")
	check(pending_frames>0,"Movement genuinely queues new scenery/river work")
	check(coverage_failures==0,"Motion route stays inside actual parent coverage")
	if baseline:check(barren_frames>0,"Baseline reproduces vegetation disappearing behind bare base")
	else:
		check(barren_frames==0 and native_frames==240,"Detailed vegetation presentation remains visible throughout movement")
		check(not world.visible,"Original 3D world is suppressed under the native presentation")
		check(controller.view.is_visible_in_tree(),"Private native landscape remains visible across its viewport boundary")
		check(world.campaign_ui.root.is_visible_in_tree(),"Original campaign UI stays visible")
		check(world.scenery.coarse_prefetch_km==0.,"Hidden original scenery stops starting duplicate cell generation")
		check(world.scenery.work_profile.cellsBuilt-cells_before<=1,"At most the already-running original cell completes")
	check(minimum_plants>0,"Ready vegetation cells survive movement and revisit")
	check(world.ready_frame>simulation_before,"Original simulation/camera processing continues")
	check(world.camera.get_instance_id()==camera_id and world.settlements.building_system.model.get_instance_id()==model_id,"Camera and building model identities retained")
	check(controller.view.get_instance_id()==view_id,"Local motion does not reload regional terrain")
	if not baseline:
		pose(world,start,.5)
		for zoom_frame in 8:await process_frame
		check(native_instances(controller)>0,"Zooming close still uploads actual high-detail native trees")
		check(controller.view.detail_world.native_trees.active_count<=96,"Close native detail remains bounded without deleting source vegetation")
		check(controller.view.detail_world.native_trees.max_models_built_in_tick<=1,"New full tree models prepare at most one species per update while source proxies remain")
	world.campaign_ui.show_menu();await process_frame;await process_frame
	check(not controller.presented and world.visible==original_visibility,"Menu restores original rendering")
	check(world.scenery.coarse_prefetch_km==original_prefetch,"Menu restores original scenery scheduling")
	world.campaign_ui.close_modal();await process_frame;await process_frame
	check(controller.presented,"Closing menu restores detailed presentation")
	var cpu={}
	for key in stages:cpu[key]=stats(stages[key])
	var tree_geometry=[]
	for species in controller.view.detail_world.native_trees.assets:
		var asset=controller.view.detail_world.native_trees.assets[species];var mesh=asset.get_mesh(0);var triangles=0
		for surface in mesh.get_surface_count():triangles+=mesh.surface_get_array_index_len(surface)/3
		tree_geometry.append({"species":species,"trianglesPerTree":triangles,"instances":asset.get_instance_count()})
	var report={"baseline":baseline,"gpu":RenderingServer.get_video_adapter_name(),"motionFrames":240,"pendingFrames":pending_frames,"bareBaseFrames":barren_frames,"nativeFrames":native_frames,"coverageFailures":coverage_failures,"minimumReadyPlants":minimum_plants,"originalCellsBuilt":world.scenery.work_profile.cellsBuilt-cells_before,"frameMs":stats(intervals),"rootGpuMs":stats(root_gpu),"nativeGpuMs":stats(native_gpu),"originalCpuStagesMs":cpu,"nativeTrees":tree_geometry,"nativePrimitives":controller.viewport.get_render_info(Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME,Viewport.RENDER_INFO_TYPE_VISIBLE),"scope":"Actual live campaign motion within one regional terrain, real cells/native uploaded trees, viewport presentation and original fallback. Short desktop timings are measurements, not a whole-map streaming budget certificate."}
	if controller.view.has_method("get_load_profile"):report["loadProfile"]=controller.view.get_load_profile()
	if controller.view.detail_world.scenery.has_method("prepare_campaign_close"):
		report["sceneryAdaptation"]=controller.view.detail_world.scenery.profile.duplicate(true)
		report["minimumVisibleAlignedInstances"]=minimum_aligned;report["partialVisibleViolations"]=partial_visible
		check(minimum_aligned>0 and partial_visible==0,"Actual aligned GPU instances remain visible throughout motion; no partial batch is exposed")
		check(report.sceneryAdaptation.maxSamplesPerTick<=128 and report.sceneryAdaptation.completedNodes>0,"Live original scenery uses bounded native alignment and publishes complete nodes")
		check(report.sceneryAdaptation.sourceSnapshots>0 and report.sceneryAdaptation.rendererReads==0,"Actual producer CPU uploads supply native alignment without renderer readback")
	await controller.shutdown()
	check(world.visible==original_visibility and world.scenery.coarse_prefetch_km==original_prefetch,"Shutdown restores original renderer and scheduler")
	if controller.has_method("drain_original_producers_for_close"):await controller.drain_original_producers_for_close()
	finish(report)
func stats(values):
	values.sort();var sum=0.
	for value in values:sum+=value
	return {"mean":sum/values.size(),"p95":values[int((values.size()-1)*.95)],"max":values[-1]}
func finish(extra):
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"details":extra}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("CONTINUOUS_MOTION_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
