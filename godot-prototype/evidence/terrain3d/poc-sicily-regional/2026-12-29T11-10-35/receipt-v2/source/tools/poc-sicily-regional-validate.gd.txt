extends "res://tools/campaign-native-owner-validate.gd"
var render_drained=false
func render_fence():call_deferred("mark_render_drained")
func mark_render_drained():render_drained=true
func run():
	out="res://evidence/terrain3d/poc-sicily-regional/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var loaded_hashes={}
	for file in ["world.tscn","run.ps1","poc_world.gd","poc_surface_authority.gd","poc_sicily_plugin.gd","poc_render_space.gd","poc_sicily_ownership.gdshaderinc",preload("res://poc_sicily_plugin.gd").RUNTIME.trim_prefix("res://"),"tools/poc-sicily-regional-validate.gd"]:loaded_hashes[file]=FileAccess.get_sha256("res://"+file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot)
	var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false
		plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Plugin loads in actual original POC boot")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	deadline=Time.get_ticks_msec()+360000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Actual original POC startup completes before camera review")
	if world.detail_loading!=null and world.detail_loading.covering:
		finish({"startupFailed":true,"loading":world.detail_loading.metrics,"plugin":plugin.snapshot()});return
	var original_ids={"world":world.get_instance_id(),"camera":world.camera.get_instance_id(),"city":world.city_root.get_instance_id(),"settlements":world.settlements.root.get_instance_id(),"vegetation":world.vegetation_root.get_instance_id(),"model":world.settlements.building_system.model.get_instance_id()}
	var model_before=world.settlements.building_system.model.encode()
	var records=[]
	var review_poses=[{"id":"etna","pose":[15.11,37.7,22.,8.,90.]},{"id":"taormina","pose":[15.3005,37.8505,1.4,45.,70.]},{"id":"catana","pose":[15.088142,37.502959,2.2,47.,-122.]}]
	if "--regional-towns-first" in OS.get_cmdline_user_args():review_poses.clear()
	for source in world.read_json("data/settlement-presentation.json").records:
		if plugin.owns(source.lon,source.lat):review_poses.append({"id":"town-"+source.id.replace(":","-"),"pose":[source.lon,source.lat,3.,48.,70.]})
	review_poses.append({"id":"strait-sicily","pose":[15.54,38.20,12.,25.,90.]})
	review_poses.append({"id":"west-cape","pose":[12.46,37.80,5.,35.,270.]})
	review_poses.append({"id":"southeast-cape","pose":[15.10,36.69,5.,35.,180.]})
	review_poses.append({"id":"taormina-return","pose":[15.3005,37.8505,1.4,45.,70.]})
	var water_only="--regional-water-only" in OS.get_cmdline_user_args()
	if water_only:
		review_poses=[{"id":"near-coast","pose":[15.3005,37.8505,1.4,45.,70.]},{"id":"strait-sicily","pose":[15.54,38.20,12.,25.,90.]},{"id":"strait-regional","pose":[15.54,38.20,35.,35.,90.]},{"id":"island-regional","pose":[14.1,37.6,80.,48.,90.]},{"id":"island-overview","pose":[14.1,37.6,2800.,48.,90.]},{"id":"taormina-return","pose":[15.3005,37.8505,1.4,45.,70.]}]
	if "--regional-release-smoke" in OS.get_cmdline_user_args():
		review_poses=[{"id":"etna","pose":[15.11,37.7,22.,8.,90.]}]
		check(plugin.runtime_manifest.regionalImplementationComplete and not plugin.runtime_manifest.userApproved and plugin.runtime_manifest.verifiedEvidence.size()==4,"Review-ready runtime binds completed integration evidence while user approval remains open")
	for record in review_poses:
		preload("res://campaign_terrain_review.gd").apply(world,record)
		var stable=0;deadline=Time.get_ticks_msec()+180000;var next_progress=Time.get_ticks_msec()+15000
		while Time.get_ticks_msec()<deadline:
			await process_frame
			stable=stable+1 if world.is_settled() else 0
			if Time.get_ticks_msec()>=next_progress:
				next_progress=Time.get_ticks_msec()+15000
				print("POC_SETTLING ",record.id," queue=",world.queue.size()," scenery_ready=",world.scenery.is_ready()," rivers_busy=",world.river_building," settlements_ready=",world.settlements.is_ready()," bridge=",JSON.stringify(plugin.render_space.snapshot()))
			if stable>=20:break
		check(stable>=20,record.id+": original POC detail settles")
		for i in 120:await process_frame
		RenderingServer.force_draw();root.get_texture().get_image().save_png(out+record.id+".png")
		check(world.visible and world.camera.current and not root.disable_3d,record.id+": original world/camera actually render")
		check(world.camera.get_instance_id()==original_ids.camera and world.city_root.get_instance_id()==original_ids.city and world.settlements.root.get_instance_id()==original_ids.settlements and world.vegetation_root.get_instance_id()==original_ids.vegetation,record.id+": original live feature nodes retained")
		check(plugin.coarse.get_viewport()==root and plugin.fine.get_viewport()==root,record.id+": plugin uses original viewport/world")
		check(plugin.coarse.global_transform==Transform3D.IDENTITY and plugin.fine.global_transform==Transform3D.IDENTITY,record.id+": native terrain remains metre/identity")
		check(world.transform==Transform3D.IDENTITY and not plugin.render_space.drawn,record.id+": km gameplay transform restored after draw")
		var draw=plugin.render_space.draw_contract
		check(draw.parentIdentity and draw.fineIdentity and draw.cameraMetres.distance_to(draw.expectedCameraMetres)<1.,record.id+": native identity and original camera metres submitted together")
		check(plugin.render_space.errors.is_empty(),record.id+": all original visible material protocols supported")
		check(plugin.max_resident<=4,record.id+": fine GPU tiles bounded")
		check(plugin.render_space.snapshot().recentBridgeMeanMs<30.,record.id+": steady draw adapter below 30 ms")
		var sample=world.terrain_surface_authority.sample_surface(world.focus.x,world.focus.y)
		check(sample.status=="ready" and sample.provider=="poc-sicily-candidate-v1" and abs(world.elevation(world.focus.x,world.focus.y)*1000.-sample.elevation_metres)<.01,record.id+": original height queries use rendered native surface")
		var screen=world.camera.unproject_position(world.target)
		check(screen.distance_to(root.get_visible_rect().size*.5)<1.,record.id+": original km camera projection retained")
		records.append({"id":record.id,"plugin":plugin.snapshot(),"fps":Engine.get_frames_per_second(),"cameraScreen":screen,"logicalViewport":root.get_visible_rect().size,"sites":world.sites.size(),"research":world.research.size(),"sourceCatanaNodes":world.city_root.get_child_count()})
		records[-1]["neutralContacts"]=check_live_contacts(world,plugin)
		if water_only:
			check(plugin.coarse.ocean_enabled!=plugin.fine.ocean_enabled,record.id+": exactly one native ocean clipmap owns visible water")
			if plugin.water_lod.distant:
				check(plugin.coarse.ocean_enabled and plugin.coarse.ocean_material.shader==plugin.far_water_shader,record.id+": distant water uses full-envelope native geometry and original POC shading")
				var camera=plugin.proxy_camera.global_position
				var span=plugin.coarse.ocean_mesh_size*pow(2.,plugin.coarse.ocean_mesh_lods-2)*plugin.coarse.ocean_vertex_spacing
				for lon in [12.,15.8]:
					for lat in [36.4,38.35]:
						var point=plugin.frame.geo_to_local(lon,lat)
						check(Vector2(point.x-camera.x,point.z-camera.z).length()<span,record.id+": native ocean geometry covers the full Sicily envelope")
			if record.id in ["strait-sicily","strait-regional"]:
				check(plugin.active>=0 and plugin.datasets[plugin.active].id=="coast",record.id+": detailed native coast remains active at middle zoom")
			var mainland=world.terrain_surface_authority.sample_surface(15.648,38.11)
			check(mainland.status=="ready" and mainland.provider=="campaign-legacy-v1",record.id+": opposite Calabria land retains its original provider")
		if record.id in ["taormina","strait-sicily","west-cape"]:
			for angles in [Vector2(8,0),Vector2(25,180),Vector2(70,270),Vector2(89,90)]:
				var orbit={"id":record.id+"-orbit-"+str(int(angles.x)),"pose":[record.pose[0],record.pose[1],record.pose[2],angles.x,angles.y]}
				preload("res://campaign_terrain_review.gd").apply(world,orbit)
				for i in 12:await process_frame
				await RenderingServer.frame_post_draw
				var contract=plugin.render_space.draw_contract
				check(world.camera.current and world.visible and plugin.coarse.get_viewport()==root and contract.parentIdentity and contract.fineIdentity and contract.cameraMetres.distance_to(contract.expectedCameraMetres)<1.,orbit.id+": original camera and native frame retained through orbit")
				check(plugin.render_space.errors.is_empty() and plugin.max_resident<=4,orbit.id+": bounded native terrain and supported source materials")
				root.get_texture().get_image().save_png(out+orbit.id+".png")
		print("POC_REGIONAL_CAPTURE ",record.id," contacts=",records[-1].neutralContacts)
		FileAccess.open(out+"progress-"+record.id+".json",FileAccess.WRITE).store_string(JSON.stringify({"status":"in_progress","completedStops":records.size(),"plannedStops":review_poses.size(),"checksSoFar":checks,"failuresSoFar":failures,"record":records[-1],"runtimeManifest":plugin.RUNTIME,"wholeRegionImplemented":false,"userApproved":false},"  "))
	check(world.sites.size()==35 and world.research.size()==687,"Original site/reference inventories retained")
	var census=[]
	for source in world.read_json("data/settlement-presentation.json").records:
		if not plugin.owns(source.lon,source.lat):continue
		var matches=world.settlements.records.filter(func(r):return r.id==source.id)
		check(matches.size()==1 and matches[0]==source,"Original Sicily identity/coordinates retained: "+source.name)
		var sample=world.terrain_surface_authority.sample_surface(source.lon,source.lat)
		check(sample.status=="ready","Native query covers original Sicily settlement: "+source.name)
		census.append({"source":source,"surface":sample})
	check(census.size()==15,"All fifteen original Sicily settlement records retained")
	for group in world.catana_contacts:
		var node=group.node.get_ref()
		for index in [0,group.instances.size()-1]:
			var item=group.instances[index];var expected=world.elevation(item.geo.x,item.geo.y)+item.offset
			check(abs(node.multimesh.get_instance_transform(index).origin.y-expected)<.00001,"Original Catana instance follows current native surface")
	var outside=world.terrain_surface_authority.sample_surface(12.4828,41.8931)
	check(outside.status=="ready" and outside.provider=="campaign-legacy-v1" and abs(outside.elevation_metres-world.legacy_surface_elevation(12.4828,41.8931)*1000.)<.01,"Unmigrated Roma retains its actual original terrain provider")
	var ui=world.campaign_ui;var previous=ui.top_collapsed
	ui.top_pull.pressed.emit();check(ui.top_collapsed!=previous,"Original campaign header remains interactive");ui.top_pull.pressed.emit()
	var before_time=world.water_time;world.set_water_animation(false)
	for i in 3:await process_frame
	check(world.water_time==before_time and plugin.coarse.ocean_material.get_shader_parameter("poc_water_time")==before_time,"Original static-water control freezes native plugin water")
	world.set_water_animation(true)
	check(world.settlements.building_system.model.get_instance_id()==original_ids.model and world.settlements.building_system.model.encode()==model_before,"Original development model/state retained")
	check(world.terrain_migration_registry.active.is_empty() and world.terrain_surface_authority.regions.is_empty(),"Development candidate does not falsely publish an approved region")
	var report={"originalNodeIds":original_ids,"records":records,"settlementCensus":census,"runtimeManifest":plugin.RUNTIME,"plugin":plugin.snapshot(),"sourceHashes":{},"scope":"Actual original POC, same live world/camera/feature nodes and viewport, native regional land/water candidate. Island settlement/coast travel and selected orbit witnesses. Whole-region visual approval remains open."}
	for file in loaded_hashes:
		report.sourceHashes[file]=loaded_hashes[file]
		check(loaded_hashes[file]==FileAccess.get_sha256("res://"+file),"Source unchanged during GPU verification: "+file)
	world.set_process(false);await plugin.shutdown()
	# Finish the original game's already-started background producers.
	world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing:await process_frame
	boot.free();await process_frame;await process_frame
	RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	for i in 4:await process_frame
	finish(report)

func check_live_contacts(world,plugin):
	var checked=0;var maximum_error=0.;var witness={}
	for id in world.settlements.nodes:
		var node=world.settlements.nodes[id];var anchor=node.get_meta("anchor",Vector2.ZERO)
		if not plugin.owns(anchor.x,anchor.y):continue
		var mm=node.multimesh
		for index in mm.instance_count:
			var transform=mm.get_instance_transform(index)
			if transform.basis.determinant()==0.:continue
			var geo=world.unproject(transform.origin);var sample=world.terrain_surface_authority.sample_surface(geo.x,geo.y)
			check(sample.status=="ready","Original neutral instance has a ready surface: "+str(id)+"/"+str(index))
			if sample.status!="ready":continue
			var error=abs(transform.origin.y*1000.-sample.elevation_metres)
			if error>maximum_error:maximum_error=error;witness={"id":id,"instance":index,"positionKm":transform.origin,"geo":geo,"surface":sample}
			checked+=1
	check(maximum_error<.1,"Original visible neutral buildings contact current native surface within 10 cm")
	return {"sampledInstances":checked,"maximumErrorMetres":maximum_error,"maximumErrorWitness":witness}
