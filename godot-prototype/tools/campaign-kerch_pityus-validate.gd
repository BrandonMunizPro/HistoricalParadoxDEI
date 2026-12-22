extends "res://tools/campaign-sardinia-validate.gd"
func run():
	out="res://evidence/terrain3d/kerch_pityus-coverage/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1280,800);root.gui_disable_input=true
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world)
	world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	go(world,39.1,44.2,8.)
	var controller=load("res://campaign_native_owner.gd").new();root.add_child(controller);controller.configure(world)
	check(await wait_area(controller,"kerch_pityus"),"Native Kerch to Pityus join route boots")
	if not controller.presented:await controller.shutdown();await controller.drain_original_producers_for_close();finish({"initializationFailed":true,"error":controller.last_error});return
	var view=controller.view;var detail=view.detail_world;var deadline=Time.get_ticks_msec()+120000
	while not detail.visible_detail_ready() and Time.get_ticks_msec()<deadline:await process_frame
	check(detail.visible_detail_ready(),"Original Kerch to Pityus join scenery and rivers ready")
	var expected=[]
	for record in world.read_json("data/settlement-presentation.json").records:
		var p=view.frame.geo_to_local(record.lon,record.lat)
		if view.area_rect.has_point(Vector2(p.x,p.z)):expected.append(record)
	check(view.marker_records==expected and detail.town_records==expected and detail.detail_manifest.settlements==expected,"All canonical frame records/coordinates/statuses retained")
	var routed=expected.filter(func(r):return r.name in ["Phanagoria","Gorgippia","Hermonassa","Pityus"])
	check(routed.size()==4 and routed.all(func(r):return not r.approved),"Four neighboring research records, without promotion")
	check(expected.size()==4 and controller.coarse_stream.terrain.data.get_regions_active().size()==16,"Four canonical frame records and 16 resident native regions")
	for record in routed:check(controller.select_area(Vector2(record.lon,record.lat)).get("id","")==("caucasus_coast" if record.name=="Pityus" else "crimea"),"Existing fresh neighboring route preserved at "+record.name)
	var route_probes=0;var global_land=Image.load_from_file("res://data/global/land.png")
	for iy in 44:
		for ix in 60:
			var g=Vector2(37.525+ix*.05,43.025+iy*.05)
			var x=clampi(roundi((g.x+12.)/87.*(global_land.get_width()-1)),0,global_land.get_width()-1);var y=clampi(roundi((62.-g.y)/50.*(global_land.get_height()-1)),0,global_land.get_height()-1)
			if global_land.get_pixel(x,y).r<=.5:continue
			check(controller.select_area(g).get("id","") in ["crimea","kerch_pityus","caucasus_coast"],"Dense land probe has connected regional detail");route_probes+=1
	var lakes=[];var levels=world.read_json("data/regional/lake-levels.json");var triangles=0;var vertex_checks=0
	# Compare against the actual original corrected-ring/hole adapter, not raw JSON.
	for lake in world.read_json("data/lakes.json"):
		var selected=false
		for p in lake.vertices:
			var point=view.frame.legacy_to_local(Vector3(p[0],p[1],p[2]))
			if view.area_rect.has_point(Vector2(point.x,point.z)):selected=true;break
		if not selected:continue
		var record=lake.duplicate(true)
		for p in record.vertices:p[1]=levels.get(str(lake.id),p[1])
		lakes.append(record)
	check(lakes==detail.detail_manifest.lakes,"Actual original corrected lake records/topology/levels retained")
	var actual=detail.inland_lake_node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] if detail.inland_lake_node!=null else PackedVector3Array()
	for lake in lakes:
		for index in lake.indices:
			var p=lake.vertices[index];check(triangles<actual.size() and actual[triangles]==Vector3(p[0],p[1],p[2]),"Actual original corrected water triangle vertex/level");triangles+=1;vertex_checks+=1
	check(triangles==actual.size() and lakes.size()==0,"Original frame contains no lake meshes; no invented inland water")
	var rivers=world.read_json("data/hydrology.json").rivers.filter(func(r):
		var lines=r.geometry.coordinates if r.geometry.type=="MultiLineString" else [r.geometry.coordinates]
		for line in lines:
			for p in line:
				if detail.contains_river_point(p):return true
		return false)
	check(detail.hydrology.rivers==rivers and detail.detail_manifest.rivers==rivers and rivers.size()==0,"Complete original river features retained exactly")
	var sampler=preload("res://kerch_pityus_original_sources.gd").new();sampler.configure({})
	var camera_id=controller.native_camera.get_instance_id();var coarse_id=controller.coarse_stream.terrain.get_instance_id();var records=[];var poses=[]
	poses.append(["west-gap",38.2,44.65,8.]);poses.append(["middle-gap",39.1,44.2,8.]);poses.append(["east-gap",39.4,43.9,8.])
	poses.append(["interior",39.,44.6,8.]);poses.append(["sea-context",39.,43.6,20.]);poses.append(["overview",38.8,44.1,80.])
	for entry in poses:
		go(world,entry[1],entry[2],entry[3])
		for i in 45:await process_frame
		check(controller.presented and controller.area_id=="kerch_pityus","Kerch to Pityus join route at "+entry[0])
		var point=view.frame.geo_to_local(entry[1],entry[2]);var terrain=controller.coarse_stream.terrain;var sample=controller.sample_surface(entry[1],entry[2])
		check(terrain.data.has_regionp(point) and sample.status=="ready","Actual resident native terrain")
		check(absf(sample.elevation_metres-terrain.data.get_surface_height(point))<.001,"Rendered/native queried height agreement")
		var vertex=Vector3(snappedf(point.x,100.),0,snappedf(point.z,100.));var g=view.frame.local_to_geo(vertex);var source=sampler.height_metres(g.lon,g.lat) if sampler.is_land(g.lon,g.lat) else -80.
		check(absf(terrain.data.get_surface_height(vertex)-source)<.002,"Actual original island/central/Pontic source land and height")
		check(controller.native_camera.get_instance_id()==camera_id and terrain.get_instance_id()==coarse_id,"Persistent native owners")
		check(not world.visible and not world.camera.current,"Original renderer hidden")
		check(controller.features.water_lod.distant==(entry[3]>=10.),"Accepted water distance policy")
		if entry[0]=="interior":check(sample.land_or_water=="land" and sample.elevation_metres>0.,"Original interior native land")
		RenderingServer.force_draw();var im=root.get_texture().get_image();im.save_png(out+entry[0].to_lower()+".png")
		if entry[0]=="interior":
			terrain.visible=false;RenderingServer.force_draw();var missing=root.get_texture().get_image();terrain.visible=true;var changed=0
			for y in range(100,600,4):
				for x in range(100,1180,4):
					if im.get_pixel(x,y)!=missing.get_pixel(x,y):changed+=1
			check(changed>100,"Native terrain contributes GPU pixels")
		records.append({"name":entry[0],"sample":sample})
	for angle in [[15.,0.],[48.,180.],[85.,270.]]:
		go(world,39.1,44.2,8.);world.pitch=angle[0];world.view_pitch=angle[0];world.yaw=angle[1];world.view_yaw=angle[1]
		world.camera.position=world.target+Vector3(0,sin(deg_to_rad(angle[0])),cos(deg_to_rad(angle[0]))).rotated(Vector3.UP,deg_to_rad(angle[1]))*8.;world.camera.look_at(world.target)
		for i in 4:await process_frame
		check(controller.presented and controller.area_id=="kerch_pityus" and not world.visible and not world.camera.current,"Arbitrary pitch/yaw stays native")
	var report={"gpu":RenderingServer.get_video_adapter_name(),"records":records,"identities":expected.size(),"newlyRoutedSettlementRecords":0,"corridorLandProbes":route_probes,"lakes":lakes.size(),"lakeVertexChecks":vertex_checks,"rivers":rivers.size()}
	var path=[[37.32,44.89],[37.8,44.75],[38.2,44.65],[38.7,44.45],[39.1,44.2],[39.4,43.9],[39.8,43.55],[40.34,43.16],[41.02,43.0],[40.34,43.16],[39.4,43.9],[38.2,44.65],[37.32,44.89]]
	var traversed=[]
	for g in path:
		var selected=controller.select_area(Vector2(g[0],g[1]),controller.area_id)
		check(not selected.is_empty(),"Connected regional route along coastal traverse")
		if selected.is_empty():continue
		go(world,g[0],g[1],20.);check(await wait_area(controller,selected.id),"Runtime coastal handoff follows overlap retention")
		check(not world.visible and not world.camera.current and controller.sample_surface(g[0],g[1]).status=="ready","Coastal traverse keeps native renderer and resident authority")
		check(controller.region_cache.entries.size()<=2 and controller.coarse_stream.terrain.get_instance_id()==coarse_id and controller.native_camera.get_instance_id()==camera_id,"Bounded cache and persistent camera/coarse owner on traverse")
		traversed.append({"lon":g[0],"lat":g[1],"area":controller.area_id})
	report["traverse"]=traversed
	report["scope"]="Original frontier-source coastal join, four neighboring canonical records, no new settlement routes, zero original lake/river features. Three prior basic-land witnesses and bidirectional Crimea-to-Caucasian-coast traverse verified. Fine shores, contacts, seams, gameplay and full original streamed-parent parity remain uncertified."
	await controller.shutdown();await controller.drain_original_producers_for_close();finish(report)
