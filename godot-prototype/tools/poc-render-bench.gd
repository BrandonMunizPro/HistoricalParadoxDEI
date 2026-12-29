extends "res://tools/campaign-native-owner-validate.gd"
var render_drained=false
func render_fence():call_deferred("mark_render_drained")
func mark_render_drained():render_drained=true
func startup_node(node):
	if node.name=="CampaignWorld":node.startup_preparation_requested=false
func run():
	out="res://evidence/terrain3d/poc-render-bench/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	node_added.connect(startup_node)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot)
	var world;var plugin;var deadline=Time.get_ticks_msec()+120000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Actual POC plugin loads for isolated adapter timing")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	await world.coastal_focus.prepare_baseline(self)
	for i in 180:
		await process_frame
		if i%30==29:print("POC_ADAPTER_PROFILE ",JSON.stringify(plugin.render_space.snapshot()))
	var report={"plugin":plugin.snapshot(),"fps":Engine.get_frames_per_second(),"scope":"Adapter profiling only; intentionally skips original shared-asset startup warmup. Not a regional completion or original-command startup acceptance test."}
	RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"profile.png")
	world.set_process(false);await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing:await process_frame
	boot.free();await process_frame;await process_frame
	RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	for i in 4:await process_frame
	finish(report)
