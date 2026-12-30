extends "res://tools/poc-sicily-land-visibility-validate.gd"
## Matched original-camera ground-only comparison with the actual original mesh.
func mean_color(image,point):
	var result=Color(0,0,0,0);var pixel=Vector2i(point)
	for y in range(-3,4):
		for x in range(-3,4):result+=image.get_pixelv(pixel+Vector2i(x,y))
	return result/49.
func run():
	out="res://evidence/terrain3d/poc-italy-frontier-material-diagnostic/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-italy-frontier-material-validate.gd","res://tools/poc-sicily-land-visibility-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot);var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Actual original POC loads material candidate")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	preload("res://campaign_terrain_review.gd").apply(world,{"id":"material-start","pose":[12.235,41.75,3.,38.,95.]})
	deadline=Time.get_ticks_msec()+600000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original startup completes")
	var stable=0;deadline=Time.get_ticks_msec()+600000;var progress=Time.get_ticks_msec()+30000
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if world.is_settled() else 0
		if stable>=20:break
		if Time.get_ticks_msec()>progress:print("POC_MATERIAL_WAIT queue=",world.queue.size()," scenery=",world.scenery.is_ready()," settlements=",world.settlements.is_ready()," river=",world.river_building);progress=Time.get_ticks_msec()+30000
	check(stable>=20,"Original source settles before matched material isolation")
	await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(out+"normal-estuary.png")
	var camera=world.camera.get_instance_id();var state=world.settlements.building_system.model.encode();var keep=[world.context_node,world.regional_node]
	for entry in world.resident.values():keep.append(entry.node)
	world.process_mode=Node.PROCESS_MODE_DISABLED;plugin.process_mode=Node.PROCESS_MODE_ALWAYS;plugin.set_process(false)
	for node in world.find_children("*","GeometryInstance3D",true,false):
		if not plugin.is_ancestor_of(node) and not keep.has(node):node.visible=false
	for layer in world.find_children("*","CanvasLayer",true,false):layer.visible=false
	for asset in plugin.vegetation.assets.values():asset.enabled=false
	world.scene_environment.fog_enabled=false;world.scene_environment.glow_enabled=false
	probe_world=world;RenderingServer.frame_pre_draw.connect(capture_native_camera)
	var rect=plugin.italy.rect;var records=[];var maximum=0.;var total=0
	for edge in ["east"]:
		var middle=Vector2(rect.end.x-64.,rect.get_center().y) if edge=="east" else Vector2(rect.get_center().x,rect.position.y+64.);var geo=plugin.frame.local_to_geo(Vector3(middle.x,0.,middle.y))
		preload("res://campaign_terrain_review.gd").apply(world,{"id":"material-"+edge,"pose":[geo.lon,geo.lat,8.,48.,270. if edge=="east" else 0.]})
		# Apply the ordinary world camera-distance uniform while its actor
		# producers are held, so the original reference uses the same view.
		world.base_material.set_shader_parameter("camera_distance",world.distance)
		keep=[world.context_node,world.regional_node]
		for entry in world.resident.values():keep.append(entry.node)
		for node in keep:
			if not is_instance_valid(node) or node.is_queued_for_deletion():continue
			var material=plugin.render_space.original_material(node.material_override)
			if material is ShaderMaterial:material.set_shader_parameter("camera_distance",world.distance)
		world.camera.near=.2;world.camera.far=500.;plugin._process(0.);plugin.coarse.ocean_enabled=false;plugin.fine.ocean_enabled=false
		var publication=plugin.publications;var textures=0
		for name in plugin.italy.frontier_material.source_uniforms:
			var value=world.base_material.get_shader_parameter(name)
			if value is Texture2D:textures+=1;check(plugin.fine.material.get_shader_param(name)==value,"Native material retains exact original texture identity")
		check(textures>=7,"Actual original close-ground textures are bound")
		for node in keep:
			if not is_instance_valid(node) or node.is_queued_for_deletion():continue
			var reference=plugin.render_space.original_material(node.material_override)
			if reference is ShaderMaterial:
				for name in ["camera_distance","italy_surface_enabled","political_blend","landscape_enabled","tile_bounds","reveal"]:print("SOURCE_MATERIAL ",node.name," ",name,"=",reference.get_shader_parameter(name)," live=",node.material_override.get_shader_parameter(name))
		for i in 12:await process_frame
		await RenderingServer.frame_post_draw;var native=root.get_texture().get_image();native.save_png(out+edge+"-native.png")
		# Show the actual same source meshes as an isolated reference. No second
		# world/camera or donor actors; only this diagnostic temporarily yields
		# the candidate's clipping and hides its native draw.
		plugin.italy.enabled=false;plugin.fine.visible=false;plugin.ownership_bindings.clear()
		for i in 8:await process_frame
		await RenderingServer.frame_post_draw;var original=root.get_texture().get_image();original.save_png(out+edge+"-original.png")
		var samples=[]
		for i in range(1,65):
			var p=Vector3(rect.end.x-16.,0.,lerpf(rect.position.y,rect.end.y,float(i)/65.)) if edge=="east" else Vector3(lerpf(rect.position.x,rect.end.x,float(i)/65.),0.,rect.position.y+16.)
			var g=plugin.frame.local_to_geo(p)
			if not plugin.italy.frontier.source_land(g.lon,g.lat):continue
			p.y=plugin.italy.height_at(p)
			if p.y<20.:continue
			var pixel=project_native(p,native.get_size())
			if not Rect2(Vector2(70,150),Vector2(1510,630)).has_point(pixel):continue
			var a=mean_color(native,pixel);var b=mean_color(original,pixel);var error=Vector3(a.r-b.r,a.g-b.g,a.b-b.b).length()
			check(error<=.05,"Native frontier matches original ground colour within fixed RGB tolerance")
			samples.append({"geo":[g.lon,g.lat],"pixel":pixel,"nativeColor":a,"originalColor":b,"difference":error});maximum=maxf(maximum,error);total+=1
		check(samples.size()>=2,edge+": matched reference has exposed inland witnesses")
		await diagnose(world,plugin,keep,edge)
		plugin.italy.enabled=true;plugin.fine.visible=true;plugin.ownership_bindings.clear();plugin.italy.bind_detail()
		check(plugin.publications==publication,edge+": matched capture does not republish native data")
		records.append({"edge":edge,"samples":samples});print("POC_FRONTIER_MATERIAL ",edge," samples=",samples.size())
	check(total>=4,"Material comparison has actual rendered witnesses")
	check(world.camera.get_instance_id()==camera and world.camera.current and world.settlements.building_system.model.encode()==state,"Original camera and development state retained")
	check(plugin.errors.is_empty() and plugin.render_space.errors.is_empty(),"No material/render/contact protocol errors")
	for file in hashes:check(FileAccess.get_sha256(file)==hashes[file],"Material proof source unchanged: "+file)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"records":records,"samples":total,"maximumRgbDifference":maximum,"scope":"Actual original-boot matched original-camera close ground-only reference on exposed east/north frontier at 8 km. Same original source meshes, camera and native clipmap; original actors/oceans and Canvas overlays held only during comparison, candidate temporarily yields clipping for the reference. Original PBR textures/normals reused; fixed RGB-vector tolerance 0.05. Not all zooms, coast materials, full actor/UI continuity, whole Italy or approval."}
	await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	RenderingServer.frame_pre_draw.disconnect(capture_native_camera);probe_world=null;boot.free();await process_frame;await process_frame;RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)

func diagnose(world,plugin,keep,edge):
	var material=plugin.fine.material;var native_shader=material.shader_override;var source_materials={}
	for node in keep:
		if not is_instance_valid(node) or node.is_queued_for_deletion():continue
		var reference=plugin.render_space.original_material(node.material_override)
		if reference is ShaderMaterial:source_materials[reference]=reference.shader
	for stage in ["albedo","normal","coordinates","scope"]:
		var expression="ALBEDO"
		var native_expression=expression
		if stage=="normal":expression="NORMAL*.5+vec3(.5)";native_expression=expression
		if stage=="coordinates":expression="vec3(fract(world_pos.x*.1),fract(world_pos.z*.1),0.)";native_expression="vec3(fract((v_vertex.x*.001+poc_italy_frontier_origin.x)*.1),fract((v_vertex.z*.001+poc_italy_frontier_origin.y)*.1),0.)"
		if stage=="scope":expression="vec3(italy_surface_weight(coast_geo,camera_distance),landscape_scope(world_pos.xz),political_blend)";native_expression="vec3(poc_reference_weight,italy_surface_weight(poc_italy_frontier_geographic(v_vertex.xz),poc_italy_material_camera_km),political_blend)"
		var shader=Shader.new();shader.code=native_shader.code.insert(native_shader.code.rfind("}"),"EMISSION="+native_expression+";ALBEDO=vec3(0.);
");material.shader_override=shader;plugin.italy.enabled=true;plugin.ownership_bindings.clear();plugin.fine.visible=true;plugin.bind_ownership(material);plugin.italy.bind_detail();preload("res://campaign_fine_support.gd").bind(plugin.fine,plugin.coarse)
		for i in 8:await process_frame
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(out+edge+"-"+stage+"-native.png")
		plugin.italy.enabled=false;plugin.ownership_bindings.clear();plugin.fine.visible=false
		for reference in source_materials:
			var original=source_materials[reference];var diagnostic=Shader.new();diagnostic.code=original.code.insert(original.code.rfind("}"),"EMISSION="+expression+";ALBEDO=vec3(0.);
");reference.shader=diagnostic
		for i in 8:await process_frame
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(out+edge+"-"+stage+"-original.png")
		for reference in source_materials:reference.shader=source_materials[reference]
	material.shader_override=native_shader
