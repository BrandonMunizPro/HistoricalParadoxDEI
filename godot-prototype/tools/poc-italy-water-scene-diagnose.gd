extends "res://tools/poc-sicily-land-visibility-validate.gd"
## Full original boot and Roma-to-Ostia history, then isolate source overlays.
func capture(name):
	for i in 6:await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image();image.save_png(out+name+".png");return image
func differences(a,b,pixels):
	var changed=0;var blue=0
	for p in pixels:
		var x=a.get_pixelv(p);var y=b.get_pixelv(p)
		if Vector3(x.r-y.r,x.g-y.g,x.b-y.b).length()>.05:changed+=1
		if y.b>y.r*1.15 and y.g>y.r*1.15:blue+=1
	return {"changed":changed,"blue":blue,"samples":pixels.size()}
func run():
	out="res://evidence/terrain3d/poc-italy-water-scene-diagnostic/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,900)
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-italy-water-scene-diagnose.gd","res://tools/poc-sicily-land-visibility-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot);var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Original campaign initializes the water candidate")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	deadline=Time.get_ticks_msec()+600000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Actual startup completes before review and cleanup")
	var state=world.settlements.building_system.model.encode();var records=[]
	for pose in [{"id":"roma","pose":[12.491258,41.889977,1.5,48.,70.]},{"id":"ostia","pose":[12.235,41.75,3.,38.,95.]}]:
		preload("res://campaign_terrain_review.gd").apply(world,pose);var stable=0;deadline=Time.get_ticks_msec()+360000;var progress=Time.get_ticks_msec()+30000
		while Time.get_ticks_msec()<deadline:
			await process_frame;stable=stable+1 if world.is_settled() else 0
			if stable>=12:break
			if Time.get_ticks_msec()>progress:print("WATER_SCENE_WAIT ",pose.id);progress=Time.get_ticks_msec()+30000
		check(stable>=12,pose.id+": original producers settle")
		check(world.focus.distance_to(Vector2(pose.pose[0],pose.pose[1]))<.00001 and absf(world.distance-pose.pose[2])<.0001,pose.id+": actual requested focus and distance retained")
		await capture(pose.id);print("WATER_SCENE_VIEW ",pose.id)
	world.process_mode=Node.PROCESS_MODE_DISABLED;plugin.process_mode=Node.PROCESS_MODE_ALWAYS;plugin.set_process(false)
	probe_world=world;RenderingServer.frame_pre_draw.connect(capture_native_camera)
	var full=await capture("ostia-held");var pixels=[];var r=plugin.italy.rect
	for y in 64:
		for x in 64:
			var p=Vector3(lerpf(r.position.x,r.end.x,(x+.37)/64.),0.,lerpf(r.position.y,r.end.y,(y+.61)/64.))
			if plugin.italy.height_at(p)>=-.05:continue
			var pixel=project_native(p,full.get_size())
			if Rect2(Vector2(70,150),Vector2(1450,600)).has_point(pixel):pixels.append(Vector2i(pixel))
	check(pixels.size()>=8,"Actual review includes projected source-field sea witnesses")
	var roots=[]
	for node in world.get_children():
		if node is Node3D and node!=world.camera and node!=world.sun and node!=plugin and node.visible:roots.append(node);node.visible=false
	var isolated=await capture("native-only");records.append({"id":"native-only","comparison":differences(full,isolated,pixels)})
	for node in roots:node.visible=true
	for node in roots:
		node.visible=false;var image=await capture("without-"+String(node.name).validate_filename());var delta=differences(full,image,pixels);records.append({"id":str(node.get_path()),"comparison":delta});node.visible=true
		if delta.changed>0:print("WATER_SCENE_OVERLAY ",node.name," ",JSON.stringify(delta))
	check(world.settlements.building_system.model.encode()==state,"Diagnostic retains original campaign development state")
	for file in hashes:check(FileAccess.get_sha256(file)==hashes[file],"Water diagnostic source unchanged: "+file)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"records":records,"pixels":pixels,"scope":"Actual original startup and settled Roma-to-Ostia travel, then held-camera source-root visibility isolation. Diagnostic comparisons locate source overlays that change sea witnesses; not coastal visual acceptance, performance, whole Italy or approval."}
	world.process_mode=Node.PROCESS_MODE_INHERIT;world.set_process(false);await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	RenderingServer.frame_pre_draw.disconnect(capture_native_camera);probe_world=null;boot.free();await process_frame;await process_frame;RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
