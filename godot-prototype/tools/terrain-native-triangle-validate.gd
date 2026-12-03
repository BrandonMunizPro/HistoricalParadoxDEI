extends SceneTree
const Provider=preload("res://terrain_native_triangle_provider.gd")
const Probe=preload("res://terrain_rendered_boundary_probe.gd")
var checks=0
var failures=[]
var epochs={"source":1,"native":1}
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	if DisplayServer.get_name()=="headless" or "--building-test-no-save" not in OS.get_cmdline_user_args():printerr("Triangle audit requires GPU and disabled saving");quit(2);return
	var audit=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/terrain3d/campaign-origin-audit.json"));var binding=audit.pairedCapture.boundaryComposition.innerRenderedBoundary.binding
	var frame=preload("res://terrain_coordinate_frame.gd").new(binding.frame.originLonLat[0],binding.frame.originLonLat[1],int(binding.frame.originRevision))
	var viewport=SubViewport.new();viewport.own_world_3d=true;viewport.size=Vector2i(768,768);viewport.use_debanding=false;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
	var view=load("res://terrain3d_roma.tscn").instantiate();var bundle=audit.candidateSurfaceBinding
	check(view.prepare_candidate_bundle(bundle.candidateBundlePath,bundle.candidateBundleSha256),"Same immutable campaign guard loads cold before initialization")
	viewport.add_child(view);view.set_process(false)
	for child in view.get_children():
		if child is CanvasLayer or child is Label3D:child.visible=false
	var focus_mode="--focus-window" in OS.get_cmdline_user_args();var focus:Node3D
	var terrain=view.terrain;terrain.mesh_size=48 if focus_mode else 256
	if focus_mode:focus=Node3D.new();view.add_child(focus);terrain.set_clipmap_target(focus)
	var basis=binding.cameraBasis;view.camera.global_transform=Transform3D(Basis(Vector3(basis[0][0],basis[0][1],basis[0][2]),Vector3(basis[1][0],basis[1][1],basis[1][2]),Vector3(basis[2][0],basis[2][1],basis[2][2])),Vector3(binding.cameraPositionMetres[0],binding.cameraPositionMetres[1],binding.cameraPositionMetres[2]));terrain.set_camera(view.camera)
	for i in 8:await process_frame;RenderingServer.force_draw()
	terrain.process_mode=Node.PROCESS_MODE_DISABLED
	var material=terrain.material
	for property in material.get_property_list():
		if String(property.name).begins_with("show_") and material.get(property.name) is bool:material.set(property.name,false)
	var mask=preload("res://terrain_candidate_land_mask.gd").new();var land_source=Image.load_from_file("res://data/regional/land.png");var regional=JSON.parse_string(FileAccess.get_file_as_string("res://data/regional/manifest.json"))
	check(mask.capture(land_source,regional.bounds,view.surface_bounds,512.,{"path":"res://data/regional/land.png","sha256":FileAccess.get_sha256("res://data/regional/land.png"),"policySha256":FileAccess.get_sha256("res://world.gd")}),"Actual source land raster snapshots with provenance")
	var classifier=preload("res://terrain_tiber_land_classifier.gd").new();check(classifier.capture(mask,preload("res://coast_catalog.gd").new()),"Actual source coastal-clearance classification snapshots independently")
	var kind={"value":"source","mutate":false};var classify=func(lon,lat):
		if kind.mutate:epochs.source+=1;kind.mutate=false
		return classifier.classify(lon,lat) if kind.value=="source" else kind.value
	var provider=Provider.new();var rect=Rect2(-384,-384,768,768)
	var policy="focus-window-48" if focus_mode else "frozen-camera-256"
	check(provider.prepare(terrain,frame,rect,func():return epochs.native,func():return epochs.source,classify,policy),"Explicit fine-triangle candidate prepares: "+provider.last_error)
	check(not provider.is_ready() and provider.sample_surface(frame.origin_lon,frame.origin_lat).status=="unavailable","Unverified triangle geometry cannot serve placement")
	if provider.index==null or not provider.geometry_current():provider.close();viewport.free();quit(1);return
	var saved={"override":material.shader_override,"enabled":material.shader_override_enabled,"parameters":material.get("_shader_parameters").duplicate()}
	var code=Probe.instrument(RenderingServer.shader_get_code(material.get_shader_rid()),true);check(not code.is_empty(),"Actual native vertex shader supports calibrated raster probe")
	var probe_camera=Camera3D.new();view.add_child(probe_camera);probe_camera.projection=Camera3D.PROJECTION_ORTHOGONAL;probe_camera.size=768.;probe_camera.near=.5;probe_camera.far=8192.;probe_camera.position=Vector3(0,2048,0);probe_camera.look_at(Vector3.ZERO,Vector3.FORWARD)
	var environment=Environment.new();environment.background_mode=Environment.BG_COLOR;environment.background_color=Color.WHITE;environment.tonemap_mode=Environment.TONE_MAPPER_LINEAR;probe_camera.environment=environment;probe_camera.make_current();terrain.set_camera(view.camera)
	var shader=Shader.new();shader.code=code;material.shader_override=shader;material.shader_override_enabled=true
	var output=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d/native-triangle-fixtures/run-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]).simplify_path();DirAccess.make_dir_recursive_absolute(output)
	var probe=Probe.new();var images=[]
	for mode in 2:
		material.set_shader_param("migration_probe_mode",mode);var image=await probe.capture(viewport,100 if mode==0 else 0);images.append(image);check(image.save_png(output.path_join("native-"+str(mode)+".png"))==OK,"Full interior raster retained for mode "+str(mode))
	material.shader_override=saved.override;material.shader_override_enabled=saved.enabled;material.set("_shader_parameters",saved.parameters);view.camera.make_current();terrain.set_camera(view.camera);probe_camera.free()
	check(provider.geometry_current() and not provider.is_ready(),"Diagnostic camera/shader/parameter restoration preserves pending geometry")
	var samples=[];var api_errors=[];var missing=0
	for y in range(0,768,4):
		for x in range(0,768,4):
			var point=Vector3(x-383.5,0,y-383.5);var height=Probe.height(images[0],x,y);var value=provider.index.sample(point)
			if not is_finite(height) or not value.ready:missing+=1;continue
			var sample={"point":point,"height":height};var same=value.minimumBarycentric>.01
			for delta in [Vector3(1,0,0),Vector3(0,0,1),Vector3(1,0,1)]:
				var other=provider.index.sample(point+delta)
				if not other.ready or other.triangle!=value.triangle or other.minimumBarycentric<=.01:same=false
			if same:sample["normal"]=Probe.normal(images[1],x,y)
			samples.append(sample);api_errors.append(abs(height-terrain.data.get_surface_height(point)))
	check(missing==0 and samples.size()==36864,"All 9216 interior cells supply four raster heights each")
	check(not provider.verify_raster_samples(samples.slice(4)) and not provider.is_ready(),"Missing cell coverage cannot certify partial geometry")
	var incorrect=samples[0].duplicate();incorrect.height+=1.
	check(not provider.verify_raster_samples([incorrect]) and not provider.is_ready(),"Incorrect actual raster height cannot certify a provider")
	check(provider.verify_raster_samples(samples),"Full actual fine-raster geometry verifies triangle authority: "+provider.last_error)
	check(provider.is_ready() and provider.certificate.cells==9216,"Only verified fine geometry becomes queryable")
	check(not provider.verify_raster_samples(samples) and provider.is_ready(),"A verified provider cannot silently replace its certificate")
	var certificate=provider.certificate.duplicate(true)
	var camera_proofs=[]
	if focus_mode:
		var original_pose=view.camera.global_transform
		for position in [Vector3(1100,800,600),Vector3(0,350,400),Vector3(-500,2400,2800)]:
			view.camera.position=position;view.camera.look_at(Vector3(0,36,0));terrain.process_mode=Node.PROCESS_MODE_ALWAYS
			for i in 8:await process_frame;RenderingServer.force_draw()
			terrain.process_mode=Node.PROCESS_MODE_DISABLED
			check(provider.is_ready(),"Viewing-camera orbit/zoom retains focus-window triangle certificate")
			var independent_provider=Provider.new();check(independent_provider.prepare(terrain,frame,rect,func():return epochs.native,func():return epochs.source,classify,policy),"Moved-view verification prepares independently")
			var pose_dir=output.path_join("view-"+str(camera_proofs.size()));DirAccess.make_dir_recursive_absolute(pose_dir)
			var proof=await preload("res://terrain_native_triangle_raster.gd").new().certify(view,viewport,independent_provider,[],pose_dir)
			check(proof.completed and provider.is_ready(),"Actual full-window raster remains fine-grid at moved viewing camera")
			proof["viewPositionMetres"]=[position.x,position.y,position.z];camera_proofs.append(proof);independent_provider.close()
		view.camera.global_transform=original_pose
		var rejected=Provider.new();check(not rejected.prepare(terrain,frame,Rect2(-392,-392,784,784),func():return epochs.native,func():return epochs.source,classify,policy),"Focus policy rejects coverage outside conservative unmorphed core");rejected.close()
	var live=preload("res://terrain_surface_authority.gd").new(frame);var retained=live.snapshot().duplicate(true);var context=preload("res://terrain_contact_candidate.gd").new()
	check(context.configure(live,provider,view.surface_bounds,func():return epochs.source,func():return epochs.native),"Existing private contact context binds verified triangle provider")
	var contact=context.building_contact({"position":Vector2.ZERO,"angle":.2,"footprint":Vector2(.012,.008)},frame.origin_lon,frame.origin_lat,{"sampleSpacingM":2.,"maxReliefM":10.,"maxGrade":.5})
	check(contact.valid and contact.candidateBinding.current,"Existing building contact planner samples actual classified native triangles")
	check(context.footprint(frame.origin_lon,frame.origin_lat,Vector2(20,20)).status=="ready","Bounded footprint guard accepts fully verified source-classified interior")
	var farm=preload("res://grain_farm_environment.gd").new();root.add_child(farm);var projected=frame.local_to_legacy(Vector3.ZERO)
	farm.setup(context,projected,.2,{"yard":{"centerM":[0,0],"sizeM":[4,4]},"fields":[{"centerM":[8,0],"sizeM":[4,4]}],"threshing":{"centerM":[0,8],"radiusM":1}})
	check(farm.visible and farm.crops.multimesh.instance_count>0,"Existing private farm builds ground/crop buffers through triangle authority")
	var crop=farm.crops.multimesh.get_instance_transform(0).origin;var geo=context.unproject(crop);var crop_surface=provider.sample_surface(geo.x,geo.y)
	check(crop_surface.status=="ready" and abs(crop.y-(crop_surface.elevation_metres*.001-.00006))<.000001,"Private crop contact uses actual triangle height with preserved 6 cm offset")
	kind.value="unknown";check(not context.building_contact({"position":Vector2.ZERO,"angle":0.,"footprint":Vector2(.01,.01)},frame.origin_lon,frame.origin_lat,{"sampleSpacingM":2.,"maxReliefM":10.,"maxGrade":.5}).valid,"Unknown source land blocks private building contact")
	kind.value="water";check(context.footprint(frame.origin_lon,frame.origin_lat,Vector2(10,10)).status!="ready","Water blocks private farm/building footprint")
	kind.value="source"
	var outside=frame.local_to_geo(Vector3(400,0,0));check(provider.sample_surface(outside.lon,outside.lat).status=="out_of_coverage","Unverified geographic coverage has no bilinear/legacy fallback")
	var pose=view.camera.transform;view.camera.position.x+=1.
	if focus_mode:check(provider.is_ready() and context.current(),"View movement alone retains fixed-focus private contacts")
	else:check(not provider.is_ready() and not context.current(),"LOD-camera movement invalidates query certification")
	view.camera.transform=pose
	if focus_mode:
		focus.position.x=8.;check(not provider.is_ready() and not context.current(),"Geometry focus movement invalidates old contact window");focus.position.x=0.
	terrain.mesh_size=128;check(not provider.is_ready(),"Unsupported native mesh refuses fine-triangle contacts");terrain.mesh_size=48 if focus_mode else 256
	for i in 4:await process_frame;RenderingServer.force_draw()
	check(provider.is_ready(),"Restored exact camera/resolution retains the immutable certificate")
	epochs.native+=1;farm.update_surface(true);check(not provider.is_ready() and not farm.visible,"Terrain revision loss hides farm and invalidates triangle contacts");epochs.native-=1
	epochs.source+=1;check(not provider.is_ready() and not context.current(),"Source revision change invalidates triangle context");epochs.source-=1
	kind.mutate=true;check(provider.sample_surface(frame.origin_lon,frame.origin_lat).status=="unavailable","Mid-query source mutation rejects a sampled height");epochs.source-=1
	frame.origin_revision+=1;check(not provider.is_ready(),"Origin revision change invalidates triangle authority");frame.origin_revision-=1
	data_invalidation(provider,terrain)
	check(live.snapshot()==retained and live.providers.is_empty(),"All private contact preparation and failures preserve retained authority")
	check(classifier.source_files_current() and mask.matches_source(land_source),"Actual source classification inputs remain unchanged")
	farm.free();context.close();provider.close();check(not provider.is_ready(),"Closed triangle provider cannot serve contacts")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"certificate":certificate,"oldApiVsActualRasterMetres":Probe.metrics(api_errors),"classification":classifier.binding(),"bundle":bundle,"output":output,"privateBuildingContact":contact,"eligibleForPublication":false,"scope":"Cold original Roma/immutable guard, original campaign LOD camera at experimental mesh256. Full 768 m interior GPU verification and private existing building/farm consumers with source raster/coast classification. No live contact adoption, moving-camera/streaming policy, pilot release or saves."}
	report["geometryPolicy"]=policy;report["viewCameraProofs"]=camera_proofs
	if focus_mode:report.scope="Cold original Roma/native guard at original mesh48 and explicit fixed focus target; dense GPU proof across view-camera orbit/zoom and private component contacts. No target-window movement, full campaign adoption, streaming, release or save writes."
	var destination="res://evidence/terrain3d/m0c-focus-triangle-provider.json" if focus_mode else "res://evidence/terrain3d/m0c-native-triangle-provider.json"
	FileAccess.open(destination,FileAccess.WRITE).store_string(JSON.stringify(report,"  "));print("NATIVE_TRIANGLE_AUTHORITY ",JSON.stringify(report));viewport.free();quit(0 if failures.is_empty() else 1)
func data_invalidation(provider,terrain):
	var point=Vector3(16,0,16);var original=terrain.data.get_height(point)
	terrain.data.set_height(point,original+.25);terrain.data.update_maps(Terrain3DRegion.TYPE_HEIGHT)
	check(not provider.is_ready(),"Actual in-memory native height edit invalidates retained triangle samples")
	terrain.data.set_height(point,original);terrain.data.update_maps(Terrain3DRegion.TYPE_HEIGHT)
	check(terrain.data.get_height(point)==original and not provider.is_ready(),"Restoring height data cannot revive a stale raster certificate")
