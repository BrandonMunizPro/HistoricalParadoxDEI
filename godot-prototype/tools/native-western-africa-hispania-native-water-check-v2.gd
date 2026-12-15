extends SceneTree
const OUT="res://evidence/terrain3d/native-hispania-south/native-water-review-2/"
var checks=0
var failures=[]
func check(ok,message):
	checks+=1
	if not ok:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func read(p):return JSON.parse_string(FileAccess.get_file_as_string(p))
func tag(c):
	if c.b>.5 and c.r>.5 and c.g<.1:return 0
	if c.b>.5 and c.g>.5 and c.r<.1:return 1
	return -1
func capture(viewport,path):
	for i in 4:await process_frame
	RenderingServer.force_draw();var image=viewport.get_texture().get_image();check(image.save_png(path)==OK,"Actual native GPU capture "+path);return image
func run():
	assert(not FileAccess.file_exists(OUT+"validation.json"),"Retain completed native proof");DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var viewport=SubViewport.new();viewport.size=Vector2i(128,128);viewport.own_world_3d=true;viewport.msaa_3d=Viewport.MSAA_DISABLED;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
	var environment=WorldEnvironment.new();var settings=Environment.new();settings.background_mode=Environment.BG_COLOR;settings.background_color=Color.BLACK;environment.environment=settings;viewport.add_child(environment)
	var camera=Camera3D.new();camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=256.;camera.near=.1;camera.far=10000.;camera.rotation_degrees=Vector3(-90,0,0);viewport.add_child(camera);camera.current=true
	var parent=read("res://data/terrain3d/native-regions/hispania-south-parent-v1/manifest.json");var terrain=Terrain3D.new();terrain.vertex_spacing=100.;terrain.collision_mode=0;terrain.free_editor_textures=false;terrain.data_directory=parent.nativeDirectory;terrain.mesh_size=64;viewport.add_child(terrain)
	var ground_code=RenderingServer.shader_get_code(terrain.material.get_shader_rid());check(ground_code.count("ALBEDO = mat.albedo_height.rgb * color_map.rgb;")==1,"Actual native terrain shader supports neutral diagnostic albedo without vertex changes");var ground_shader=Shader.new();ground_shader.code=ground_code.replace("ALBEDO = mat.albedo_height.rgb * color_map.rgb;","ALBEDO = vec3(0.15);");terrain.material.shader_override=ground_shader;terrain.material.shader_override_enabled=true
	var water=preload("res://native_hispania_south_water_render.gd").new();viewport.add_child(water);water.diagnostic()
	check(terrain.transform==Transform3D.IDENTITY and water.transform==Transform3D.IDENTITY and water.node.transform==Transform3D.IDENTITY,"Actual ground and original raw water use native identity metre transforms")
	var arrays=water.node.mesh.surface_get_arrays(0);check(arrays[Mesh.ARRAY_VERTEX].size()==546,"All 182 original triangles are rendered without changed indices or bed grading")
	var oracle=preload("res://native_hispania_south_water_oracle.gd").new();root.add_child(oracle);var policy=preload("res://native_hispania_south_water_policy_v3.gd").new(oracle);var source=read("res://evidence/terrain3d/native-hispania-south/water-samples-v1.json");var jobs=[];var pending=0;var stable_errors=0;var old=preload("res://native_hispania_south_water_policy.gd").new()
	for s in source.samples:
		var geo=policy.frame.unproject_precise(s.legacyXZ[0],s.legacyXZ[1]);var p=policy.frame.geo_to_local(geo.lon,geo.lat);var h=terrain.data.get_surface_height(p);var before=old.sample(geo.lon,geo.lat,h);var answer=policy.sample(geo.lon,geo.lat,h)
		var guarded=before.status=="unavailable";jobs.append({"sample":s,"geo":geo,"point":p,"height":h,"guarded":guarded})
		if guarded:pending+=1;check(answer.status=="unavailable","Boundary first query is pending, not a guessed classification")
		elif answer.status!="ready" or (answer.classification=="water")!=s.nativeHeightAllowsWater:stable_errors+=1
	check(stable_errors==0,"Existing certified interior classifications remain unchanged")
	await oracle.flush();var ready=0;var precision_unavailable=0;var total_water=0;var fallback_water=0;var fallback_ground=0;var selected=[];var seen={};var categories={}
	for job in jobs:
		var answer=policy.sample(job.geo.lon,job.geo.lat,job.height);job.answer=answer
		if answer.status=="unavailable":
			check(answer.reason=="raw-shore-float32-precision" and answer.uncertainty_metres<.15,"Only bounded original/native float32 raw-shore ambiguity remains unavailable");precision_unavailable+=1;continue
		check(answer.status=="ready","Supported original guard queries resolve after actual triangle/mask GPU readback");ready+=1
		if answer.get("classification","")=="water":total_water+=1
		if job.guarded:
			if answer.get("classification","")=="water":fallback_water+=1
			else:fallback_ground+=1
		var key=oracle.key(job.point,job.height);var category=job.sample.lake+"|"+str(job.guarded)+"|"+answer.get("classification","")+"|"+str(job.sample.originalMaskHidden)
		if not seen.has(key) and categories.get(category,0)<10:
			seen[key]=true;categories[category]=categories.get(category,0)+1;selected.append(job)
	check(ready+precision_unavailable==7098 and precision_unavailable>0 and precision_unavailable<549 and pending==765 and oracle.pending.is_empty() and not oracle.busy and oracle.cache.size()<=oracle.MAX_CACHE,"Bounded cache/queue resolves full old guard cohorts")
	check(policy.sample(-5.,39.,NAN).status=="unavailable","Missing native ground never becomes ready water")
	var mismatches=[];var actual_water=0;var tested=0;var captures=[]
	for job in selected:
		var s=job.sample;camera.position=Vector3(job.point.x,s.waterLevelMetres+2000.,job.point.z)
		var ray=camera.project_ray_origin(Vector2(64.5,64.5));camera.position+=Vector3(job.point.x-ray.x,0,job.point.z-ray.z)
		for i in 4:await process_frame
		RenderingServer.force_draw();var image=viewport.get_texture().get_image();var pixel=camera.unproject_position(Vector3(job.point.x,s.waterLevelMetres,job.point.z));var position=Vector2i(floori(pixel.x),floori(pixel.y));var actual=tag(image.get_pixelv(position));var expected=-1
		if job.answer.classification=="water":expected=0 if job.answer.lake_id==water.records[0].id else 1
		if actual>=0:actual_water+=1
		if actual!=expected:mismatches.append({"lake":s.lake,"point":[job.point.x,job.point.z],"heightMetres":job.height,"levelMetres":s.waterLevelMetres,"guarded":job.guarded,"pixel":[pixel.x,pixel.y],"actualLakeIndex":actual,"expectedLakeIndex":expected})
		if captures.size()<2 and actual>=0:
			var path=OUT+"native-water-contact-"+str(captures.size())+".png";check(image.save_png(path)==OK,"Native actual water-contact screenshot");captures.append(path)
		tested+=1
		if tested%20==0:print("HISPANIA_NATIVE_WATER_PROGRESS ",tested,"/",selected.size()," differences=",mismatches.size())
	check(tested>30 and actual_water>0 and mismatches.is_empty(),"Actual native Terrain3D depth/original water triangles agree with queried interior and boundary probes")
	var batches=oracle.batches;var resolved=oracle.resolved;oracle.invalidate();check(oracle.cache.is_empty() and oracle.pending.is_empty(),"Explicit source-revision invalidation clears cached GPU decisions")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"sourceSamples":jobs.size(),"oldGuardedQueries":pending,"readyAfterReadback":ready,"remainingFloat32ShoreUnavailable":precision_unavailable,"queryWater":total_water,"fallbackWater":fallback_water,"fallbackGround":fallback_ground,"gpuBatches":batches,"gpuUniqueResolved":resolved,"nativePixelTests":tested,"actualNativeWaterPixels":actual_water,"nativeQueryDifferences":mismatches,"captures":captures,"providerRegistered":false,"viewerImplemented":false,"regionCutover":false,"scope":"Actual original raw triangles at metre coordinates, original historical fragment masks and native Terrain3D depth. CPU-certified interior remains; previously unavailable boundaries use bounded asynchronous actual-triangle GPU rasterization. Pending, missing-ground and explicitly bounded original/native float32 shore ambiguity remain unavailable. Diagnostic audit component, not a campaign-live viewer."}
	FileAccess.open(OUT+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("HISPANIA_NATIVE_WATER_CHECK ",JSON.stringify(result));viewport.free();oracle.free();quit(0 if failures.is_empty() else 1)
