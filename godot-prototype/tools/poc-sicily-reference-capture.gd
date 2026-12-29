extends "res://tools/campaign-native-owner-validate.gd"
var render_drained=false
var reference_camera
var reference_point=Vector3.ZERO
var reference_enabled=false
var reference_drawn=false
var saved_camera=Transform3D.IDENTITY
var last_draw_camera=Transform3D.IDENTITY
func begin_reference_draw():
	if not reference_enabled or reference_drawn:return
	saved_camera=reference_camera.transform;reference_camera.position=reference_point
	reference_camera.force_update_transform();last_draw_camera=reference_camera.global_transform;reference_drawn=true
func end_reference_draw():
	if not reference_drawn:return
	reference_camera.transform=saved_camera;reference_camera.force_update_transform();reference_drawn=false
func render_fence():call_deferred("mark_render_drained")
func mark_render_drained():render_drained=true
func run():
	if not "--poc-plugin-baseline" in OS.get_cmdline_user_args():
		push_error("Reference capture requires explicit --poc-plugin-baseline; never changes the default launcher.");quit(1);return
	out="res://evidence/terrain3d/poc-sicily-reference/"+Time.get_datetime_string_from_system().replace(":","-")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var source_hashes={}
	for file in ["world.tscn","campaign_boot.gd","campaign_boot.tscn","world.gd","northern_italy_world.gd","poc_world.gd","tools/poc-sicily-reference-capture.gd"]:
		source_hashes[file]=FileAccess.get_sha256("res://"+file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot)
	var world;var deadline=Time.get_ticks_msec()+360000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false
		if world.detail_loading==null or not world.detail_loading.covering:break
	check(world!=null and (world.detail_loading==null or not world.detail_loading.covering),"Actual original reference startup completes")
	if world==null:finish({"scope":"Original POC visual baseline; initialization failed"});return
	check(not world.poc_in_place and world.poc_sicily==null,"Explicit reference flag retains original renderer inside original boot")
	var camera_id=world.camera.get_instance_id();var model_before=world.settlements.building_system.model.encode();var records=[]
	var matched="--reference-match-native" in OS.get_cmdline_user_args();var native_points={}
	if matched:
		var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854)
		for file in ["evidence/terrain3d/poc-sicily-in-place/2026-12-28T21-12-10/validation.json","evidence/terrain3d/poc-sicily-regional/2026-12-28T22-32-52/validation.json"]:
			source_hashes[file]=FileAccess.get_sha256("res://"+file)
			var native=JSON.parse_string(FileAccess.get_file_as_string("res://"+file));assert(native.passed)
			for record in native.details.records:
				var point=str_to_var("Vector3"+record.plugin.renderSpace.drawContract.expectedCameraMetres)
				assert(point is Vector3 and point.is_finite())
				native_points[record.id]=frame.local_to_legacy(point)
		reference_camera=world.camera
		RenderingServer.frame_pre_draw.connect(begin_reference_draw);RenderingServer.frame_post_draw.connect(end_reference_draw)
	for record in [{"id":"etna","pose":[15.11,37.7,22.,8.,90.]},{"id":"taormina","pose":[15.3005,37.8505,1.4,45.,70.]},{"id":"catana","pose":[15.088142,37.502959,2.2,47.,-122.]},{"id":"akragas","pose":[13.585475,37.290594,3.,48.,70.]},{"id":"tauromenium","pose":[15.29,37.85,3.,48.,70.]}]:
		preload("res://campaign_terrain_review.gd").apply(world,record)
		if matched:
			var key={"akragas":"town-5c5f9130-5076-5a71-b63a-4a51353c70d9","tauromenium":"town-research-r16-ita-tauromenium"}.get(record.id,record.id)
			assert(native_points.has(key));reference_point=native_points[key];reference_enabled=true
		var stable=0;deadline=Time.get_ticks_msec()+180000
		while Time.get_ticks_msec()<deadline:
			await process_frame;stable=stable+1 if world.is_settled() else 0
			if stable>=20:break
		check(stable>=20,record.id+": original reference detail settles")
		for i in 120:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out+record.id+".png")
		check(world.visible and world.camera.current and world.camera.get_instance_id()==camera_id,record.id+": original live world/camera retained")
		if matched:check(last_draw_camera.origin.distance_to(reference_point)<.00001 and world.camera.fov==42.,record.id+": absolute native reference camera submitted within 1 cm with source FOV")
		records.append({"id":record.id,"pose":record.pose,"fps":Engine.get_frames_per_second(),"fov":world.camera.fov,"logicalViewport":root.get_visible_rect().size,"physicalViewport":root.size,"cameraKm":last_draw_camera if matched else world.camera.global_transform,"absoluteNativeCameraMatched":matched,"surface":world.terrain_surface_authority.sample_surface(world.focus.x,world.focus.y)})
		print("POC_REFERENCE_CAPTURE ",record.id," fps=",Engine.get_frames_per_second())
	check(world.settlements.building_system.model.encode()==model_before,"Reference captures preserve original development state")
	for file in source_hashes:check(source_hashes[file]==FileAccess.get_sha256("res://"+file),"Reference source unchanged: "+file)
	var report={"mode":"explicit_original_renderer_baseline","entry":"res://campaign_boot.tscn","records":records,"sourceHashes":source_hashes,"absoluteNativeCameraMatched":matched,"scope":"Original-POC visual/performance reference only. Optional absolute camera replay binds recorded passing native camera positions; source gameplay/terrain stay original. Diagnostic flag disables the new plugin within the same original boot; the default user launcher remains native in-place."}
	if matched:
		reference_enabled=false;end_reference_draw();RenderingServer.frame_pre_draw.disconnect(begin_reference_draw);RenderingServer.frame_post_draw.disconnect(end_reference_draw)
	world.set_process(false);world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing:await process_frame
	boot.free();await process_frame;await process_frame
	RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	for i in 30:await process_frame
	finish(report)
