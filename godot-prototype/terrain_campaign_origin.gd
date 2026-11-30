extends RefCounted
## Frame-only preparation while the original legacy renderer remains authoritative.
## Does not stage native contacts, publish regions or enable the native renderer.
const Legacy=preload("res://terrain_legacy_provider.gd")
const Camera=preload("res://terrain_campaign_camera.gd")
var last_error=""
var compositor_ref:WeakRef
var authority
var previous_frame
var previous_id=""
var previous_revision=-1
var provider_id=""
var provider
var camera_ref:WeakRef
var camera_signature=[]
var candidate
var candidate_id=""
var committed=false
var restored=false
func reject(reason):last_error=reason;return false
func eligible(compositor):
	if not is_instance_valid(compositor) or compositor.is_queued_for_deletion() or compositor.world==null or compositor.authority==null or compositor.registry==null or compositor.registry.authority!=compositor.authority:return reject("Configured campaign compositor required")
	if compositor.active or is_instance_valid(compositor.view) or compositor.update_driver!=null:return reject("Origin preparation requires an inactive, unstaged compositor")
	if not is_instance_valid(compositor.viewport) or compositor.viewport.is_queued_for_deletion() or not compositor.viewport.is_inside_tree() or compositor.camera_bridge==null:return reject("Compositor configuration is incomplete")
	var service=compositor.authority
	if not service.regions.is_empty() or not service.staged.is_empty():return reject("Legacy-only origin preparation cannot migrate published or staged regions")
	if not service.providers.has(service.default_provider) or not service.providers[service.default_provider] is Legacy:return reject("Authoritative default provider must be legacy")
	if not is_instance_valid(compositor.world.camera) or not compositor.world.camera.is_inside_tree() or compositor.world.camera.get_viewport().disable_3d:return reject("Original campaign rendering must remain available")
	return true
func prepare(compositor,lon,lat):
	if compositor_ref!=null:return reject("Origin preparation is single use")
	if not (lon is float or lon is int) or not (lat is float or lat is int) or not is_finite(lon) or not is_finite(lat) or abs(lon)>180. or abs(lat)>90.:return reject("Finite geographic origin required")
	if not eligible(compositor):return false
	authority=compositor.authority
	if authority.publishing:return reject("Authority transaction is already running")
	previous_frame=authority.frame;previous_id=previous_frame.frame_id();previous_revision=authority.publication_revision
	if previous_frame.origin_lon==lon and previous_frame.origin_lat==lat:return reject("Origin is already selected")
	candidate=previous_frame.rebased(lon,lat);candidate_id=candidate.frame_id()
	provider_id=authority.default_provider;provider=authority.providers[provider_id]
	if not provider.is_ready() or not provider.can_use_frame(candidate):return reject("Legacy provider cannot stage the candidate frame")
	compositor_ref=weakref(compositor);camera_ref=weakref(compositor.world.camera)
	camera_signature=Camera.new(authority).signature(compositor.world.camera)
	last_error="";return true
func current():
	if compositor_ref==null or candidate==null:return reject("No prepared origin")
	var compositor=compositor_ref.get_ref()
	if not eligible(compositor):return false
	if compositor.authority!=authority or authority.frame!=previous_frame or authority.frame.frame_id()!=previous_id or authority.publication_revision!=previous_revision:return reject("Prepared authority frame is stale")
	if authority.default_provider!=provider_id or authority.providers.get(provider_id)!=provider or not provider.is_ready() or not provider.can_use_frame(candidate):return reject("Prepared legacy provider changed")
	if candidate.frame_id()!=candidate_id:return reject("Prepared origin was changed")
	var camera=camera_ref.get_ref()
	if camera==null or compositor.world.camera!=camera or Camera.new(authority).signature(camera)!=camera_signature:return reject("Source camera or viewport changed")
	return true
func _commit():
	if not authority.publishing:return reject("Origin commit requires authority transaction")
	return current()
func commit():
	if committed:return reject("Prepared origin cannot replay")
	if not current():return false
	if authority.publishing:return reject("Authority transaction is already running")
	if not authority.publish_frame(candidate,Callable(self,"_commit")):return reject(authority.last_error)
	committed=true;last_error="";return true
func restore():
	if not committed or restored:return reject("No committed origin to restore")
	if authority.frame!=candidate or authority.frame.frame_id()!=candidate_id:return reject("Another origin superseded this preparation")
	var rollback=get_script().new()
	if not rollback.prepare(compositor_ref.get_ref(),previous_frame.origin_lon,previous_frame.origin_lat) or not rollback.commit():return reject(rollback.last_error)
	restored=true;last_error="";return true
