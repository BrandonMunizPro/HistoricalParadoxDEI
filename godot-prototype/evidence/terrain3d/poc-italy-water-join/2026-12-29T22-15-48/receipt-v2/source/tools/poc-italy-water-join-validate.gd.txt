extends "res://tools/poc-sicily-land-visibility-validate.gd"
## Actual original-camera water boundary and Sicily material-return regression.
func mean_pixel(image,point):
	var color=Color(0,0,0,0);var center=Vector2i(point)
	for y in range(-3,4):
		for x in range(-3,4):color+=image.get_pixelv(center+Vector2i(x,y))
	return color/49.
func color_distance(a,b):return Vector3(a.r-b.r,a.g-b.g,a.b-b.b).length()
func run():
	out="res://evidence/terrain3d/poc-italy-water-join/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-italy-water-join-validate.gd","res://tools/poc-sicily-land-visibility-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot)
	var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Actual original POC loads Italy water candidate")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	deadline=Time.get_ticks_msec()+360000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original startup completes")
	var state=world.settlements.building_system.model.encode();var camera=world.camera.get_instance_id();var native_shader;var native_values={};var records=[]
	probe_world=world;RenderingServer.frame_pre_draw.connect(capture_native_camera)
	var r=plugin.italy.rect;var g=plugin.frame.local_to_geo(Vector3(r.position.x+64.,0.,r.get_center().y))
	for record in [{"id":"sicily-before","pose":[15.3005,37.8505,1.4,45.,70.]},{"id":"italy-west","pose":[g.lon,g.lat,8.,48.,90.]},{"id":"italy-estuary","pose":[12.235,41.75,3.,38.,95.]},{"id":"sicily-return","pose":[15.3005,37.8505,1.4,45.,70.]},{"id":"italy-west-return","pose":[g.lon,g.lat,8.,48.,90.]}]:
		preload("res://campaign_terrain_review.gd").apply(world,record)
		var stable=0;deadline=Time.get_ticks_msec()+180000
		while Time.get_ticks_msec()<deadline:
			await process_frame;stable=stable+1 if world.is_settled() else 0
			if stable>=20:break
		check(stable>=20,record.id+": original details settle")
		for i in 12:await process_frame
		await RenderingServer.frame_post_draw
		var material=plugin.fine.ocean_material;var entry=plugin.water_lod.entries[material.get_instance_id()];var image=root.get_texture().get_image()
		image.save_png(out+record.id+".png")
		check(plugin.fine.ocean_enabled and not plugin.water_lod.distant,record.id+": actual near plugin ocean clipmap retained")
		if record.id=="sicily-before":
			native_shader=material.shader
			for name in ["height_scale","visible_depth","depth_curve","foam_shore_intensity"]:native_values[name]=material.get_shader_parameter(name)
		elif record.id=="sicily-return":
			check(material.shader==native_shader and entry.detail==native_shader and plugin.italy.water_backup.is_empty(),"Sicily native near-water shader identity restored")
			for name in native_values:check(material.get_shader_parameter(name)==native_values[name],"Sicily native water parameter restored: "+name)
		else:
			check(material.shader==plugin.italy.water_shader and entry.detail==entry.flat,"Italy keeps campaign water shading at near zoom")
			check(material.get_shader_parameter("poc_italy_detail_active")==true and material.get_shader_parameter("poc_italy_height_map")==plugin.italy.height_texture,"Italy water retains authoritative dry-land mask")
			check(is_equal_approx(material.get_shader_parameter("wave_intensity"),world.water_material.get_shader_parameter("wave_intensity")),"Italy uses the same surrounding campaign wave settings")
		var differences=[]
		if record.id.begins_with("italy-west"):
			for i in range(-3,4):
				var p=Vector3(r.position.x,0.,r.get_center().y+float(i)*100.)
				var pixels=[]
				for dx in [-150.,-50.,50.,150.]:pixels.append(project_native(p+Vector3(dx,0,0),image.get_size()))
				var valid=pixels.all(func(q):return Rect2(Vector2(65,145),Vector2(1525,640)).has_point(q))
				check(valid,"West boundary colour samples are inside the original viewport")
				if not valid:continue
				var colors=pixels.map(func(q):return mean_pixel(image,q));var across=color_distance(colors[1],colors[2]);var nearby=maxf(color_distance(colors[0],colors[1]),color_distance(colors[2],colors[3]));var limit=maxf(.04,nearby*2.)
				check(across<=limit,"West water colour change has no excess boundary step")
				differences.append({"across":across,"nearby":nearby,"limit":limit})
		records.append({"id":record.id,"pose":record.pose,"boundaryColors":differences});print("POC_ITALY_WATER_JOIN ",record.id," samples=",differences.size())
	check(world.camera.get_instance_id()==camera and world.settlements.building_system.model.encode()==state,"Original camera and development state retained")
	check(plugin.errors.is_empty() and plugin.render_space.errors.is_empty(),"No product rendering/contact protocol errors")
	for file in hashes:check(FileAccess.get_sha256(file)==hashes[file],"Water join source unchanged: "+file)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"records":records,"scope":"Actual original-boot native ocean retained with campaign shading at Ostia, same-field dry-land mask, west boundary colour steps compared against adjacent water variation, and native Sicily near-water shader/parameters restored after travel. Original camera/state unchanged. Not terrain seam, whole Italy, final FPS or user approval."}
	world.set_process(false);await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	RenderingServer.frame_pre_draw.disconnect(capture_native_camera);probe_world=null;boot.free();await process_frame;await process_frame;RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
