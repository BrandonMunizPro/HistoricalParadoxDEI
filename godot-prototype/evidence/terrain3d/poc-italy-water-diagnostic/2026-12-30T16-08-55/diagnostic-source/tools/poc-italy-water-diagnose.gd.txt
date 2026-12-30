extends "res://tools/poc-sicily-land-visibility-validate.gd"
## Fast actual-boot water isolation; source producers/UI held, not feature proof.
func body_shader(original,body):
	var code=original.code;var at=code.find("void fragment(){");assert(at>=0 and code.count("void fragment(){")==1)
	var shader=Shader.new();shader.code=code.substr(0,at)+"void fragment(){"+body+"}\n";return shader
func capture(world,plugin,material,shader,values,name):
	material.shader=shader
	for key in values:
		if values[key]!=null:material.set_shader_parameter(key,values[key])
	plugin.ownership_bindings.clear();plugin._process(0.);plugin.coarse.visible=false
	for i in 8:await process_frame
	await RenderingServer.frame_post_draw;var image=root.get_texture().get_image();image.save_png(out+name+".png");return image
func run():
	out="res://evidence/terrain3d/poc-italy-water-diagnostic/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,900)
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-italy-water-diagnose.gd","res://tools/poc-sicily-land-visibility-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot);var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Original boot initializes the shared native water candidate")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	world.process_mode=Node.PROCESS_MODE_DISABLED;plugin.process_mode=Node.PROCESS_MODE_ALWAYS;plugin.set_process(false)
	for i in 4:await process_frame
	for node in world.get_children():
		if node is Node3D and node!=world.camera and node!=world.sun and node!=plugin:node.visible=false
	for layer in boot.find_children("*","CanvasLayer",true,false):layer.visible=false
	world.scene_environment.fog_enabled=false;world.scene_environment.glow_enabled=false
	var pose={"id":"water-isolation","pose":[12.235,41.75,3.,38.,95.]}
	preload("res://campaign_terrain_review.gd").apply(world,pose);plugin._process(0.);preload("res://campaign_terrain_review.gd").apply(world,pose)
	world.camera.near=.075;world.camera.far=500.;world.water_material.set_shader_parameter("camera_distance",3.);world.base_material.set_shader_parameter("camera_distance",3.);world.political_map.update();plugin._process(0.);plugin.coarse.visible=false
	probe_world=world;RenderingServer.frame_pre_draw.connect(capture_native_camera)
	var material=plugin.fine.ocean_material;var original=material.shader;var values={}
	for uniform in original.get_shader_uniform_list():values[uniform.name]=material.get_shader_parameter(uniform.name)
	check(plugin.fine.ocean_enabled and plugin.italy.active(),"Actual near native ocean is enabled at the Ostia focus")
	var normal=await capture(world,plugin,material,original,values,"original");var dry=await capture(world,plugin,material,body_shader(original,"discard;"),values,"no-water")
	var marker=await capture(world,plugin,material,body_shader(original,"ALBEDO=vec3(0.);EMISSION=vec3(0.,0.,1.);"),values,"plane-marker")
	var field=await capture(world,plugin,material,body_shader(original,"float h=poc_italy_height(v_vertex.xz);ALBEDO=vec3(0.);EMISSION=h>=0.?vec3(1.,0.,0.):vec3(0.,0.,1.);"),values,"field-marker")
	var unmasked=Shader.new();unmasked.code=original.code.replace("if(poc_italy_detail_active&&poc_italy_height(v_vertex.xz)>=sea_level)discard;","")
	var no_dry=await capture(world,plugin,material,unmasked,values,"no-dry-mask")
	var parameters={}
	for key in ["_target_pos","_mesh_size","_vertex_spacing","_vertex_density","_subdiv","sea_level","camera_distance","poc_italy_detail_active","poc_italy_height_rect","poc_italy_frontier_active","poc_origin_km","poc_italy_rect","poc_roma_rect","poc_roma_active","poc_roma_detail_rect"]:parameters[key]={"stored":material.get_shader_parameter(key),"gpu":RenderingServer.material_get_param(material.get_rid(),key)}
	var samples=[];var changed=0;var markers=0;var r=plugin.italy.rect
	for y in 64:
		for x in 64:
			var p=Vector3(lerpf(r.position.x,r.end.x,(x+.37)/64.),0.,lerpf(r.position.y,r.end.y,(y+.61)/64.))
			if plugin.italy.height_at(p)>=-.05:continue
			var pixel=project_native(p,normal.get_size())
			if not Rect2(Vector2(10,10),Vector2(1580,880)).has_point(pixel):continue
			var q=Vector2i(pixel);var a=normal.get_pixelv(q);var b=dry.get_pixelv(q);var m=marker.get_pixelv(q)
			if Vector3(a.r-b.r,a.g-b.g,a.b-b.b).length()>.01:changed+=1
			if m.b>.8 and m.r<.2 and m.g<.2:markers+=1
			samples.append({"point":p,"pixel":pixel,"original":a,"noWater":b,"planeMarker":m,"fieldMarker":field.get_pixelv(q),"noDryMask":no_dry.get_pixelv(q)})
	check(samples.size()>=4,"Isolation includes actual source-field sea witnesses")
	check(changed>0,"Original native water affects rendered sea witnesses")
	material.shader=original;plugin.ownership_bindings.clear();plugin.italy.bind_detail()
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"parameters":parameters,"cameraNative":draw_pose,"fineTarget":plugin.fine.get_clipmap_target_position(),"cameraTracker":plugin.proxy_camera.global_transform,"samples":samples,"waterAffectedSamples":changed,"planeMarkerSamples":markers,"scope":"Fast actual original-boot near-water isolation before startup completion. Original source producers and Canvas overlays held/hidden; same native terrain/ocean/camera. Diagnostic shader swaps distinguish missing geometry, field dry-mask and original fragment. Not live source actor/UI, all views, full water quality, whole Italy or approval."}
	await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	RenderingServer.frame_pre_draw.disconnect(capture_native_camera);probe_world=null;boot.free();await process_frame;await process_frame;RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
