extends "res://tools/poc-sicily-land-visibility-validate.gd"
## Compare cached and original coast frustum decisions through actual camera moves.
func image_difference(a,b):
	if a.get_data()==b.get_data():return {"maximum":0.,"differentPixels":0}
	var maximum=0.;var different=0
	for y in a.get_height():
		for x in a.get_width():
			var ca=a.get_pixel(x,y);var cb=b.get_pixel(x,y);var error=Vector3(ca.r-cb.r,ca.g-cb.g,ca.b-cb.b).length();maximum=maxf(maximum,error)
			if error>.001:different+=1
	return {"maximum":maximum,"differentPixels":different}
func capture(plugin,enabled,name):
	plugin.render_space.coast_view_cache.enabled=enabled
	for i in 10:await process_frame
	await RenderingServer.frame_post_draw;var image=root.get_texture().get_image();image.save_png(out+name+".png");return image
func run():
	out="res://evidence/terrain3d/poc-coast-view-render/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-coast-view-render-validate.gd","res://tools/poc-sicily-land-visibility-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot);var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Original campaign initializes the exact coast-cache candidate")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	deadline=Time.get_ticks_msec()+600000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original startup completes before coast comparisons")
	preload("res://campaign_terrain_review.gd").apply(world,{"id":"coast-start","pose":[12.235,41.75,3.,38.,95.]});var stable=0;deadline=Time.get_ticks_msec()+600000
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if world.is_settled() else 0
		if stable>=20:break
	check(stable>=20,"Original coastal source actors settle before controlled comparisons")
	var state=world.settlements.building_system.model.encode();var camera_id=world.camera.get_instance_id();var time_scale=Engine.time_scale
	world.process_mode=Node.PROCESS_MODE_DISABLED;plugin.process_mode=Node.PROCESS_MODE_ALWAYS;plugin.set_process(false);Engine.time_scale=0.
	var a=await capture(plugin,false,"stability-a");var b=await capture(plugin,false,"stability-b");var stability=image_difference(a,b);check(stability.maximum<=.01,"Held original coastal scene is stable before cached/uncached comparison")
	var records=[];var total_hits=0;var maximum=0.;var rect=plugin.italy.rect
	if stability.maximum<=.01:
		for edge in ["west","east","north","south"]:
			for shift in [-64.,0.,64.]:
				var point=Vector3(rect.position.x+shift if edge=="west" else rect.end.x+shift,0.,rect.get_center().y) if edge in ["west","east"] else Vector3(rect.get_center().x,0.,rect.position.y+shift if edge=="north" else rect.end.y+shift);var geo=plugin.frame.local_to_geo(point)
				var yaw=90. if edge=="west" else (270. if edge=="east" else (0. if edge=="north" else 180.));var id=edge+"-"+str(int(shift))
				preload("res://campaign_terrain_review.gd").apply(world,{"id":id,"pose":[geo.lon,geo.lat,8.,38.,yaw]});world.camera.near=.2;world.camera.far=500.;world.political_map.update();plugin._process(0.)
				var uncached=await capture(plugin,false,id+"-uncached");var cached=await capture(plugin,true,id+"-cached");var delta=image_difference(uncached,cached);maximum=maxf(maximum,delta.maximum);total_hits+=plugin.render_space.coast_view_cache.hits
				check(delta.maximum<=.01,id+": cached source coast visibility matches original rendered pixels")
				check(plugin.errors.is_empty() and plugin.render_space.errors.is_empty(),id+": original rendering/contact protocols remain supported")
				check(plugin.max_resident<=4 and plugin.fine.data.get_region_count()<=4,id+": native residency remains bounded during camera moves")
				records.append({"id":id,"focus":world.focus,"distanceKm":world.distance,"difference":delta,"coastFrustumTests":plugin.render_space.timings.get("coastFrustumTests",-1),"coastFrustumHits":plugin.render_space.timings.get("coastFrustumHits",0),"cameraKm":world.camera.global_transform});print("COAST_VIEW_RENDER ",id," max_rgb=",delta.maximum)
		check(total_hits>0,"Actual static encoded-coast chunks use the stationary-view cache")
	check(world.camera.get_instance_id()==camera_id and world.settlements.building_system.model.encode()==state,"Original camera identity and development state retained")
	for file in hashes:check(FileAccess.get_sha256(file)==hashes[file],"Rendered coast comparison source unchanged: "+file)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"records":records,"maximumRgbDifference":maximum,"stabilityControl":stability,"scope":"Actual original startup and settled coastal actors/UI, then held source producers and shader clock. Cached versus original static-coast frustum rendering at twelve camera positions crossing all four native focus edges, with live same native owners/oceans/materials. Not ongoing source streaming, all zooms, all terrain/feature continuity, FPS, Italy completion or approval."}
	Engine.time_scale=time_scale;world.process_mode=Node.PROCESS_MODE_INHERIT;world.set_process(false);await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	boot.free();await process_frame;await process_frame;RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
