extends "res://tools/campaign-native-owner-validate.gd"
func run():
	out="res://evidence/terrain3d/aeolian-coverage/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1280,800);root.gui_disable_input=true
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	pose(world,48.,70.)
	var controller=load("res://campaign_native_owner.gd").new();root.add_child(controller);controller.configure(world)
	check(await wait_area(controller,"south"),"Initial southern native region ready")
	if not controller.presented:await controller.shutdown();await controller.drain_original_producers_for_close();finish({"initializationFailed":true});return
	var camera_id=controller.native_camera.get_instance_id();var coarse_id=controller.coarse_stream.terrain.get_instance_id();var records=[]
	for entry in [["lipari",14.95,38.47],["stromboli",15.21,38.79],["pellaro",15.644,38.024]]:
		var geo=Vector2(entry[1],entry[2]);world.focus=geo;world.goal_focus=geo;world.distance=8.;world.goal_distance=8.
		world.target=world.project(geo.x,geo.y);world.target.y=world.elevation(geo.x,geo.y)
		world.camera.position=world.target+Vector3(0,sin(deg_to_rad(48.)),cos(deg_to_rad(48.))).rotated(Vector3.UP,deg_to_rad(70.))*8.;world.camera.look_at(world.target)
		for i in 60:await process_frame
		check(await wait_area(controller,"south"),"Southern native route retained: "+entry[0])
		var point=controller.view.frame.geo_to_local(geo.x,geo.y);var terrain=controller.coarse_stream.terrain
		var height=terrain.data.get_surface_height(point);var sample=controller.sample_surface(geo.x,geo.y)
		check(terrain.data.has_regionp(point) and is_finite(height),"Actual resident native samples: "+entry[0])
		check(sample.status=="ready","Native sampled surface ready: "+entry[0])
		if entry[0]!="pellaro":
			check(height>0. and sample.land_or_water=="land","Actual resident island and sampled land: "+entry[0])
			check(absf(sample.elevation_metres-height)<.001,"Rendered parent and authority agree: "+entry[0])
		check(controller.native_camera.get_instance_id()==camera_id and terrain.get_instance_id()==coarse_id,"Shared camera/coarse owner retained: "+entry[0])
		check(not world.visible and not world.camera.current,"Original renderer remains hidden: "+entry[0])
		check(not controller.features.water_lod.distant,"Accepted close water retained: "+entry[0])
		RenderingServer.force_draw();root.get_texture().get_image().save_png(out+entry[0]+".png")
		records.append({"name":entry[0],"lon":geo.x,"lat":geo.y,"coarseHeightMetres":height,"sample":sample})
	await controller.shutdown();await controller.drain_original_producers_for_close()
	finish({"gpu":RenderingServer.get_video_adapter_name(),"islands":records,"scope":"Prepared southern parent connected in previously basic-only Aeolian geography; actual native land and visual authority. No new fine island rasters, seam or gameplay/contact certification."})
