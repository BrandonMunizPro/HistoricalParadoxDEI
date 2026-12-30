extends "res://tools/campaign-native-owner-validate.gd"
var render_drained=false
func render_fence():call_deferred("mark_render_drained")
func mark_render_drained():render_drained=true
func run():
	out="res://evidence/terrain3d/poc-italy-ostia/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for path in manifest.bindings:hashes[path]=FileAccess.get_sha256(path)
	hashes["res://tools/poc-italy-ostia-validate.gd"]=FileAccess.get_sha256("res://tools/poc-italy-ostia-validate.gd")
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot)
	var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Native plugin loads inside actual original boot")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	deadline=Time.get_ticks_msec()+360000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original startup completes")
	var identity=world.camera.get_instance_id();var state=world.settlements.building_system.model.encode();var records=[];var land=0;var water=0
	for record in [{"id":"ostia","pose":[12.289357418323796,41.753575752221614,1.5,48.,70.]},{"id":"ostia-estuary","pose":[12.235,41.75,3.,38.,95.]},{"id":"sicily-etna","pose":[15.11,37.7,22.,8.,90.]},{"id":"ostia-return","pose":[12.235,41.75,3.,38.,95.]}]:
		preload("res://campaign_terrain_review.gd").apply(world,record)
		var stable=0;deadline=Time.get_ticks_msec()+180000;var next_progress=Time.get_ticks_msec()+15000
		while Time.get_ticks_msec()<deadline:
			await process_frame;stable=stable+1 if world.is_settled() else 0
			if stable>=20:break
			if Time.get_ticks_msec()>=next_progress:print("POC_ITALY_SETTLING ",record.id);next_progress=Time.get_ticks_msec()+15000
		check(stable>=20,record.id+": original details settle")
		for i in 30:await process_frame
		await RenderingServer.frame_post_draw;check(root.get_texture().get_image().save_png(out+record.id+".png")==OK,record.id+": screenshot saved")
		check(world.visible and world.camera.current and world.camera.get_instance_id()==identity,record.id+": original camera/world retained")
		check(world.transform==Transform3D.IDENTITY and plugin.coarse.transform==Transform3D.IDENTITY and plugin.fine.transform==Transform3D.IDENTITY,record.id+": original gameplay units and identity native nodes retained")
		check(plugin.fine.data.get_region_count()<=4 and plugin.max_resident<=4,record.id+": shared four-region budget retained")
		var surface=world.terrain_surface_authority.sample_surface(world.focus.x,world.focus.y)
		check(surface.provider==("poc-sicily-candidate-v1" if record.id=="sicily-etna" else "poc-italy-ostia-candidate-v1"),record.id+": correct authoritative native provider")
		check(plugin.render_space.errors.is_empty() and plugin.errors.is_empty(),record.id+": no unsupported rendering or contact errors")
		if record.id!="sicily-etna":
			check(plugin.italy.active() and plugin.fine.region_size==2048 and plugin.fine.vertex_spacing==16.,record.id+": actual bounded Italy derivative is resident")
			check(plugin.fine.clipmap_target==plugin.italy_focus and plugin.italy_focus.global_position.distance_to(plugin.frame.geo_to_local(world.focus.x,world.focus.y))<.1,record.id+": fine clipmaps track viewed Italy geography")
			check(plugin.fine.material.get_shader_param("poc_italy_rect").z>0.,record.id+": rendered Italy ownership is active")
			check(plugin.fine.ocean_material.get_shader_parameter("poc_italy_rect").z>0. and plugin.fine.ocean_enabled,record.id+": native water receives Italy ownership")
			check(plugin.fine.ocean_material.get_shader_parameter("poc_italy_detail_active")==true and "poc_italy_height(v_vertex.xz)>=sea_level" in plugin.fine.ocean_material.shader.code,record.id+": water respects authoritative dry land")
			check(plugin.fine.material.get_shader_param("poc_italy_detail_active")==true and plugin.fine.material.get_shader_param("poc_italy_height_map")==plugin.italy.height_texture,record.id+": native shader uses the authoritative lossless 8 m field")
			var r=plugin.italy.rect
			for y in range(2,31,2):
				for x in range(2,31,2):
					var p=Vector3(r.position.x+r.size.x*x/32.,0.,r.position.y+r.size.y*y/32.);var geo=plugin.frame.local_to_geo(p);var sample=world.terrain_surface_authority.sample_surface(geo.lon,geo.lat);var h=plugin.italy.height_at(p)
					check(sample.status=="ready" and sample.provider=="poc-italy-ostia-candidate-v1" and absf(sample.elevation_metres-h)<.08,"Shared rendered/query height at Ostia interior sample")
					if sample.land_or_water=="land":land+=1
					elif sample.land_or_water=="water":water+=1
			records.append({"id":record.id,"pose":record.pose,"provider":surface.provider,"fps":Engine.get_frames_per_second(),"fineRegions":plugin.fine.data.get_region_count(),"publications":plugin.publications})
			# Fixed-focus zoom must not evict terrain or change shared geography.
			var publication=plugin.publications;var revision=world.terrain_publication_revision()
			for distance in [1.4,8.,11.9,12.1,39.9,40.1,120.,300.,2800.,3.]:
				world.distance=distance;world.goal_distance=distance
				for frame in 4:await process_frame
				check(plugin.publications==publication and world.terrain_publication_revision()==revision,"Ostia zoom retains native data and shared authority")
			for pitch in [15.,48.,75.]:
				for yaw in [0.,90.,180.,270.]:
					world.pitch=pitch;world.view_pitch=pitch;world.yaw=yaw;world.view_yaw=yaw
					for frame in 2:await process_frame
					check(plugin.italy.active() and world.camera.current and world.visible,"Italy orbit retains native ground and original camera")
	check(land>0 and water>0,"Real Ostia footprint includes authoritative native land and water")
	for geo in [Vector2(12.491258,41.889977),Vector2(12.673347,41.7214)]:check(world.terrain_surface_authority.sample_surface(geo.x,geo.y).provider=="campaign-legacy-v1","Unmigrated Roma/Aricia provider retained")
	check(world.sites.size()==35 and world.research.size()==687,"Original reference inventories retained")
	check(world.settlements.building_system.model.encode()==state,"Original development state retained")
	check(world.terrain_surface_authority.regions.is_empty() and world.terrain_surface_authority.additional_candidates.size()==1,"Development witness does not claim approved publication")
	for path in hashes:check(FileAccess.get_sha256(path)==hashes[path],"Loaded source unchanged: "+path)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"records":records,"landSamples":land,"waterSamples":water,"scope":"Initial Ostia native witness inside actual original POC, with same camera/world, shared bounded fine owner, native land/water query contacts, fixed-focus zoom/orbit, Sicily travel and return. 16 m native support grid plus lossless 8 m shader/shared-authority height field. Not whole-Italy completion, vegetation improvement, edge-seam or final visual acceptance."}
	world.set_process(false);await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	boot.free();await process_frame;await process_frame;RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
