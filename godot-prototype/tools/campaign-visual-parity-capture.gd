extends "res://tools/campaign-native-owner-validate.gd"
## Diagnostic only: matching original and native camera captures, never a parity assertion.
const REVIEW="res://data/terrain3d/review/coverage-2026-12-21-22-v1.json"
const OUTPUT="res://evidence/terrain3d/visual-parity-2026-12-22/matched-v2/"
func camera_record(world):
	var p=world.camera.position
	return {"position":[p.x,p.y,p.z],"pitch":world.view_pitch,"yaw":world.view_yaw,"distance":world.distance,"fov":world.camera.fov,"near":world.camera.near,"far":world.camera.far}
func run():
	var native="--native-comparison" in OS.get_cmdline_user_args()
	var mode="native" if native else "original"
	out=OUTPUT+mode+"/"
	if DirAccess.dir_exists_absolute(out) and not DirAccess.get_files_at(out).is_empty():push_error("Keep existing captures; choose a new evidence revision");quit(1);return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var catalog=JSON.parse_string(FileAccess.get_file_as_string(REVIEW))
	var records=[{"id":"etna","pose":[15.11,37.7,22.,8.,90.]}]
	records.append_array(catalog.records)
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	world.startup_preparation_requested=false
	root.size=Vector2i(1600,900);root.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT;root.content_scale_size=Vector2i(1600,900);root.gui_disable_input=true
	if not native:
		# Match the actual reference launcher's persistent visual sources, rather
		# than just waiting for the local tile/scenery queues.
		preload("res://campaign_terrain_review.gd").apply(world,records[0])
		await world.coastal_focus.catalog.preload_all(self)
		await world.coastal_focus.prepare_baseline(self)
		if not world.coastal_focus.baseline_ready:push_error("Original worldwide coast baseline missing");quit(1);return
		if world.settlements.visual_pipeline.active:await world.settlements.visual_pipeline.prepare_baselines(self)
		await world.settlements.building_system.prepare(self)
	var controller
	var evidence=[]
	for record in records:
		world.comparison_camera={}
		preload("res://campaign_terrain_review.gd").apply(world,record)
		if native:
			var reference=JSON.parse_string(FileAccess.get_file_as_string(OUTPUT+"original/"+record.id+".json"))
			if reference==null:push_error("Missing reference: "+record.id);quit(1);return
			world.comparison_camera=reference.camera
			world.camera.fov=reference.camera.fov
			if controller==null:
				controller=load("res://campaign_native_owner.gd").new();root.add_child(controller);controller.configure(world)
		var began=Time.get_ticks_msec();var deadline=began+180000;var stable=0;var settled=false
		while Time.get_ticks_msec()<deadline:
			await process_frame
			var ready=world.is_settled()
			if native:ready=controller.presented and not controller.busy and controller.view.detail_world.visible_detail_ready() and (record.id=="etna" or controller.area_id==record.get("expectedArea",record.get("area","")))
			stable=stable+1 if ready else 0
			if stable>=30 and Time.get_ticks_msec()-began>=3000:settled=true;break
		RenderingServer.force_draw()
		root.get_texture().get_image().save_png(out+record.id+".png")
		var item={"id":record.id,"mode":mode,"settled":settled,"coastBaselineReady":world.coastal_focus.baseline_ready,"waitMs":Time.get_ticks_msec()-began,"pose":record.pose,"camera":camera_record(world),"viewport":[1600,900],"gpu":RenderingServer.get_video_adapter_name(),"sourceElevationMetres":world.elevation(record.pose[0],record.pose[1])*1000.,"image":out+record.id+".png"}
		if native:
			item["controller"]=controller.snapshot();item["nativeSurface"]=controller.sample_surface(record.pose[0],record.pose[1]);item["nativeCameraTransform"]=str(controller.native_camera.global_transform)
			var expected=controller.owner_frame.legacy_to_local(world.camera.global_position)
			item["cameraMatch"]={"positionErrorMetres":expected.distance_to(controller.native_camera.global_position),"basisError":(world.camera.global_basis.x-controller.native_camera.global_basis.x).length()+(world.camera.global_basis.y-controller.native_camera.global_basis.y).length()+(world.camera.global_basis.z-controller.native_camera.global_basis.z).length(),"fovError":absf(world.camera.fov-controller.native_camera.fov),"viewport":str(controller.viewport.size)}
		FileAccess.open(out+record.id+".json",FileAccess.WRITE).store_string(JSON.stringify(item,"  ",true,true));evidence.append(item)
		print("VISUAL_COMPARISON_CAPTURE ",record.id," ",mode," settled=",settled," waitMs=",item.waitMs)
	FileAccess.open(out+"captures.json",FileAccess.WRITE).store_string(JSON.stringify({"mode":mode,"records":evidence,"scope":"Matched camera visual evidence; readiness and source consistency do not assert visual parity."},"  ",true,true))
	if native:await controller.shutdown();await controller.drain_original_producers_for_close()
	else:
		world.set_process(false)
		if world.ocean_renderer!=null:world.ocean_renderer.set_process(false)
		while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or (world.settlements.visual_pipeline!=null and (world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing)):await process_frame
		await process_frame;await process_frame
	quit()
