extends RefCounted
## Coalesces opt-in private restages. Failed/stale boundaries need a fresh event.
var owner
var factory:Callable
var enabled=false
var pending=false
var running=false
var serial=0
var attempts=0
var boundary_attempts=0
var phase="idle"
var reason=""
var records=[]
func configure(compositor,specification:Callable):
	if owner!=null or not specification.is_valid():return false
	owner=compositor;factory=specification;enabled=true;return true
func request(why="source changed"):
	if not enabled:return
	serial+=1;pending=true;reason=why;phase="draining" if running else "queued"
	if owner.private_contacts!=null and not owner.private_contacts.retire(why):phase="restore_failed"
	if owner.private_restager!=null and owner.private_restager.busy:owner.private_restager.cancel(why)
	var boundary_job=owner.get("private_boundary_restager")
	if boundary_job!=null and boundary_job.busy:boundary_job.cancel(why)
func can_regenerate(spec):
	return spec is Dictionary and spec.has("boundary_stage") and is_instance_valid(spec.boundary_stage) and spec.get("boundary_source") is Callable and spec.boundary_source.is_valid()
func tick():
	if not enabled or running or not pending:return
	if owner.private_contacts==null or owner.private_contacts.phase=="restore_failed":phase="restore_failed";pending=false;return
	var captured=serial;var spec=factory.call()
	if captured!=serial:return # A factory-side event must keep the newer request queued.
	if not spec is Dictionary or not spec.has("boundary") or not is_instance_valid(spec.boundary) or (not spec.boundary.is_ready() and not can_regenerate(spec)):
		phase="boundary_required";reason="A current boundary renderer is required before retry";pending=false;return
	pending=false;running=true;attempts+=1;phase="building"
	_run(spec,captured)
func _run(spec,captured):
	var boundary_result={}
	if not spec.boundary.is_ready():
		phase="regenerating-boundary";boundary_attempts+=1
		var ready=await owner.regenerate_private_boundary(spec.boundary_stage,spec.boundary_source.call(),spec.native_version,spec.source_version,true)
		boundary_result=owner.private_boundary_restager.snapshot()
		if not ready or captured!=serial or not enabled:
			finish(false,captured,{"phase":"not_started","error":boundary_result.get("error","Boundary preparation superseded")},boundary_result,"");return
		# The stable facade now owns a different surface. Read the saved factory again.
		spec=factory.call()
		if captured!=serial or not enabled or not spec is Dictionary or not is_instance_valid(spec.get("boundary")) or not spec.boundary.is_ready():
			finish(false,captured,{"phase":"not_started","error":"Fresh boundary specification became stale"},boundary_result,"");return
	phase="building"
	var directory=spec.output_dir.path_join("request-"+str(captured)+"-"+str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(directory)
	var ok=await owner.restage_private_contacts(spec.boundary,spec.blueprint,spec.source_version,spec.native_version,spec.land,spec.hidden,directory,spec.get("policy","focus-window-48"))
	var result=owner.private_restager.snapshot() if owner.private_restager!=null else {"phase":"failed","error":owner.last_error}
	finish(ok,captured,result,boundary_result,directory)
func finish(ok,captured,result,boundary_result,directory):
	records.append({"request":captured,"latestRequest":serial,"succeeded":ok,"worker":result,"boundary":boundary_result,"output":directory})
	running=false
	if not enabled:phase="stopped"
	elif pending:phase="queued"
	else:phase="ready" if ok else "failed";reason="" if ok else result.get("error","Restaging failed")
func stop():
	enabled=false;pending=false;phase="draining" if running else "stopped"
	if running and owner.private_restager!=null:owner.private_restager.cancel("Contact requests stopped")
	var boundary_job=owner.get("private_boundary_restager")
	if running and boundary_job!=null and boundary_job.busy:boundary_job.cancel("Contact requests stopped")
func snapshot():return {"enabled":enabled,"pending":pending,"running":running,"serial":serial,"attempts":attempts,"boundaryAttempts":boundary_attempts,"phase":phase,"reason":reason,"records":records.duplicate(true),"eligibleForPublication":false}
