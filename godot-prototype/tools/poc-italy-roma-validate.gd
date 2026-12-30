extends "res://tools/poc-sicily-land-visibility-validate.gd"
## Roma integration in the actual original POC with live source actors/UI.
func run():
	out="res://evidence/terrain3d/poc-italy-roma/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-italy-roma-validate.gd","res://tools/poc-sicily-land-visibility-validate.gd","res://tools/campaign-native-owner-validate.gd","res://data/sites.json","res://data/settlement-presentation.json"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot);var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Native atlas loads inside actual original campaign boot")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	# Startup restores its own saved/preset camera. Finish it before posing; an
	# overview capture must never masquerade as a normal close settlement view.
	deadline=Time.get_ticks_msec()+600000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original startup finishes before camera review")
	probe_world=world;RenderingServer.frame_pre_draw.connect(capture_native_camera)
	var camera_id=world.camera.get_instance_id();var state=world.settlements.building_system.model.encode();var identities={};var records=[];var atlas_ids={};var atlas_publication=-1
	for site in world.sites:
		if site.key in ["roma","ostia","aricia"]:identities[site.key]=site.duplicate(true)
	check(identities.size()==3,"Original Roma/Ostia/Aricia identities retained")
	var poses=[{"id":"roma","pose":[12.491258,41.889977,1.5,48.,70.],"provider":"poc-italy-roma-candidate-v1"},{"id":"roma-tiber","pose":[12.475,41.889,3.,48.,145.],"provider":"poc-italy-roma-candidate-v1"},{"id":"ostia","pose":[12.235,41.75,3.,38.,95.],"provider":"poc-italy-ostia-candidate-v1"},{"id":"unmigrated-gap","pose":[12.37,41.82,1.5,48.,70.],"provider":"campaign-legacy-v1"},{"id":"sicily-etna","pose":[15.11,37.7,22.,8.,90.],"provider":"poc-sicily-candidate-v1"},{"id":"roma-return","pose":[12.491258,41.889977,1.5,48.,70.],"provider":"poc-italy-roma-candidate-v1"}]
	for record in poses:
		preload("res://campaign_terrain_review.gd").apply(world,record);var stable=0;deadline=Time.get_ticks_msec()+600000;var progress=Time.get_ticks_msec()+30000
		while Time.get_ticks_msec()<deadline:
			await process_frame;stable=stable+1 if world.is_settled() else 0
			if stable>=20:break
			if Time.get_ticks_msec()>progress:print("POC_ROMA_WAIT ",record.id," queue=",world.queue.size()," scenery=",world.scenery.is_ready()," settlements=",world.settlements.is_ready()," river=",world.river_building);progress=Time.get_ticks_msec()+30000
		check(stable>=20,record.id+": original live source producers settle")
		for i in 20:await process_frame
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(out+record.id+".png")
		check(world.visible and world.camera.current and world.camera.get_instance_id()==camera_id,record.id+": original visible world/camera retained")
		check(world.focus.distance_to(Vector2(record.pose[0],record.pose[1]))<.00001 and absf(world.distance-record.pose[2])<.0001,record.id+": actual review focus/distance retained after startup")
		check(world.camera.position.distance_to(world.target)<world.distance*1.01 and world.camera.position.distance_to(world.target)>world.distance*.99,record.id+": actual camera is at close review distance rather than the overview")
		check(world.transform==Transform3D.IDENTITY and plugin.fine.global_transform==Transform3D.IDENTITY and plugin.coarse.global_transform==Transform3D.IDENTITY,record.id+": original gameplay units and identity native owners retained")
		var surface=world.terrain_surface_authority.sample_surface(world.focus.x,world.focus.y,true)
		check(surface.status=="ready" and surface.provider==record.provider,record.id+": expected shared source authority")
		check(plugin.max_resident<=4 and plugin.fine.data.get_region_count()<=4,record.id+": native resident budget retained")
		check(plugin.errors.is_empty() and plugin.render_space.errors.is_empty(),record.id+": no unsupported original actor/material/contact protocols")
		if record.provider in ["poc-italy-roma-candidate-v1","poc-italy-ostia-candidate-v1"]:
			check(plugin.roma.active() and plugin.italy.active() and plugin.fine.data.get_region_count()==2,record.id+": separate original fields share exactly two native cells")
			check(plugin.window==Vector2i(-9,-14) and plugin.grid==Vector4(-9,-14,2,1) and plugin.mask.get_width()==2 and plugin.mask.get_height()==1,record.id+": actual fixed 2x1 atlas mask is published")
			check(plugin.fine.clipmap_target==plugin.italy_focus and plugin.italy_focus.global_position.distance_to(plugin.frame.geo_to_local(world.focus.x,world.focus.y))<.1,record.id+": clipmap follows the actual viewed source")
			check(plugin.fine.material.get_shader_param("poc_roma_active")==true and plugin.fine.material.get_shader_param("poc_roma_heights")==plugin.roma.source.texture,record.id+": exact qualified Roma texture reaches native geometry")
			check(plugin.fine.ocean_material.get_shader_parameter("poc_roma_active")==true and plugin.fine.ocean_material.get_shader_parameter("poc_roma_heights")==plugin.roma.source.texture,record.id+": water shares the Roma field dispatcher")
			check(plugin.fine.ocean_material.get_shader_parameter("poc_italy_rect")==plugin.italy.shader_rect() and RenderingServer.material_get_param(plugin.fine.ocean_material.get_rid(),"poc_italy_rect")==plugin.italy.shader_rect(),record.id+": actual rendered water has the current Italy ownership footprint")
			check(plugin.fine.ocean_material.get_shader_parameter("poc_roma_rect")==plugin.roma.shader_rect() and RenderingServer.material_get_param(plugin.fine.ocean_material.get_rid(),"poc_roma_rect")==plugin.roma.shader_rect(),record.id+": actual rendered water has the current Roma ownership footprint")
			var ids={}
			for region in plugin.fine.data.get_regions_active():ids[str(region.location)]=region.get_instance_id()
			if record.id=="roma":atlas_ids=ids;atlas_publication=plugin.publications
			elif record.id in ["roma-tiber","ostia"]:check(ids==atlas_ids and plugin.publications==atlas_publication,record.id+": native maps retain identity without republishing between source fields")
		if record.id=="ostia":
			check(plugin.fine.ocean_enabled,"Actual original-boot Ostia near ocean is enabled")
			plugin.set_process(false);plugin.fine.ocean_enabled=false
			for i in 6:await process_frame
			await RenderingServer.frame_post_draw;var without=root.get_texture().get_image();without.save_png(out+"ostia-without-ocean.png")
			plugin.fine.ocean_enabled=true;plugin.set_process(true)
			for i in 12:await process_frame
			await RenderingServer.frame_post_draw;var with_ocean=root.get_texture().get_image();with_ocean.save_png(out+"ostia-ocean-restored.png")
			var sea=0;var affected=0;var r=plugin.italy.rect
			for y in 64:
				for x in 64:
					var p=Vector3(lerpf(r.position.x,r.end.x,(x+.37)/64.),0.,lerpf(r.position.y,r.end.y,(y+.61)/64.))
					if plugin.italy.height_at(p)>=-.05:continue
					var pixel=project_native(p,with_ocean.get_size())
					if not Rect2(Vector2(70,150),Vector2(1450,600)).has_point(pixel):continue
					sea+=1;var q=Vector2i(pixel);var a=without.get_pixelv(q);var b=with_ocean.get_pixelv(q)
					if Vector3(a.r-b.r,a.g-b.g,a.b-b.b).length()>.02:affected+=1
			check(sea>=8,"Original-boot Ostia view includes actual source-field sea witnesses")
			check(sea>0 and affected>=ceili(sea*.95),"Original-boot native ocean renders at least 95 percent of projected sea witnesses")
			record["seaWitnesses"]=sea;record["waterAffectedWitnesses"]=affected
		if record.provider=="poc-italy-roma-candidate-v1":
			var r=plugin.roma.source.rect;var maximum=0.
			for y in 16:
				for x in 16:
					var p=Vector3(lerpf(r.position.x,r.end.x,(x+.37)/16.),0.,lerpf(r.position.y,r.end.y,(y+.61)/16.));var geo=plugin.frame.local_to_geo(p);var sample=world.terrain_surface_authority.sample_surface(geo.lon,geo.lat,true);var h=plugin.roma.height_at(p)
					if sample.status=="ready":maximum=maxf(maximum,absf(sample.elevation_metres-h))
					check(sample.status=="ready" and sample.provider=="poc-italy-roma-candidate-v1" and absf(sample.elevation_metres-h)<.08,"Resident Roma contacts use the same original native field")
			check(maximum<.08,"Shared Roma field remains within native-coordinate round-trip tolerance")
		check(world.settlements.building_system.model.encode()==state,record.id+": original development state unchanged")
		records.append({"id":record.id,"pose":record.pose,"surface":surface,"cameraKm":world.camera.global_transform,"submittedCameraMetres":plugin.render_space.draw_contract.get("cameraMetres"),"fps":Engine.get_frames_per_second(),"fineResident":plugin.fine.data.get_region_count(),"publications":plugin.publications,"settlements":world.settlements.nodes.keys()});print("POC_ROMA_VIEW ",record.id," fps=",Engine.get_frames_per_second())
	check(world.terrain_surface_authority.regions.is_empty() and world.terrain_surface_authority.additional_candidates.size()==2,"Native source witnesses do not claim approved regional publication")
	check(world.sites.size()==35 and world.research.size()==687,"Original reference inventories retained")
	for file in hashes:check(FileAccess.get_sha256(file)==hashes[file],"Roma proof source unchanged: "+file)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"identities":identities,"records":records,"scope":"Actual original campaign boot with live source actors/UI, Roma original-field native geometry/water/query dispatch, shared fixed two-cell Ostia/Roma atlas, original camera pose checks, gap legacy authority and Sicily travel/return. Not whole Italy, complete rendered land/material/all-zoom/feature acceptance, vegetation/FPS improvement or user approval."}
	world.set_process(false);await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	RenderingServer.frame_pre_draw.disconnect(capture_native_camera);probe_world=null;boot.free();await process_frame;await process_frame;RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
