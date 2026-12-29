extends "res://tools/campaign-native-owner-validate.gd"
var render_drained=false
func render_fence():call_deferred("mark_render_drained")
func mark_render_drained():render_drained=true
func run():
	out="res://evidence/terrain3d/poc-sicily-in-place/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var loaded_hashes={}
	for file in ["world.tscn","run.ps1","poc_world.gd","poc_surface_authority.gd","poc_sicily_plugin.gd","poc_render_space.gd","poc_sicily_ownership.gdshaderinc",preload("res://poc_sicily_plugin.gd").RUNTIME.trim_prefix("res://"),"tools/poc-sicily-in-place-validate.gd"]:loaded_hashes[file]=FileAccess.get_sha256("res://"+file)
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
	for record in [{"id":"etna","pose":[15.11,37.7,22.,8.,90.]},{"id":"taormina","pose":[15.3005,37.8505,1.4,45.,70.]},{"id":"catana","pose":[15.088142,37.502959,2.2,47.,-122.]}]:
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
		print("POC_IN_PLACE_CAPTURE ",record.id)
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
	var report={"originalNodeIds":original_ids,"records":records,"settlementCensus":census,"runtimeManifest":plugin.RUNTIME,"plugin":plugin.snapshot(),"sourceHashes":{},"scope":"Actual original POC, same live world/camera/feature nodes and viewport, native regional land/water candidate. Regional completion, final contact/feature/visual approval remain open."}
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
