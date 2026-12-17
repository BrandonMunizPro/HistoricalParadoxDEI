extends SceneTree
var checks=0
var failures=[]
var out=""
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func pose(world,geo):
	world.focus=geo;world.goal_focus=geo;world.distance=1.2;world.goal_distance=1.2;world.pitch=48.;world.view_pitch=48.;world.yaw=70.;world.view_yaw=70.
	world.target=world.project(geo.x,geo.y);world.target.y=world.elevation(geo.x,geo.y)
	world.camera.position=world.target+Vector3(0,sin(deg_to_rad(48.)),cos(deg_to_rad(48.))).rotated(Vector3.UP,deg_to_rad(70.))*1.2
	world.camera.near=.03;world.camera.far=500.;world.camera.look_at(world.target)
func wait_ready(controller,area):
	var deadline=Time.get_ticks_msec()+150000
	while Time.get_ticks_msec()<deadline:
		await process_frame
		if controller.presented and controller.area_id==area and controller.fine_stream.active>=0 and controller.fine_stream.worker==null and controller.fine_stream.owns(controller.view.focus) and controller.view.detail_world.visible_detail_ready():return true
	return false
func visible_instances(controller):
	var count=0
	for root in controller.view.detail_world.scenery.local_roots.values():
		if not root.visible:continue
		for node in root.get_children():
			if node is MultiMeshInstance3D and node.visible:count+=node.multimesh.instance_count
	return count
func compare_rasters(stream):
	var d=stream.datasets[stream.active];var height_error=0.;var seam=0.;var count=0
	for key in ["sicily_fine_rect","sicily_etna_rect","auto_overlay_texture","sicily_detail_origin_km"]:
		if d.parameters.has(key):check(stream.terrain.material.get_shader_param(key)==d.parameters[key],"Live native shader preserves source uniform: "+key)
	for region in stream.terrain.data.get_regions_active():
		var size=stream.tile_size;var location=region.location;var source_key=location;var source=d.maps[source_key];var offset=Vector2i.ZERO;var rect=Rect2i(offset,Vector2i(size,size))
		check(region.get_control_map().get_data()==source.control.get_region(rect).get_data(),"Control bits preserved: "+str(location))
		check(region.get_height_map().get_data()==source.height.get_region(rect).get_data(),"Native source height bytes preserved: "+str(location))
		for pixel in [Vector2i(4,4),Vector2i(127,128),Vector2i(250,249)]:
			var point=Vector3((location.x*size+pixel.x)*d.spacing,0,(location.y*size+pixel.y)*d.spacing)
			var actual=stream.terrain.data.get_surface_height(point);var expected=source.height.get_pixelv(offset+pixel).r
			height_error=maxf(height_error,absf(actual-expected));count+=1
		var point=Vector3((location.x*size+128)*d.spacing,0,(location.y*size+128)*d.spacing)
		var parent=stream.view_ref.get_ref().parent_terrain.data.get_surface_height(point)
		seam=maxf(seam,absf(stream.terrain.data.get_surface_height(point)-parent))
	check(height_error<.002,"Actual native surface samples match streamed source vertices")
	return {"maximumSourceErrorMetres":height_error,"sampleCount":count,"maximumInteriorFineParentDifferenceMetres":seam}
func run():
	out="res://evidence/terrain3d/shared-fine-stream/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1280,800);root.gui_disable_input=true
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world);world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	pose(world,Vector2(15.644,38.024));var controller=preload("res://campaign_native_owner.gd").new();root.add_child(controller);controller.configure(world)
	check(await wait_ready(controller,"south"),"Initial streamed Strait terrain/scenery ready")
	if not controller.presented or controller.fine_stream.active<0:await controller.shutdown();await controller.drain_original_producers_for_close();finish({"initializationFailed":true});return
	var terrain_id=controller.fine_stream.terrain.get_instance_id();var camera_id=controller.native_camera.get_instance_id();var view_id=controller.view.get_instance_id();var roots={}
	for id in controller.view.detail_world.scenery.local_roots:roots[id]=controller.view.detail_world.scenery.local_roots[id].get_instance_id()
	check(controller.fine_stream.terrain.region_size==controller.fine_stream.datasets[controller.fine_stream.active].size,"Fine tiles retain the source-native region size and valid coordinate range")
	check(controller.fine_stream.terrain.data.get_regions_active().size()<=4,"Fine resident allocation is at most four native tiles")
	var raster=compare_rasters(controller.fine_stream);var minimum=visible_instances(controller);var switches=0
	RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"stream-start.png")
	for destination in [Vector2(15.667,38.071),Vector2(15.675,38.12),Vector2(15.644,38.024)]:
		var start=world.focus
		for frame in 60:
			pose(world,start.lerp(destination,float(frame+1)/60.));await process_frame
			minimum=mini(minimum,visible_instances(controller))
			if not controller.presented or world.visible or world.camera.current:switches+=1
		check(await wait_ready(controller,"south"),"New fine window and retained scenery complete")
		check(controller.fine_stream.terrain.get_instance_id()==terrain_id and controller.native_camera.get_instance_id()==camera_id and controller.view.get_instance_id()==view_id,"Movement retains fine terrain/camera/regional scenery owners")
	check(minimum>0 and switches==0,"Ready scenery stays visible with no renderer switches")
	var retained=true
	for id in roots:retained=retained and controller.view.detail_world.scenery.local_roots.has(id) and controller.view.detail_world.scenery.local_roots[id].get_instance_id()==roots[id]
	check(retained,"Original ready scenery cells survive tile publication and revisit")
	check(controller.fine_stream.profile.publications>1,"Motion genuinely publishes different fine tile windows")
	check(controller.fine_stream.profile.maxResidentTexels<controller.fine_stream.profile.sourceTexels,"Fine GPU map texels are bounded below the original full dataset")
	RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"stream-return.png")
	var scenery=controller.view.detail_world.scenery.profile.duplicate(true);var stream=controller.fine_stream.snapshot()
	if not "--local-only" in OS.get_cmdline_user_args():
		pose(world,Vector2(15.305,37.854));check(await wait_ready(controller,"sicily"),"Sicily fine source ready in shared terrain")
		check(controller.fine_stream.terrain.get_instance_id()==terrain_id and controller.native_camera.get_instance_id()==camera_id,"Regional change retains the same fine terrain and map camera")
		compare_rasters(controller.fine_stream)
		# Prove actual GPU ground contribution independently of CPU raster data
		# and ocean coverage. Disabling fine ground must change rendered pixels.
		var fine=controller.fine_stream.terrain;var parent=controller.view.parent_terrain
		controller.set_process(false);controller.view.set_process(false)
		fine.ocean_enabled=false;parent.ocean_enabled=false
		for frame in 3:await process_frame
		RenderingServer.force_draw();var ground_image=root.get_texture().get_image();var with_ground=ground_image.get_data()
		ground_image.save_png(out+"sicily-ground-no-ocean.png")
		fine.visible=false
		for frame in 3:await process_frame
		RenderingServer.force_draw();var without_ground=root.get_texture().get_image().get_data()
		var changed=0
		for i in with_ground.size():
			if with_ground[i]!=without_ground[i]:changed+=1
		check(changed>4000,"Sicily fine terrain contributes actual GPU pixels independently of water")
		fine.visible=true;controller.fine_stream.apply_ownership()
		controller.set_process(true);controller.view.set_process(true)
		for frame in 3:await process_frame
		RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"sicily-handoff.png")
		var template=controller.fine_stream.datasets[0].material.shader_override.code
		var etna=controller.fine_stream.datasets[1].rect.get_center()
		var geo=controller.view.frame.local_to_geo(Vector3(etna.x,0,etna.y))
		pose(world,Vector2(geo.lon,geo.lat));world.distance=20.;world.goal_distance=20.
		check(await wait_ready(controller,"sicily"),"Etna source ready after native detail-level change")
		check(controller.fine_stream.datasets[controller.fine_stream.active].manifest.id=="etna","Detail-level change selects actual Etna dataset")
		compare_rasters(controller.fine_stream)
		pose(world,Vector2(15.305,37.854));check(await wait_ready(controller,"sicily"),"Fine source returns after Etna detail level")
		check(controller.fine_stream.datasets[0].material.shader_override.code==template,"Source material template survives live material updates")
		check(controller.fine_stream.terrain.region_size==controller.fine_stream.datasets[controller.fine_stream.active].size and controller.fine_stream.terrain.get_instance_id()==terrain_id,"Different native tile dimensions retain the shared terrain owner")
	var report={"raster":raster,"stream":stream,"finalStream":controller.fine_stream.snapshot(),"scenery":scenery,"minimumVisibleInstances":minimum,"rendererSwitches":switches,"gpu":RenderingServer.get_video_adapter_name(),"scope":"Persistent bounded native fine tiles and original raster/control fidelity; regional coarse/scenery scene switching and final seams/contact gates remain."}
	await controller.shutdown();await controller.drain_original_producers_for_close();finish(report)
func finish(extra):
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"details":extra};FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("SHARED_FINE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
