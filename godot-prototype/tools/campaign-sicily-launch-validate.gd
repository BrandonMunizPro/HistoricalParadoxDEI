extends "res://tools/campaign-native-owner-validate.gd"
## Boot the same scene/production view as the existing continuous launcher.
func run():
	out="res://evidence/terrain3d/sicily-launch/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var hashes={}
	for source in ["campaign_continuous_boot.gd","campaign_boot.gd","campaign_native_loading.gd","campaign_native_owner.gd","campaign_fine_stream.gd","campaign_native_features.gd","sicily_coastal_map.gd","campaign_window_controls.gd","tools/campaign-sicily-launch-validate.gd"]:hashes[source]=FileAccess.get_sha256("res://"+source)
	var boot=load("res://campaign_continuous_boot.tscn").instantiate();root.add_child(boot)
	var began=Time.get_ticks_msec();var controller;var world
	while Time.get_ticks_msec()-began<180000:
		await process_frame
		world=boot.get_node_or_null("CampaignWorld");controller=boot.get_node_or_null("ContinuousCampaignTerrain")
		if world==null or controller==null:continue
		if world.detail_loading!=null and world.detail_loading.startup_complete and controller.presented:break
	check(world!=null and controller!=null,"Actual continuous boot constructs original campaign and native owner")
	if world==null or controller==null:finish({"initializationFailed":true});return
	check(controller.area_id=="sicily" and controller.presented,"Production Etna launch presents native Sicily")
	check(world.resolved_view=="etna" and world.focus.distance_to(Vector2(15.11,37.7))<.0001 and absf(world.distance-22.)<.001,"Original production Etna navigation retained")
	check(world.detail_loading!=null and world.detail_loading.startup_complete and not world.detail_loading.covering,"Real native loading screen releases")
	check(not world.visible and not world.camera.current and root.get_camera_3d()==null,"Actual boot never exposes reference renderer")
	check(world.get_node_or_null("CampaignWindowControls")!=null,"Actual boot attaches normal/fullscreen controls")
	check(not world.settlements.building_system.autosave,"Isolated boot test cannot write user save")
	check(controller.fine_stream.active>=0 and controller.fine_stream.datasets[controller.fine_stream.active].manifest.id=="etna","Production Etna source uses real shared native landmark")
	check(controller.sicily_contacts.city_source_parts==747,"Normal boot retains original Catana source geometry")
	check(controller.private_authority==controller.view.detail_world.terrain_surface_authority,"Normal boot shares visible/query surface")
	RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"normal-launch-etna.png")
	var report={"startupWaitMs":Time.get_ticks_msec()-began,"loading":world.detail_loading.metrics.duplicate(true),"controller":controller.snapshot(),"sourceHashes":hashes,"scope":"The existing continuous boot scene with --view=etna and isolated test data, including its real loading screen and window controls. No separate regional viewer or user save access."}
	await controller.shutdown();await controller.drain_original_producers_for_close();boot.free();await process_frame;await process_frame
	finish(report)
