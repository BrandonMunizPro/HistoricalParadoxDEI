extends RefCounted
## Rebuilds a same-frame private boundary. Contacts must be freshly certified next.
var owner
var facade
var busy=false
var cancelled=false
var phase="idle"
var error=""
var replacement_surface
var replacement_stage
var snapshot_before={}
var snapshot_fresh={}
var frame_id=""
var source_epoch
var native_epoch
var source_version:Callable
var native_version:Callable
var timings={}
func timed(label,started):timings[label]=Time.get_ticks_usec()-started
func cancel(reason="Boundary restage superseded"):cancelled=true;error=reason
func capture(target):return {"override":target.shader_override,"enabled":target.shader_override_enabled,"parameters":target.get("_shader_parameters").duplicate()}
func restore(target,state):target.shader_override=state.override;target.shader_override_enabled=state.enabled;target.set("_shader_parameters",state.parameters.duplicate())
func matches(target,state):return target.shader_override==state.override and target.shader_override_enabled==state.enabled and target.get("_shader_parameters")==state.parameters
func current():return not cancelled and owner.authority.frame.frame_id()==frame_id and source_version.call()==source_epoch and native_version.call()==native_epoch
func fail(reason):
	if error.is_empty():error=reason
	if replacement_stage!=null and not replacement_stage.active:replacement_stage.close()
	if replacement_surface!=null:replacement_surface.close()
	busy=false;phase="cancelled" if cancelled else "failed";return false
func run(compositor,stage,source:MeshInstance3D,native_revision:Callable,source_revision:Callable,keep_request_loop=false):
	if phase!="idle":return false
	owner=compositor;facade=stage;native_version=native_revision;source_version=source_revision;busy=true;phase="draining"
	if owner.active or not is_instance_valid(source) or not native_version.is_valid() or not source_version.is_valid():return fail("Inactive compositor and explicit current source required")
	frame_id=owner.authority.frame.frame_id()
	if owner.staged_frame_id!=frame_id or facade.surface.frame_id!=frame_id:return fail("Changed origin requires coherent whole-viewport restaging first")
	if not keep_request_loop and owner.private_contact_requests!=null:owner.private_contact_requests.stop()
	if owner.private_restager!=null and owner.private_restager.busy:owner.private_restager.cancel("Parent boundary regeneration")
	var tree=owner.get_tree()
	while (owner.private_restager!=null and owner.private_restager.busy) or (not keep_request_loop and owner.private_contact_requests!=null and owner.private_contact_requests.running):
		await tree.process_frame;RenderingServer.force_draw()
		if cancelled:return fail(error)
	if not keep_request_loop and owner.private_contact_requests!=null:owner.private_contact_requests=null
	if owner.private_contacts!=null and not owner.private_contacts.retire("Parent boundary regeneration"):return fail(owner.private_contacts.reason)
	if owner.private_restager!=null:
		if not owner.private_restager.close():return fail(owner.private_restager.error)
		owner.private_restager=null
	owner.actors.root.visible=false
	if is_instance_valid(facade.root):facade.root.set_process(false);facade.root.visible=false
	var target=owner.view.terrain.material;snapshot_before=capture(target)
	if target.shader_override!=facade.native_shader and target.shader_override!=facade.original_override:return fail("Foreign native shader prevents boundary regeneration")
	source_epoch=source_version.call();native_epoch=native_version.call();phase="preparing"
	var previous=facade.surface
	var started=Time.get_ticks_usec()
	var native=preload("res://terrain3d_surface_provider.gd").new(owner.view.terrain,owner.authority.frame)
	replacement_surface=preload("res://terrain_boundary_surface.gd").new()
	if not replacement_surface.configure(owner.authority.frame,native,source,previous.inner,previous.outer,8.,native_version,source_version,Callable(),previous.native_collar_metres>0.):return fail(replacement_surface.last_error)
	timed("surfaceConfigure",started);started=Time.get_ticks_usec()
	if not replacement_surface.extend_legacy_query_coverage(previous.legacy_query_rect):return fail(replacement_surface.last_error)
	timed("sourceQueryExtension",started);started=Time.get_ticks_usec()
	# Generate a fresh source-compatible base rather than nesting old clip shaders.
	target.shader_override=null;target.shader_override_enabled=false
	var skin=preload("res://terrain_native_surface_skin.gd").new();var policy=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/actor-material-review.json")).derivedGround
	var ready=skin.configure(owner.authority.frame,source.material_override,target,policy)
	var image=Image.create(2,2,false,Image.FORMAT_R8);image.fill(Color.WHITE)
	var inner=preload("res://terrain_ground_ownership.gd").new();ready=ready and inner.configure(owner.authority.frame,previous.inner,image) and skin.enable_material_transition(inner,128.)
	replacement_stage=preload("res://terrain_boundary_stage.gd").new()
	ready=ready and replacement_stage.prepare(replacement_surface,owner.view,target)
	snapshot_fresh=capture(target);restore(target,snapshot_before)
	if not ready:return fail("Fresh boundary source skin/ownership preparation failed")
	timed("shaderAndStagePreparation",started)
	phase="prepared"
	await tree.process_frame
	if not current() or not replacement_surface.is_ready():return fail("Boundary source, native data, frame or request changed")
	if not matches(target,snapshot_before):return fail("Native material changed before boundary commit")
	restore(target,snapshot_fresh)
	started=Time.get_ticks_usec()
	if not replacement_stage.commit():restore(target,snapshot_before);return fail(replacement_stage.last_error)
	replacement_stage.legacy.visible=false
	if not facade.adopt_replacement(replacement_stage):return fail(facade.last_error)
	timed("commitAndRetirement",started)
	busy=false;phase="ready";return true
func snapshot():return {"phase":phase,"busy":busy,"error":error,"sourceEpoch":source_epoch,"nativeEpoch":native_epoch,"frame":frame_id,"timingsMicroseconds":timings.duplicate(),"eligibleForPublication":false}
