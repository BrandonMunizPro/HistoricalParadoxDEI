extends "res://tools/campaign-native-owner-validate.gd"
var render_drained=false
func render_fence():call_deferred("mark_render_drained")
func mark_render_drained():render_drained=true
func region_ids(plugin):
	var ids={}
	for region in plugin.fine.data.get_regions_active():ids[region.location]=region.get_instance_id()
	return ids
func settle(world,plugin,id):
	var until=Time.get_ticks_msec()+180000;var stable=0;var progress=Time.get_ticks_msec()+15000
	while Time.get_ticks_msec()<until:
		await process_frame;stable=stable+1 if world.is_settled() and plugin.vegetation.pending.is_empty() else 0
		if stable>=20:return true
		if Time.get_ticks_msec()>progress:
			progress=Time.get_ticks_msec()+15000;print("POC_ZOOM_SETTLING ",id," source=",plugin.active," publication=",plugin.publications," queue=",world.queue.size())
	return false
func run():
	out="res://evidence/terrain3d/poc-sicily-zoom-continuity/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for path in manifest.bindings:hashes[path]=FileAccess.get_sha256(path)
	hashes["res://tools/poc-sicily-zoom-continuity-validate.gd"]=FileAccess.get_sha256("res://tools/poc-sicily-zoom-continuity-validate.gd")
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot)
	var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Actual original POC plugin loads")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	deadline=Time.get_ticks_msec()+360000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original startup cover completes")
	var camera_id=world.camera.get_instance_id();var model=world.settlements.building_system.model;var state=model.encode();world.set_water_animation(false)
	var records=[];var routes=[{"id":"etna","geo":Vector2(15.11,37.7),"near":22.,"pitch":8.,"yaw":90.},{"id":"taormina","geo":Vector2(15.3005,37.8505),"near":1.4,"pitch":45.,"yaw":70.},{"id":"west","geo":Vector2(12.46,37.8),"near":5.,"pitch":35.,"yaw":270.}]
	for route in routes:
		var first={"id":route.id+"-start","pose":[route.geo.x,route.geo.y,route.near,route.pitch,route.yaw]};preload("res://campaign_terrain_review.gd").apply(world,first)
		check(await settle(world,plugin,route.id),route.id+": original actors and terrain settle before motion")
		var publication=plugin.publications;var authority_revision=world.terrain_surface_authority.publication_revision;var ids=region_ids(plugin)
		var height=world.elevation(route.geo.x,route.geo.y);var root_ids={}
		var cached_native={}
		for key in plugin.vegetation.entries:cached_native[key]=plugin.vegetation.entries[key].node
		for key in world.scenery.local_roots:root_ids[key]=world.scenery.local_roots[key].get_instance_id()
		var distances=[.65,1.4,4.,8.,11.9,12.,12.1,18.,22.,31.,35.,39.9,40.,40.1,60.,80.,119.9,120.,120.1,180.,299.9,300.,300.1,500.,1000.,2800.,8500.,30000.,8500.,2800.,1000.,500.,300.,120.,40.,12.,route.near]
		for step in distances.size():
			var distance=distances[step];var id=route.id+"-"+str(step)
			var pose={"id":id,"pose":[route.geo.x,route.geo.y,distance,route.pitch,route.yaw]};preload("res://campaign_terrain_review.gd").apply(world,pose)
			for frame in 3:
				await process_frame
				check(plugin.publications==publication and world.terrain_surface_authority.publication_revision==authority_revision,id+": zoom retains terrain authority publication")
				check(region_ids(plugin)==ids,id+": zoom retains exact native terrain regions")
				check(plugin.coarse.visible and plugin.fine.visible==(plugin.active>=0) and plugin.max_resident<=4,id+": native terrain stays visible within residency budget")
				check(abs(world.elevation(route.geo.x,route.geo.y)-height)<.00001,id+": geography height remains unchanged across zoom")
				check(plugin.coarse.clipmap_target==plugin.clipmap_focus and plugin.fine.clipmap_target==plugin.clipmap_focus,id+": native geometry follows geography focus")
				check(plugin.render_space.errors.is_empty(),id+": original render protocols remain valid")
				for key in cached_native:
					var source=cached_native[key].get_ref()
					if source!=null and source.is_inside_tree() and not source.is_queued_for_deletion():check(plugin.vegetation.entries.has(key),id+": prepared native vegetation remains resident across zoom")
			if step in [0,8,12,17,22,25,27,36]:
				await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(out+id+".png")
			var survivors=0
			for key in root_ids:
				if world.scenery.local_roots.has(key) and world.scenery.local_roots[key].get_instance_id()==root_ids[key]:survivors+=1
			records.append({"id":id,"distance":distance,"publication":plugin.publications,"authorityRevision":authority_revision,"fineSource":plugin.datasets[plugin.active].id if plugin.active>=0 else "","resident":plugin.fine.data.get_region_count(),"retainedSourceCells":survivors,"initialSourceCells":root_ids.size(),"height":height,"fps":Engine.get_frames_per_second()})
		print("POC_ZOOM_ROUTE_COMPLETE ",route.id," publication=",publication," records=",records.size())
		check(await settle(world,plugin,route.id+"-return"),route.id+": original scene settles after zoom return")
		var native_groups=0
		for region in plugin.coarse.data.get_regions_active():native_groups+=region.get_instances().size()
		check(native_groups>0 and plugin.vegetation.active_count>0,route.id+": actual native vegetation instance data survives zoom return")
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(out+route.id+"-return.png")
		for angles in [Vector2(8,0),Vector2(25,180),Vector2(70,270),Vector2(89,90)]:
			preload("res://campaign_terrain_review.gd").apply(world,{"id":route.id+"-orbit","pose":[route.geo.x,route.geo.y,route.near,angles.x,angles.y]})
			for frame in 5:await process_frame
			check(plugin.publications==publication and region_ids(plugin)==ids,route.id+": orbit retains the same native geography")
			check(world.camera.get_instance_id()==camera_id and world.camera.current and world.visible,route.id+": original live camera and world retained")
	# Traverse the coast's 2x2 window boundaries and verify shared native regions
	# survive each transaction, instead of being cleared and re-created.
	var previous={};var previous_source=-1;var previous_publication=plugin.publications;var overlap_checks=0;var retained_scenery_checks=0
	for lon in [12.46,12.52,12.58,12.64,12.70,12.76,12.82,12.76,12.70,12.64,12.58,12.52,12.46]:
		var previous_scenery={}
		for key in world.scenery.local_roots:
			var cell=world.scenery.local_roots[key]
			if cell.get_meta("ready",false):previous_scenery[key]=cell.get_instance_id()
		preload("res://campaign_terrain_review.gd").apply(world,{"id":"west-pan","pose":[lon,37.8,35.,35.,270.]})
		for frame in 4:await process_frame
		var current=region_ids(plugin)
		if previous_source==plugin.active and previous_publication!=plugin.publications:
			for loc in current:
				if previous.has(loc):check(previous[loc]==current[loc],"Coast pan retains overlapping native region identity");overlap_checks+=1
		previous=current;previous_source=plugin.active;previous_publication=plugin.publications
		for key in previous_scenery:
			if world.scenery.local_roots.has(key):check(world.scenery.local_roots[key].get_instance_id()==previous_scenery[key],"Geographic publication retains ready original scenery cell identity");retained_scenery_checks+=1
		check(plugin.max_resident<=4,"Coast pan remains within four fine tiles")
	check(overlap_checks>0 and plugin.retained_regions>0,"Real coast pan exercises retained native window overlap")
	check(retained_scenery_checks>0 and plugin.scenery_contact_count>0,"Real geographic transitions recontact retained original scenery")
	# Exercise the actual cursor-anchored wheel path as well as fixed-focus poses.
	preload("res://campaign_terrain_review.gd").apply(world,{"id":"wheel-start","pose":[12.46,37.8,5.,35.,270.]})
	var cursor=root.get_visible_rect().size*Vector2(.62,.5)
	for step in 32:
		world.zoom_at(cursor,1./.85 if step<16 else .85)
		for frame in 6:await process_frame
		check(world.camera.current and world.visible and world.camera.get_instance_id()==camera_id,"Real wheel zoom retains original camera/world")
		check(plugin.max_resident<=4 and plugin.coarse.visible,"Real wheel zoom retains bounded native terrain")
		check(plugin.render_space.errors.is_empty(),"Real wheel zoom retains supported source render protocols")
		if step in [0,8,15,23,31]:
			await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(out+"wheel-"+str(step)+".png")
	check(model==world.settlements.building_system.model and model.encode()==state,"Original development model/state unchanged")
	check(world.sites.size()==35 and world.research.size()==687,"Original reference inventories retained")
	check(plugin.errors.is_empty(),"No terrain/scenery recontact errors")
	for geo in [Vector2(12.4828,41.8931),Vector2(15.644,38.024)]:check(world.terrain_surface_authority.sample_surface(geo.x,geo.y).provider=="campaign-legacy-v1","Unmigrated Roma/Calabria providers retained")
	for path in hashes:check(FileAccess.get_sha256(path)==hashes[path],"Source unchanged during continuity run: "+path)
	var report={"runtimeManifest":runtime,"records":records,"sourceHashes":hashes,"wheelZoomSteps":32,"retainedNativeRegions":plugin.retained_regions,"uploadedNativeRegions":plugin.uploaded_regions,"panOverlapChecks":overlap_checks,"retainedSceneryChecks":retained_scenery_checks,"sceneryContacts":plugin.scenery_contact_count,"scope":"Actual original POC with original actor producers active: continuous zoom sweeps, threshold crossings, return, orbit, geographic window pan and real cursor-anchored wheel zoom. Native geography/authority stay resident across fixed-focus zoom; ready original scenery cells recontact across geographic publications. No user approval implied."}
	world.set_process(false);await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing:await process_frame
	boot.free();await process_frame;await process_frame
	RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
