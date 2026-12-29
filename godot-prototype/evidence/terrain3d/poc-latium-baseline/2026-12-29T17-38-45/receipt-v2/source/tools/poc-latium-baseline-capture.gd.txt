extends "res://tools/campaign-native-owner-validate.gd"
## Baseline in the real original POC, not a regional replacement scene.
var render_drained=false
func render_fence():call_deferred("mark_render_drained")
func mark_render_drained():render_drained=true
func run():
	out="res://evidence/terrain3d/poc-latium-baseline/"+Time.get_datetime_string_from_system().replace(":","-")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME
	var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-latium-baseline-capture.gd","res://data/settlement-presentation.json","res://data/sites.json"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot)
	var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false
		plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Original boot retains approved Sicily implementation")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	var camera_id=world.camera.get_instance_id();var state=world.settlements.building_system.model.encode();var records=[];var identities={}
	for site in world.sites:
		if site.key in ["roma","ostia","aricia"]:identities[site.key]=site.duplicate(true)
	check(identities.size()==3,"All three original pilot identities are present")
	deadline=Time.get_ticks_msec()+360000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original POC startup completes")
	var poses=[]
	for key in ["roma","ostia","aricia"]:
		if not identities.has(key):continue
		var site=identities[key];poses.append({"id":key,"pose":[site.lon,site.lat,1.5,48.,70.]})
	poses.append({"id":"ostia-estuary","pose":[12.235,41.75,3.,38.,95.]})
	poses.append({"id":"tiber-corridor","pose":[12.37,41.82,25.,48.,70.]})
	for record in poses:
		preload("res://campaign_terrain_review.gd").apply(world,record)
		var stable=0;deadline=Time.get_ticks_msec()+180000;var progress=Time.get_ticks_msec()+15000
		while Time.get_ticks_msec()<deadline:
			await process_frame;stable=stable+1 if world.is_settled() else 0
			if stable>=20:break
			if Time.get_ticks_msec()>=progress:print("POC_LATIUM_SETTLING ",record.id);progress=Time.get_ticks_msec()+15000
		check(stable>=20,record.id+": original detail settles")
		for frame in 30:await process_frame
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(out+record.id+".png")==OK,record.id+": capture saved")
		check(world.visible and world.camera.current and world.camera.get_instance_id()==camera_id,record.id+": original visible camera/world retained")
		check(world.transform==Transform3D.IDENTITY and not plugin.render_space.drawn,record.id+": original gameplay units restored")
		check(not plugin.owns(world.focus.x,world.focus.y),record.id+": Sicily ownership does not expand into Latium")
		var surface=world.terrain_surface_authority.sample_surface(world.focus.x,world.focus.y)
		check(surface.status=="ready" and surface.provider=="campaign-legacy-v1",record.id+": original Latium surface remains authoritative")
		check(plugin.render_space.errors.is_empty(),record.id+": supported original render protocols")
		records.append({"id":record.id,"pose":record.pose,"fps":Engine.get_frames_per_second(),"surface":surface,"cameraKm":world.camera.global_transform,"submittedCameraMetres":plugin.render_space.draw_contract.get("cameraMetres"),"sceneryCells":world.scenery.roots.size()+world.scenery.local_roots.size(),"settlementKeys":world.settlements.nodes.keys()})
		print("POC_LATIUM_BASELINE ",record.id," fps=",Engine.get_frames_per_second())
	check(world.settlements.building_system.model.encode()==state,"Original development state unchanged")
	check(world.sites.size()==35 and world.research.size()==687,"Original reference inventories retained")
	check(plugin.errors.is_empty(),"Approved Sicily baseline has no plugin errors")
	for file in hashes:check(hashes[file]==FileAccess.get_sha256(file),"Source unchanged during baseline: "+file)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"identities":identities,"records":records,"gpu":RenderingServer.get_video_adapter_name(),"scope":"Pre-migration Latium baseline in actual original campaign_boot with approved Sicily v30 retained. Roma/Ostia/Aricia, estuary and corridor remain original terrain; no Latium native integration, approval or performance target claimed."}
	world.set_process(false);await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing:await process_frame
	boot.free();await process_frame;await process_frame
	RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
