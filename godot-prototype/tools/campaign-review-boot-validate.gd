extends "res://tools/campaign-native-owner-validate.gd"
func run():
	out="res://evidence/terrain3d/review-boot/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1280,800);root.gui_disable_input=true
	var boot=load("res://campaign_continuous_boot.tscn").instantiate();root.add_child(boot)
	var controller;var world;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame
		controller=boot.get_node_or_null("ContinuousCampaignTerrain");world=boot.get_node_or_null("CampaignWorld")
		if controller!=null and controller.presented and not controller.busy and controller.area_id=="kerch_pityus" and controller.view.detail_world.visible_detail_ready() and (world.detail_loading==null or not world.detail_loading.covering):break
	check(controller!=null and controller.presented and controller.area_id=="kerch_pityus","Existing production boot opens the named review area")
	var report={"initializationFailed":controller==null or not controller.presented,"scope":"Actual existing campaign boot with --review-area=coastal-join; same native renderer/UI and normal loading cover. No game saves, new launcher or standalone regional viewer."}
	if controller!=null and controller.presented:
		check(world.focus.distance_to(Vector2(39.1,44.2))<.0001 and absf(world.distance-8.)<.001,"Named review pose applied before native startup")
		check(not world.visible and not world.camera.current,"Original renderer remains hidden in review boot")
		check(controller.sample_surface(39.1,44.2).status=="ready","Review startup has resident native authority")
		check(world.campaign_ui!=null,"Existing campaign UI retained")
		check(world.detail_loading==null or not world.detail_loading.covering,"Loading cover releases to interactive map")
		RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"review-start.png")
		report["area"]=controller.area_id;report["focus"]=[world.focus.x,world.focus.y];report["sample"]=controller.sample_surface(39.1,44.2)
	if world!=null and world.detail_loading!=null:world.detail_loading.set_process(false);world.detail_loading.queue_free();world.detail_loading=null
	if controller!=null:await controller.shutdown();await controller.drain_original_producers_for_close()
	finish(report)
