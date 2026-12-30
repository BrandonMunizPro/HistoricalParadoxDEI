extends "res://tools/campaign-native-owner-validate.gd"
## Exposed ground and source-mask-aware water joins in the actual original boot.
var render_drained=false
func render_fence():call_deferred("mark_render_drained")
func mark_render_drained():render_drained=true
func run():
	out="res://evidence/terrain3d/poc-italy-frontier/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-italy-frontier-validate.gd","res://tools/campaign-native-owner-validate.gd","res://terrain_legacy_provider.gd"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot)
	var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Actual original POC loads the scoped Ostia witness")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	deadline=Time.get_ticks_msec()+360000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original startup completes")
	var state=world.settlements.building_system.model.encode();var camera=world.camera.get_instance_id()
	var rect=plugin.italy.rect;var center=rect.get_center();var records=[];var maximum=0.;var sign_changes=0
	for edge in ["west","east","north","south"]:
		# Keep focus just inside ownership so the actual bounded native dataset
		# stays resident while viewing both sides of each boundary.
		var focus=Vector2(rect.position.x+64.,center.y) if edge=="west" else Vector2(rect.end.x-64.,center.y) if edge=="east" else Vector2(center.x,rect.position.y+64.) if edge=="north" else Vector2(center.x,rect.end.y-64.)
		var geo=plugin.frame.local_to_geo(Vector3(focus.x,0.,focus.y))
		preload("res://campaign_terrain_review.gd").apply(world,{"id":"ostia-seam-"+edge,"pose":[geo.lon,geo.lat,8.,48.,0. if edge=="north" else 180. if edge=="south" else 90. if edge=="west" else 270.]})
		var stable=0;deadline=Time.get_ticks_msec()+180000
		while Time.get_ticks_msec()<deadline:
			await process_frame;stable=stable+1 if world.is_settled() else 0
			if stable>=20:break
		check(stable>=20,edge+": original details settle")
		check(plugin.italy.active(),edge+": same native Ostia owner is active")
		var samples=[];var largest=0.;var changes=0
		var normal=Vector2.LEFT if edge=="west" else Vector2.RIGHT if edge=="east" else Vector2.UP if edge=="north" else Vector2.DOWN
		for i in range(1,65):
			var fraction=float(i)/65.;var p=Vector2(rect.position.x if edge=="west" else rect.end.x,lerpf(rect.position.y,rect.end.y,fraction)) if edge in ["west","east"] else Vector2(lerpf(rect.position.x,rect.end.x,fraction),rect.position.y if edge=="north" else rect.end.y)
			var local=Vector3(p.x,0.,p.y);var g=plugin.frame.local_to_geo(local)
			var legacy=world.terrain_surface_authority.providers["campaign-legacy-v1"].sample_surface(g.lon,g.lat)
			var native_height=plugin.italy.height_at(local);var land=plugin.italy.frontier.source_land(g.lon,g.lat);var gap=absf(native_height-legacy.elevation_metres) if land else 0.
			check(legacy.status=="ready" and is_finite(native_height) and is_finite(gap),edge+": finite same-coordinate boundary samples")
			var inside=p-normal;var outside=p+normal
			var gi=plugin.frame.local_to_geo(Vector3(inside.x,0.,inside.y));var go=plugin.frame.local_to_geo(Vector3(outside.x,0.,outside.y))
			check(world.terrain_surface_authority.sample_surface(gi.lon,gi.lat).provider=="poc-italy-ostia-candidate-v1" and world.terrain_surface_authority.sample_surface(go.lon,go.lat).provider=="campaign-legacy-v1",edge+": ownership switches at the actual boundary")
			largest=maxf(largest,gap)
			if (native_height>=0.)!=land:changes+=1
			samples.append({"geo":[g.lon,g.lat],"nativeMetres":native_height,"outsideProviderMetres":legacy.elevation_metres,"gapMetres":gap})
		check(largest<=1.,edge+": exposed boundary surfaces agree within 1 metre")
		check(changes==0,edge+": effective boundary classification agrees with original source mask")
		maximum=maxf(maximum,largest);sign_changes+=changes
		for i in 8:await process_frame
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(out+edge+".png")
		records.append({"edge":edge,"maximumGapMetres":largest,"materialSignChanges":changes,"samples":samples});print("POC_ITALY_SEAM ",edge," gap_metres=",largest," sign_changes=",changes)
	check(world.camera.get_instance_id()==camera and world.settlements.building_system.model.encode()==state,"Original camera and development state retained")
	for file in hashes:check(FileAccess.get_sha256(file)==hashes[file],"Seam audit source unchanged: "+file)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"maximumGapMetres":maximum,"materialSignChanges":sign_changes,"records":records,"scope":"Actual original-boot Ostia frontier, 64 same-coordinate exposed native/original-provider samples per edge with fixed 1 m tolerance and effective boundary land/water classification versus the original source mask. Underwater native heights are not compared to the original positive CPU clamp. Four original-camera edge captures. Does not establish full edge pixel continuity, all zoom/pan, harbor access, whole Italy quality or approval."}
	world.set_process(false);await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	boot.free();await process_frame;await process_frame;RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
