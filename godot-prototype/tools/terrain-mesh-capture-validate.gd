extends SceneTree
const Job=preload("res://terrain_campaign_actor_job.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Readback=preload("res://terrain_multimesh_readback.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func complete(job):
	for index in 1000:
		if job.phase not in ["build","validate"]:break
		job.step(2,2000);await process_frame
	return job.phase=="ready"
func wait_read(request):
	for index in 180:
		if request.poll().done:break
		await process_frame
	return request.poll()
func run():
	# Dummy rendering cannot validate surface counts or captured geometry. Stop
	# before creating fixtures or replacing the retained GPU evidence record.
	if DisplayServer.get_name()=="headless":
		printerr("MESH_CAPTURE_VALIDATION requires a desktop GPU renderer; retained evidence was not modified.")
		quit(2);return
	var host=Node3D.new();root.add_child(host)
	var mesh=ArrayMesh.new();var arrays=BoxMesh.new().get_mesh_arrays()
	var colors=PackedColorArray();colors.resize(arrays[Mesh.ARRAY_VERTEX].size());colors.fill(Color(.2,.4,.6,.8));arrays[Mesh.ARRAY_COLOR]=colors
	mesh.add_blend_shape("RoofLift")
	var shape=[];shape.resize(Mesh.ARRAY_MAX)
	for slot in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_TANGENT]:shape[slot]=arrays[slot]
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[shape])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[shape],{2.0:PackedInt32Array([0,1,2])})
	mesh.surface_set_name(0,"Walls");mesh.surface_set_name(1,"Roof")
	mesh.resource_name="Captured geometry";mesh.custom_aabb=AABB(Vector3(-2,-2,-2),Vector3(4,4,4))
	var material=StandardMaterial3D.new();material.albedo_color=Color.RED;mesh.surface_set_material(0,material)
	# MeshInstance blend-shape animation remains explicitly unsupported. A
	# MultiMesh retains the mesh's dormant blend-shape surface data unchanged.
	var actor=MultiMeshInstance3D.new();var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=mesh;mm.instance_count=1;mm.set_instance_transform(0,Transform3D.IDENTITY);actor.multimesh=mm;host.add_child(actor)
	var frame=Frame.new(12.491258174555,41.889976986485);var epoch={"value":1};var read=func():return epoch.value
	var job=Job.new();check(job.begin(frame,{"town":host},read),"ArrayMesh capture begins")
	job.candidate.profiling=true
	check(await complete(job),"ArrayMesh capture and staged validation complete")
	var candidate=job.take()
	check(candidate!=null,"Validated capture can be taken")
	if candidate!=null:
		var copy=candidate.meshes[mesh.get_instance_id()]
		check(copy!=mesh and copy.get_rid()!=mesh.get_rid(),"Captured geometry is independently owned")
		check(copy.get_surface_count()==2 and copy.resource_name==mesh.resource_name and copy.custom_aabb==mesh.custom_aabb,"Surface layout and resource properties survive")
		for surface in 2:
			check(copy.surface_get_arrays(surface)==mesh.surface_get_arrays(surface),"Exact vertex/index/normal/UV arrays survive surface "+str(surface))
			check(copy.surface_get_blend_shape_arrays(surface)==mesh.surface_get_blend_shape_arrays(surface),"Exact blend shape arrays survive surface "+str(surface))
			check(RenderingServer.mesh_get_surface(copy.get_rid(),surface).get("lods")==RenderingServer.mesh_get_surface(mesh.get_rid(),surface).get("lods"),"LODs survive surface "+str(surface))
			check(copy.surface_get_name(surface)==mesh.surface_get_name(surface),"Surface names survive")
		check(copy.surface_get_material(0)!=material and copy.surface_get_material(0).albedo_color==Color.RED,"Surface materials remain independently adapted")
		check(copy.surface_get_material(1)==null,"Empty surface material remains empty")
		check(copy.get_blend_shape_count()==1 and copy.get_blend_shape_name(0)=="RoofLift","Blend shape declaration survives")
		check(candidate.sources_current(),"Captured snapshot is current")
		mesh.surface_set_name(0,"Edited")
		check(not candidate.sources_current() and copy.surface_get_name(0)=="Walls","Source edit invalidates freshness without changing captured geometry")
		candidate.clear()
	job=Job.new();job.begin(frame,{"town":host},read);job.step(2,2000)
	mesh.surface_set_name(0,"Changed during capture")
	check(not job.step(2,2000) and job.phase=="failed","Mesh notification during asynchronous capture rejects job")
	job.cancel()
	job=Job.new();job.begin(frame,{"town":host},read)
	check(await complete(job),"Fresh capture recovers")
	mesh.surface_set_material(0,StandardMaterial3D.new())
	check(job.take()==null,"Mesh edit after validation rejects handoff")
	job.cancel()
	var batch=Readback.new();check(batch.request([mesh]),"Mesh RID readback starts")
	batch.cancel()
	for index in 3:await process_frame
	check(batch.poll().cancelled and batch.poll().buffers.is_empty(),"Cancelled mesh capture discards results")
	var immutable=Readback.new();immutable.request([mesh,mm])
	var captured=await wait_read(immutable);var mesh_id=mesh.get_instance_id()
	check(captured.done and not captured.cancelled and captured.buffers.has(mm.get_instance_id()),"Mixed mesh/instance batch completes")
	var original_bytes=captured.buffers[mesh_id][0].vertex_data.duplicate()
	captured.buffers[mesh_id][0].vertex_data[0]=255-int(original_bytes[0])
	captured.buffers[mesh_id][0]["injected"]=true;captured.buffers[mesh_id].pop_back()
	var repeated=immutable.poll()
	check(repeated.buffers[mesh_id].size()==2 and not repeated.buffers[mesh_id][0].has("injected") and repeated.buffers[mesh_id][0].vertex_data==original_bytes,"Poll results cannot mutate retained arrays, dictionaries or packed geometry")
	var transient=ArrayMesh.new();transient.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var transient_ref=weakref(transient);var retained=Readback.new();var transient_id=transient.get_instance_id()
	retained.request([transient]);transient=null
	check(transient_ref.get_ref()!=null,"Pending mesh capture retains source RID lifetime")
	var lifetime=await wait_read(retained)
	check(lifetime.done and lifetime.buffers[transient_id].size()==1,"Mesh capture survives loss of external source reference")
	# Deliberately stage a stale captured count before dispatch to make the
	# request/callback layout race deterministic rather than timing-dependent.
	var shrinking=ArrayMesh.new();shrinking.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var changed=Readback.new();changed.started=true;changed.held=[mm,shrinking]
	changed.ids=[mm.get_instance_id(),shrinking.get_instance_id()];changed.rids=[mm.get_rid(),shrinking.get_rid()];changed.surface_counts=[-1,1]
	shrinking.clear_surfaces();RenderingServer.call_on_render_thread(Callable(changed,"_read"))
	var mismatch=await wait_read(changed)
	check(mismatch.done and mismatch.cancelled and mismatch.buffers.is_empty(),"Changed renderer surface count rejects entire batch before any out-of-bounds read")
	host.free()
	for index in 3:await process_frame
	var report={"checks":checks,"failures":failures,"passed":failures.is_empty(),"scope":"GPU ArrayMesh asynchronous surface capture, exact arrays/LODs/names/materials, isolation, cancellation and notification guards. No campaign performance acceptance or live cutover."}
	FileAccess.open("res://evidence/terrain3d/m0c-mesh-capture.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("MESH_CAPTURE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
