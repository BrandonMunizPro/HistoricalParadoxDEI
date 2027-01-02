extends "res://tools/campaign-native-owner-validate.gd"
## Diagnose the observed north frontier with live settled original producers.
var render_drained=false
func render_fence():call_deferred("mark_render_drained")
func mark_render_drained():render_drained=true
func run():
	var baseline="--poc-plugin-baseline" in OS.get_cmdline_user_args();out="res://evidence/terrain3d/poc-italy-north-normal/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-italy-north-normal-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot);var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null or world.get("camera")==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if baseline or (plugin!=null and plugin.native_ready):break
	check(world!=null and (baseline or (plugin!=null and plugin.native_ready)),"Original requested boot mode initializes")
	if world==null or (not baseline and (plugin==null or not plugin.native_ready)):finish({"initializationFailed":true,"baseline":baseline});return
	deadline=Time.get_ticks_msec()+600000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original startup completes before live north review")
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854);var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/poc-italy/ostia-shared-v2/manifest.json"));var r=m.ownershipRectMetres;var rect=Rect2(r[0],r[1],r[2],r[3]);var geo=frame.local_to_geo(Vector3(rect.get_center().x,0.,rect.position.y+64.));var camera=world.camera.get_instance_id();var state=world.settlements.building_system.model.encode();var records=[]
	for distance in [8.,3.]:
		var id="north-"+str(int(distance))+"km";preload("res://campaign_terrain_review.gd").apply(world,{"id":id,"pose":[geo.lon,geo.lat,distance,38.,0.]});var stable=0;deadline=Time.get_ticks_msec()+600000;var progress=Time.get_ticks_msec()+30000
		while Time.get_ticks_msec()<deadline:
			await process_frame;stable=stable+1 if world.is_settled() else 0
			if stable>=20:break
			if Time.get_ticks_msec()>progress:print("NORTH_LIVE_WAIT ",id);progress=Time.get_ticks_msec()+30000
		check(stable>=20,id+": original live terrain, coast and actor producers settle")
		for i in 20:await process_frame
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(out+id+".png")
		check(world.focus.distance_to(Vector2(geo.lon,geo.lat))<.00001 and absf(world.distance-distance)<.0001,id+": actual source camera retains the requested review pose")
		check(world.camera.get_instance_id()==camera and world.settlements.building_system.model.encode()==state,id+": original camera and campaign state retained")
		if not baseline:check(plugin.errors.is_empty() and plugin.render_space.errors.is_empty(),id+": no unsupported original render/contact protocol")
		records.append({"id":id,"pose":[geo.lon,geo.lat,distance,38.,0.],"cameraKm":world.camera.global_transform,"surface":world.terrain_surface_authority.sample_surface(world.focus.x,world.focus.y),"residentTiles":world.resident.keys(),"coastPatch":world.coastal_focus.get("patch_key"),"fps":Engine.get_frames_per_second()});print("NORTH_LIVE_CAPTURE ",id," baseline=",baseline)
	for file in hashes:check(FileAccess.get_sha256(file)==hashes[file],"Live north diagnostic source unchanged: "+file)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"baseline":baseline,"records":records,"scope":"Live original campaign startup/producers at the observed north frontier, same two requested distances. Optional existing --poc-plugin-baseline mode supplies an original-renderer visual reference. Diagnostic captures/technical controls only; no coastline visual acceptance, regional completion or approval."}
	world.set_process(false)
	if plugin!=null:await plugin.shutdown()
	world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	boot.free();await process_frame;await process_frame;RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
