extends "res://tools/poc-italy-land-visibility-validate.gd"
## Actual native pixels while crossing all ownership edges with the same camera.
func land_probe(plugin,image,points):
	var visible=0;var missing=0;var authority_mismatches=0;var examples=[]
	for geo in points:
		var p=plugin.frame.geo_to_local(geo.x,geo.y);p.y=plugin.italy.height_at(p)
		var pixel=Vector2i(project_native(p,image.get_size()))
		if not Rect2i(65,145,1525,640).has_point(pixel):continue
		visible+=1;var found=false
		for y in range(-2,3):
			for x in range(-2,3):
				if is_native_pixel(image.get_pixelv(pixel+Vector2i(x,y))):found=true
		if not found:
			missing+=1
			if examples.size()<10:examples.append({"geo":geo,"pixel":pixel,"heightMetres":p.y,"color":image.get_pixelv(pixel)})
		var sample=plugin.world.terrain_surface_authority.sample_surface(geo.x,geo.y)
		if sample.get("provider","")!="poc-italy-ostia-candidate-v1" or absf(sample.elevation_metres-p.y)>.05:authority_mismatches+=1
	return {"visibleSamples":visible,"missingSamples":missing,"authorityMismatches":authority_mismatches,"missingExamples":examples}
func run():
	out="res://evidence/terrain3d/poc-italy-frontier-pan/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in manifest.bindings:hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://tools/poc-italy-frontier-pan-validate.gd","res://tools/poc-italy-land-visibility-validate.gd","res://tools/poc-sicily-land-visibility-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot)
	var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Actual original POC loads the joined native candidate")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	preload("res://campaign_terrain_review.gd").apply(world,{"id":"frontier-pan-start","pose":[12.235,41.75,3.,38.,95.]})
	deadline=Time.get_ticks_msec()+600000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original startup completes")
	var stable=0;deadline=Time.get_ticks_msec()+600000;var next_progress=Time.get_ticks_msec()+30000
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if world.is_settled() else 0
		if stable>=20:break
		if Time.get_ticks_msec()>next_progress:
			print("POC_FRONTIER_WAIT queue=",world.queue.size()," scenery_ready=",world.scenery.is_ready()," settlements_ready=",world.settlements.is_ready()," river_busy=",world.river_building," coast_ready=",world.coastal_focus.is_ready());next_progress=Time.get_ticks_msec()+30000
	check(stable>=20,"Original source actors settle before land-only isolation")
	await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(out+"normal-estuary.png")
	var state=world.settlements.building_system.model.encode();var camera_id=world.camera.get_instance_id()
	world.process_mode=Node.PROCESS_MODE_DISABLED;plugin.process_mode=Node.PROCESS_MODE_ALWAYS;plugin.set_process(false)
	for node in world.find_children("*","GeometryInstance3D",true,false):
		if not plugin.is_ancestor_of(node):node.visible=false
	# Canvas faction banners otherwise cover valid land witnesses. The
	# previous diagnostics' missing examples land on the Ligurian flag icon.
	for layer in world.find_children("*","CanvasLayer",true,false):layer.visible=false
	for asset in plugin.vegetation.assets.values():asset.enabled=false
	world.scene_environment.fog_enabled=false;world.scene_environment.glow_enabled=false
	plugin.coarse.material.shader_override=diagnostic_shader(plugin.coarse.material.shader_override,"0.,1.,0.");plugin.fine.material.shader_override=diagnostic_shader(plugin.fine.material.shader_override,"1.,0.,0.")
	probe_world=world;RenderingServer.frame_pre_draw.connect(capture_native_camera)
	var rect=plugin.italy.rect;var points=[]
	for y in range(1,32):
		for x in range(1,32):
			var p=Vector3(lerpf(rect.position.x+8.,rect.end.x-8.,float(x)/32.),0.,lerpf(rect.position.y+8.,rect.end.y-8.,float(y)/32.));var land=true
			for d in [Vector3.ZERO,Vector3(8,0,0),Vector3(-8,0,0),Vector3(0,0,8),Vector3(0,0,-8)]:
				if plugin.italy.height_at(p+d)<.5:land=false
			if land:
				var g=plugin.frame.local_to_geo(p);points.append(Vector2(g.lon,g.lat))
	check(points.size()>100,"Joined surface provides buffered land witnesses")
	var publication=plugin.publications;var ids={};var records=[];var seen=0
	for region in plugin.fine.data.get_regions_active():ids[region.location]=region.get_instance_id()
	for edge in ["west","east","north","south"]:
		var middle=Vector2(rect.position.x,rect.get_center().y) if edge=="west" else Vector2(rect.end.x,rect.get_center().y) if edge=="east" else Vector2(rect.get_center().x,rect.position.y) if edge=="north" else Vector2(rect.get_center().x,rect.end.y)
		var normal=Vector2.LEFT if edge=="west" else Vector2.RIGHT if edge=="east" else Vector2.UP if edge=="north" else Vector2.DOWN
		var yaw=270. if edge=="west" else 90. if edge=="east" else 180. if edge=="north" else 0.
		for offset in [-256.,-16.,16.,256.,1024.]:
			var focus=middle+normal*offset;var geo=plugin.frame.local_to_geo(Vector3(focus.x,0.,focus.y));var id=edge+"-"+str(offset).replace(".","p")
			preload("res://campaign_terrain_review.gd").apply(world,{"id":id,"pose":[geo.lon,geo.lat,8.,8. if edge=="west" else 38.,yaw]})
			world.camera.near=maxf(.003,world.distance*.025);world.camera.far=maxf(500.,world.distance*5.+200.)
			plugin._process(0.);plugin.coarse.ocean_enabled=false;plugin.fine.ocean_enabled=false
			plugin.bind_ownership(plugin.coarse.material);plugin.bind_ownership(plugin.fine.material);plugin.italy.bind_detail();preload("res://campaign_fine_support.gd").bind(plugin.fine,plugin.coarse)
			check(plugin.italy.active(),id+": visible native patch survives crossing the focus boundary")
			check(plugin.publications==publication,id+": panning does not republish the visible patch")
			for region in plugin.fine.data.get_regions_active():check(ids.get(region.location)==region.get_instance_id(),id+": same native region instance retained")
			for frame in [1,8]:
				for i in (1 if frame==1 else 7):await process_frame;await RenderingServer.frame_post_draw
				var image=root.get_texture().get_image();var result=land_probe(plugin,image,points);seen+=result.visibleSamples
				check(result.missingSamples<=2,id+": actual native land pixels remain visible")
				check(result.authorityMismatches==0,id+": rendered witnesses retain shared native authority")
				records.append({"id":id,"offsetMetres":offset,"frame":frame,"probe":result});print("POC_FRONTIER_PAN ",id," frame=",frame," missing=",result.missingSamples,"/",result.visibleSamples)
				if frame==8 and absf(offset)==16.:image.save_png(out+id+".png")
	check(seen>100,"Pan proof contains visible land pixels rather than only empty views")
	preload("res://campaign_terrain_review.gd").apply(world,{"id":"offscreen-eviction","pose":[12.491258,41.889977,1.4,48.,90.]});world.camera.near=.035;plugin._process(0.)
	check(not plugin.italy.active() and plugin.fine.data.get_region_count()==0,"Offscreen native patch can be evicted")
	preload("res://campaign_terrain_review.gd").apply(world,{"id":"return","pose":[12.235,41.75,3.,38.,95.]});world.camera.near=.075;plugin._process(0.)
	check(plugin.italy.active() and plugin.fine.data.get_region_count()<=4 and plugin.max_resident<=4,"Native return respects the original four-region owner")
	check(world.camera.get_instance_id()==camera_id and world.camera.current and world.visible and world.settlements.building_system.model.encode()==state,"Original camera/world and development state retained")
	check(plugin.errors.is_empty() and plugin.render_space.errors.is_empty(),"No rendering/contact protocol errors")
	for file in hashes:check(FileAccess.get_sha256(file)==hashes[file],"Pan proof source unchanged: "+file)
	var report={"runtimeManifest":runtime,"sourceHashes":hashes,"samplePoints":points.size(),"visibleLandSamples":seen,"records":records,"scope":"Actual original-boot native joined land pixels at 20 original-camera poses / 40 frames crossing all four focus boundaries; source actors/native oceans and Canvas UI overlays held only during terrain isolation, real native vertex/discard/depth paths retained with final emission marked. UI flags previously occluded witnesses. Shared query agreement, unchanged resident identities, offscreen eviction/return and original state. Not full actor/UI continuity, all zooms, whole Italy or user approval."}
	await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing or world.coastal_focus.busy:await process_frame
	RenderingServer.frame_pre_draw.disconnect(capture_native_camera);probe_world=null;boot.free();await process_frame;await process_frame;diagnostic_shaders.clear();RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
