extends "res://tools/campaign-native-owner-validate.gd"
func shot(name):
	RenderingServer.force_draw();root.get_texture().get_image().save_png(out+name+".png")
func run():
	out="res://evidence/terrain3d/etna-perimeter/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	world.startup_preparation_requested=false
	root.size=Vector2i(1600,900);root.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT;root.content_scale_size=Vector2i(1600,900);root.gui_disable_input=true
	var reference=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/terrain3d/visual-parity-2026-12-22/matched-v2/original/etna.json"))
	preload("res://campaign_terrain_review.gd").apply(world,{"id":"etna","pose":reference.pose});world.comparison_camera=reference.camera
	var controller=load("res://campaign_native_owner.gd").new();root.add_child(controller);controller.configure(world)
	var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame
		if controller.presented and controller.area_id=="sicily" and controller.view.detail_world.visible_detail_ready() and controller.fine_stream.mask!=null and controller.fine_stream.worker==null:break
	check(controller.presented and controller.area_id=="sicily" and controller.fine_stream.mask!=null,"Resident Etna native fine/coarse view")
	var result={"gpu":RenderingServer.get_video_adapter_name(),"controller":controller.snapshot()}
	if controller.presented:
		for i in 30:await process_frame
		var stream=controller.fine_stream;var parent=controller.coarse_stream.terrain;var fine=stream.terrain
		result["fineRect"]=str(stream.datasets[stream.active].rect);result["grid"]=str(stream.grid);result["spacing"]=fine.vertex_spacing;result["tileSize"]=stream.tile_size
		FileAccess.open(out+"coarse-shader.txt",FileAccess.WRITE).store_string(parent.material.shader_override.code)
		FileAccess.open(out+"fine-shader.txt",FileAccess.WRITE).store_string(fine.material.shader_override.code)
		var rect=stream.datasets[stream.active].rect.intersection(Rect2(stream.grid.x*stream.tile_size*fine.vertex_spacing,stream.grid.y*stream.tile_size*fine.vertex_spacing,stream.grid.z*stream.tile_size*fine.vertex_spacing,stream.grid.w*stream.tile_size*fine.vertex_spacing))
		var samples=[]
		for side in 4:
			for i in 41:
				var along=float(i)/40.;var p=Vector3.ZERO
				if side<2:p=Vector3(lerpf(rect.position.x,rect.end.x,along),0,rect.position.y if side==0 else rect.end.y)
				else:p=Vector3(rect.position.x if side==2 else rect.end.x,0,lerpf(rect.position.y,rect.end.y,along))
				var a=parent.data.get_surface_height(p);var b=fine.data.get_surface_height(p)
				samples.append({"side":side,"x":p.x,"z":p.z,"coarse":a if is_finite(a) else null,"fine":b if is_finite(b) else null,"delta":b-a if is_finite(a) and is_finite(b) else null,"fineOwned":stream.owns(p)})
		result["edgeSamples"]=samples;result["residentRect"]=str(rect)
		shot("etna-normal")
		await inspect(controller,world,result)
	await controller.shutdown();await controller.drain_original_producers_for_close();finish(result)
func inspect(controller,world,_result):
	# Layer isolation is diagnostic, not seam acceptance.
	var parent=controller.coarse_stream.terrain;var fine=controller.fine_stream.terrain
	controller.set_process(false);world.set_process(false)
	parent.material.set_shader_param("shared_fine_rect",Vector4.ZERO)
	await process_frame;await process_frame;shot("etna-unmasked-parent")
	fine.visible=false
	await process_frame;await process_frame;shot("etna-parent-only")
	fine.visible=true;parent.visible=false
	await process_frame;await process_frame;shot("etna-fine-only")
	parent.visible=true;controller.set_process(true)
