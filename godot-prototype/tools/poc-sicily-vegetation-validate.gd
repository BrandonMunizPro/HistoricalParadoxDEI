extends "res://tools/campaign-native-owner-validate.gd"
var render_drained=false
func render_fence():call_deferred("mark_render_drained")
func mark_render_drained():render_drained=true
func run():
	out="res://evidence/terrain3d/poc-sicily-vegetation/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var manifest=preload("res://poc_sicily_plugin.gd").RUNTIME
	var bound=JSON.parse_string(FileAccess.get_file_as_string(manifest));var before={}
	for path in bound.bindings:before[path]=FileAccess.get_sha256(path)
	before["res://tools/poc-sicily-vegetation-validate.gd"]=FileAccess.get_sha256("res://tools/poc-sicily-vegetation-validate.gd")
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot)
	var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false
		plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Plugin loads in original POC boot")
	var foliage=plugin.vegetation
	deadline=Time.get_ticks_msec()+360000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original POC startup cover completes")
	var original_camera=world.camera.get_instance_id();var model=world.settlements.building_system.model;var state=model.encode()
	var records=[]
	for record in [{"id":"etna","pose":[15.11,37.7,22.,8.,90.]},{"id":"taormina","pose":[15.3005,37.8505,1.4,45.,70.]},{"id":"woodland-close","pose":[15.265,37.835,.65,35.,70.]},{"id":"woodland-orbit","pose":[15.265,37.835,.65,65.,-60.]},{"id":"coarse","pose":[15.11,37.7,80.,35.,70.]},{"id":"return-close","pose":[15.265,37.835,.65,35.,70.]}]:
		preload("res://campaign_terrain_review.gd").apply(world,record)
		deadline=Time.get_ticks_msec()+180000;var stable=0;var progress=Time.get_ticks_msec()+15000
		while Time.get_ticks_msec()<deadline:
			await process_frame
			stable=stable+1 if world.is_settled() and foliage.pending.is_empty() else 0
			if Time.get_ticks_msec()>progress:
				progress=Time.get_ticks_msec()+15000;print("POC_VEGETATION_SETTLING ",record.id," stable=",stable," queue=",world.queue.size()," scenery=",world.scenery.is_ready()," ",JSON.stringify(foliage.snapshot()))
			if stable>=40:break
		check(stable>=40,record.id+": original producers and native foliage finish")
		for i in 60:await process_frame
		RenderingServer.force_draw();root.get_texture().get_image().save_png(out+record.id+".png")
		check(world.visible and world.camera.current and world.camera.get_instance_id()==original_camera,record.id+": same original visible world and camera")
		check(plugin.coarse.global_transform==Transform3D.IDENTITY and world.transform==Transform3D.IDENTITY,record.id+": native metres and gameplay km retained")
		check(foliage.active_count>0 and plugin.coarse.instancer.mode==1,record.id+": real Terrain3D instances replace source vegetation")
		check(foliage.errors.is_empty() and plugin.render_space.errors.is_empty(),record.id+": no foliage or render protocol errors")
		var checked=0;var local=0;var coarse=0;var native_total=0
		for region in plugin.coarse.data.get_regions_active():
			var instances=region.get_instances()
			# Persist the plugin's own data shape, separately from manager counters.
			for mesh_id in instances:native_total+=1
		check(native_total>0,record.id+": Terrain3DRegion contains actual native instance groups")
		for entry in foliage.entries.values():
			var node=entry.node.get_ref();check(node!=null,record.id+": live source batch retained")
			if node==null:continue
			if entry.slot>=0 and foliage.assets[entry.slot].get_meta("stand"):coarse+=entry.poses.size()
			else:local+=entry.poses.size()
			for j in entry.hidden.size():
				var item=entry.hidden[j];var source_pose=node.multimesh.get_instance_transform(item.index)
				check(source_pose.basis.determinant()==0.,record.id+": source card hidden exactly once")
				var pose=entry.poses[j];var geo=plugin.frame.local_to_geo(pose.origin)
				check(plugin.owns(geo.lon,geo.lat),record.id+": replacement is inside Sicily ownership")
				var expected=plugin.frame.legacy_to_local(node.global_transform*item.pose.origin)
				check(Vector2(pose.origin.x-expected.x,pose.origin.z-expected.z).length()<.1,record.id+": original scatter X/Z preserved")
				if j%31==0:
					var sample=world.terrain_surface_authority.sample_surface(geo.lon,geo.lat)
					check(sample.status=="ready" and abs(sample.elevation_metres-pose.origin.y)<.5,record.id+": root contacts shared rendered ground")
				checked+=1
		check(checked==foliage.active_count,record.id+": hidden source count equals native original-anchor count")
		for slot in foliage.assets:
			var asset=foliage.assets[slot]
			check(asset.get_lod_count()==(2 if asset.get_meta("stand") else 3),record.id+": native tree asset has expected LOD levels")
			if not asset.get_meta("stand"):check(asset.get_mesh(0).get_surface_count()<=5,record.id+": detailed tree surfaces bounded")
		check(plugin.max_resident<=4,record.id+": original fine streaming budget retained")
		records.append({"id":record.id,"pose":record.pose,"foliage":foliage.snapshot(),"localAnchors":local,"coarseGroves":coarse,"nativeRegionMeshGroups":native_total,"fps":Engine.get_frames_per_second(),"plugin":plugin.snapshot()})
		print("POC_VEGETATION_CAPTURE ",record.id," ",JSON.stringify(foliage.snapshot()))
	check(model==world.settlements.building_system.model and model.encode()==state,"Original development model and state unchanged")
	check(world.terrain_surface_authority.sample_surface(12.4828,41.8931).provider=="campaign-legacy-v1","Roma retains original provider")
	check(world.terrain_surface_authority.sample_surface(15.644,38.024).provider=="campaign-legacy-v1","Calabria retains original provider")
	check(world.sites.size()==35 and world.research.size()==687,"Original site and research inventories retained")
	world.set_water_animation(false);var frozen_time=world.water_time
	for i in 5:await process_frame
	check(world.water_time==frozen_time,"Original static-water clock retained")
	for material in foliage.materials:check(material.get_shader_parameter("foliage_time")==frozen_time,"Native foliage follows original frozen clock")
	world.set_water_animation(true)
	world.political_map.enabled=true;world.political_map.blend=1.
	foliage.tick()
	for asset in foliage.assets.values():check(not asset.enabled,"Native vegetation hides in full political presentation")
	world.political_map.enabled=false;world.political_map.blend=0.;foliage.tick()
	for asset in foliage.assets.values():check(asset.enabled,"Native vegetation restores after political presentation")
	for path in before:check(before[path]==FileAccess.get_sha256(path),"Bound source unchanged during actual-boot verification: "+path)
	var report={"runtimeManifest":manifest,"records":records,"sourceHashes":before,"scope":"Original campaign boot; Sicily native vegetation replacement, exact anchors, shared-surface contacts, LODs, orbit, coarse zoom and return. User approval remains open."}
	world.set_process(false);await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing:await process_frame
	boot.free();await process_frame;await process_frame
	RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	for i in 4:await process_frame
	finish(report)
