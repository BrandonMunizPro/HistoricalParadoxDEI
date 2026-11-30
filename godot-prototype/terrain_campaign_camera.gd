extends RefCounted
## Prepared camera/picking boundary; it never changes the source campaign camera.
## Renderer coordinator must own viewport placement and atomic frame publication.
var authority
var last_error=""
var binding={}
func _init(surface_authority):authority=surface_authority
func reject(reason):last_error=reason;return false
func viewport_size(camera):return camera.get_viewport().get_visible_rect().size
func signature(camera):
	return [camera.global_transform,camera.projection,camera.fov,camera.size,camera.near,camera.far,camera.frustum_offset,camera.h_offset,camera.v_offset,camera.keep_aspect,camera.cull_mask,camera.attributes,camera.get_viewport().get_instance_id(),viewport_size(camera)]
func prepare(source:Camera3D,target_viewport:Viewport,coordinates=null):
	last_error=""
	if not is_instance_valid(source) or not source.is_inside_tree() or not is_instance_valid(target_viewport) or not target_viewport.is_inside_tree():reject("Camera/viewport is not in the scene tree");return {}
	if source.attributes!=null:reject("Camera attributes require an explicit metre-space adaptation");return {}
	var source_size=viewport_size(source);var target_size=target_viewport.get_visible_rect().size
	if source_size.x<=0. or source_size.y<=0. or target_size.x<=0. or target_size.y<=0. or abs(source_size.x/source_size.y-target_size.x/target_size.y)>1e-6:reject("Viewport aspect ratios must match before native camera publication");return {}
	var frame=authority.frame if coordinates==null else coordinates
	for value in [source.fov,source.size,source.near,source.far,source.h_offset,source.v_offset]:
		if not is_finite(value) or abs(value)*1000.>3e38:reject("Invalid camera projection value");return {}
	if not source.frustum_offset.is_finite() or not (source.frustum_offset*1000.).is_finite():reject("Invalid camera frustum offset");return {}
	var transform=source.global_transform
	if not transform.is_finite() or abs(transform.basis.determinant())<1e-8 or not transform.basis.is_equal_approx(transform.basis.orthonormalized()):reject("Scaled/nonfinite campaign camera requires adaptation");return {}
	transform.origin=frame.legacy_to_local(transform.origin)
	if not transform.is_finite() or source.near<=0. or source.far<=source.near or source.far*1000.>3e38:reject("Invalid camera clip range/position");return {}
	return {"kind":"campaign_camera_metres","frame_id":frame.frame_id(),"source":weakref(source),"source_signature":signature(source),"target_viewport":weakref(target_viewport),"target_size":target_size,"source_size":source_size,"transform":transform,"projection":source.projection,"fov":source.fov,"size":source.size*1000.,"near":source.near*1000.,"far":source.far*1000.,"frustum_offset":source.frustum_offset*1000.,"h_offset":source.h_offset*1000.,"v_offset":source.v_offset*1000.,"keep_aspect":source.keep_aspect,"cull_mask":source.cull_mask}
func commit(native:Camera3D,prepared,expected_frame):
	if expected_frame==null or not expected_frame.has_method("frame_id"):return reject("Expected renderer frame is unavailable")
	if not prepared is Dictionary or not prepared.has_all(["kind","frame_id","source","source_signature","target_viewport","target_size","source_size","transform","projection","fov","size","near","far","frustum_offset","h_offset","v_offset","keep_aspect","cull_mask"]):return reject("Prepared camera packet is incomplete")
	if not prepared.source is WeakRef or not prepared.target_viewport is WeakRef:return reject("Prepared camera references are invalid")
	if not prepared is Dictionary or prepared.get("kind")!="campaign_camera_metres" or prepared.get("frame_id")!=expected_frame.frame_id():return reject("Prepared camera frame differs from renderer transaction")
	if not is_instance_valid(native) or not native.is_inside_tree() or native.attributes!=null:return reject("Native camera is unavailable or has unadapted attributes")
	var source=prepared.source.get_ref();var target=prepared.target_viewport.get_ref()
	if source==null or source==native or not source.is_inside_tree() or target==null or native.get_viewport()!=target:return reject("Prepared camera endpoints changed")
	if signature(source)!=prepared.source_signature or target.get_visible_rect().size!=prepared.target_size:return reject("Source camera or viewport changed after preparation")
	native.projection=prepared.projection;native.fov=prepared.fov;native.size=prepared.size
	native.near=prepared.near;native.far=prepared.far;native.frustum_offset=prepared.frustum_offset
	native.h_offset=prepared.h_offset;native.v_offset=prepared.v_offset
	native.keep_aspect=prepared.keep_aspect;native.cull_mask=prepared.cull_mask;native.global_transform=prepared.transform
	binding={"frame_id":prepared.frame_id,"source":prepared.source,"native":weakref(native),"source_signature":prepared.source_signature,"native_signature":signature(native),"source_size":prepared.source_size,"target_size":prepared.target_size}
	last_error="";return true
func sync(source:Camera3D,native:Camera3D):
	if not is_instance_valid(native) or not native.is_inside_tree():return reject("Native camera unavailable")
	var prepared=prepare(source,native.get_viewport())
	if prepared.is_empty():return false
	return commit(native,prepared,authority.frame)
func map_screen_position(point:Vector2):
	if not point.is_finite():reject("Invalid screen position");return null
	if binding.is_empty() or binding.frame_id!=authority.frame.frame_id():reject("Camera frame is stale for picking");return null
	var source=binding.source.get_ref();var native=binding.native.get_ref()
	if source==null or native==null or not source.is_inside_tree() or not native.is_inside_tree() or signature(source)!=binding.source_signature or signature(native)!=binding.native_signature:reject("Camera projection changed before picking");return null
	return point*binding.target_size/binding.source_size
func legacy_ray(point:Vector2):
	var mapped=map_screen_position(point)
	if mapped==null:return null
	var native=binding.native.get_ref()
	return {"origin_km":authority.frame.local_to_legacy(native.project_ray_origin(mapped)),"direction":native.project_ray_normal(mapped)}
