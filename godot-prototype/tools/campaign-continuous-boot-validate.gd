extends SceneTree
var checks=0
var failures=[]
var out=""
func _initialize():call_deferred("run")
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func run():
	out="res://evidence/terrain3d/continuous-boot/"+Time.get_datetime_string_from_system().replace(":","-")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.gui_disable_input=true
	var boot=load("res://campaign_continuous_boot.tscn").instantiate();root.add_child(boot)
	var controller;var world;var deadline=Time.get_ticks_msec()+240000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world!=null:controller=world.get_node_or_null("ContinuousCampaignTerrain")
		if controller!=null and (controller.presented or controller.base_presented):break
	check(controller!=null,"Actual boot creates continuous controller")
	if controller!=null:
		if "--require-native-start" in OS.get_cmdline_user_args():
			deadline=Time.get_ticks_msec()+120000
			while not controller.presented and Time.get_ticks_msec()<deadline:await process_frame
			check(controller.presented and controller.area_id=="south","Pellaro full boot reaches the correct detailed mainland landscape")
		check(controller.presented or controller.base_presented,"Actual startup cover releases into native/base landscape")
		check(world.detail_loading==null or not world.detail_loading.covering,"Original startup loading flow completes")
		check(world.campaign_ui!=null and world.settlements.building_system.model!=null,"Original UI/building model survives full boot")
		if "--map-mode-check" in OS.get_cmdline_user_args():
			var saved_distance=world.distance;var saved_goal=world.goal_distance
			check(not world.political_map.enabled,"Continuous launcher starts in terrain mode")
			world.distance=5200.;world.goal_distance=5200.;await process_frame;await process_frame
			check(controller.base_presented,"Default zoomed-out view retains continuous geography")
			world.campaign_ui.show_settings();await process_frame;await process_frame
			var mode=world.campaign_ui.modal_box.get_node_or_null("ContinuousMapMode")
			check(mode!=null,"One map-mode control is available in Settings")
			if mode!=null:
				check(mode.text=="Map view: Terrain","Settings reflects current terrain mode")
				mode.pressed.emit();check(world.political_map.enabled,"Settings enables original political view")
			world.campaign_ui.close_modal();await process_frame;await process_frame
			check(not controller.base_presented and controller.campaign_requires_original(),"Political view retains original renderer")
			world.campaign_ui.show_settings();await process_frame;await process_frame
			mode=world.campaign_ui.modal_box.get_node_or_null("ContinuousMapMode")
			if mode!=null:mode.pressed.emit()
			world.campaign_ui.close_modal();await process_frame;await process_frame
			check(not world.political_map.enabled and controller.base_presented,"Settings returns to continuous terrain")
			world.toggle_research(true);await process_frame;await process_frame
			check(controller.campaign_requires_original() and not controller.base_presented,"Original research-marker feature remains visible through fallback")
			world.toggle_research(false);world.set_water_animation(false);await process_frame;await process_frame
			check(controller.campaign_requires_original() and not controller.base_presented,"Original static-water control remains effective through fallback")
			world.set_water_animation(true)
			world.distance=saved_distance;world.goal_distance=saved_goal;await process_frame;await process_frame
		var controls=world.get_node_or_null("CampaignWindowControls");check(controls!=null,"One campaign window input owner attaches")
		if controls!=null:
			root.gui_disable_input=false
			var original_mode=root.mode;var event=InputEventKey.new();event.pressed=true;event.keycode=KEY_F11
			Input.parse_input_event(event);await process_frame;await process_frame
			check(root.mode==Window.MODE_FULLSCREEN,"F11 enters integrated fullscreen")
			event=InputEventKey.new();event.pressed=true;event.keycode=KEY_ESCAPE;Input.parse_input_event(event);await process_frame;await process_frame
			check(root.mode==original_mode,"Escape restores original window mode")
			root.gui_disable_input=true
		RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"full-boot.png")
		# Start cooperative terrain work and use the same controller shutdown that
		# OS close invokes. Do not terminate the test before its receipt is saved.
		controller.base_view.poll_worker()
		if controller.base_view.worker==null:controller.base_view.request_window(-4.,40.)
		check(controller.base_view.worker!=null and controller.base_view.worker.is_alive(),"Close witness has native terrain genuinely in flight")
		await controller.shutdown()
		check(controller.base_view==null and controller.view==null,"Integrated close drains both native workers and regional producers")
		await controller.drain_original_producers_for_close()
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"gpu":RenderingServer.get_video_adapter_name(),"mapModeChecks":"--map-mode-check" in OS.get_cmdline_user_args(),"nativeStartupRequired":"--require-native-start" in OS.get_cmdline_user_args(),"scope":"Actual boot/startup-cover and F11/Escape input; same cooperative close handler with pending base terrain. Optional Settings map-mode and original feature fallback checks. OS close signal delivery, minimization and in-process reopen remain separate checks."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("CONTINUOUS_BOOT_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
