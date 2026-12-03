extends RefCounted
## Asynchronous private restaging against a current, already prepared boundary renderer.
var owner
var surface
var provider
var context
var candidate
var floors
var supports=[]
var job
var source_revision:Callable
var native_revision:Callable
var source_epoch=-1
var native_epoch=-1
var frame_id=""
var cancelled=false
var busy=false
var published=false
var bound=false
var phase="idle"
var error=""
var proof={}
var actor_stats={}
var floor_count=0
func cancel(reason="Restaging cancelled"):cancelled=true;error=reason
func current():
	return not cancelled and is_instance_valid(owner) and is_instance_valid(owner.view) and owner.authority.frame.frame_id()==frame_id and source_revision.is_valid() and native_revision.is_valid() and source_revision.call()==source_epoch and native_revision.call()==native_epoch
func cleanup():
	if context!=null:context.close()
	for i in range(supports.size()-1,-1,-1):
		if supports[i].committed and not supports[i].rollback():error=supports[i].last_error;return false
	if floors!=null and floors.committed and not floors.rollback():error=floors.last_error;return false
	if bound:
		if surface.native_provider!=provider:error="Foreign query binding prevents cleanup";return false
		surface.restore_native_queries();bound=false
	if provider!=null:provider.close()
	if job!=null:job.cancel();job=null
	if candidate!=null:candidate.clear();candidate=null
	return true
func fail(reason):
	if error.is_empty():error=reason
	phase="cancelled" if cancelled else "failed"
	if not cleanup():phase="restore_failed"
	busy=false;return false
func close():
	if busy:cancel("Drain restaging before teardown");return false
	if published and owner.private_contacts!=null and owner.private_contacts.context==context:
		if not owner.private_contacts.retire("Restaging resources released"):return false
	if not cleanup():phase="restore_failed";return false
	phase="closed";return true
func run(compositor,boundary,blueprint:Callable,source_version:Callable,native_version:Callable,land:Callable,hidden:Array,output_dir:String,policy="focus-window-48"):
	if phase!="idle":return false
	owner=compositor;surface=boundary;source_revision=source_version;native_revision=native_version;busy=true;phase="retiring"
	if owner.active or owner.private_contacts==null or not blueprint.is_valid() or not source_revision.is_valid() or not native_revision.is_valid():return fail("Inactive compositor and existing private ownership required")
	if not owner.private_contacts.retire("Fresh contact generation requested"):return fail(owner.private_contacts.reason)
	frame_id=owner.authority.frame.frame_id();source_epoch=source_revision.call();native_epoch=native_revision.call()
	if not source_epoch is int or source_epoch<0 or not native_epoch is int or native_epoch<1 or not surface.is_ready():return fail("Current boundary, source and native revisions required")
	if not surface.retained_native_queries.is_empty():surface.restore_native_queries()
	var selected=owner.selected_sources()
	if selected==null:return fail(owner.last_error)
	job=preload("res://terrain_campaign_actor_job.gd").new()
	if not job.begin(owner.authority.frame,selected,source_revision):return fail(job.error)
	job.candidate.profiling="--contact-rebuild-profile" in OS.get_cmdline_user_args()
	job.candidate.root.visible=false;owner.view.add_child(job.candidate.root);phase="actors"
	var tree=owner.get_tree()
	while job.phase not in ["ready","failed"]:
		if not current():return fail("Source, terrain, frame or request changed during actor preparation")
		job.step(16,2000)
		await tree.process_frame
		RenderingServer.force_draw()
	if not current() or job.phase!="ready":return fail(job.error)
	actor_stats=job.snapshot();candidate=job.take()
	if candidate==null or not owner._bind_ground_actors(candidate,selected):return fail("Fresh actor ownership preparation failed")
	provider=preload("res://terrain_native_triangle_provider.gd").new()
	if not provider.prepare(owner.view.terrain,owner.authority.frame,surface.inner,native_revision,source_revision,land,policy):return fail(provider.last_error)
	phase="certifying";var hidden_nodes=hidden.duplicate();hidden_nodes.append(candidate.root)
	proof=await preload("res://terrain_native_triangle_raster.gd").new().certify(owner.view,owner.viewport,provider,hidden_nodes,output_dir)
	# Certification always drains/restores its camera/material state before cancellation.
	if not current() or not proof.get("completed",false):return fail("Fresh raster certification cancelled, stale or unsuccessful")
	if not surface.bind_verified_native(provider,land):return fail(surface.last_error)
	bound=true;context=preload("res://terrain_contact_candidate.gd").new()
	if not context.configure(owner.authority,surface,owner.view.surface_bounds,source_revision,native_revision):return fail(context.last_error)
	var data=blueprint.call()
	if not data is Dictionary or not current():return fail("Source contact blueprint changed")
	var heights=[];var lows=[];phase="contacts"
	for item in data.contacts:
		var low=INF;var high=-INF;var center=0.
		var geo=context.unproject(item.center);var coverage=context.footprint(geo.x,geo.y,Vector2.ONE*item.extent*2000.,0.,5.)
		if coverage.status!="ready":return fail("Authored footprint leaves prepared terrain coverage")
		for offset in [Vector3.ZERO,Vector3(-1,0,-1)*item.extent,Vector3(1,0,-1)*item.extent,Vector3(1,0,1)*item.extent,Vector3(-1,0,1)*item.extent]:
			geo=context.unproject(item.center+offset);var sample=context.sample_placement_surface(geo.x,geo.y)
			if sample.status!="ready" or not sample.land:return fail("Authored source support is unavailable or water")
			if offset==Vector3.ZERO:center=sample.height
			low=minf(low,sample.height);high=maxf(high,sample.height)
		heights.append((center if data.center_floor else high)*1000.+.15);lows.append(low*1000.)
		if heights.size()%8==0:
			await tree.process_frame
			if not current():return fail("Contacts superseded during preparation")
	floors=preload("res://terrain_actor_grounding_stage.gd").new()
	if not floors.prepare(candidate,data.root,data.contacts,heights,context) or not floors.commit():return fail(floors.last_error)
	floor_count=floors.instance_count
	var source_nodes={}
	for record in candidate.records.values():
		var node=record.source.get_ref()
		if node is MeshInstance3D and data.root.is_ancestor_of(node):source_nodes[node.mesh]=node
	var skirt=preload("res://terrain_roma_skirt_stage.gd").new()
	if not skirt.prepare(floors,source_nodes.get(data.skirt_mesh),data.contacts,heights,lows) or not skirt.commit():return fail(skirt.last_error)
	supports.append(skirt)
	var wall=preload("res://terrain_roma_skirt_stage.gd").new()
	if not wall.prepare_wall(floors,source_nodes.get(data.wall_mesh),data.center,data.source_height,data.wall_height) or not wall.commit():return fail(wall.last_error)
	supports.append(wall)
	if not current() or not floors.current():return fail("Prepared contact generation became stale")
	for support in supports:
		if not support.current() or support.maximum_height_error()>=.001:return fail("Fresh support geometry failed contact validation")
	var previous=owner.actors;owner.actors=candidate;candidate.root.visible=true
	if not owner.adopt_private_contacts(floors,supports):owner.actors=previous;candidate.root.visible=false;return fail(owner.last_error)
	owner.sources=selected.duplicate();candidate=null;previous.clear();published=true;busy=false;phase="published";return true
func snapshot():return {"phase":phase,"busy":busy,"error":error,"published":published,"floorCount":floor_count,"sourceEpoch":source_epoch,"nativeEpoch":native_epoch,"frame":frame_id,"raster":proof.duplicate(true),"actorPreparation":actor_stats.duplicate(true),"eligibleForPublication":false}
