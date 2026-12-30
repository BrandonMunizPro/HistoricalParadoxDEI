extends "res://tools/poc-sicily-land-visibility-validate.gd"
## Native render isolation in the original world; deliberately skips boot warmup.
func shader_body(original,body):
	var code=original.code;var at=code.find("void fragment(){");assert(at>=0 and code.count("void fragment(){")==1)
	var shader=Shader.new();shader.code=code.substr(0,at)+"void fragment(){"+body+"}\n";return shader
func capture(world,plugin,name,records):
	for i in 8:await process_frame
	await RenderingServer.frame_post_draw;var image=root.get_texture().get_image();image.save_png(out+name+".png")
	var material=plugin.fine.ocean_material;var values={}
	for key in ["_target_pos","_mesh_size","_vertex_spacing","_vertex_density","_subdiv","sea_level","camera_distance","poc_italy_detail_active","poc_roma_active","poc_origin_km","poc_italy_rect","poc_roma_rect"]:values[key]={"stored":material.get_shader_parameter(key),"gpu":RenderingServer.material_get_param(material.get_rid(),key)}
	records.append({"id":name,"parameters":values,"focus":world.focus,"distance":world.distance,"cameraNative":draw_pose,"fineTarget":plugin.fine.get_clipmap_target_position(),"oceanEnabled":plugin.fine.ocean_enabled,"fineVisible":plugin.fine.visible,"coarseVisible":plugin.coarse.visible,"fineRegionCount":plugin.fine.data.get_region_count(),"waterDistant":plugin.water_lod.distant,"waterShaderIsItaly":material.shader==plugin.italy.water_shader})
	check(material.get_shader_parameter("poc_italy_rect")==plugin.italy.shader_rect(),name+": current Italy water ownership is bound")
	check(material.get_shader_parameter("poc_roma_rect")==plugin.roma.shader_rect(),name+": current Roma water ownership is bound")
	print("OCEAN_DIAGNOSTIC ",name," enabled=",plugin.fine.ocean_enabled," target=",values._target_pos.gpu);return image
func swap(material,shader,values):
	material.shader=shader
	for key in values:preload("res://campaign_water_lod.gd").write_uniform(material,key,values[key])
func run():
	out="res://evidence/terrain3d/poc-italy-ocean-diagnostic/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,900)
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-italy-ocean-diagnose.gd","res://tools/poc-sicily-land-visibility-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate()
	var skip_warmup=func(node):
		if node.get_parent()==boot and node.name=="CampaignWorld":node.startup_preparation_requested=false
	node_added.connect(skip_warmup);root.add_child(boot)
	var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	node_added.disconnect(skip_warmup)
	check(plugin!=null and plugin.native_ready,"Original world initializes the native candidate")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	world.process_mode=Node.PROCESS_MODE_DISABLED;plugin.process_mode=Node.PROCESS_MODE_ALWAYS;plugin.set_process(true)
	for node in world.get_children():
		if node is Node3D and node!=world.camera and node!=world.sun and node!=plugin:node.visible=false
	for layer in world.find_children("*","CanvasLayer",true,false):layer.visible=false
	world.scene_environment.fog_enabled=false;world.scene_environment.glow_enabled=false
	probe_world=world;RenderingServer.frame_pre_draw.connect(capture_native_camera);var records=[]
	for pose in [{"id":"roma","pose":[12.491258,41.889977,1.5,48.,70.]},{"id":"ostia","pose":[12.235,41.75,3.,38.,95.]}]:
		preload("res://campaign_terrain_review.gd").apply(world,pose);plugin._process(0.);preload("res://campaign_terrain_review.gd").apply(world,pose)
		world.camera.near=.075;world.camera.far=500.;world.water_material.set_shader_parameter("camera_distance",world.distance);world.base_material.set_shader_parameter("camera_distance",world.distance);world.political_map.update();plugin._process(0.)
		await capture(world,plugin,pose.id,records)
	plugin.set_process(false)
	plugin.coarse.visible=false;await capture(world,plugin,"without-parent",records)
	plugin.fine.visible=false;await capture(world,plugin,"without-terrain",records);plugin.fine.visible=true
	var material=plugin.fine.ocean_material;var original=material.shader;var values={}
	for uniform in original.get_shader_uniform_list():values[uniform.name]=preload("res://campaign_water_lod.gd").read_uniform(material,uniform.name)
	swap(material,shader_body(original,"ALBEDO=vec3(0.);EMISSION=vec3(0.,0.,1.);"),values);var marker=await capture(world,plugin,"water-plane-marker",records)
	swap(material,shader_body(original,"float h=poc_italy_height(v_vertex.xz);ALBEDO=vec3(0.);EMISSION=h>=0.?vec3(1.,0.,0.):vec3(0.,0.,1.);"),values);await capture(world,plugin,"water-field-marker",records)
	swap(material,original,values);await capture(world,plugin,"water-restored",records)
	plugin.fine.ocean_enabled=false;var no_ocean=await capture(world,plugin,"without-ocean",records);plugin.fine.ocean_enabled=true;var restored=await capture(world,plugin,"ocean-reenabled",records)
	plugin._process(0.);plugin.coarse.visible=false;await capture(world,plugin,"after-process",records)
	var witnesses=0;var affected=0;var r=plugin.italy.rect
	for y in 64:
		for x in 64:
			var p=Vector3(lerpf(r.position.x,r.end.x,(x+.37)/64.),0.,lerpf(r.position.y,r.end.y,(y+.61)/64.))
			if plugin.italy.height_at(p)>=-.05:continue
			var pixel=project_native(p,marker.get_size())
			if not Rect2(Vector2(10,10),Vector2(1580,880)).has_point(pixel):continue
			var q=Vector2i(pixel);var m=marker.get_pixelv(q)
			if not (m.b>.8 and m.r<.45 and m.g<.45):continue
			witnesses+=1;var a=no_ocean.get_pixelv(q);var b=restored.get_pixelv(q)
			if Vector3(a.r-b.r,a.g-b.g,a.b-b.b).length()>.02:affected+=1
	check(witnesses>=8,"Native water plane includes visible source-field sea witnesses")
	check(witnesses>0 and affected>=ceili(witnesses*.95),"Original water fragment covers at least 95 percent of visible sea witnesses")
	for file in hashes:check(FileAccess.get_sha256(file)==hashes[file],"Diagnostic source unchanged: "+file)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"records":records,"seaWitnesses":witnesses,"waterAffectedWitnesses":affected,"scope":"Native terrain/ocean render isolation in the actual original world scene, with Roma-to-Ostia manual poses, live plugin updates, current renderer parameter checks and rendered sea coverage. Startup warmup and original source actors deliberately held; not original boot/feature acceptance, full coast quality, FPS, whole Italy or approval."}
	await plugin.shutdown();world.distance=9999.;world.queue.clear();world.process_mode=Node.PROCESS_MODE_INHERIT;world.set_process(false)
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	RenderingServer.frame_pre_draw.disconnect(capture_native_camera);probe_world=null;boot.free();await process_frame;await process_frame;RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
