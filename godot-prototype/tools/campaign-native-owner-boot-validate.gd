extends SceneTree
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func key(code):
	var event=InputEventKey.new();event.keycode=code;event.pressed=true;Input.parse_input_event(event)
	await process_frame;await process_frame
	event=InputEventKey.new();event.keycode=code;event.pressed=false;Input.parse_input_event(event)
	await process_frame
func run():
	var out="res://evidence/terrain3d/native-owner-boot/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1280,800);root.gui_disable_input=true
	var boot=load("res://campaign_continuous_boot.tscn").instantiate();root.add_child(boot)
	var world;var controller;var deadline=Time.get_ticks_msec()+240000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld");controller=boot.get_node_or_null("ContinuousCampaignTerrain")
		if world!=null:world.automation_input_locked=true;world.settlements.building_system.autosave=false
		if controller!=null and controller.presented and world.detail_loading!=null and world.detail_loading.startup_complete:break
	check(controller!=null,"Actual launcher creates native visual owner")
	if controller!=null:
		check(controller.presented and controller.area_id=="south","Native Pellaro landscape is presented at actual startup")
		check(world.detail_loading!=null and world.detail_loading.startup_complete and not world.detail_loading.covering,"Startup cover releases using native landscape readiness")
		check(not world.startup_preparation_requested,"Reference renderer does not run its old landscape preparation")
		check(controller.get_parent()==boot and world.get_parent()==boot,"Native owner and reference state are independent siblings")
		check(not world.visible and not world.camera.current and root.get_camera_3d()==null,"Original map has no active rendering camera")
		check(controller.viewport.get_camera_3d()==controller.native_camera,"Native camera owns the visible map viewport")
		check(world.campaign_ui.root.is_visible_in_tree(),"Original campaign UI remains visible")
		var camera_id=controller.native_camera.get_instance_id();var model_id=world.settlements.building_system.model.get_instance_id();var window_mode=root.mode
		RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"native-startup.png")
		root.gui_disable_input=false
		await key(KEY_F11);check(root.mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN],"F11 enters fullscreen")
		await key(KEY_ESCAPE);check(root.mode==window_mode,"Escape restores window mode")
		root.gui_disable_input=true
		world.campaign_ui.show_menu();await process_frame;await process_frame
		check(controller.presented and not world.visible and not world.camera.current,"Actual menu retains native ground")
		world.campaign_ui.close_modal();await process_frame;await process_frame
		check(controller.native_camera.get_instance_id()==camera_id and world.settlements.building_system.model.get_instance_id()==model_id,"Window/menu actions preserve camera and building model identity")
		check(world.terrain_surface_authority.regions.is_empty(),"No uncertified gameplay terrain cutover")
		var report=controller.snapshot();var loading=world.detail_loading.metrics.duplicate(true)
		await controller.shutdown();await controller.drain_original_producers_for_close()
		check(not is_instance_valid(controller.view) and not world.camera.current and not world.visible,"Close drains native work without restoring original terrain")
		var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"details":{"controller":report,"loading":loading,"scope":"Actual continuous launcher, native readiness/startup, original UI/state, F11/Escape/menu and close; no gameplay/contact or all-region fine seam certificate."}}
		FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_BOOT_VALIDATION ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
	else:
		FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify({"passed":false,"checks":checks,"failures":failures}));quit(1)
