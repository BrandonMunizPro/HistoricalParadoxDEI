extends "res://tools/campaign-sardinia-validate.gd"
func run():
	out="res://evidence/terrain3d/thrace-coverage/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1280,800);root.gui_disable_input=true
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	go(world,28.98,41.01,8.)
	var controller=load("res://campaign_native_owner.gd").new();root.add_child(controller);controller.configure(world)
	check(await wait_area(controller,"thrace"),"Native Thrace route boots")
	if not controller.presented:await controller.shutdown();await controller.drain_original_producers_for_close();finish({"initializationFailed":true,"error":controller.last_error});return
	var view=controller.view;var detail=view.detail_world;var deadline=Time.get_ticks_msec()+120000
	while not detail.visible_detail_ready() and Time.get_ticks_msec()<deadline:await process_frame
	check(detail.visible_detail_ready(),"Original Thrace-frame scenery ready")
	var original=JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-presentation.json")).records;var expected=[]
	for record in original:
		var p=view.frame.geo_to_local(record.lon,record.lat)
		if view.area_rect.has_point(Vector2(p.x,p.z)):expected.append(record)
	check(view.marker_records==expected and detail.town_records==expected and detail.detail_manifest.settlements==expected,"Full canonical frame records/coordinates/statuses preserved")
	var routed=expected.filter(func(r):return r.name in ["Byzantium","Chalcedon","Perinthos","Bisanthe","Kypsela","Doriskos","Kabyle","Apollonia Pontica","Mesembria","Odessos"])
	check(routed.size()==10 and routed.all(func(r):return not r.approved),"Ten original Thrace research records, without promotion")
	var lakes=JSON.parse_string(FileAccess.get_file_as_string("res://data/lakes.json"));var selected=[]
	for lake in lakes:
		for p in lake.vertices:
			var point=view.frame.legacy_to_local(Vector3(p[0],p[1],p[2]))
			if view.area_rect.has_point(Vector2(point.x,point.z)):selected.append(lake);break
	var rivers=JSON.parse_string(FileAccess.get_file_as_string("res://data/hydrology.json")).rivers.filter(func(r):
		var lines=r.geometry.coordinates if r.geometry.type=="MultiLineString" else [r.geometry.coordinates]
		for line in lines:
			for p in line:
				if detail.contains_river_point(p):return true
		return false)
	check(selected.is_empty() and detail.detail_manifest.lakes.is_empty() and detail.inland_lake_node==null,"No lake features in original bounded source window")
	check(rivers.is_empty() and detail.hydrology.rivers==rivers and detail.detail_manifest.rivers==rivers,"No original source rivers dropped or invented")
	var sampler=preload("res://thrace_original_sources.gd").new();sampler.configure({})
	var camera_id=controller.native_camera.get_instance_id();var coarse_id=controller.coarse_stream.terrain.get_instance_id();var records=[];var poses=[]
	for record in routed:poses.append([record.name,record.lon,record.lat,8.])
	poses.append(["interior",27.8,41.7,8.]);poses.append(["bosporus-probe",29.05,41.1,8.]);poses.append(["overview",27.9,41.5,80.])
	for entry in poses:
		go(world,entry[1],entry[2],entry[3])
		for i in 45:await process_frame
		check(controller.presented and controller.area_id=="thrace","Thrace route at "+entry[0])
		var point=view.frame.geo_to_local(entry[1],entry[2]);var terrain=controller.coarse_stream.terrain;var sample=controller.sample_surface(entry[1],entry[2])
		check(terrain.data.has_regionp(point) and sample.status=="ready","Resident native ground at "+entry[0])
		check(absf(sample.elevation_metres-terrain.data.get_surface_height(point))<.001,"Rendered/native height agreement")
		var vertex=Vector3(snappedf(point.x,100.),0,snappedf(point.z,100.));var g=view.frame.local_to_geo(vertex);var source=sampler.height_metres(g.lon,g.lat) if sampler.is_land(g.lon,g.lat) else -80.
		check(absf(terrain.data.get_surface_height(vertex)-source)<.002,"Native vertex retains original Mediterranean-islands source rule")
		check(controller.native_camera.get_instance_id()==camera_id and terrain.get_instance_id()==coarse_id,"Persistent native owners")
		check(not world.visible and not world.camera.current,"Original renderer remains hidden")
		check(controller.features.water_lod.distant==(entry[3]>=10.),"Accepted close/far water policy")
		if entry[0]=="interior":check(sample.land_or_water=="land" and sample.elevation_metres>0.,"Original regional interior land")
		RenderingServer.force_draw();var im=root.get_texture().get_image();im.save_png(out+entry[0].to_lower()+".png")
		if entry[0]=="interior":
			terrain.visible=false;RenderingServer.force_draw();var missing=root.get_texture().get_image();terrain.visible=true;var changed=0
			for y in range(100,600,4):
				for x in range(100,1180,4):
					if im.get_pixel(x,y)!=missing.get_pixel(x,y):changed+=1
			check(changed>100,"Native ground contributes actual GPU pixels")
		records.append({"name":entry[0],"sample":sample})
	for angle in [[15.,0.],[48.,180.],[85.,270.]]:
		go(world,28.98,41.01,8.);world.pitch=angle[0];world.view_pitch=angle[0];world.yaw=angle[1];world.view_yaw=angle[1]
		world.camera.position=world.target+Vector3(0,sin(deg_to_rad(angle[0])),cos(deg_to_rad(angle[0]))).rotated(Vector3.UP,deg_to_rad(angle[1]))*8.;world.camera.look_at(world.target)
		for i in 4:await process_frame
		check(controller.presented and controller.area_id=="thrace" and not world.visible and not world.camera.current,"Native-only arbitrary pitch/yaw retained")
	go(world,22.049,40.802,8.);check(await wait_area(controller,"macedonia"),"Thrace -> accepted Macedonia travel")
	go(world,28.98,41.01,8.);check(await wait_area(controller,"thrace"),"Cached Byzantium return after Macedonia")
	go(world,28.5,38.5,20.);check(await wait_area(controller,"anatolia_west"),"Thrace -> original western Anatolia travel")
	go(world,29.03,40.99,8.);check(await wait_area(controller,"thrace"),"Cached Chalcedon return after Anatolia")
	check(controller.region_cache.entries.size()<=2,"New source respects two-entry regional cache")
	check(controller.coarse_stream.terrain.get_instance_id()==coarse_id and controller.native_camera.get_instance_id()==camera_id,"Neighbor/cache travel retains native owners")
	var report={"gpu":RenderingServer.get_video_adapter_name(),"records":records,"identities":expected.size(),"newlyRoutedThraceRecords":routed.size(),"rivers":rivers.size(),"lakes":selected.size(),"scope":"Original Anatolian/frontier/island source arithmetic, actual native eastern-Thrace/Bosporus regional ground, original research identities, water policy, arbitrary camera angles and Macedonia/Anatolia/cache travel. Point strait probe is not open-channel or shore/contact certification. No fine shore, seam, gameplay/contact or public region certification."}
	await controller.shutdown();await controller.drain_original_producers_for_close();finish(report)
