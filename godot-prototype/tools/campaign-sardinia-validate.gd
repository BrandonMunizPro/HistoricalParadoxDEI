extends "res://tools/campaign-native-owner-validate.gd"
func go(world,lon,lat,distance):
	world.focus=Vector2(lon,lat);world.goal_focus=world.focus;world.distance=distance;world.goal_distance=distance
	world.target=world.project(lon,lat);world.target.y=world.elevation(lon,lat)
	world.camera.position=world.target+Vector3(0,sin(deg_to_rad(48.)),cos(deg_to_rad(48.))).rotated(Vector3.UP,deg_to_rad(70.))*distance;world.camera.far=maxf(500.,distance*4.);world.camera.look_at(world.target)
func run():
	out="res://evidence/terrain3d/sardinia-coverage/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1280,800);root.gui_disable_input=true
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	go(world,9.12,39.22,8.)
	var controller=load("res://campaign_native_owner.gd").new();root.add_child(controller);controller.configure(world)
	check(await wait_area(controller,"sardinia"),"New native Sardinia route boots")
	if not controller.presented:await controller.shutdown();await controller.drain_original_producers_for_close();finish({"initializationFailed":true,"error":controller.last_error});return
	var view=controller.view;var detail=view.detail_world
	var deadline=Time.get_ticks_msec()+120000
	while not detail.visible_detail_ready() and Time.get_ticks_msec()<deadline:await process_frame
	check(detail.visible_detail_ready(),"Original scenery and source rivers finish")
	var original=JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-presentation.json")).records;var expected=[]
	for record in original:
		var p=view.frame.geo_to_local(record.lon,record.lat)
		if view.area_rect.has_point(Vector2(p.x,p.z)):expected.append(record)
	check(view.marker_records==expected and detail.town_records==expected,"All canonical records/coordinates/statuses preserved exactly")
	var lakes=JSON.parse_string(FileAccess.get_file_as_string("res://data/lakes.json"));var levels=JSON.parse_string(FileAccess.get_file_as_string("res://data/regional/lake-levels.json"));var triangles=0
	for lake in detail.detail_manifest.lakes:
		var source={}
		for candidate in lakes:
			if candidate.id==lake.id:source=candidate;break
		check(not source.is_empty() and source.indices==lake.indices,"Original lake identity/triangle topology retained: "+lake.id)
		if source.is_empty():continue
		for i in source.vertices.size():
			var p=source.vertices[i];check(lake.vertices[i]==[p[0],levels.get(str(lake.id),p[1]),p[2]],"Original lake triangle coordinate/level retained")
		triangles+=lake.indices.size()
	check(detail.inland_lake_node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==triangles,"Actual rendered original lake triangle count")
	check(detail.hydrology.rivers==detail.detail_manifest.rivers,"Full selected original river features retained exactly")
	var camera_id=controller.native_camera.get_instance_id();var coarse_id=controller.coarse_stream.terrain.get_instance_id();var records=[]
	for entry in [["caralis",9.12,39.22,8.],["nora",9.01,38.99,8.],["sulci",8.45,39.07,8.],["tharros",8.44,39.87,8.],["interior",9.3,40.02,8.],["overview",9.,40.3,80.]]:
		go(world,entry[1],entry[2],entry[3])
		for i in 45:await process_frame
		check(controller.presented and controller.area_id=="sardinia","Sardinia route at "+entry[0])
		var sample=controller.sample_surface(entry[1],entry[2]);var point=view.frame.geo_to_local(entry[1],entry[2]);var terrain=controller.coarse_stream.terrain
		check(terrain.data.has_regionp(point) and sample.status=="ready","Actual resident native ground at "+entry[0])
		check(absf(sample.elevation_metres-terrain.data.get_surface_height(point))<.001,"Native surface query/rendered height agree at "+entry[0])
		check(controller.native_camera.get_instance_id()==camera_id and terrain.get_instance_id()==coarse_id,"Persistent native owners at "+entry[0])
		check(not world.visible and not world.camera.current,"Original renderer remains hidden")
		check(controller.features.water_lod.distant==(entry[3]>=10.),"Accepted water quality policy at "+entry[0])
		if entry[0]=="interior":check(sample.land_or_water=="land" and sample.elevation_metres>100.,"Actual sourced interior relief")
		RenderingServer.force_draw();var im=root.get_texture().get_image();im.save_png(out+entry[0]+".png")
		if entry[0]=="interior":
			terrain.visible=false;RenderingServer.force_draw();var missing=root.get_texture().get_image();terrain.visible=true
			var changed=0
			for y in range(100,600,4):
				for x in range(100,1180,4):
					if im.get_pixel(x,y)!=missing.get_pixel(x,y):changed+=1
			check(changed>100,"Actual native ground contributes visible pixels")
		records.append({"name":entry[0],"sample":sample})
	go(world,15.644,38.024,8.);check(await wait_area(controller,"south"),"Travel from new Sardinia to existing South")
	go(world,9.12,39.22,8.);check(await wait_area(controller,"sardinia"),"Cached Sardinia return")
	check(controller.coarse_stream.terrain.get_instance_id()==coarse_id and controller.native_camera.get_instance_id()==camera_id,"New source/cache travel retains shared native owners")
	var report={"gpu":RenderingServer.get_video_adapter_name(),"records":records,"identities":expected.size(),"lakes":detail.detail_manifest.lakes.size(),"riverFeatures":detail.detail_manifest.rivers.size(),"scope":"New regional native parent and original feature presentation integrated in the continuous campaign. No fine shoreline, lakebed/contact, seam or gameplay certification."}
	await controller.shutdown();await controller.drain_original_producers_for_close()
	finish(report)
