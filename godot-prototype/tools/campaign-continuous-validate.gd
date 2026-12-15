extends SceneTree
const Controller=preload("res://campaign_continuous_terrain.gd")
var checks=0
var failures=[]
var out=""
var live=false
func _initialize():call_deferred("run")
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func wait_idle(controller,expected,seconds=100.):
	var deadline=Time.get_ticks_msec()+int(seconds*1000.)
	await process_frame
	await process_frame
	while Time.get_ticks_msec()<deadline:
		await process_frame
		if not controller.busy and controller.presented and controller.area_id==expected:return true
		if not controller.failed_areas.is_empty():return false
	return false
func run():
	out="res://evidence/terrain3d/continuous-campaign/"+Time.get_datetime_string_from_system().replace(":","-")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	check(Controller.select_area(Vector2(15.3,37.85)).id=="sicily","Sicily routes geographically")
	check(Controller.select_area(Vector2(15.65,38.1),"south").id=="south","Overlap retains southern owner")
	check(Controller.select_area(Vector2(15.65,38.1),"sicily").id=="sicily","Overlap retains Sicily owner")
	check(Controller.select_area(Vector2(-4.,40.)).is_empty(),"Unconverted Spain retains original map")
	check(Controller.select_area(Vector2(15.644,38.024)).id=="south","Fresh Pellaro starts on mainland native terrain")
	check(Controller.select_area(Vector2(15.555,38.2)).id=="sicily","Fresh Messana retains original island ownership")
	if "--catalog-only" in OS.get_cmdline_user_args():
		for area in Controller.prepared_areas:
			var origin=Vector2(area.originLonLat[0],area.originLonLat[1]);var selected=Controller.select_area(origin)
			check(not selected.is_empty() and selected.id==area.id,"Prepared region has reachable geographic ownership: "+area.id+" actual="+selected.get("id",""))
			check(ResourceLoader.exists(area.scene),"Prepared scene is present: "+area.id)
		finish({"scope":"Prepared catalog routing/resource presence only; no new GPU regional integration proof","preparedAreas":Controller.AREAS.size()+Controller.prepared_areas.size()});return
	if "--routing-only" in OS.get_cmdline_user_args():finish({"scope":"Routing checks only; no GPU integration proof"});return
	root.gui_disable_input=true
	live="--live-simulation" in OS.get_cmdline_user_args()
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process(live)
	world.set_process_input(false);world.set_process_unhandled_input(false)
	world.campaign_ui.set_process_input(false)
	# This harness pauses source simulation and moves its camera manually. Pause
	# its independent FFT producer too; native plugin water continues rendering.
	world.water_animation_enabled=true
	if not live and world.ocean_renderer!=null:world.ocean_renderer.set_process(false)
	if world.detail_loading!=null:
		world.detail_loading.queue_free();world.detail_loading=null
	var model=world.settlements.building_system.model
	world.settlements.building_system.autosave=false
	var model_id=model.get_instance_id();var camera_id=world.camera.get_instance_id();var ui_id=world.campaign_ui.get_instance_id()
	var controller=Controller.new();world.add_child(controller);controller.configure(world)
	var original_title=root.title
	# Manual camera updates make the route reproducible while exercising the real
	# campaign camera/UI/model rather than a mock campaign or a regional window.
	var capture_index=0
	var route=[["sicily",15.305,37.854],["south",16.25,39.3],["south",15.644,38.024],["central",13.7,42.5],["sicily",15.305,37.854]]
	if "--all-regions" in OS.get_cmdline_user_args():
		for area in Controller.prepared_areas:route.append([area.id,area.originLonLat[0],area.originLonLat[1]])
	for entry in route:
		var geo=Vector2(entry[1],entry[2]);world.focus=geo;world.goal_focus=geo
		world.distance=2.;world.goal_distance=2.;world.view_pitch=48.;world.view_yaw=70.
		world.pitch=48.;world.yaw=70.
		world.target=world.project(geo.x,geo.y);world.target.y=world.elevation(geo.x,geo.y)
		world.camera.position=world.target+Vector3(0,sin(deg_to_rad(48.)),cos(deg_to_rad(48.))).rotated(Vector3.UP,deg_to_rad(70.))*2.
		world.camera.near=.003;world.camera.far=500.;world.camera.look_at(world.target)
		var ready=await wait_idle(controller,entry[0])
		print("CONTINUOUS_ROUTE_WITNESS ",entry[0]," ready=",ready)
		check(ready,"Native campaign presentation ready at "+entry[0]+": "+JSON.stringify(controller.snapshot()))
		if not ready:break
		check(controller.area_id==entry[0],"Camera selects expected region "+entry[0])
		check(controller.view.get_viewport()==controller.viewport,"Native terrain stays in campaign compositor")
		check(not controller.view.standalone_window and root.title==original_title,"Native scenery does not take ownership of the campaign window")
		check(world.camera.get_instance_id()==camera_id and world.campaign_ui.get_instance_id()==ui_id,"Campaign camera and UI identities survive travel")
		check(world.settlements.building_system.model.get_instance_id()==model_id,"One original building model survives travel")
		check(world.terrain_surface_authority.regions.is_empty(),"Uncertified presentation never publishes campaign terrain")
		check(not root.disable_3d,"Original renderer remains available throughout")
		check(not controller.view.is_processing() and not controller.view.is_processing_input(),"Only campaign owns navigation input")
		if entry[1]==16.25:
			check(controller.view.native_terrain_at(controller.view.focus).data.get_surface_height(controller.view.focus)>0.,"Southern inland witness contains actual native land")
		var local=controller.view.frame.legacy_to_local(world.target)
		var source_pixel=world.camera.unproject_position(world.target)
		var native_pixel=controller.view.camera.unproject_position(local)
		check(source_pixel.distance_to(native_pixel)<.1,"Source and native camera projections agree within 0.1 pixels: "+str([source_pixel,native_pixel,root.get_visible_rect(),controller.viewport.get_visible_rect(),world.camera.global_transform,controller.view.camera.global_transform]))
		var prior_size=root.size
		root.size=Vector2i(1280,800);await process_frame;await process_frame
		check(controller.viewport.size==Vector2i(root.get_visible_rect().size),"Native presentation follows campaign window resize")
		root.size=prior_size;await process_frame;await process_frame
		RenderingServer.force_draw()
		capture_index+=1
		root.get_texture().get_image().save_png(out+entry[0]+"-"+str(capture_index)+".png")
	world.campaign_ui.show_menu();await process_frame;await process_frame
	check(not controller.presented,"Existing campaign menu restores original rendering")
	var hidden=true
	for child in world.campaign_ui.modal_box.get_children():
		if child is Button and "terrain3d" in child.text.to_lower() and child.visible:hidden=false
	check(hidden,"Integrated campaign menu omits separate regional launchers")
	world.campaign_ui.close_modal()
	world.distance=5200.;world.goal_distance=5200.;await process_frame;await process_frame
	check(not controller.presented,"Strategic zoom retains original whole map")
	world.distance=2.;world.goal_distance=2.;world.focus=Vector2(-4.,40.);world.goal_focus=world.focus;await process_frame;await process_frame
	while controller.busy:await process_frame
	await process_frame;await process_frame
	check(not controller.presented and controller.base_presented,"Area without prepared detail retains continuous plugin substrate")
	check(controller.base_view.base_ready,"Whole-map base remains ready under original campaign UI")
	RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"continuous-base-spain.png")
	world.distance=5200.;world.goal_distance=5200.;world.political_map.enabled=false
	await process_frame;await process_frame
	check(controller.base_presented,"Geographic strategic overview uses continuous substrate")
	RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"continuous-base-overview.png")
	var report=controller.snapshot()
	if live:
		controller.coast_cache_guard.protect_cache()
		var coast=controller.coast_cache_guard.coast_ref.get_ref();var intact=coast!=null
		if coast!=null:
			for entry in coast.patch_cache.values():
				var meshes=entry.get("meshes",[])
				intact=intact and meshes is Array and meshes.size()==2 and meshes[0] is Mesh and meshes[1] is Mesh and not is_same(meshes,coast.global_meshes)
		check(intact,"Every actual retained source coast cache has complete, independently owned mesh arrays")
	await controller.shutdown()
	check(not is_instance_valid(controller.view) and not controller.layer.visible,"Shutdown drains and releases native view")
	await controller.drain_original_producers_for_close()
	finish({"scope":"Actual original campaign scene/UI/model and controlled geographic destinations; native presentation integration only, not gameplay/contact/continuous-seam certification","liveSimulation":live,"controller":report})
func finish(extra):
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"details":extra}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("CONTINUOUS_CAMPAIGN_VALIDATION ",JSON.stringify(report))
	quit(0 if failures.is_empty() else 1)
