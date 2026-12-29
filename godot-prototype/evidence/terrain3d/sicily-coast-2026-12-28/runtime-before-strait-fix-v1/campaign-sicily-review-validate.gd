extends "res://tools/campaign-fine-stream-validate.gd"
## Actual continuous map, isolated test saves. Approval remains a user decision.
var world
var controller
var witnesses=[]
var performance=[]
var source_hashes={}
func locate(id,lon,lat,distance=2.2,pitch=48.,yaw=70.):
	world.comparison_camera={}
	preload("res://campaign_terrain_review.gd").apply(world,{"id":id,"pose":[lon,lat,distance,pitch,yaw]})
func settle(area="sicily",timeout=180000):
	var began=Time.get_ticks_msec();var stable=0
	while Time.get_ticks_msec()-began<timeout:
		await process_frame
		var ready=controller.presented and controller.area_id==area and not controller.busy and controller.fine_stream.worker==null and controller.view.detail_world.visible_detail_ready()
		if area=="sicily":ready=ready and controller.sicily_contacts.refreshes>0
		stable=stable+1 if ready else 0
		if stable>=12 and Time.get_ticks_msec()-began>750:return true
	return false
func camera_checks(label):
	check(not world.visible and not world.camera.current and controller.presented,label+": native only")
	check(controller.private_authority==controller.view.detail_world.terrain_surface_authority,label+": visible/query authority shared")
	var sample=controller.sample_surface(world.focus.x,world.focus.y)
	check(sample.status=="ready" and absf(world.target.y*1000.-maxf(0.,sample.get("elevation_metres",0.)))<.02,label+": camera targets native surface")
	check(controller.fine_stream.terrain.data.get_regions_active().size()<=4,label+": bounded fine window")
func town_contacts(detail,record):
	var root_node
	for node in detail.town_root.get_children():
		if node.get_meta("source_record").id==record.id:root_node=node;break
	check(root_node!=null,record.name+": source town identity present")
	if root_node==null:return {}
	var houses=[];var bases=[]
	for node in root_node.get_children():
		if node.multimesh.use_colors:houses.append(node)
		else:bases.append(node)
	var count=0;var error=0.;var invalid=0
	for node in houses:
		for index in node.multimesh.instance_count:
			var pose=node.multimesh.get_instance_transform(index);var low=INF;var high=-INF
			for corner in [Vector3(-.56,0,-.57),Vector3(.56,0,-.57),Vector3(-.56,0,.57),Vector3(.56,0,.57)]:
				var point=node.global_transform*(pose.origin+pose.basis*corner)
				var geo=controller.owner_frame.local_to_geo(point);var sample=controller.sample_surface(geo.lon,geo.lat)
				if sample.status!="ready" or sample.land_or_water!="land":invalid+=1;continue
				low=minf(low,sample.elevation_metres);high=maxf(high,sample.elevation_metres)
			var floor_y=(node.global_transform*pose.origin).y
			error=maxf(error,absf(floor_y-high))
			if not bases.is_empty():
				var base=bases[0].multimesh.get_instance_transform(index)
				var top=(bases[0].global_transform*(base.origin+Vector3(0,base.basis.y.length()*.5,0))).y
				var bottom=(bases[0].global_transform*(base.origin-Vector3(0,base.basis.y.length()*.5,0))).y
				if absf(top-floor_y)>.2 or bottom>low+.2:invalid+=1
			count+=1
	check(count>0 and invalid==0 and error<.25,record.name+": house corners and foundations on native land, max error="+str(error)+", invalid="+str(invalid))
	return {"houses":count,"maximumCornerContactErrorMetres":error,"invalid":invalid}
func catana_contacts(detail):
	var count=0;var pairs={};var invalid=0;var error=0.
	for node in detail.city_root.get_children():
		if not node is MultiMeshInstance3D or node.name=="NativeCatanaHouseFoundations":continue
		for index in node.multimesh.instance_count:
			var pose=node.multimesh.get_instance_transform(index);var dimensions=Vector3(pose.basis.x.length(),pose.basis.y.length(),pose.basis.z.length())
			if dimensions==Vector3.ZERO:continue
			var key=str(roundi(pose.origin.x*100000.))+"/"+str(roundi(pose.origin.z*100000.))
			if not pairs.has(key):pairs[key]={}
			if node.multimesh.mesh is PrismMesh:pairs[key].roof=pose;continue
			if dimensions.x<.011 or dimensions.x>.028 or dimensions.z<.013 or dimensions.z>.031 or dimensions.y<.0085 or dimensions.y>.019:continue
			pairs[key].body=pose;var high=-INF
			for x in [-.5,.5]:
				for z in [-.5,.5]:
					var point=node.global_transform*(pose.origin+pose.basis*Vector3(x,-.5,z));var geo=controller.owner_frame.local_to_geo(point)
					var sample=controller.sample_surface(geo.lon,geo.lat)
					if sample.status!="ready" or sample.land_or_water!="land":invalid+=1;continue
					high=maxf(high,sample.elevation_metres)
			var floor_y=(node.global_transform*(pose.origin-Vector3(0,dimensions.y*.5,0))).y
			error=maxf(error,absf(floor_y-high));count+=1
	for pair in pairs.values():
		if not pair.has("body"):continue
		if not pair.has("roof"):invalid+=1;continue
		var expected=pair.body.origin.y+pair.body.basis.y.length()*.5+.002
		if absf(pair.roof.origin.y-expected)>.0002:invalid+=1
	check(count>300 and invalid==0 and error<.25,"Catana: native house footprints, retained paired roofs; max error="+str(error)+", invalid="+str(invalid))
	var streets=detail.city_root.get_node_or_null("NativeCatanaOriginalStreetRoutes")
	var street_error=0.
	if streets!=null:
		for point in streets.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var native_point=streets.global_transform*point;var geo=controller.owner_frame.local_to_geo(native_point);var sample=controller.sample_surface(geo.lon,geo.lat)
			street_error=maxf(street_error,absf(native_point.y-sample.elevation_metres-.15))
	check(streets!=null and street_error<.25,"Catana: three original street routes follow native terrain")
	return {"houses":count,"maximumCornerContactErrorMetres":error,"invalid":invalid,"streetVertexErrorMetres":street_error,"adapter":controller.sicily_contacts.snapshot()}
func measure(name):
	var times=[];var began=Time.get_ticks_usec()
	for frame in 120:
		await process_frame;var now=Time.get_ticks_usec();times.append((now-began)*.001);began=now
	times.sort();var result={"pose":name,"frames":times.size(),"medianFrameMs":times[60],"p95FrameMs":times[114],"drawCalls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"gpu":RenderingServer.get_video_adapter_name()}
	performance.append(result);print("SICILY_FRAME_SAMPLE ",JSON.stringify(result))
func run():
	out="res://evidence/terrain3d/sicily-review/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	for path in ["campaign_native_owner.gd","campaign_native_features.gd","campaign_sicily_contacts.gd","campaign_sicily_labels.gd","campaign_fine_stream.gd","sicily_coastal_map.gd","data/terrain3d/sicily-native/island-coast-v2/manifest.json","tools/campaign-sicily-review-validate.gd"]:source_hashes[path]=FileAccess.get_sha256("res://"+path)
	root.size=Vector2i(1600,900);root.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT;root.content_scale_size=root.size;root.gui_disable_input=true
	world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	world.startup_preparation_requested=false;locate("catana",15.088142,37.502959)
	var model=world.settlements.building_system.model;var initial=model.encode();var model_id=model.get_instance_id()
	controller=preload("res://campaign_native_owner.gd").new();root.add_child(controller);controller.configure(world)
	check(await settle(),"Sicily initialized in actual continuous owner")
	if not controller.presented:await controller.shutdown();await controller.drain_original_producers_for_close();finish({"initializationFailed":true});return
	var camera_id=controller.native_camera.get_instance_id();var world_id=controller.viewport.find_world_3d().get_instance_id();var fine_id=controller.fine_stream.terrain.get_instance_id()
	var records=controller.view.marker_records.duplicate(true);check(records.size()==15,"All 15 original Sicily records retained")
	var approved=records.filter(func(record):return record.approved);check(approved.size()==2,"Two approved anchors; research remains unapproved")
	for record in records:
		var key=record.get("key",record.name.to_snake_case())
		locate(key,record.lon,record.lat)
		check(await settle(),record.name+": scenery and native tile window ready")
		camera_checks(record.name)
		var sample=controller.sample_surface(record.lon,record.lat)
		check(sample.status=="ready" and sample.land_or_water=="land",record.name+": original anchor on native land")
		var detail=controller.view.detail_world
		var contacts=catana_contacts(detail) if key=="catana" else town_contacts(detail,record)
		check(not model.settlements.has(record.id),record.name+": original unconfigured construction eligibility retained")
		var dataset=controller.fine_stream.datasets[controller.fine_stream.active].manifest.id if controller.fine_stream.active>=0 else "parent"
		RenderingServer.force_draw();root.get_texture().get_image().save_png(out+key+".png")
		witnesses.append({"id":record.id,"key":key,"surface":sample,"contacts":contacts,"dataset":dataset,"stream":controller.fine_stream.snapshot()})
		print("SICILY_TOWN_CHECK ",key," contacts=",JSON.stringify(contacts))
		if key=="catana":await measure("catana-close")
	# Native label picking must reach the original model/UI selection, using its
	# actual native projection. Panels/modal guards retain original behavior.
	locate("catana-picking",15.088142,37.502959);check(await settle(),"Return to Catana ready")
	var label
	for item in controller.features.approved:
		if item.source.site.key=="catana":label=item.node;break
	world.campaign_ui.close_panel();await process_frame
	check(label!=null and label.visible,"Catana native label visible")
	world.automation_input_locked=false
	var click=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true;click.position=controller.native_camera.unproject_position(label.position)
	controller._unhandled_input(click);await process_frame
	check(world.selected=="catana" and world.campaign_ui.selected_site.name=="Catana","Native picking opens original Catana panel")
	world.campaign_ui.show_menu();var selected=world.selected;controller._unhandled_input(click);check(world.selected==selected and world.campaign_ui.blocks_camera(),"Modal blocks native picking")
	world.campaign_ui.close_modal();world.campaign_ui.close_panel();world.automation_input_locked=true
	for pitch in [8.,25.,48.,89.]:
		for yaw in [0.,90.,180.,270.]:
			locate("orbit",15.088142,37.502959,2.2,pitch,yaw)
			for frame in 4:await process_frame
			camera_checks("Orbit "+str([pitch,yaw]))
			check(controller.native_camera.get_instance_id()==camera_id and controller.viewport.find_world_3d().get_instance_id()==world_id,"Orbit retains persistent camera/world")
	world.toggle_research(true);await process_frame;await process_frame
	check(controller.features.research.size()==world.research_root.get_child_count() and controller.features.research.size()>0,"Research source eligibility retained")
	world.toggle_research(false);world.water_animation_enabled=false;await process_frame
	var clock=controller.features.water_time;await process_frame;await process_frame
	check(controller.features.water_time==clock,"Native water clock freezes")
	world.water_animation_enabled=true;await process_frame;await process_frame
	check(controller.features.water_time>clock,"Native water clock resumes")
	locate("regional",15.088142,37.502959,8.);check(await settle(),"Regional coast ready");await measure("catana-regional")
	check(controller.fine_stream.datasets[controller.fine_stream.active].manifest.id=="sicily_coast","Regional coast uses actual 25 m native tiles")
	var raster=compare_rasters(controller.fine_stream)
	check(controller.features.ocean_materials.has(controller.fine_stream.terrain.ocean_material.get_instance_id()),"New coast ocean is registered with native water clock and LOD")
	for entry in [["south",15.644,38.024],["sicily",15.305,37.854],["sicily",15.0,37.75]]:
		locate("travel",entry[1],entry[2],1.2 if entry[1]!=15.0 else 22.)
		check(await settle(entry[0]),"Travel ready "+str(entry))
		check(controller.native_camera.get_instance_id()==camera_id and controller.viewport.find_world_3d().get_instance_id()==world_id and controller.fine_stream.terrain.get_instance_id()==fine_id,"Travel retains shared camera/world/fine owner")
		check(not world.visible and not world.camera.current,"Travel keeps reference renderer hidden")
	# Repository-local roundtrip uses a separate model and never a user save.
	check(model.get_instance_id()==model_id and model.encode()==initial,"UI/travel/contact work leaves original model and state intact")
	var save_path=out+"test-development-save.json";FileAccess.open(save_path,FileAccess.WRITE).store_string(model.encode())
	var restored=preload("res://settlement_building_model.gd").new(world.read_json("data/settlement-building-chains.json"))
	check(restored.restore(FileAccess.get_file_as_string(save_path)),"Existing building state restores from isolated file")
	check(JSON.parse_string(restored.encode())==JSON.parse_string(initial),"Save roundtrip preserves all six configured settlements and counters")
	var report={"witnesses":witnesses,"performance":performance,"raster":raster,"controller":controller.snapshot(),"sourceHashes":source_hashes,"scope":"Sicily original records, native contact/picking/camera/modes, isolated state roundtrip and travel. User visual approval remains open; no Sicily construction/ports are invented."}
	await controller.shutdown();await controller.drain_original_producers_for_close();controller.free();world.free();await process_frame;await process_frame
	finish(report)
