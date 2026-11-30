extends RefCounted
## Opt-in scheduler for an already-published native compositor. Source owners
## must supply a monotonic revision covering un-signalled source mutations.
const Job=preload("res://terrain_campaign_actor_job.gd")
var owner
var source_revision:Callable
var last_external=-1
var generation=0
var enabled=false
var pending=true
var job
var groups={}
var dirty_groups={}
var retired=[]
var max_items=16
var max_usec=2000
var last_error=""
var last_job={}
var publications=0
var blocked_generation=-1
var profiling=false
var timing={}
func record_timing(label,started):
	if not profiling:return
	var elapsed=Time.get_ticks_usec()-started
	if not timing.has(label):timing[label]={"calls":0,"totalUsec":0,"maxUsec":0}
	timing[label].calls+=1;timing[label].totalUsec+=elapsed;timing[label].maxUsec=max(timing[label].maxUsec,elapsed)
func configure(compositor,revision_provider:Callable,items=16,usec=2000):
	if not compositor.active or not revision_provider.is_valid() or items<1 or usec<1:last_error="Published compositor, authoritative revision and positive budgets required";return false
	owner=compositor;source_revision=revision_provider;max_items=items;max_usec=usec
	if revision()<0:return false
	enabled=true;return true
func mark_dirty(group_id="*",reason="source changed"):
	generation+=1;pending=true;dirty_groups[group_id]=reason
func revision():
	if not source_revision.is_valid():last_error="Authoritative actor revision was lost";return -1
	var value=source_revision.call()
	if not value is int or value<0 or (last_external>=0 and value<last_external):last_error="Authoritative actor revision is invalid or regressed";return -1
	if value!=last_external:last_external=value;mark_dirty("*","source revision")
	return generation
func cancel_job():
	if job==null:return
	var candidate=job.discard()
	if candidate!=null:retired.append(candidate)
	job=null
func tick():
	var started=Time.get_ticks_usec()
	var result=tick_internal(started)
	record_timing("tick",started)
	return result
func tick_internal(tick_started):
	if not enabled:return false
	if not owner.active:stop();return false
	if revision()<0:cancel_job();pending=true;return false
	var selected_started=Time.get_ticks_usec()
	var selected=owner.selected_sources()
	record_timing("sourceSelection",selected_started)
	if selected==null:cancel_job();pending=true;last_error=owner.last_error;return false
	if selected!=groups:groups=selected.duplicate();mark_dirty("*","actor group census")
	var camera_started=Time.get_ticks_usec()
	var camera_ready=owner.refresh_camera()
	record_timing("camera",camera_started)
	if not camera_ready:
		last_error=owner.last_error;pending=true;return false
	# A structural shader edit may need the replacement itself to recover.
	# Retain the previous animation rather than preventing that replacement.
	var animation_started=Time.get_ticks_usec()
	if not owner.refresh_shader_uniforms():last_error=owner.last_error;pending=true
	record_timing("animation",animation_started)
	# Retire one old/cancelled snapshot at a time; do not also spend a full build
	# budget in this tick. Camera and animation still update above.
	if not retired.is_empty():
		if retired[0].retire_step(max_items,maxi(1,max_usec-(Time.get_ticks_usec()-tick_started))):retired.pop_front()
		return true
	if job==null and pending:
		if blocked_generation==generation:return false
		job=Job.new()
		if not job.begin(owner.authority.frame,selected,Callable(self,"revision")):last_error=job.error;cancel_job();return false
		job.candidate.profiling=profiling
		if owner.has_method("_stage_scheduled_actors"):
			var attach_started=Time.get_ticks_usec()
			var attached=owner._stage_scheduled_actors(job.candidate)
			record_timing("hiddenStage",attach_started)
			if not attached:last_error=owner.last_error;cancel_job();return false
	if job==null:return true
	var already_ready=job.phase=="ready"
	job.step(max_items,maxi(1,max_usec-(Time.get_ticks_usec()-tick_started)))
	if job.phase=="failed":
		last_error=job.error;last_job=job.snapshot()
		# step() already checks freshness. A stale job must retry the new source
		# generation rather than permanently blocking it as a construction error.
		if job.current():blocked_generation=generation
		cancel_job();return false
	if job.phase!="ready":return true
	# Keep final validation/build work and atomic adoption on separate ticks.
	if not already_ready:return true
	last_job=job.snapshot()
	var candidate=job.take()
	if candidate==null:last_error=job.error;cancel_job();return false
	job=null
	var publication_started=Time.get_ticks_usec()
	var previous=owner._adopt_scheduled_actors(candidate,selected)
	record_timing("publication",publication_started)
	if previous==null:retired.append(candidate);last_error=owner.last_error;return false
	retired.append(previous);pending=false;dirty_groups.clear();publications+=1;last_error="";return true
func blocks_picking():
	if revision()<0:return true
	return pending or job!=null
func stop():
	enabled=false;cancel_job()
	for candidate in retired:candidate.clear()
	retired.clear()
func snapshot():return {"enabled":enabled,"pending":pending,"generation":generation,"dirtyGroups":dirty_groups.duplicate(),"publications":publications,"retiring":retired.size(),"job":job.snapshot() if job!=null else last_job,"error":last_error,"softBudgetUsec":max_usec,"maxItems":max_items,"timing":timing.duplicate(true)}
