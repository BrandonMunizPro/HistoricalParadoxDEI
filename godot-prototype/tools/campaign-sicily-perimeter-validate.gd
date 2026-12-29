extends "res://tools/campaign-sicily-review-validate.gd"
## Additional source-island/cape views and independent GPU contribution witness.
func run():
	out="res://evidence/terrain3d/sicily-perimeter/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT;root.content_scale_size=root.size;root.gui_disable_input=true
	world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	world.startup_preparation_requested=false;locate("favignana",12.32,37.93,8.)
	controller=preload("res://campaign_native_owner.gd").new();root.add_child(controller);controller.configure(world)
	var records=[]
	for p in [["favignana",12.32,37.93,8.,45.,70.],["marettimo",12.06,37.97,8.,45.,70.],["levanzo",12.335,38.0,4.,45.,70.],["capo-passero",15.15,36.686,3.,38.,90.],["south-sandy-shore",14.24,37.055,2.,38.,90.],["north-rocky-shore",15.05,38.14,3.,38.,0.],["whole-sicily",14.0,37.55,110.,65.,70.]]:
		locate(p[0],p[1],p[2],p[3],p[4],p[5]);check(await settle(),p[0]+": actual native view ready")
		camera_checks(p[0]);var sample=controller.sample_surface(p[1],p[2])
		RenderingServer.force_draw();root.get_texture().get_image().save_png(out+p[0]+".png")
		records.append({"id":p[0],"pose":p,"surface":sample,"stream":controller.fine_stream.snapshot()})
		print("SICILY_PERIMETER_VIEW ",p[0])
	locate("strategic",14.,37.55,600.);world.political_map.enabled=true
	var strategic_deadline=Time.get_ticks_msec()+120000
	while Time.get_ticks_msec()<strategic_deadline:
		await process_frame
		if controller.base_presented and not controller.busy:break
	for frame in 5:await process_frame
	check(controller.base_presented and not world.visible and not world.camera.current,"Strategic political map retains native visual ownership")
	check(world.political_map.blend>0. and "political_land_color" in controller.base_view.terrain.material.shader_override.code,"Original political data reaches native strategic ground")
	RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"strategic-political.png")
	world.political_map.enabled=false
	locate("catana-ground-proof",15.088142,37.502959,2.2);check(await settle(),"Coastal fine ground ready for GPU witness")
	check(controller.fine_stream.active>=0 and controller.fine_stream.datasets[controller.fine_stream.active].manifest.id=="sicily_coast","GPU witness selects actual new coast dataset")
	controller.set_process(false);world.set_process(false);controller.view.set_process(false);controller.view.detail_world.set_process(false)
	var fine=controller.fine_stream.terrain;var parent=controller.view.parent_terrain
	fine.ocean_enabled=false;parent.ocean_enabled=false
	for frame in 4:await process_frame
	RenderingServer.force_draw();var first=root.get_texture().get_image();var original=first.get_data();first.save_png(out+"coast-ground-no-water.png")
	fine.visible=false
	for frame in 4:await process_frame
	RenderingServer.force_draw();var second=root.get_texture().get_image();var missing=second.get_data();second.save_png(out+"coast-ground-disabled.png")
	var changed=0
	for index in original.size():
		if original[index]!=missing[index]:changed+=1
	check(changed>4000,"New coastal Terrain3D contributes actual GPU ground pixels independently of ocean: "+str(changed))
	fine.visible=true;controller.fine_stream.apply_ownership()
	var report={"records":records,"changedGroundBytes":changed,"controller":controller.snapshot(),"sourceHashes":{},"scope":"Actual continuous native Egadi/capes/north/south/whole-island witnesses and actual coastal GPU ground contribution. Matched POC images and all 15 town contacts have separate reports; user approval remains open."}
	for path in ["campaign_native_owner.gd","campaign_fine_stream.gd","sicily_coastal_map.gd","campaign_sicily_contacts.gd","campaign_native_features.gd","campaign_sicily_labels.gd","tools/campaign-sicily-perimeter-validate.gd"]:report.sourceHashes[path]=FileAccess.get_sha256("res://"+path)
	await controller.shutdown();await controller.drain_original_producers_for_close();controller.free();world.free();await process_frame;await process_frame
	finish(report)
