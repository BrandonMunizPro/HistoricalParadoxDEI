extends "res://tools/poc-italy-roma-performance.gd"
## Experiment first: skip only PBR outputs that Roma's original surface replaces.
func candidate_shader(source):
	if "poc_roma_skip_redundant_pbr" in source.code:
		check(true,"Production Roma material exposes the qualified PBR control");return source
	var code=source.code;var fragment=code.find("void fragment() {");var control=RegEx.new();var final=RegEx.new()
	control.compile("\\buvec4\\s+control\\s*=");final.compile("if\\s*\\(\\s*poc_italy_detail_active\\s*&&\\s*poc_italy_material_active\\s*\\)")
	var start=control.search(code,fragment);var end=final.search(code,fragment)
	check(fragment>=0 and start!=null and end!=null and start.get_start()<end.get_start(),"Actual native/POC shader code has the required PBR experiment anchors")
	if fragment<0 or start==null or end==null or start.get_start()>=end.get_start():return null
	code=code.insert(end.get_start(),"}\n").insert(start.get_start(),"if(!(poc_roma_skip_redundant_pbr&&poc_italy_detail_active&&poc_italy_material_active&&poc_roma_contains(v_vertex.xz))){\n")
	code=code.replace("shader_type spatial;","shader_type spatial;\nuniform bool poc_roma_skip_redundant_pbr=false;")
	var shader=Shader.new();shader.code=code;return shader
func median_gpu(record):
	var values=[]
	for row in record.rows:values.append(row.gpuRenderMs)
	values.sort();return values[values.size()/2]
func ground_capture(plugin,enabled,name):
	plugin.fine.material.set_shader_param("poc_roma_skip_redundant_pbr",enabled)
	for i in 12:await process_frame
	await RenderingServer.frame_post_draw;var image=root.get_texture().get_image();image.save_png(out+name+".png");return image
func run():
	out="res://evidence/terrain3d/poc-roma-pbr-cost/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-roma-pbr-cost-validate.gd","res://tools/poc-italy-roma-performance.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot);var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Cost experiment initializes the actual original POC")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	var material=plugin.fine.material;var original=material.shader_override
	FileAccess.open(out+"original.gdshader.txt",FileAccess.WRITE).store_string(original.code)
	var candidate=candidate_shader(original)
	if candidate==null:finish({"candidateConstructionFailed":true,"runtimeManifest":runtime,"sourceHashes":hashes});return
	FileAccess.open(out+"candidate.gdshader.txt",FileAccess.WRITE).store_string(candidate.code);print("ROMA_COST_SHADER_PREPARED ",candidate.code.sha256_text())
	deadline=Time.get_ticks_msec()+600000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original startup completes before matched performance measurements")
	preload("res://campaign_terrain_review.gd").apply(world,{"id":"roma-cost","pose":[12.491258,41.889977,1.5,48.,70.]});var stable=0;deadline=Time.get_ticks_msec()+600000
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if world.is_settled() else 0
		if stable>=20:break
	check(stable>=20,"Actual Roma source actors settle before comparison")
	var state=world.settlements.building_system.model.encode();var camera_id=world.camera.get_instance_id();var pose=world.camera.global_transform;var publications=plugin.publications
	var values={}
	for uniform in original.get_shader_uniform_list():values[uniform.name]=RenderingServer.material_get_param(material.get_material_rid(),uniform.name)
	material.shader_override=candidate
	for key in values:
		if values[key]!=null:RenderingServer.material_set_param(material.get_material_rid(),key,values[key])
	RenderingServer.viewport_set_measure_render_time(world.get_viewport().get_viewport_rid(),true)
	var records=[]
	for stage in [{"fast":false,"cache":false},{"fast":true,"cache":false},{"fast":true,"cache":true},{"fast":false,"cache":false}]:
		material.set_shader_param("poc_roma_skip_redundant_pbr",stage.fast);plugin.render_space.coast_view_cache.enabled=stage.cache
		records.append(await measure(world,plugin,"fast-"+str(stage.fast)+"-cache-"+str(stage.cache)+"-"+str(records.size())))
		check(world.camera.get_instance_id()==camera_id and world.camera.global_transform.is_equal_approx(pose),"Performance stages retain the actual camera/pose")
		check(plugin.publications==publications and plugin.fine.data.get_region_count()==2,"Cost experiment retains the same native atlas publication")
	var baseline_gpu=(median_gpu(records[0])+median_gpu(records[3]))*.5;var fast_gpu=median_gpu(records[2])
	check(fast_gpu<baseline_gpu*.9,"Skipping replaced PBR reduces median GPU time by at least ten percent")
	check(records[2].medianFrameMs<records[1].medianFrameMs*.95,"Reusing exact stationary coast visibility improves median frame time by at least five percent")
	world.process_mode=Node.PROCESS_MODE_DISABLED;plugin.process_mode=Node.PROCESS_MODE_ALWAYS;plugin.set_process(false)
	for node in world.get_children():
		if node is Node3D and node!=world.camera and node!=world.sun and node!=plugin:node.visible=false
	for layer in boot.find_children("*","CanvasLayer",true,false):layer.visible=false
	plugin.coarse.visible=false;plugin.coarse.ocean_enabled=false;plugin.fine.ocean_enabled=false;world.scene_environment.fog_enabled=false;world.scene_environment.glow_enabled=false
	var a=await ground_capture(plugin,false,"ground-original");var b=await ground_capture(plugin,true,"ground-fast");var maximum=0.;var different=0;var pixels=0
	for y in a.get_height():
		for x in a.get_width():
			var ca=a.get_pixel(x,y);var cb=b.get_pixel(x,y);var error=Vector3(ca.r-cb.r,ca.g-cb.g,ca.b-cb.b).length();maximum=maxf(maximum,error);pixels+=1
			if error>.001:different+=1
	check(maximum<=.01,"Matched ground capture retains original material pixels within RGB-vector 0.01")
	check(world.settlements.building_system.model.encode()==state,"Experiment retains original campaign development state")
	for file in hashes:check(FileAccess.get_sha256(file)==hashes[file],"Cost experiment source unchanged: "+file)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"records":records,"baselineMedianGpuMs":baseline_gpu,"fastMedianGpuMs":fast_gpu,"maximumGroundRgbDifference":maximum,"differentGroundPixels":different,"comparedGroundPixels":pixels,"originalShaderSha256":original.code.sha256_text(),"candidateShaderSha256":candidate.code.sha256_text(),"scope":"Actual original POC startup, same live Roma actors/camera/atlas and alternating GPU measurements, then matched native ground-only pixels. Experimental shader reorder only inside this test; production runtime unchanged. Not adoption, all-zoom/region/feature qualification, whole Italy or approval."}
	world.process_mode=Node.PROCESS_MODE_INHERIT;world.set_process(false);await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	boot.free();await process_frame;await process_frame;RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
