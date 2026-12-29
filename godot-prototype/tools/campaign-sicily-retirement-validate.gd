extends "res://tools/campaign-fine-stream-validate.gd"
## Reproduce the fine-coast -> coarse-interior shutdown route from the quality audit.
func run():
	out="res://evidence/terrain3d/sicily-fine-retirement/"+Time.get_datetime_string_from_system().replace(":","-")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	world.startup_preparation_requested=false
	pose(world,Vector2(15.305,37.854))
	var controller=load("res://campaign_native_owner.gd").new();root.add_child(controller);controller.configure(world)
	var ready=await wait_ready(controller,"sicily")
	check(ready,"Native Sicily fine coast ready")
	var details={"gpu":RenderingServer.get_video_adapter_name()}
	if ready:
		details["raster"]=compare_rasters(controller.fine_stream)
		var terrain_id=controller.fine_stream.terrain.get_instance_id();var camera_id=controller.native_camera.get_instance_id()
		pose(world,Vector2(14.28,37.57));world.distance=8.;world.goal_distance=8.
		var deadline=Time.get_ticks_msec()+180000
		while Time.get_ticks_msec()<deadline:
			await process_frame
			if controller.presented and controller.area_id=="sicily" and controller.fine_stream.active<0 and controller.view.detail_world.visible_detail_ready():break
		check(controller.presented and controller.area_id=="sicily" and controller.fine_stream.active<0 and controller.view.detail_world.visible_detail_ready(),"Coarse Sicily interior ready after retiring fine coast")
		check(controller.fine_stream.terrain.data.get_region_count()==0,"All fine source regions retired")
		check(controller.fine_stream.terrain.get_instance_id()==terrain_id and controller.native_camera.get_instance_id()==camera_id,"Retirement retains shared fine terrain and native camera")
		check(not world.visible and not world.camera.current,"Original renderer stays hidden")
		check(controller.sicily_lighting.active and controller.sicily_ground.active,"Sicily quality adapters remain active after detail change")
		check(absf(controller.coarse_stream.terrain.material.get_shader_param("auto_height_reduction"))<.00001,"Coarse Sicily material correction survives detail change")
		RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"coarse-interior.png")
		details["controller"]=controller.snapshot()
	await controller.shutdown();await controller.drain_original_producers_for_close()
	controller.free();world.free();await process_frame;await process_frame
	details["scope"]="Real fine coast to coarse interior retirement, raster fidelity and shared owner retention. Engine log must also be inspected for shutdown resource errors."
	finish(details)
