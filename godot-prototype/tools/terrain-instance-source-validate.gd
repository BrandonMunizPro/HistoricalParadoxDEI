extends SceneTree
const Source=preload("res://terrain_instance_source.gd")
const Job=preload("res://terrain_campaign_actor_job.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Packer=preload("res://scenery_buffers.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func finish(job):
	for index in 1000:
		if job.phase not in ["build","validate"]:break
		job.step(3,2000);await process_frame
	return job.phase=="ready"
func run():
	var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.use_custom_data=true;mm.mesh=BoxMesh.new();mm.instance_count=2
	var transforms=[Transform3D(Basis.from_euler(Vector3(.13,.27,.39)),Vector3(.012,.004,.008)),Transform3D(Basis.IDENTITY,Vector3(-.015,.009,.011))]
	var values=Packer.pack([transforms],[[Color(.143,.287,.391,.563),Color(.876,.754,.632,.519)]],[[Color(1,0,.12345,.67891),Color(0,1,-.4321,.2345)]])[0]
	check(Source.snapshot(mm).is_empty(),"Unowned source buffers use readback fallback")
	check(Source.publish(mm,values),"Game-owned source publishes its exact CPU upload")
	var first=Source.snapshot(mm)
	check(not first.is_empty() and Source.is_current(first),"CPU record is bound to the original resource and layout")
	check(first.data==mm.buffer,"CPU upload and renderer readback preserve exact transform/color/custom values")
	values[3]=99.
	check(Source.snapshot(mm).data[3]!=99.,"Caller cannot mutate the retained input buffer through its original array")
	first.data[3]=88.
	check(Source.snapshot(mm).data[3]!=88.,"Returned snapshot cannot mutate the owner's retained buffer")
	values=Source.snapshot(mm).data
	check(not Source.publish(mm,PackedFloat32Array([1.])),"Wrong-stride publication is rejected")
	var invalid=values.duplicate();invalid[0]=NAN
	check(not Source.publish(mm,invalid) and Source.is_current(first),"Nonfinite publication preserves the previous valid record")
	var duplicate=mm.duplicate(false)
	check(Source.snapshot(duplicate).is_empty(),"Copied metadata cannot authenticate a different resource")
	mm.instance_count=3
	check(Source.snapshot(mm).is_empty() and not Source.is_current(first),"Changed instance layout invalidates a CPU record")
	mm.instance_count=2
	check(Source.publish(mm,values) and not Source.is_current(first),"New upload advances record identity and revision")
	var fresh=Source.snapshot(mm)
	check(fresh.revision>first.revision,"Upload revisions increase monotonically")
	var host=Node3D.new();root.add_child(host)
	var field=MultiMeshInstance3D.new();field.multimesh=mm;host.add_child(field)
	var epoch={"value":1};var revision=func():return epoch.value
	var job=Job.new();job.begin(Frame.new(),{"field":field},revision)
	check(await finish(job),"Actor job accepts a CPU-owned source")
	check(job.cpu_sources.size()==1 and job.readback_batches==1,"CPU construction skips the initial readback but retains fresh renderer validation")
	var candidate=job.take()
	check(candidate!=null and candidate.sources_current(),"CPU-assisted candidate passes source freshness checks")
	check(candidate.root.get_child(0).multimesh.buffer==mm.buffer,"CPU-assisted clone preserves renderer instance data")
	candidate.clear()
	job=Job.new();job.begin(Frame.new(),{"field":field},revision)
	while job.cpu_sources.is_empty() and job.phase=="build":job.step(3,2000);await process_frame
	values[3]+=.001;Source.publish(mm,values)
	check(not job.step(3,2000) and job.phase=="failed","Managed re-upload cancels staging even without changing the external source epoch")
	job.cancel()
	job=Job.new();job.begin(Frame.new(),{"field":field},revision)
	mm.set_instance_transform(0,Transform3D(Basis.IDENTITY,Vector3(.7,0,0)))
	check(not await finish(job),"Renderer validation rejects an unregistered edit behind the CPU record")
	job.cancel();Source.publish(mm,values)
	job=Job.new();job.begin(Frame.new(),{"field":field},revision)
	check(await finish(job),"Fresh managed candidate reaches handoff readiness")
	Source.publish(mm,values)
	check(job.take()==null,"Owner re-upload invalidates a ready candidate before handoff")
	job.cancel()
	job=Job.new();job.begin(Frame.new(),{"field":field},revision)
	while job.cpu_sources.is_empty() and job.phase=="build":job.step(3,2000);await process_frame
	Source.release(mm)
	check(not job.step(3,2000) and Source.snapshot(mm).is_empty(),"Released owner record invalidates in-flight staging")
	job.cancel()
	mm.set_meta(Source.META,{"revision":1,"data":values})
	check(Source.snapshot(mm).is_empty(),"Plain metadata cannot impersonate a typed owner upload")
	var temporary=MultiMesh.new();temporary.transform_format=MultiMesh.TRANSFORM_3D
	Source.publish(temporary,PackedFloat32Array());var lifetime=Source.snapshot(temporary);temporary=null
	check(not Source.is_current(lifetime),"A CPU ticket does not keep its source resource alive")
	Source.release(mm);host.queue_free()
	for index in 5:await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"GPU CPU-upload ownership, immutable copies, record revisions, typed source binding, layout/finite-value rejection, actor capture reuse and mandatory fresh renderer validation. Not full source-owner notification coverage or live campaign cutover."}
	FileAccess.open("res://evidence/terrain3d/m0c-instance-source.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("INSTANCE_SOURCE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
