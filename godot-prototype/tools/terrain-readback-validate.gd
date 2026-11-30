extends SceneTree
const Readback=preload("res://terrain_multimesh_readback.gd")
const Job=preload("res://terrain_campaign_actor_job.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func wait_read(request):
	for index in 180:
		var state=request.poll()
		if state.done:return state
		await process_frame
	return request.poll()
func finish(job):
	for index in 1000:
		if job.phase not in ["build","validate"]:break
		job.step(3,2000);await process_frame
	return job.phase=="ready"
func run():
	var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.use_custom_data=true;mm.instance_count=3;mm.mesh=BoxMesh.new()
	for index in 3:
		mm.set_instance_transform(index,Transform3D(Basis.from_euler(Vector3(.1,.2,.3)),Vector3(index*.01,.003,-.02)))
		mm.set_instance_color(index,Color(.2,.4,.6,.8));mm.set_instance_custom_data(index,Color(.3,.5,.7,.9))
	var empty=MultiMesh.new();empty.transform_format=MultiMesh.TRANSFORM_3D
	var request=Readback.new()
	check(not request.request([]) and not request.request([null]),"Empty or invalid buffer batches are rejected")
	check(request.request([mm,empty]),"Batched RID readback accepts populated and empty buffers")
	check(not request.request([mm]),"Readback request is single use")
	var state=await wait_read(request)
	check(state.done and not state.cancelled,"Asynchronous readback completes")
	check(state.buffers[mm.get_instance_id()]==mm.buffer,"Readback preserves instance transforms, colors and custom data exactly")
	check(state.buffers[mm.get_instance_id()].size()==60,"Captured 3D instance layout has expected stride")
	check(state.buffers[empty.get_instance_id()].is_empty(),"Zero-instance resource captures an empty buffer")
	check(state.elapsedUsec>=0,"Renderer callback duration is recorded separately")
	var cancelled=Readback.new();cancelled.request([mm]);cancelled.cancel()
	state=await wait_read(cancelled)
	check(state.done and state.cancelled and state.buffers.is_empty(),"Cancellation never publishes late renderer data")
	check(not cancelled.request([mm]),"Cancelled request cannot restart")
	var orphan=Readback.new()
	check(orphan.request([mm]),"Unpolled worker-dispatch request starts")
	var orphan_ref=weakref(orphan);orphan.cancel();orphan=null
	var release_deadline=Time.get_ticks_msec()+5000
	while orphan_ref.get_ref()!=null and Time.get_ticks_msec()<release_deadline:await process_frame
	check(orphan_ref.get_ref()==null,"Cancelled unpolled request reclaims its worker and releases retained ownership")
	var transient=MultiMesh.new();transient.transform_format=MultiMesh.TRANSFORM_3D;transient.instance_count=1
	var transient_id=transient.get_instance_id();var held=weakref(transient);var retained=Readback.new()
	retained.request([transient]);transient=null
	check(held.get_ref()!=null,"Readback retains the source resource while its RID is in flight")
	state=await wait_read(retained)
	check(state.done and state.buffers[transient_id].size()==12,"Retained resource completes without a scene-node owner")
	var host=Node3D.new();root.add_child(host)
	var field=MultiMeshInstance3D.new();field.multimesh=mm;host.add_child(field)
	var frame=Frame.new();var epoch={"value":1};var read=func():return epoch.value
	var job=Job.new();job.begin(frame,{"field":field},read)
	check(await finish(job),"Actor job completes both asynchronous capture passes")
	var actors=job.take()
	check(actors!=null and actors.sources_current(),"Batched actor snapshot passes full source freshness checks")
	check(actors.root.get_child(0).multimesh.buffer==mm.buffer,"Actor clone reuses captured input without losing buffer contents")
	check(job.readback_batches==2,"Source buffer is captured once for construction and once for fresh validation")
	actors.clear()
	job=Job.new();job.begin(frame,{"field":field},read)
	while job.build_stage!="clone" and job.phase=="build":job.step(3,2000);await process_frame
	mm.instance_count=4
	check(not await finish(job) and job.phase=="failed","Unsignalled instance-layout change rejects captured data before upload")
	job.cancel();mm.instance_count=3
	job=Job.new();job.begin(frame,{"field":field},read)
	while job.phase=="build":job.step(3,2000);await process_frame
	mm.set_instance_transform(0,Transform3D(Basis.IDENTITY,Vector3(.5,0,0)))
	check(not await finish(job),"Fresh validation readback catches an unsignalled in-place instance edit")
	job.cancel()
	job=Job.new();job.begin(frame,{"field":field},read)
	while job.readback==null and job.phase=="build":job.step(3,2000);await process_frame
	epoch.value+=1
	check(not job.step(3,2000) and job.phase=="failed","Source revision change rejects an in-flight buffer capture")
	job.cancel();check(job.candidate==null,"Cancelled actor job releases its partial snapshot")
	host.queue_free()
	for index in 8:await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"GPU render-thread batch readback fidelity, resource lifetime, cancellation, captured layout rejection and fresh source-buffer validation. No live campaign cutover or frame-time acceptance."}
	FileAccess.open("res://evidence/terrain3d/m0c-readback.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("READBACK_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
