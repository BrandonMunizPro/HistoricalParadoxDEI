extends "res://tools/poc-sicily-land-visibility-validate.gd"
## Pixel proof of the actual native shader/8 m field in the original POC boot.
func diagnostic_shader(source,color):
	# Keep the real render modes/depth path. Override final colour only.
	var code=source.code;var start=code.find("void fragment() {");assert(start>=0)
	var brace=code.find("{",start);var level=1;var end=brace+1
	while level>0 and end<code.length():
		if code[end]=="{":level+=1
		if code[end]=="}":level-=1
		end+=1
	code=code.insert(end-1,"\nALBEDO=vec3(0.);EMISSION=vec3("+color+");\n")
	var shader=Shader.new();shader.code=code;diagnostic_shaders.append(shader);return shader
func is_native_pixel(color):
	# Only native terrain has these diagnostic hues; recognise its antialiased
	# contribution instead of assuming a fully saturated sub-pixel fragment.
	return (color.r>color.g+.15 and color.r>color.b+.15) or (color.g>color.r+.15 and color.g>color.b+.15)
func run():
	out="res://evidence/terrain3d/poc-italy-land-visibility/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-italy-land-visibility-validate.gd","res://tools/poc-sicily-land-visibility-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot)
	var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Actual original boot loads the native Italy candidate")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	preload("res://campaign_terrain_review.gd").apply(world,{"id":"italy-probe-start","pose":[12.235,41.75,3.,38.,95.]})
	deadline=Time.get_ticks_msec()+360000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original startup completes")
	var stable=0;deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if world.is_settled() else 0
		if stable>=20:break
	check(stable>=20,"Original actors settle before terrain isolation")
	var state=world.settlements.building_system.model.encode();world.set_process(false);plugin.set_process(false)
	world.process_mode=Node.PROCESS_MODE_DISABLED;plugin.process_mode=Node.PROCESS_MODE_ALWAYS
	probe_world=world;RenderingServer.frame_pre_draw.connect(capture_native_camera)
	for node in world.find_children("*","GeometryInstance3D",true,false):
		if not plugin.is_ancestor_of(node):node.visible=false
	for asset in plugin.vegetation.assets.values():asset.enabled=false
	world.scene_environment.fog_enabled=false
	world.scene_environment.glow_enabled=false
	plugin.coarse.material.shader_override=diagnostic_shader(plugin.coarse.material.shader_override,"0.,1.,0.")
	plugin.fine.material.shader_override=diagnostic_shader(plugin.fine.material.shader_override,"1.,0.,0.")
	var r=plugin.italy.rect;var points=[]
	for y in range(2,62,2):
		for x in range(2,62,2):
			var p=Vector3(r.position.x+r.size.x*x/64.,0.,r.position.y+r.size.y*y/64.);var interior=true
			for d in [Vector3.ZERO,Vector3(16,0,0),Vector3(-16,0,0),Vector3(0,0,16),Vector3(0,0,-16)]:
				if plugin.italy.height_at(p+d)<1.:interior=false
			if interior:
				var geo=plugin.frame.local_to_geo(p);points.append(Vector2(geo.lon,geo.lat))
	check(points.size()>100,"Real source field supplies enough buffered land samples")
	var records=[]
	for route in [{"id":"estuary","geo":Vector2(12.235,41.75),"pitch":38.,"yaw":95.},{"id":"city","geo":Vector2(12.289357,41.753576),"pitch":45.,"yaw":70.}]:
		var publication=-1;var ids={}
		for distance in [1.4,3.,8.,11.9,12.1,39.9,40.1,120.,300.,1000.,2800.]:
			var id=route.id+"-"+str(distance).replace(".","p");var pose={"id":id,"pose":[route.geo.x,route.geo.y,distance,route.pitch,route.yaw]}
			preload("res://campaign_terrain_review.gd").apply(world,pose);plugin.sync_camera();plugin.update_fine()
			preload("res://campaign_terrain_review.gd").apply(world,pose)
			# The paused world normally updates these in world.gd::_process.
			# Retaining the startup overview near plane clips close terrain away.
			world.camera.near=maxf(.003,world.distance*.025)
			world.camera.far=maxf(500.,world.distance*5.+200.)
			plugin._process(0.)
			check(is_equal_approx(world.camera.near,maxf(.003,distance*.025)),id+": original distance-dependent camera clip policy retained")
			# Terrain isolation excludes native oceans as well as original actors.
			# The normal full-scene run separately verifies native water presence
			# and its shared dry-land mask with the real, unmodified materials.
			plugin.coarse.ocean_enabled=false;plugin.fine.ocean_enabled=false
			plugin.bind_ownership(plugin.coarse.material);plugin.bind_ownership(plugin.fine.material);plugin.italy.bind_detail();preload("res://campaign_fine_support.gd").bind(plugin.fine,plugin.coarse)
			if publication<0:
				publication=plugin.publications
				for region in plugin.fine.data.get_regions_active():ids[region.location]=region.get_instance_id()
			check(plugin.publications==publication and plugin.italy.active(),id+": fixed-focus zoom keeps Italy native residency")
			for region in plugin.fine.data.get_regions_active():check(ids.get(region.location)==region.get_instance_id(),id+": actual native region identity retained")
			for frame in [1,8]:
				for i in (1 if frame==1 else 7):await process_frame;await RenderingServer.frame_post_draw
				var image=root.get_texture().get_image();var result=probe(world,plugin,image,points)
				var target=plugin.frame.geo_to_local(world.focus.x,world.focus.y,world.elevation(world.focus.x,world.focus.y)*1000.);var screen=project_native(target,image.get_size())
				check(screen.distance_to(Vector2(image.get_size())*.5)<2.,id+": submitted camera projection calibrates")
				check(result.missingSamples<=2,id+": native Italy land pixels remain rendered")
				records.append({"id":id,"distance":distance,"frame":frame,"probe":result,"targetScreen":screen});print("POC_ITALY_LAND ",id," frame=",frame," missing=",result.missingSamples,"/",result.visibleSamples)
				if frame==8:image.save_png(out+id+".png")
	check(world.settlements.building_system.model.encode()==state,"Probe preserves original development state")
	check(plugin.errors.is_empty() and plugin.render_space.errors.is_empty(),"No product terrain/contact/render protocol errors")
	for file in hashes:check(FileAccess.get_sha256(file)==hashes[file],"Source unchanged during rendered Italy probe: "+file)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"samplePoints":points.size(),"records":records,"scope":"Actual original-boot rendered Italy land-only probe. Original presentation controllers disabled and actors/native oceans held off only during isolation. Native render modes, vertex, source detail and discard logic retained; final emission colours changed, glow/fog held off and antialiased hue recognised. Calibrated actual draw-camera projection. Full-scene water proof is separate; not feature continuity, seam or whole-Italy acceptance."}
	await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	RenderingServer.frame_pre_draw.disconnect(capture_native_camera);probe_world=null
	boot.free();await process_frame;await process_frame;diagnostic_shaders.clear();RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
