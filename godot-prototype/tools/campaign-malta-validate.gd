extends "res://tools/campaign-sardinia-validate.gd"
func run():
	out="res://evidence/terrain3d/malta-coverage/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1280,800);root.gui_disable_input=true
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	go(world,14.4,35.88,2.)
	var controller=load("res://campaign_native_owner.gd").new();root.add_child(controller);controller.configure(world)
	check(await wait_area(controller,"malta"),"Native Malta route boots")
	if not controller.presented:await controller.shutdown();await controller.drain_original_producers_for_close();finish({"initializationFailed":true,"error":controller.last_error});return
	var view=controller.view;var detail=view.detail_world;var deadline=Time.get_ticks_msec()+120000
	while not detail.visible_detail_ready() and Time.get_ticks_msec()<deadline:await process_frame
	check(detail.visible_detail_ready(),"Original Melite scenery ready")
	var original=JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-presentation.json")).records;var expected=[]
	for record in original:
		var p=view.frame.geo_to_local(record.lon,record.lat)
		if view.area_rect.has_point(Vector2(p.x,p.z)):expected.append(record)
	check(view.marker_records==expected and detail.town_records==expected and expected==detail.detail_manifest.settlements,"All original records/coordinates/statuses retained")
	check(expected.size()==1 and expected[0].name=="Melite" and not expected[0].approved,"Melite remains original research identity")
	var lakes=JSON.parse_string(FileAccess.get_file_as_string("res://data/lakes.json"));var selected_lakes=[]
	for lake in lakes:
		for p in lake.vertices:
			var point=view.frame.legacy_to_local(Vector3(p[0],p[1],p[2]))
			if view.area_rect.has_point(Vector2(point.x,point.z)):selected_lakes.append(lake);break
	var rivers=JSON.parse_string(FileAccess.get_file_as_string("res://data/hydrology.json")).rivers.filter(func(r):
		var lines=r.geometry.coordinates if r.geometry.type=="MultiLineString" else [r.geometry.coordinates]
		for line in lines:
			for p in line:
				if detail.contains_river_point(p):return true
		return false)
	check(selected_lakes.is_empty() and detail.detail_manifest.lakes.is_empty() and detail.inland_lake_node==null,"Original source window has no lake features; none invented")
	check(rivers.is_empty() and detail.hydrology.rivers==rivers and detail.detail_manifest.rivers==rivers,"Original source window has no river features; none invented")
	var camera_id=controller.native_camera.get_instance_id();var coarse_id=controller.coarse_stream.terrain.get_instance_id();var records=[]
	check(controller.coarse_stream.terrain.region_size==256 and controller.coarse_stream.terrain.data.get_region_count()==16,"Bounded 16 by 256-square native dataset")
	for entry in [["melite",14.4,35.88,2.],["gozo",14.25,36.05,2.],["comino",14.335,36.015,2.],["overview",14.35,35.95,20.]]:
		go(world,entry[1],entry[2],entry[3])
		for i in 45:await process_frame
		check(controller.presented and controller.area_id=="malta","Malta route at "+entry[0])
		var sample=controller.sample_surface(entry[1],entry[2]);var point=view.frame.geo_to_local(entry[1],entry[2]);var terrain=controller.coarse_stream.terrain
		check(terrain.data.has_regionp(point) and sample.status=="ready","Resident native ground at "+entry[0])
		check(absf(sample.elevation_metres-terrain.data.get_surface_height(point))<.001,"Rendered/native sampled heights agree")
		check(controller.native_camera.get_instance_id()==camera_id and terrain.get_instance_id()==coarse_id,"Shared native owners retained")
		check(not world.visible and not world.camera.current,"Original renderer hidden")
		check(controller.features.water_lod.distant==(entry[3]>=10.),"Accepted close/far water policy")
		if entry[0]!="overview":check(sample.land_or_water=="land" and sample.elevation_metres>0.,"Original island native land at "+entry[0])
		RenderingServer.force_draw();var im=root.get_texture().get_image();im.save_png(out+entry[0]+".png")
		if entry[0]=="gozo":
			terrain.visible=false;RenderingServer.force_draw();var missing=root.get_texture().get_image();terrain.visible=true;var changed=0
			for y in range(100,600,4):
				for x in range(100,1180,4):
					if im.get_pixel(x,y)!=missing.get_pixel(x,y):changed+=1
			check(changed>100,"Native island ground contributes visible GPU pixels")
		records.append({"name":entry[0],"sample":sample})
	go(world,14.4,35.88,2.)
	for i in 4:await process_frame
	world.water_animation_enabled=false
	for i in 3:await process_frame
	var clock=controller.features.water_time
	for i in 3:await process_frame
	check(controller.features.water_time==clock and not controller.features.water_lod.distant,"Static water freezes the accepted close shader")
	world.water_animation_enabled=true
	for i in 3:await process_frame
	check(controller.features.water_time>clock,"Close water animation resumes")
	go(world,15.305,37.854,8.);check(await wait_area(controller,"sicily"),"Travel from Malta to original native Sicily")
	go(world,14.4,35.88,2.);check(await wait_area(controller,"malta"),"Cached Malta return after Sicily")
	check(controller.native_camera.get_instance_id()==camera_id and controller.coarse_stream.terrain.get_instance_id()==coarse_id,"Differing source grid sizes retain camera/coarse owner")
	var report={"gpu":RenderingServer.get_video_adapter_name(),"records":records,"identities":expected.size(),"rivers":rivers.size(),"lakes":selected_lakes.size(),"scope":"Original-source Malta regional coverage and existing Melite identity, archipelago GPU land and native authority, original empty hydrology, water modes and Sicily/cache travel. No fine shores, seam, gameplay or contact certification."}
	await controller.shutdown();await controller.drain_original_producers_for_close();finish(report)
