extends "res://tools/campaign-native-owner-validate.gd"
func frames(count):
	for i in count:await process_frame
func measure(controller,distance_km):
	controller.features.water_lod.update(distance_km)
	await frames(20)
	var gpu=[];var elapsed=[];var last=Time.get_ticks_usec()
	for i in 60:
		await process_frame
		var now=Time.get_ticks_usec();elapsed.append((now-last)/1000.);last=now
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(controller.viewport.get_viewport_rid()))
	gpu.sort();elapsed.sort()
	return {"medianGpuMs":gpu[30],"medianFrameMs":elapsed[30],"water":controller.features.water_lod.snapshot()}
func run():
	out="res://evidence/terrain3d/water-lod/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1280,800);root.gui_disable_input=true
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	pose(world,48.,70.)
	var controller=load("res://campaign_native_owner.gd").new();root.add_child(controller);controller.configure(world)
	var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame
		if controller.presented and controller.area_id=="south" and controller.view.detail_world.visible_detail_ready():break
	check(controller.presented,"Actual native campaign initialized")
	if not controller.presented:await controller.shutdown();await controller.drain_original_producers_for_close();finish({"initializationFailed":true});return
	RenderingServer.viewport_set_measure_render_time(controller.viewport.get_viewport_rid(),true)
	var records=[]
	for distance in [2.,12.,80.,600.,2.]:
		pose(world,48.,70.);world.distance=distance;world.goal_distance=distance
		world.camera.position=world.target+Vector3(0,sin(deg_to_rad(48.)),cos(deg_to_rad(48.))).rotated(Vector3.UP,deg_to_rad(70.))*distance;world.camera.far=maxf(500.,distance*4.);world.camera.look_at(world.target)
		await frames(60)
		while controller.busy:await process_frame
		controller.set_process(false)
		var detailed=await measure(controller,0.)
		var automatic=await measure(controller,distance)
		check(controller.features.water_lod.distant==(distance>=10.),"Expected water quality at "+str(distance)+" km")
		check(not world.visible and not world.camera.current,"Native owner retained at "+str(distance)+" km")
		for entry in controller.features.water_lod.entries.values():
			var mat=entry.material.get_ref()
			if mat==null:continue
			check(mat.shader==entry.flat if distance>=10. else mat.shader==entry.detail,"Correct material shader")
			if distance>=10.:check(not "hint_screen_texture" in mat.shader.code and not "ocean_height(" in mat.shader.code and not "ALPHA" in mat.shader.code,"Distant shader skips refraction/waves/transparency")
		RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"water-"+str(int(distance))+"km.png")
		records.append({"distanceKm":distance,"detailed":detailed,"automatic":automatic})
		controller.set_process(true)
	controller.features.water_lod.update(10.);controller.features.water_lod.update(9.)
	check(controller.features.water_lod.distant,"Zoom hysteresis retains flat water at 9km")
	controller.features.water_lod.update(8.)
	check(not controller.features.water_lod.distant,"Close water restored at 8km")
	await controller.shutdown();await controller.drain_original_producers_for_close()
	finish({"gpu":RenderingServer.get_video_adapter_name(),"measurements":records,"scope":"Actual campaign A/B at fixed poses; GPU medians are viewport render time, frame medians include other ongoing campaign work."})
