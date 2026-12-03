extends RefCounted
## Isolated composition only. Caller must supply a private identity parent/terrain.
const Ownership=preload("res://terrain_boundary_ownership.gd")
const Probe=preload("res://terrain_rendered_boundary_probe.gd")
class Monitor extends Node3D:
	var stage_ref:WeakRef
	func _process(_delta):
		var stage=stage_ref.get_ref() if stage_ref!=null else null
		if stage!=null:stage.poll()
var surface
var ownership
var parent_ref:WeakRef
var target_ref:WeakRef
var root:Node3D
var legacy:MeshInstance3D
var ring:MeshInstance3D
var native_shader:Shader
var original_override
var original_enabled=false
var original_parameters={}
var original_code=""
var prepared_native_code=""
var prepared_legacy_code=""
var prepared_ring_code=""
var legacy_transform=Transform3D.IDENTITY
var legacy_material:ShaderMaterial
var ring_material:ShaderMaterial
var native_source_uniforms=[]
var active=false
var closed=false
var last_error=""
var owns_replacement_surface=false
func adopt_replacement(replacement):
	if replacement==null or not replacement.current():return reject("Fresh committed boundary replacement required")
	var previous_root=root;var previous_surface=surface
	for field in ["surface","ownership","parent_ref","target_ref","root","legacy","ring","native_shader","prepared_native_code","prepared_legacy_code","prepared_ring_code","legacy_transform","legacy_material","ring_material","native_source_uniforms"]:set(field,replacement.get(field))
	root.stage_ref=weakref(self);active=true;closed=false;owns_replacement_surface=true
	replacement.active=false;replacement.closed=true;replacement.root=null
	if is_instance_valid(previous_root):previous_root.set_process(false);previous_root.visible=false;previous_root.queue_free()
	if previous_surface!=null:previous_surface.close()
	return current()
func reject(reason):last_error=reason;return false
static func ring_code(code:String):
	var start=code.find("void vertex()");var opening=code.find("{",start);var end=Probe.closing_brace(code,opening)
	if start<0 or opening<0 or end<0 or code.count("void vertex()")!=1 or "varying vec3 world_pos;" not in code:return ""
	# Heights/normal morph and lake deformation are already baked into the ring.
	# Keep the entire original fragment and all its helpers, masks and paint.
	return code.substr(0,start)+"uniform vec2 migration_ring_origin_km;\nvoid vertex(){world_pos=VERTEX*.001+vec3(migration_ring_origin_km.x,0.,migration_ring_origin_km.y);ground_normal=NORMAL;}"+code.substr(end+1)
func prepare(candidate,parent:Node3D,target):
	if surface!=null or closed:return reject("Boundary stage is single use")
	if candidate==null or not candidate.is_ready() or parent==null or not parent.is_inside_tree() or parent.global_transform!=Transform3D.IDENTITY or target==null:return reject("Current surface and private identity parent/native material required")
	var parameters=target.get("_shader_parameters")
	if not parameters is Dictionary:return reject("Native parameter restoration contract missing")
	var own=Ownership.new()
	if not own.configure(candidate):return reject("Boundary ownership unavailable")
	var native_code=own.patch(RenderingServer.shader_get_code(target.get_shader_rid()),"native")
	var legacy_code=own.patch(candidate.source_code,"legacy");var boundary_code=own.patch(ring_code(candidate.source_code),"boundary")
	if native_code.is_empty() or legacy_code.is_empty() or boundary_code.is_empty():return reject(own.last_error)
	surface=candidate;ownership=own;parent_ref=weakref(parent);target_ref=weakref(target)
	original_override=target.shader_override;original_enabled=target.shader_override_enabled;original_parameters=parameters.duplicate();original_code=RenderingServer.shader_get_code(target.get_shader_rid())
	root=Monitor.new();root.name="PrivateBoundaryComposition";root.stage_ref=weakref(self)
	legacy=MeshInstance3D.new();legacy.name="LegacyExterior";legacy.mesh=surface.source_mesh
	legacy.transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*1000.),Vector3(-surface.frame.origin_projected_km[0]*1000.,0.,-surface.frame.origin_projected_km[1]*1000.));root.add_child(legacy)
	legacy_transform=legacy.transform
	ring=MeshInstance3D.new();ring.name="BoundaryRing";ring.mesh=surface.mesh;root.add_child(ring)
	for pair in [[legacy,legacy_code],[ring,boundary_code]]:
		var material=surface.source_material.duplicate();material.shader=Shader.new();material.shader.code=pair[1];pair[0].material_override=material
		if not ownership.bind(material):close();return reject("Boundary material binding failed")
	ring.material_override.set_shader_parameter("migration_ring_origin_km",Vector2(surface.frame.origin_projected_km[0],surface.frame.origin_projected_km[1]))
	legacy_material=legacy.material_override;ring_material=ring.material_override
	prepared_native_code=native_code;prepared_legacy_code=legacy_code;prepared_ring_code=boundary_code
	native_shader=Shader.new();native_shader.code=native_code
	var source_names=[]
	for item in surface.source_shader.get_shader_uniform_list():source_names.append(String(item.name))
	for item in native_shader.get_shader_uniform_list():
		if String(item.name) in source_names:native_source_uniforms.append(String(item.name))
	return true
func commit():
	if closed or active or surface==null or not ownership.current():return reject("Prepared boundary is stale")
	var parent=parent_ref.get_ref();var target=target_ref.get_ref()
	if parent==null or parent.global_transform!=Transform3D.IDENTITY or target==null or target.shader_override!=original_override or target.shader_override_enabled!=original_enabled or target.get("_shader_parameters")!=original_parameters or RenderingServer.shader_get_code(target.get_shader_rid())!=original_code:return reject("Prepared renderer changed before commit")
	target.shader_override=native_shader;target.shader_override_enabled=true
	if not ownership.bind(target):restore_native(target);return reject("Native ownership binding failed")
	parent.add_child(root);active=true;return true
func current():
	if closed or not active or not ownership.current() or not is_instance_valid(root) or root.is_queued_for_deletion():return false
	var parent=parent_ref.get_ref();var target=target_ref.get_ref()
	return parent!=null and parent.global_transform==Transform3D.IDENTITY and root.get_parent()==parent and root.transform==Transform3D.IDENTITY and target!=null and target.shader_override==native_shader and target.shader_override_enabled and native_shader.code==prepared_native_code and ring.mesh==surface.mesh and legacy.mesh==surface.source_mesh and ring.transform==Transform3D.IDENTITY and legacy.transform==legacy_transform and ring.material_override==ring_material and legacy.material_override==legacy_material and ring_material.shader.code==prepared_ring_code and legacy_material.shader.code==prepared_legacy_code
func poll():
	if not current():
		if active:close()
		return false
	# Copy current source uniforms without changing shader/ownership parameters.
	for item in surface.source_shader.get_shader_uniform_list():
		var name=String(item.name);var value=surface.source_material.get_shader_parameter(name)
		legacy.material_override.set_shader_parameter(name,value);ring.material_override.set_shader_parameter(name,value)
	var target=target_ref.get_ref()
	for name in native_source_uniforms:target.set_shader_param(name,surface.source_material.get_shader_parameter(name))
	return true
func restore_native(target):
	target.shader_override=original_override;target.shader_override_enabled=original_enabled;target.set("_shader_parameters",original_parameters.duplicate())
func close():
	if closed:return
	if active:
		var target=target_ref.get_ref()
		if target!=null:restore_native(target)
	if is_instance_valid(root):
		root.visible=false
		if root.is_inside_tree():root.queue_free()
		else:root.free()
	active=false;closed=true
	if owns_replacement_surface and surface!=null:surface.close()
