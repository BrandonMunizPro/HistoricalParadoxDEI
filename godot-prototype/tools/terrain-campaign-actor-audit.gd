extends SceneTree
## Isolated audit of real campaign actor groups and ephemeral property edits.
const Actors=preload("res://terrain_campaign_actors.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Job=preload("res://terrain_campaign_actor_job.gd")
const Driver=preload("res://terrain_campaign_update_driver.gd")
const CameraBridge=preload("res://terrain_campaign_camera.gd")
class AuditHost extends Node3D:
	var active=true
	var authority
	var actors
	var sources={}
	var last_error=""
	var source_camera
	var native_camera
	var camera_bridge
	func selected_sources():return sources
	func refresh_camera():return camera_bridge.sync(source_camera,native_camera)
	func refresh_shader_uniforms():return actors.sync_shader_uniforms()
	func _stage_scheduled_actors(candidate):candidate.root.visible=false;add_child(candidate.root);return true
	func _adopt_scheduled_actors(candidate,selected):
		var previous=actors;actors=candidate;sources=selected.duplicate()
		previous.root.visible=false;candidate.root.visible=true
		remove_child(previous.root);return previous
var paths={}
var seen={}
func _initialize():call_deferred("run")
func material_paths(material):
	if material==null or seen.has(material.get_instance_id()):return
	seen[material.get_instance_id()]=true
	if material is ShaderMaterial and material.shader!=null:paths[material.shader.resource_path]=true
	material_paths(material.next_pass)
func scan(node):
	if node is GeometryInstance3D:
		material_paths(node.material_override);material_paths(node.material_overlay)
		var mesh
		if node is MeshInstance3D:
			mesh=node.mesh
			for index in node.get_surface_override_material_count():material_paths(node.get_surface_override_material(index))
		elif node is MultiMeshInstance3D and node.multimesh!=null:mesh=node.multimesh.mesh
		if mesh!=null:
			for index in mesh.get_surface_count():material_paths(mesh.surface_get_material(index))
	for child in node.get_children():scan(child)
func run():
	var world=load("res://world.tscn").instantiate();root.add_child(world);world.capture_done=true
	var started=Time.get_ticks_msec()
	while world.detail_loading.covering and Time.get_ticks_msec()-started<90000:await process_frame
	if world.detail_loading.covering:push_error("Actor audit timed out at startup");quit(1);return
	world.select_site("roma");world.focus=world.goal_focus;world.distance=1.5;world.goal_distance=1.5;world.queue_tiles()
	started=Time.get_ticks_msec()
	var stable=0
	while Time.get_ticks_msec()-started<90000:
		await process_frame
		stable=stable+1 if world.is_settled() else 0
		if stable>=6:break
	var sources=world.native_campaign_actor_sources()
	if sources==null:push_error("Required campaign actor groups unavailable");quit(1);return
	var absent=[]
	for id in ["research-markers","city-environment"]:
		if not sources.has(id):absent.append(id)
	for node in sources.values():scan(node)
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/roma/manifest.json"))
	var bridge=Actors.new(Frame.new(data.originLonLat[0],data.originLonLat[1]))
	var prepare_started=Time.get_ticks_usec()
	var ready=bridge.prepare(sources)
	var prepare_ms=(Time.get_ticks_usec()-prepare_started)/1000.
	var incremental={"attempted":false}
	if ready:
		var original_root=bridge.root
		var update_started=Time.get_ticks_usec()
		var plan=bridge.plan_incremental(sources)
		var plan_ms=(Time.get_ticks_usec()-update_started)/1000.
		var updated=not plan.is_empty() and bridge.commit_incremental(plan)
		incremental={"attempted":true,"passed":updated,"elapsedMs":(Time.get_ticks_usec()-update_started)/1000.,"planMs":plan_ms,"sameRoot":bridge.root==original_root,"stats":bridge.last_update_stats.duplicate()}
		var uniform_changes=0
		for item in bridge.materials.originals.values():
			var original=item.get_ref()
			if not original is ShaderMaterial or original.shader==null:continue
			for uniform in original.shader.get_shader_uniform_list():
				if uniform.name=="camera_distance":original.set_shader_parameter("camera_distance",2.);uniform_changes+=1
		update_started=Time.get_ticks_usec()
		plan=bridge.plan_incremental(sources)
		updated=not plan.is_empty() and bridge.commit_incremental(plan)
		incremental["uniformChanges"]=uniform_changes
		incremental["uniformUpdatePassed"]=updated
		incremental["uniformUpdateMs"]=(Time.get_ticks_usec()-update_started)/1000.
		incremental["uniformStats"]=bridge.last_update_stats.duplicate()
		for item in bridge.materials.originals.values():
			var original=item.get_ref()
			if not original is ShaderMaterial or original.shader==null:continue
			for uniform in original.shader.get_shader_uniform_list():
				if uniform.name=="camera_distance":original.set_shader_parameter("camera_distance",3.)
		update_started=Time.get_ticks_usec()
		incremental["shaderOnlyPassed"]=bridge.sync_shader_uniforms()
		incremental["shaderOnlyMs"]=(Time.get_ticks_usec()-update_started)/1000.
		incremental["shaderOnlyStats"]=bridge.last_update_stats.duplicate()
	# Freeze the isolated source world's update loop while measuring chunked
	# snapshot work. Production must supply real owner revisions, not this fixture.
	world.set_process(false)
	var source_epoch={"value":1};var staged=Job.new()
	var cooperative={"began":staged.begin(bridge.frame,sources,func():return source_epoch.value)}
	staged.candidate.profiling=true
	var isolated_view=SubViewport.new();isolated_view.own_world_3d=true;isolated_view.render_target_update_mode=SubViewport.UPDATE_DISABLED;root.add_child(isolated_view)
	staged.candidate.root.visible=false
	var empty_attach_started=Time.get_ticks_usec();isolated_view.add_child(staged.candidate.root)
	cooperative["emptyRootAttachmentUsec"]=Time.get_ticks_usec()-empty_attach_started
	cooperative["attachmentMode"]="hidden empty root before paged construction in isolated disabled viewport"
	var job_started=Time.get_ticks_usec();var iterations=0
	while staged.phase in ["build","validate"] and iterations<3000:
		staged.step(8,2000);iterations+=1;await process_frame
	cooperative["wallMs"]=(Time.get_ticks_usec()-job_started)/1000.
	cooperative["job"]=staged.snapshot()
	var staged_actors=staged.take()
	cooperative["passed"]=staged_actors!=null
	if staged_actors!=null:
		cooperative["actors"]=staged_actors.snapshot()
		cooperative["sourceCurrent"]=staged_actors.sources_current()
		# Nodes have entered the isolated tree through bounded build calls.
		# Visibility publication and detachment remain separately measured costs.
		var reveal_started=Time.get_ticks_usec();staged_actors.root.visible=true
		cooperative["rootRevealUsec"]=Time.get_ticks_usec()-reveal_started
		var hide_started=Time.get_ticks_usec();staged_actors.root.visible=false
		cooperative["rootHideUsec"]=Time.get_ticks_usec()-hide_started
		var detach_started=Time.get_ticks_usec()
		isolated_view.remove_child(staged_actors.root)
		cooperative["hiddenRootDetachmentUsec"]=Time.get_ticks_usec()-detach_started
		var retire_calls=0;var max_retire=0
		while retire_calls<3000:
			var retire_started=Time.get_ticks_usec();var retired=staged_actors.retire_step(8,2000)
			max_retire=max(max_retire,Time.get_ticks_usec()-retire_started);retire_calls+=1
			if retired:break
			await process_frame
		cooperative["retirementSteps"]=retire_calls;cooperative["maxRetirementUsec"]=max_retire
	else:staged.cancel()
	# Exercise full driver ticks with the actual declared census and camera, in a
	# disabled independent viewport. This host has no terrain/contact publication.
	isolated_view.size=Vector2i(world.camera.get_viewport().get_visible_rect().size)
	var host=AuditHost.new();isolated_view.add_child(host)
	host.authority={"frame":bridge.frame};host.sources=sources;host.source_camera=world.camera
	host.native_camera=Camera3D.new();host.add_child(host.native_camera);host.camera_bridge=CameraBridge.new(host.authority)
	host.actors=Actors.new(bridge.frame)
	var driver_report={"baselineReady":host.actors.prepare(sources)}
	if driver_report.baselineReady:
		host.add_child(host.actors.root)
		var driver=Driver.new();driver.profiling=true
		driver_report["configured"]=driver.configure(host,func():return source_epoch.value,8,2000)
		var driver_calls=0;var driver_started=Time.get_ticks_usec()
		while driver_calls<3000 and (driver.publications<1 or not driver.retired.is_empty()):
			driver.tick();driver_calls+=1;await process_frame
		driver_report["wallMs"]=(Time.get_ticks_usec()-driver_started)/1000.
		driver_report["calls"]=driver_calls;driver_report["driver"]=driver.snapshot()
		driver_report["sourceCurrent"]=host.actors.sources_current()
		driver_report["actors"]=host.actors.snapshot()
		driver_report["passed"]=driver.publications==1 and driver.retired.is_empty() and driver_report.sourceCurrent
		driver.stop()
	host.actors.clear();host.free()
	cooperative["isolatedDriver"]=driver_report
	isolated_view.free()
	cooperative["partialOwnerRevisions"]={"regionalScenery":world.scenery.source_revision(),"settlementPopulation":world.settlements.source_revision(),"regionalPending":world.scenery.actor_revision.pending,"populationPending":world.settlements.actor_revision.pending}
	cooperative["diagnosticOwnerAggregate"]=world.native_campaign_actor_revision_status()
	cooperative["productionActorRevision"]=world.native_campaign_actor_revision()
	var bindings={}
	for path in ["res://terrain_campaign_revision_set.gd","res://terrain_shader_preparation.gd","res://settlement_visual_pipeline.gd","res://building_system.gd","res://political_map.gd"]:
		if FileAccess.file_exists(path):bindings[path]=FileAccess.get_sha256(path)
	for path in ["res://terrain_campaign_owner_revision.gd","res://settlement_population.gd","res://terrain_campaign_origin.gd","res://terrain_campaign_viewport.gd"]:bindings[path]=FileAccess.get_sha256(path)
	for path in ["res://world.gd","res://terrain_campaign_actors.gd","res://terrain_campaign_materials.gd","res://terrain_campaign_actor_job.gd","res://terrain_campaign_update_driver.gd","res://terrain_multimesh_readback.gd","res://terrain_instance_source.gd","res://regional_scenery.gd","res://scenery_buffers.gd","res://data/terrain3d/actor-material-review.json"]:bindings[path]=FileAccess.get_sha256(path)
	var report={"auditCompleted":true,"viewSettled":stable>=6,"readyForStaging":ready,"sourceSnapshotCurrent":ready and bridge.sources_current(),"snapshotPrepareMs":prepare_ms,"incremental":incremental,"cooperativeJob":cooperative,"bindings":bindings,"errors":bridge.errors.duplicate(),"declaredGroups":sources.keys(),"absentOptionalGroups":absent,"shaderPaths":paths.keys(),"actorSnapshot":bridge.snapshot(),"sites":world.sites.size(),"research":world.research.size(),"scope":"Isolated actual campaign Roma 1.5km declared actor audit, including hidden cached actors, property updates and cooperative staging/retirement with source world processing frozen. No development-save writes, exhaustive layer census, live edit-notification proof, native renderer cutover or performance acceptance."}
	FileAccess.open("res://evidence/terrain3d/campaign-actor-audit.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("CAMPAIGN_ACTOR_AUDIT ",JSON.stringify(report))
	var audit_passed=stable>=6 and ready and cooperative.get("passed",false) and cooperative.get("sourceCurrent",false) and driver_report.get("passed",false) and report.sourceSnapshotCurrent and incremental.get("passed",false)
	bridge.clear();world.queue_free()
	for index in 30:await process_frame
	quit(0 if audit_passed else 1)
