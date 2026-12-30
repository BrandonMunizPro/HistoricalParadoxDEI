extends SceneTree
var checks=0
var failures=[]
var out=""
var viewport_topology=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func wait_area(controller,area):
	var deadline=Time.get_ticks_msec()+120000
	while Time.get_ticks_msec()<deadline:
		await process_frame
		if not controller.busy and controller.presented and controller.area_id==area:return true
	return false
func pose(world,pitch,yaw):
	var geo=Vector2(15.644,38.024)
	world.focus=geo;world.goal_focus=geo;world.distance=2.;world.goal_distance=2.
	world.pitch=pitch;world.view_pitch=pitch;world.yaw=yaw;world.view_yaw=yaw
	world.target=world.project(geo.x,geo.y);world.target.y=world.elevation(geo.x,geo.y)
	world.camera.position=world.target+Vector3(0,sin(deg_to_rad(pitch)),cos(deg_to_rad(pitch))).rotated(Vector3.UP,deg_to_rad(yaw))*2.
	world.camera.near=.05;world.camera.far=500.;world.camera.look_at(world.target)
func run():
	var baseline="--baseline" in OS.get_cmdline_user_args()
	out="res://evidence/terrain3d/native-visual-owner/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1280,800);root.gui_disable_input=true
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	pose(world,48.,70.)
	var controller=load("res://campaign_continuous_terrain.gd" if baseline else "res://campaign_native_owner.gd").new();root.add_child(controller);controller.configure(world)
	var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame
		if controller.presented and controller.area_id=="south" and controller.view.detail_world.visible_detail_ready():break
	check(controller.presented and controller.area_id=="south","Initial native South view ready")
	if not controller.presented:await controller.shutdown();await controller.drain_original_producers_for_close();finish({"baseline":baseline,"initializationFailed":true});return
	var native_id=controller.view.camera.get_instance_id();var world_id=controller.viewport.find_world_3d().get_instance_id();var model_id=world.settlements.building_system.model.get_instance_id()
	var witnesses=[];var base_frames=0;var original_frames=0
	for pitch in [8.,15.,25.,48.,70.,89.]:
		for yaw in [0.,90.,180.,270.]:
			pose(world,pitch,yaw)
			for settle in 4:await process_frame
			if controller.base_presented:base_frames+=1
			if not controller.presented and not controller.base_presented:original_frames+=1
			witnesses.append({"pitch":pitch,"yaw":yaw,"native":controller.presented,"base":controller.base_presented,"legacyVisible":world.visible,"referenceCameraCurrent":world.camera.current})
			if not baseline:
				check(controller.presented and controller.area_id=="south","Orbit/pitch retains regional native ground "+str([pitch,yaw]))
				check(not world.visible and not world.camera.current,"Reference terrain cannot draw "+str([pitch,yaw]))
				check(controller.view.camera.get_instance_id()==native_id and controller.viewport.find_world_3d().get_instance_id()==world_id,"One persistent native camera/world "+str([pitch,yaw]))
				check(controller.private_authority==controller.view.detail_world.terrain_surface_authority,"Details share visual terrain authority")
			if yaw==0. and pitch in [8.,25.,48.,89.]:RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"pitch-"+str(int(pitch))+".png")
	if baseline:check(base_frames>0,"Baseline reproduces angle-driven terrain/base switching")
	else:
		check(base_frames==0 and original_frames==0,"No camera-angle renderer switches")
		for child in controller.find_children("*","SubViewport",true,false):viewport_topology.append({"path":str(child.get_path()),"camera":child.get_camera_3d().name if child.get_camera_3d()!=null else "none"})
		var direct=0
		for child in controller.get_children():
			if child is SubViewport:direct+=1
		check(direct==1 and controller.base_viewport==controller.viewport,"Exactly one native map rendering viewport: "+str(viewport_topology))
		world.campaign_ui.show_menu();await process_frame;await process_frame
		check(controller.presented and not world.visible and not world.camera.current,"Menu does not restore old terrain")
		world.campaign_ui.close_modal();await process_frame;await process_frame
		check(world.settlements.building_system.model.get_instance_id()==model_id,"Original model identity retained")
		check(root.get_camera_3d()==null,"Main viewport has no legacy rendering camera")
		world.toggle_research(true);await process_frame;await process_frame
		check(controller.features.research.size()==world.research_root.get_child_count() and controller.features.research.size()>0,"Native research references match source eligibility without promotion")
		check(controller.presented and not world.visible and not world.camera.current,"Research stays in native renderer")
		world.toggle_research(false);world.water_animation_enabled=false;await process_frame
		var clock=controller.features.water_time
		await process_frame;await process_frame
		check(controller.features.water_time==clock and controller.presented,"Static water freezes native water without a renderer switch")
		world.water_animation_enabled=true;await process_frame;await process_frame
		check(controller.features.water_time>clock,"Native animated water resumes")
		world.distance=600.;world.goal_distance=600.;world.political_map.enabled=true
		var mode_deadline=Time.get_ticks_msec()+120000
		while controller.busy or controller.presented or not controller.base_presented:
			await process_frame
			if Time.get_ticks_msec()>mode_deadline:break
		for settle in 4:await process_frame
		check(controller.base_presented and not world.visible and not world.camera.current,"Political strategic map remains native")
		check(world.political_map.blend>0. and "political_land_color" in controller.base_view.terrain.material.shader_override.code,"Native ground binds existing political cartography")
		check(controller.native_camera.get_instance_id()==native_id and controller.viewport.find_world_3d().get_instance_id()==world_id,"Strategic/native transitions retain one camera/world")
		RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"native-political.png")
		world.political_map.enabled=false
		for entry in [["sicily",15.305,37.854],["central",13.7,42.5],["south",15.644,38.024]]:
			pose(world,48.,70.);world.focus=Vector2(entry[1],entry[2]);world.goal_focus=world.focus
			check(await wait_area(controller,entry[0]),"Native regional travel ready: "+entry[0])
			check(controller.native_camera.get_instance_id()==native_id and controller.viewport.find_world_3d().get_instance_id()==world_id,"Regional travel preserves native camera/world: "+entry[0])
			check(not world.visible and not world.camera.current and controller.get_parent()!=world,"Native owner is independent of reference renderer: "+entry[0])
			RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"region-"+entry[0]+".png")
	var report={"baseline":baseline,"witnesses":witnesses,"viewportTopology":viewport_topology,"angleBaseSwitches":base_frames,"angleOriginalSwitches":original_frames,"gpu":RenderingServer.get_video_adapter_name(),"controller":controller.snapshot(),"scope":"Actual campaign pitch/yaw/visible ownership, native mode bindings and core travel. Not full gameplay or all-region fine seams/contact certification."}
	await controller.shutdown();await controller.drain_original_producers_for_close();finish(report)
func finish(report):
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"details":report};FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_OWNER_VALIDATION ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
