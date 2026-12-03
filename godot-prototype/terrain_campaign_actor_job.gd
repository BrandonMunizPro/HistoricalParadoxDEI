extends RefCounted
## Cooperative actor staging. Caller must advance revision for every source edit
## affecting geometry/pose/topology, including edits without Resource.changed.
const Actors=preload("res://terrain_campaign_actors.gd")
const Materials=preload("res://terrain_campaign_materials.gd")
const Readback=preload("res://terrain_multimesh_readback.gd")
const InstanceSource=preload("res://terrain_instance_source.gd")
var candidate
var sources={}
var revision:Callable
var captured_revision=-1
var frame_id=""
var phase="idle"
var error=""
var validation=[]
var cursor=0
var steps=0
var max_step_usec=0
var budget_overruns=0
var max_phase_usec={"build":0,"validate":0}
var validation_profile={}
var build_stage="discover"
var discovery_queue=[]
var discovered={}
var discovered_instances=0
var capture_resources=[]
var capture_ids={}
var capture_index=0
var readback
var capture_values={}
var validation_buffers={}
var validation_stage="capture"
var readback_batches=0
var readback_total_usec=0
var readback_max_usec=0
var cpu_sources={}
var shader_preparation_stats={}
var capture_profile={}
func profile_capture(kind,started):
	if candidate==null or not candidate.profiling:return
	var elapsed=Time.get_ticks_usec()-started
	if not capture_profile.has(kind):capture_profile[kind]={"calls":0,"totalUsec":0,"maxUsec":0}
	capture_profile[kind].calls+=1;capture_profile[kind].totalUsec+=elapsed;capture_profile[kind].maxUsec=max(capture_profile[kind].maxUsec,elapsed)
func discover_actor_shaders(source):
	if not source is GeometryInstance3D:return true
	if not candidate.materials.prepare_material_shaders(source.material_override) or not candidate.materials.prepare_material_shaders(source.material_overlay):return fail(candidate.materials.last_error)
	var mesh=null
	if source is MeshInstance3D:
		mesh=source.mesh
		for index in source.get_surface_override_material_count():
			if not candidate.materials.prepare_material_shaders(source.get_surface_override_material(index)):return fail(candidate.materials.last_error)
	elif source is MultiMeshInstance3D and source.multimesh!=null:mesh=source.multimesh.mesh
	if mesh!=null:
		for index in mesh.get_surface_count():
			if not candidate.materials.prepare_material_shaders(mesh.surface_get_material(index)):return fail(candidate.materials.last_error)
	return true
func discover_step(max_items,max_usec):
	var started=Time.get_ticks_usec();var count=0
	while not discovery_queue.is_empty() and count<max_items:
		var source=discovery_queue.pop_back().get_ref()
		if source==null or not source.is_inside_tree():return fail("Source disappeared during buffer discovery")
		if discovered.has(source.get_instance_id()):return fail("Source actor roots overlap")
		discovered[source.get_instance_id()]=true
		if not discover_actor_shaders(source):return false
		# Watch mesh changes before asynchronous capture, not only during cloning.
		var mesh=null
		if source is MeshInstance3D:mesh=source.mesh
		elif source is MultiMeshInstance3D and source.multimesh!=null:mesh=source.multimesh.mesh
		if (mesh is ArrayMesh or mesh is ImmediateMesh) and not capture_ids.has(mesh.get_instance_id()):
			candidate.watch(mesh)
			capture_ids[mesh.get_instance_id()]=true;capture_resources.append(mesh)
		if discovered.size()+discovery_queue.size()+source.get_child_count()>Actors.MAX_NODES:return fail("Actor discovery node budget exceeded")
		if source is MultiMeshInstance3D and source.multimesh!=null:
			var mm=source.multimesh;discovered_instances+=mm.instance_count
			if mm.transform_format!=MultiMesh.TRANSFORM_3D or discovered_instances>Actors.MAX_INSTANCES:return fail("Unsupported/massive source instance data")
			if not capture_ids.has(mm.get_instance_id()):
				var id=mm.get_instance_id();capture_ids[id]=true
				var owned=InstanceSource.snapshot(mm)
				if owned.is_empty():capture_resources.append(mm)
				else:cpu_sources[id]=owned;capture_values[id]=owned.data
		for child in source.get_children():discovery_queue.append(weakref(child))
		count+=1
		if Time.get_ticks_usec()-started>=max_usec:break
	if discovery_queue.is_empty():
		if not candidate.materials.begin_shader_preparation():return fail(candidate.materials.last_error)
		build_stage="capture"
	return true
func capture_step(max_items):
	if readback!=null:
		var poll_started=Time.get_ticks_usec()
		var state=readback.poll()
		profile_capture("poll",poll_started)
		if not state.done:return false
		if state.cancelled:return fail("Instance readback was cancelled")
		var merge_started=Time.get_ticks_usec()
		capture_values.merge(state.buffers)
		profile_capture("merge",merge_started)
		readback_total_usec+=state.elapsedUsec;readback_max_usec=max(readback_max_usec,state.elapsedUsec);readback_batches+=1
		readback=null
	if capture_index>=capture_resources.size():return true
	var batch=[]
	for index in mini(8,mini(max_items,capture_resources.size()-capture_index)):
		batch.append(capture_resources[capture_index]);capture_index+=1
	readback=Readback.new()
	var request_started=Time.get_ticks_usec()
	var requested=readback.request(batch)
	profile_capture("request",request_started)
	if not requested:fail("Cannot request instance-buffer batch")
	return false
func fail(message):error=message;phase="failed";return false
func begin(frame,groups:Dictionary,source_revision:Callable):
	if phase!="idle":return fail("Actor job is single use")
	if not source_revision.is_valid():return fail("Authoritative source revision is required")
	var value=source_revision.call()
	if not value is int or value<0:return fail("Source revision must be a nonnegative integer")
	revision=source_revision;captured_revision=value;frame_id=frame.frame_id();sources=groups.duplicate()
	candidate=Actors.new(frame)
	if not candidate.begin_prepare(groups):return fail("; ".join(candidate.errors))
	for source in groups.values():discovery_queue.append(weakref(source))
	phase="build";return true
func current():
	if not revision.is_valid() or revision.call()!=captured_revision:return false
	if candidate==null or candidate.frame.frame_id()!=frame_id:return false
	for owned in cpu_sources.values():
		if not InstanceSource.is_current(owned):return false
	for id in candidate.changed_resources:
		if not candidate.watched[id] is Material:return false
	return true
func validate_one(item):
	if item.kind=="node":
		var record=candidate.seen[item.id];var source=record.source.get_ref()
		if source==null or not source.is_inside_tree():return false
		var children=[]
		for child in source.get_children():children.append(child.get_instance_id())
		return children==record.children
	if item.kind=="actor":
		var record=candidate.records[item.id];var source=record.source.get_ref()
		return source!=null and candidate.stamp(source)==record.stamp and candidate.geometry_stamp(source)==record.geometry and str(source.get_path())==record.path
	if item.kind=="material":
		var source=candidate.materials.originals[item.id].get_ref()
		if source==null or Materials.structure(source)!=candidate.materials.structures[item.id]:return false
		return source is ShaderMaterial or Materials.state_stamp(source)==candidate.materials.states[item.id]
	var record=candidate.multimesh_states[item.id];var source=record.source.get_ref()
	return source!=null and validation_buffers.has(item.id) and validation_buffers[item.id]==record.buffer and source.custom_aabb==record.aabb
func step(max_items=16,max_usec=2000):
	if phase in ["failed","cancelled","taken","ready"]:return phase=="ready"
	if max_items<1 or max_usec<1:return fail("Positive actor work limits required")
	var started=Time.get_ticks_usec()
	if not current():return fail("Actor source revision, resources or frame changed")
	var remaining=maxi(1,max_usec-(Time.get_ticks_usec()-started))
	var work_phase=phase
	candidate.materials.profiling=candidate.profiling
	if phase=="build":
		if build_stage=="discover":discover_step(max_items,remaining)
		elif build_stage=="capture":
			if capture_step(max_items):candidate.preloaded_buffers=capture_values;capture_values={};build_stage="shaders"
		elif build_stage=="shaders":
			shader_preparation_stats=candidate.materials.poll_shader_preparation()
			if shader_preparation_stats.failed or shader_preparation_stats.cancelled:return fail(shader_preparation_stats.error)
			if shader_preparation_stats.done:build_stage="clone"
		else:candidate.prepare_step(max_items,remaining)
		if phase=="failed":return false
		if not candidate.errors.is_empty():return fail("; ".join(candidate.errors))
		if build_stage=="clone" and not candidate.preparing:
			for id in candidate.seen:validation.append({"kind":"node","id":id})
			for id in candidate.records:validation.append({"kind":"actor","id":id})
			for id in candidate.materials.originals:validation.append({"kind":"material","id":id})
			for id in candidate.multimesh_states:validation.append({"kind":"buffer","id":id})
			capture_resources=[];capture_index=0;capture_values={}
			for item in candidate.multimesh_states.values():capture_resources.append(item.source.get_ref())
			phase="validate"
	elif phase=="validate":
		if validation_stage=="capture":
			if capture_step(max_items):validation_buffers=capture_values;capture_values={};validation_stage="items"
			if phase=="failed":return false
		else:
			validate_step(max_items,max_usec,started)
	else:return fail("Actor job has not begun")
	var elapsed=Time.get_ticks_usec()-started;max_step_usec=max(max_step_usec,elapsed);steps+=1
	max_phase_usec[work_phase]=max(max_phase_usec[work_phase],elapsed)
	if elapsed>max_usec:budget_overruns+=1
	return phase=="ready"
func validate_step(max_items,max_usec,started):
		var count=0
		while cursor<validation.size() and count<max_items:
			var item_started=Time.get_ticks_usec()
			if not validate_one(validation[cursor]):return fail("Source changed during staged actor validation")
			if candidate.profiling:
				var kind=validation[cursor].kind;var elapsed_item=Time.get_ticks_usec()-item_started
				if not validation_profile.has(kind):validation_profile[kind]={"calls":0,"totalUsec":0,"maxUsec":0}
				validation_profile[kind].calls+=1;validation_profile[kind].totalUsec+=elapsed_item;validation_profile[kind].maxUsec=max(validation_profile[kind].maxUsec,elapsed_item)
			cursor+=1;count+=1
			if Time.get_ticks_usec()-started>=max_usec:break
		if cursor==validation.size():phase="ready"
func take():
	if phase!="ready" or not current():fail("Actor job is stale or incomplete");return null
	if not candidate.sync_shader_uniforms():fail("Animated material structure changed before publication");return null
	# Non-animated materials were validated in pages under the same authoritative
	# source revision. Redundant Resource.changed notifications need not poison a
	# candidate whose captured values have been verified.
	candidate.changed_resources.clear();candidate.dirty=false
	var result=candidate;candidate=null;phase="taken";return result
func cancel():
	var retired=discard()
	if retired!=null:retired.clear()
func discard():
	if readback!=null:readback.cancel();readback=null
	if candidate!=null:candidate.materials.cancel_shader_preparation()
	var result=candidate;candidate=null
	if phase!="taken":phase="cancelled"
	return result
func snapshot():return {"phase":phase,"steps":steps,"maxStepUsec":max_step_usec,"maxPhaseUsec":max_phase_usec.duplicate(),"budgetOverruns":budget_overruns,"validationDone":cursor,"validationTotal":validation.size(),"sourceRevision":captured_revision,"error":error,"validationProfile":validation_profile.duplicate(true),"buildProfile":candidate.operation_profile.duplicate(true) if candidate!=null else {},"materialProfile":candidate.materials.operation_profile.duplicate(true) if candidate!=null else {},"captureProfile":capture_profile.duplicate(true),"shaderPreparation":shader_preparation_stats.duplicate(true),"readbackBatches":readback_batches,"readbackTotalUsec":readback_total_usec,"maxReadbackCallbackUsec":readback_max_usec,"buildStage":build_stage,"cpuSourceBuffers":cpu_sources.size()}
