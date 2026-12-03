extends RefCounted
## Candidate-only ground ownership, retained across complete actor replacements.
const Ownership=preload("res://terrain_ground_ownership.gd")
var ownership
var required_groups=[]
var view_ref:WeakRef
var last_error=""
var shader_variants=0
func reject(message):last_error=message;return false
func configure(view,frame,local_rect:Rect2,coverage:Image,groups:Array):
	if ownership!=null:return reject("Ground stage is single use")
	if not is_instance_valid(view) or groups.is_empty():return reject("Private view and explicit ground groups required")
	var seen={}
	for group in groups:
		if not group is String or group.is_empty() or seen.has(group):return reject("Unique named ground groups required")
		seen[group]=true
	var candidate=Ownership.new()
	if not candidate.configure(frame,local_rect,coverage):return reject(candidate.last_error)
	# All four corners must lie within the staged native data's declared extent.
	# This is a conservative diagnostic containment check, not manifest acceptance.
	for point in [local_rect.position,local_rect.position+Vector2(local_rect.size.x,0),local_rect.position+Vector2(0,local_rect.size.y),local_rect.end]:
		var geo=frame.local_to_geo(Vector3(point.x,0,point.y));var bounds=view.surface_bounds
		if geo.lon<bounds.west or geo.lon>bounds.east or geo.lat<bounds.south or geo.lat>bounds.north:return reject("Ground ownership exceeds staged native extent")
	ownership=candidate;required_groups=groups.duplicate();view_ref=weakref(view);return true
func frame_current(frame):
	return ownership!=null and view_ref!=null and view_ref.get_ref()!=null and ownership.frame==frame and ownership.frame_id==frame.frame_id()
func validate_sources(sources):
	for group in required_groups:
		var source=sources.get(group)
		if not is_instance_valid(source) or not source is MeshInstance3D or source.get_child_count()!=0 or not source.material_override is ShaderMaterial:return reject("Explicit ground mesh group is missing or changed: "+group)
		if source.global_transform!=Transform3D.IDENTITY:return reject("Legacy ground requires its existing global-kilometre mesh frame: "+group)
	return true
func apply_actors(actors,sources):
	if ownership==null or actors==null or actors.prepared_frame_id!=ownership.frame_id:return reject("Ground actor frame is stale")
	if not validate_sources(sources):return false
	for group in required_groups:
		if not actors.declared_roots.has(group) or actors.declared_roots[group].get_ref()!=sources[group]:return reject("Ground group is absent from the prepared actor census: "+group)
	if actors.root.has_meta("terrain_ground_stage"):
		return actors.root.get_meta("terrain_ground_stage")==get_instance_id()
	var materials={};var shaders={};var plan=[]
	for group in required_groups:
		var source=sources.get(group)
		var material=actors.materials.cache.get(source.material_override.get_instance_id())
		if material==null or not material is ShaderMaterial:return reject("Ground source lacks a reviewed private material")
		if materials.has(material.get_instance_id()):continue
		materials[material.get_instance_id()]=true
		var shader_id=material.shader.get_instance_id()
		if not shaders.has(shader_id):
			var code=ownership.patch_shader(material.shader.code,false)
			if code.is_empty():return reject(ownership.last_error)
			var shader=Shader.new();shader.code=code;shaders[shader_id]=shader
		plan.append({"material":material,"shader":shaders[shader_id]})
	# The full ground census validates before any candidate material changes.
	for row in plan:
		row.material.shader=row.shader
		if not ownership.bind(row.material):return reject(ownership.last_error)
	shader_variants=shaders.size()
	actors.root.set_meta("terrain_ground_stage",get_instance_id());return true
func apply_native():
	var view=view_ref.get_ref() if view_ref!=null else null
	if not is_instance_valid(view):return reject("Native ground view unavailable")
	var material=view.terrain.material
	var code=ownership.patch_shader(RenderingServer.shader_get_code(material.get_shader_rid()),true)
	if code.is_empty():return reject(ownership.last_error)
	var shader=Shader.new();shader.code=code
	material.shader_override=shader;material.shader_override_enabled=true
	if not ownership.bind(material):return reject(ownership.last_error)
	return true
func snapshot():
	return {"privateOnly":true,"eligibleForPublication":false,"groundGroups":required_groups.duplicate(),"legacyGroundRoots":required_groups.size(),"legacyGroundShaderVariants":shader_variants,"nativeLocalRectMetres":[ownership.rect.position.x,ownership.rect.position.y,ownership.rect.size.x,ownership.rect.size.y]}
