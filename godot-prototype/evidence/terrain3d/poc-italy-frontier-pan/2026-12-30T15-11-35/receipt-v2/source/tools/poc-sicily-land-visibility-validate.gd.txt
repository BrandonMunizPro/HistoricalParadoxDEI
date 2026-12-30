extends "res://tools/campaign-native-owner-validate.gd"
var render_drained=false
var diagnostic_shaders=[]
var probe_world
var draw_pose=Transform3D.IDENTITY
var draw_projection=Projection()
func capture_native_camera():
	draw_pose=probe_world.camera.get_camera_transform();draw_projection=probe_world.camera.get_camera_projection()
func project_native(point,size):
	var eye=draw_pose.affine_inverse()*point;var clip_point=draw_projection*Vector4(eye.x,eye.y,eye.z,1.)
	if clip_point.w<=0:return Vector2(-100000,-100000)
	return Vector2((clip_point.x/clip_point.w*.5+.5)*size.x,(.5-clip_point.y/clip_point.w*.5)*size.y)
func render_fence():call_deferred("mark_render_drained")
func mark_render_drained():render_drained=true
func diagnostic_shader(source,color):
	var code=source.code;var start=code.find("void fragment() {");assert(start>=0)
	var brace=code.find("{",start);var level=1;var end=brace+1
	while level>0 and end<code.length():
		if code[end]=="{":level+=1
		if code[end]=="}":level-=1
		end+=1
	code=code.insert(end-1,"\nALBEDO=vec3("+color+");EMISSION=vec3(0.);\n")
	code=code.replace("render_mode ","render_mode unshaded, ")
	var shader=Shader.new();shader.code=code;diagnostic_shaders.append(shader);return shader
func is_native_pixel(color):return (color.g>.55 and color.r<.45 and color.b<.45) or (color.r>.55 and color.g<.45 and color.b<.45)
func probe(world,plugin,image,points):
	var visible=0;var missing=[];var ready=0;var negative=0
	for geo in points:
		var sample=world.terrain_surface_authority.sample_surface(geo.x,geo.y)
		if sample.status!="ready":continue
		ready+=1
		if sample.elevation_metres<0:negative+=1;continue
		var p=plugin.frame.geo_to_local(geo.x,geo.y,sample.elevation_metres)
		var screen=project_native(p,image.get_size());var pixel=Vector2i(screen)
		if not Rect2i(65,145,1525,640).has_point(pixel):continue
		visible+=1;var found=false
		for dy in range(-2,3):
			for dx in range(-2,3):
				if is_native_pixel(image.get_pixelv(pixel+Vector2i(dx,dy))):found=true
		if not found:missing.append({"geo":geo,"screen":screen,"height":sample.elevation_metres,"pixel":image.get_pixelv(pixel)})
	return {"visibleSamples":visible,"missingSamples":missing.size(),"missingExamples":missing.slice(0,30),"readySamples":ready,"negativeInteriorSamples":negative}
func run():
	out="res://evidence/terrain3d/poc-sicily-land-visibility/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900);root.gui_disable_input=true
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var manifest=JSON.parse_string(FileAccess.get_file_as_string(runtime));var source_hashes={}
	for path in manifest.bindings:source_hashes[path]=FileAccess.get_sha256(path)
	source_hashes["res://tools/poc-sicily-land-visibility-validate.gd"]=FileAccess.get_sha256("res://tools/poc-sicily-land-visibility-validate.gd")
	var boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot)
	var world;var plugin;var deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world==null:continue
		world.automation_input_locked=true;world.settlements.building_system.autosave=false;plugin=world.get("poc_sicily")
		if plugin!=null and plugin.native_ready:break
	check(plugin!=null and plugin.native_ready,"Actual original POC terrain plugin loads")
	if plugin==null or not plugin.native_ready:finish({"initializationFailed":true});return
	deadline=Time.get_ticks_msec()+360000
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Original startup completes")
	var stable=0;deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if world.is_settled() else 0
		if stable>=20:break
	var identity=world.camera.get_instance_id();var state=world.settlements.building_system.model.encode()
	probe_world=world;RenderingServer.frame_pre_draw.connect(capture_native_camera)
	# Hold original actor producers only during terrain isolation. Exercise the
	# actual plugin update and original camera; no substitute terrain/world.
	world.set_process(false);plugin.set_process(false)
	var hidden=[]
	for node in world.find_children("*","GeometryInstance3D",true,false):
		if plugin.is_ancestor_of(node):continue
		hidden.append({"node":weakref(node),"visible":node.visible});node.visible=false
	var enabled=[]
	for asset in plugin.vegetation.assets.values():enabled.append({"asset":asset,"enabled":asset.enabled});asset.enabled=false
	var fog=world.scene_environment.fog_enabled;world.scene_environment.fog_enabled=false
	var original=[plugin.coarse.material.shader_override,plugin.fine.material.shader_override]
	plugin.coarse.material.shader_override=diagnostic_shader(original[0],"0.,1.,0.")
	plugin.fine.material.shader_override=diagnostic_shader(original[1],"1.,0.,0.")
	for terrain in [plugin.coarse,plugin.fine]:plugin.bind_ownership(terrain.material)
	if plugin.active>=0:preload("res://campaign_fine_support.gd").bind(plugin.fine,plugin.coarse)
	var focus_target=Node3D.new();focus_target.name="NativeCoverageExperiment";focus_target.top_level=true;plugin.add_child(focus_target)
	var points=[]
	for y in range(15,95,2):
		for x in range(15,180,2):
			var lon=12.+x*.02;var lat=36.4+y*.02
			if not plugin.owns(lon,lat):continue
			var q=Vector2i(floori((lon-11.8)/4.*plugin.island.get_width()),floori((38.6-lat)/2.2*plugin.island.get_height()));var interior=true
			for offset in [Vector2i.ZERO,Vector2i(-2,0),Vector2i(2,0),Vector2i(0,-2),Vector2i(0,2)]:
				var pixel=q+offset
				if not Rect2i(Vector2i.ZERO,plugin.island.get_size()).has_point(pixel) or plugin.island.get_pixelv(pixel).r<.5:interior=false
			if interior:points.append(Vector2(lon,lat))
	var records=[]
	var series=[{"id":"etna","geo":Vector2(15.11,37.7),"pitch":8.,"yaw":90.,"distances":[8.,11.9,12.1,22.,39.9,40.1,119.,121.,299.,301.,1000.,2800.,8500.,30000.]},{"id":"island","geo":Vector2(14.1,37.6),"pitch":48.,"yaw":90.,"distances":[12.,40.,120.,300.,1000.,2800.,8500.,30000.]},{"id":"taormina","geo":Vector2(15.3005,37.8505),"pitch":45.,"yaw":70.,"distances":[1.4,8.,11.9,12.1,22.,39.9,40.1,120.,2800.,30000.]}]
	var tracking_modes=["camera","focus"] if "--compare-tracking" in OS.get_cmdline_user_args() else ["product"]
	for tracking in tracking_modes:
		if tracking!="product":
			plugin.coarse.clipmap_target=focus_target if tracking=="focus" else null
			plugin.fine.clipmap_target=focus_target if tracking=="focus" else null
		await sweep(world,plugin,series,tracking,focus_target,points,records)
	plugin.coarse.clipmap_target=plugin.clipmap_focus;plugin.fine.clipmap_target=plugin.clipmap_focus
	RenderingServer.frame_pre_draw.disconnect(capture_native_camera)
	plugin.coarse.material.shader_override=original[0];plugin.fine.material.shader_override=original[1]
	world.scene_environment.fog_enabled=fog
	for item in hidden:
		var node=item.node.get_ref()
		if node!=null:node.visible=item.visible
	for item in enabled:item.asset.enabled=item.enabled
	check(world.settlements.building_system.model.encode()==state,"Original development state unchanged")
	check(world.camera.get_instance_id()==identity,"Original camera retained throughout diagnostic")
	for path in source_hashes:check(FileAccess.get_sha256(path)==source_hashes[path],"Source unchanged during land visibility probe: "+path)
	var report={"runtimeManifest":runtime,"records":records,"sourceHashes":source_hashes,"samplePoints":points.size(),"scope":"Diagnostic original-boot native rendered-land visibility through zoom cutoffs and far overview, with calibrated actual draw-camera projection and camera/focus clipmap tracking comparison. Green=parent, red=fine. Original actor producers held only during terrain isolation; not full feature continuity or user approval."}
	await plugin.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing:await process_frame
	boot.free();await process_frame;await process_frame;diagnostic_shaders.clear()
	RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	finish(report)
func sweep(world,plugin,series,tracking,focus_target,points,records):
	for route in series:
		var publication=-1;var resident_ids={}
		for distance in route.distances:
			check(not plugin.render_space.drawn and world.transform==Transform3D.IDENTITY,"Source frame restored before setting probe camera")
			var id=tracking+"-"+route.id+"-"+str(distance).replace(".","p")
			var pose={"id":id,"pose":[route.geo.x,route.geo.y,distance,route.pitch,route.yaw]}
			preload("res://campaign_terrain_review.gd").apply(world,pose)
			plugin.sync_camera();plugin.update_fine()
			# Recontact camera to the newly selected authority before stable probing.
			preload("res://campaign_terrain_review.gd").apply(world,pose);plugin.sync_camera()
			# Execute actual product land/water zoom policy while source actors stay
			# paused. Native foliage remains disabled only in this diagnostic pass.
			plugin._process(0.)
			if tracking=="product":
				if publication<0:
					publication=plugin.publications
					for region in plugin.fine.data.get_regions_active():resident_ids[region.location]=region.get_instance_id()
				check(plugin.publications==publication,id+": zoom does not republish or invalidate scenery")
				for region in plugin.fine.data.get_regions_active():check(resident_ids.get(region.location)==region.get_instance_id(),id+": native resident region identity retained")
				check(plugin.coarse.mesh_size==256 and plugin.max_resident<=4,id+": stable parent geometry and bounded residency")
			focus_target.global_position=plugin.frame.geo_to_local(world.focus.x,world.focus.y);focus_target.force_update_transform()
			for asset in plugin.vegetation.assets.values():asset.enabled=false
			for frame in [1,8]:
				for i in (1 if frame==1 else 7):
					await process_frame;await RenderingServer.frame_post_draw
				var image=root.get_texture().get_image();var result=probe(world,plugin,image,points)
				var target=plugin.frame.geo_to_local(world.focus.x,world.focus.y,world.elevation(world.focus.x,world.focus.y)*1000.)
				var projected=project_native(target,image.get_size())
				check(projected.distance_to(Vector2(image.get_size())*.5)<2.,id+": actual draw-camera projection calibrates to original target")
				if tracking=="product":check(result.missingSamples<=2,id+": native land remains rendered at sampled interior points")
				if frame==8:image.save_png(out+id+"-probe.png")
				var record={"id":id,"tracking":tracking,"frame":frame,"distance":distance,"probe":result,"targetScreen":projected,"fineSource":plugin.datasets[plugin.active].id if plugin.active>=0 else "","fineResident":plugin.fine.data.get_region_count(),"parentMeshSize":plugin.coarse.mesh_size,"clipmapTarget":plugin.coarse.get_clipmap_target_position(),"drawPose":draw_pose,"tracker":plugin.proxy_camera.global_position,"camera":plugin.frame.legacy_to_local(world.camera.global_position)}
				records.append(record);print("POC_LAND_PROBE ",id," frame=",frame," missing=",result.missingSamples,"/",result.visibleSamples," target=",projected)
