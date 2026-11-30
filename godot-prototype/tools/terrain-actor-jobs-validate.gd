extends SceneTree
const Job=preload("res://terrain_campaign_actor_job.gd")
const Driver=preload("res://terrain_campaign_update_driver.gd")
const Actors=preload("res://terrain_campaign_actors.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
class Host extends Node3D:
	var active=true
	var authority
	var actors
	var sources={}
	var last_error=""
	var camera_ticks=0
	var animation_ticks=0
	func selected_sources():return sources
	func refresh_camera():camera_ticks+=1;return true
	func refresh_shader_uniforms():animation_ticks+=1;return actors.sync_shader_uniforms()
	func _stage_scheduled_actors(candidate):candidate.root.visible=false;add_child(candidate.root);return true
	func _adopt_scheduled_actors(candidate,selected):
		var previous=actors;actors=candidate;sources=selected.duplicate();candidate.root.visible=true
		previous.root.visible=false;remove_child(previous.root);return previous
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func finish(job,items=3):
	var limit=0
	while job.phase in ["build","validate"] and limit<2000:job.step(items,2000);limit+=1
	return job.phase=="ready"
func run():
	var frame=Frame.new(12.491258174555,41.889976986485)
	var host=Host.new();root.add_child(host);host.authority={"frame":frame}
	var camera=Camera3D.new();host.add_child(camera);camera.position=Vector3(0,3,6);camera.look_at(Vector3.ZERO)
	var source=Node3D.new();host.add_child(source)
	var material=StandardMaterial3D.new();material.albedo_color=Color("9e4e28")
	for index in 45:
		var node=MeshInstance3D.new();node.mesh=BoxMesh.new();node.mesh.size=Vector3.ONE*.001;node.material_override=material;node.position=Vector3(index*.002,0,0);source.add_child(node)
	var epoch={"value":1};var read=func():return epoch.value
	var groups={"town":source}
	var job=Job.new()
	check(not job.begin(frame,groups,Callable()),"Job refuses a missing authoritative source revision")
	job=Job.new();check(job.begin(frame,groups,read),"Cooperative actor job begins")
	job.step(2,2000)
	check(job.phase=="build" and job.candidate.records.size()<=2,"Node item limit slices preparation instead of traversing the whole tree")
	check(job.candidate.root.get_parent()==null,"Partial replacement remains outside the visible world")
	check(finish(job),"Preparation and validation complete across bounded calls")
	check(job.steps>20 and job.snapshot().validationDone==job.snapshot().validationTotal,"Validation is also paged across calls")
	var candidate=job.take()
	check(candidate!=null and candidate.snapshot().actors==45,"Ready job returns the complete actor census")
	check(job.take()==null,"Published candidate cannot be taken twice")
	candidate.clear()
	job=Job.new();job.begin(frame,groups,read);job.step(2,2000);epoch.value+=1
	check(not job.step(2,2000) and job.phase=="failed","Changed authoritative revision cancels an in-flight build")
	job.cancel();check(job.candidate==null,"Cancellation releases the partial candidate")
	job=Job.new();job.begin(frame,groups,read);check(finish(job),"Fresh job recovers after source revision change")
	epoch.value+=1
	check(job.take()==null,"Revision is checked again immediately before adopting a completed candidate")
	job.cancel()
	job=Job.new();job.begin(frame,groups,read)
	while job.phase=="build":job.step(4,2000)
	source.get_child(0).position.x+=.002
	check(not finish(job) and job.phase=="failed","Paged validation detects a changed source pose")
	job.cancel()
	job=Job.new();job.begin(frame,groups,read)
	while job.phase=="build":job.step(4,2000)
	var extra=Node3D.new();source.add_child(extra)
	check(not finish(job),"Changed source topology rejects a prepared candidate")
	job.cancel();extra.free()
	job=Job.new();job.begin(frame,groups,read);job.step(2,2000);frame.origin_revision+=1
	check(not job.step(2,2000) and job.phase=="failed","Frame changes reject an in-flight candidate")
	job.cancel();frame.origin_revision-=1
	job=Job.new();job.begin(frame,groups,read)
	check(not job.step(0,2000),"Nonpositive work limits fail closed")
	job.cancel()
	var unknown=ShaderMaterial.new();unknown.shader=Shader.new();unknown.shader.code="shader_type spatial;void fragment(){ALBEDO=vec3(1.);}"
	source.get_child(0).material_override=unknown
	job=Job.new();job.begin(frame,groups,read)
	check(not finish(job),"Unreviewed shader cannot enter a cooperatively built snapshot")
	job.cancel();source.get_child(0).material_override=material
	job=Job.new();job.begin(frame,groups,read)
	while job.phase=="build":job.step(4,2000)
	material.albedo_color=Color.BLUE;material.albedo_color=Color("9e4e28")
	check(finish(job),"Redundant material notifications do not reject verified captured values")
	var verified=job.take()
	check(verified!=null and verified.sources_current(),"Verified candidate clears redundant dirty notifications")
	if verified!=null:verified.clear()
	host.sources=groups;host.actors=Actors.new(frame);check(host.actors.prepare(groups),"Driver baseline prepares");host.add_child(host.actors.root)
	var driver=Driver.new();check(driver.configure(host,read,3,2000),"Driver accepts an active renderer and authoritative revision")
	driver.profiling=true
	check(driver.blocks_picking(),"Initial scheduled reconciliation blocks stale picking")
	var previous=host.actors.root;driver.tick()
	check(host.actors.root==previous and driver.job!=null,"First scheduler tick retains the visible actor snapshot")
	check(driver.job.candidate.root.get_parent()==host and not driver.job.candidate.root.visible,"Scheduled candidate enters the tree hidden before incremental construction")
	driver.mark_dirty("town","new construction");driver.mark_dirty("town","terrain contact")
	check(driver.snapshot().dirtyGroups.has("town"),"Dirty group notifications coalesce by group")
	var attempts=0
	var ready_before_publication=false
	while driver.publications<1 and attempts<1000:
		driver.tick();attempts+=1
		if driver.job!=null and driver.job.phase=="ready":ready_before_publication=host.actors.root==previous and not driver.job.candidate.root.visible
	check(ready_before_publication,"Completed hidden validation and publication occupy separate ticks")
	check(driver.publications==1 and host.actors.root!=previous,"Scheduler publishes a fresh complete replacement")
	check(host.actors.root.visible and driver.snapshot().timing.hiddenStage.calls==2,"Publication reveals the staged replacement after cancellation of its predecessor")
	var measured=driver.snapshot().timing
	check(measured.tick.calls==attempts+1 and measured.publication.calls==1,"Optional profiling measures every full tick and successful publication")
	check(measured.tick.maxUsec>=measured.publication.maxUsec,"Full tick timing includes publication cost")
	check(host.camera_ticks>20 and host.animation_ticks==host.camera_ticks,"Camera and animation keep updating while build work is sliced")
	check(not driver.blocks_picking(),"Reconciled source generation unblocks picking")
	check(driver.retired.size()==1,"Previous actor snapshot is queued for incremental retirement")
	var retired_root=driver.retired[0].root;driver.tick()
	check(is_instance_valid(retired_root) and retired_root.get_child_count()>=42,"Retirement observes the per-tick node limit")
	while not driver.retired.is_empty() and attempts<2000:driver.tick();attempts+=1
	check(driver.retired.is_empty(),"Retired nodes and resource watches drain across ticks")
	epoch.value+=1
	check(driver.blocks_picking(),"External revision invalidates picking before the next scheduled tick")
	var selected=Node3D.new();host.add_child(selected);host.sources["research"]=selected
	while driver.publications<2 and attempts<3000:driver.tick();attempts+=1
	check(driver.publications==2 and host.actors.declared_roots.size()==2,"Dynamic group census is reconciled by the driver")
	source.get_child(0).material_override=unknown;epoch.value+=1
	var retained=host.actors.root;var fail_ticks=0
	while driver.blocked_generation!=driver.generation and fail_ticks<1000:driver.tick();fail_ticks+=1
	check(driver.blocked_generation==driver.generation and host.actors.root==retained,"Unsupported scheduled replacement preserves the previous visible snapshot")
	for index in 200:driver.tick()
	check(driver.job==null and driver.publications==2,"Failed source generation does not retry an invalid rebuild every frame")
	source.get_child(0).material_override=material;epoch.value+=1
	while driver.publications<3 and attempts<4000:driver.tick();attempts+=1
	check(driver.publications==3,"A new source generation recovers from rejected material work")
	epoch.value=0
	check(not driver.tick() and driver.blocks_picking(),"Regressing authoritative revision fails closed")
	driver.stop();check(not driver.enabled and driver.job==null and driver.retired.is_empty(),"Stopping releases pending candidates and retirement work")
	var stopped=Driver.new();stopped.configure(host,read,3,2000);stopped.tick()
	var hidden_partial=stopped.job.candidate.root
	stopped.stop()
	check(not is_instance_valid(hidden_partial),"Stopping frees an attached partial hidden tree")
	host.actors.clear();host.queue_free()
	for index in 5:await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"GPU component fixtures for cooperative preparation/validation/retirement, source generation cancellation, opt-in automatic tick behavior and dynamic source groups. Budgets are soft around atomic renderer/resource calls. Authoritative edit notifications are required; no live campaign cutover."}
	report["driverTiming"]=driver.snapshot().timing
	FileAccess.open("res://evidence/terrain3d/m0c-actor-jobs.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("ACTOR_JOBS_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
