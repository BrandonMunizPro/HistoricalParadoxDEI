extends RefCounted
## Explicitly declared legacy actor roots. No gameplay scripts or UI are cloned.
const Materials=preload("res://terrain_campaign_materials.gd")
const MAX_NODES=4096
const MAX_INSTANCES=65536
const GEOMETRY_PROPERTIES=["layers","cast_shadow","gi_mode","transparency","custom_aabb","extra_cull_margin","visibility_range_begin","visibility_range_end","visibility_range_begin_margin","visibility_range_end_margin","visibility_range_fade_mode","lod_bias","material_override","material_overlay"]
const LABEL_PROPERTIES=["text","font","font_size","outline_size","pixel_size","offset","billboard","modulate","outline_modulate","no_depth_test","shaded","double_sided","alpha_cut","alpha_scissor_threshold"]
var frame
var materials
var root:Node3D
var records={}
var errors=[]
var seen={}
var meshes={}
var instances=0
var watched={}
var dirty=false
var material_stamps={}
var declared_roots={}
var multimesh_states={}
var immediate_mesh_states={}
var changed_resources={}
var update_serial=0
var last_update_error=""
var last_update_stats={}
var prepared_frame_id=""
var prepare_queue=[]
var preparing=false
var profiling=false
var operation_profile={}
var preloaded_buffers={}
func profile_operation(label,started,source):
	if not profiling:return
	var elapsed=Time.get_ticks_usec()-started
	if not operation_profile.has(label):operation_profile[label]={"calls":0,"totalUsec":0,"maxUsec":0,"worstSource":""}
	var item=operation_profile[label];item.calls+=1;item.totalUsec+=elapsed
	if elapsed>item.maxUsec:item.maxUsec=elapsed;item.worstSource=str(source.get_path()) if source is Node else source.get_class()+":"+source.resource_path
static func material_uses_reveal(material,depth=0):
	if material==null or depth>16:return false
	if material is ShaderMaterial and material.shader!=null:
		var code=material.shader.code
		if "scenery_reveal" in code or "scenery_fade" in code:return true
	return material_uses_reveal(material.next_pass,depth+1)
func read_reveal(source):
	# Querying an instance parameter crosses the renderer boundary. Most actors
	# do not have this parameter at all; avoid a synchronous renderer read there.
	if material_uses_reveal(source.material_override) or material_uses_reveal(source.material_overlay):return source.get_instance_shader_parameter("scenery_reveal")
	var mesh
	if source is MeshInstance3D:
		mesh=source.mesh
		for index in source.get_surface_override_material_count():
			if material_uses_reveal(source.get_surface_override_material(index)):return source.get_instance_shader_parameter("scenery_reveal")
	elif source is MultiMeshInstance3D and source.multimesh!=null:mesh=source.multimesh.mesh
	if mesh!=null:
		for index in mesh.get_surface_count():
			if material_uses_reveal(mesh.surface_get_material(index)):return source.get_instance_shader_parameter("scenery_reveal")
	return null
func retire_step(max_items=16,max_usec=2000):
	# Flat native actor nodes can be retired independently. Resource teardown and
	# renderer calls remain indivisible operations under this soft work budget.
	var started=Time.get_ticks_usec();var count=0
	if is_instance_valid(root):root.visible=false
	while count<max_items:
		if is_instance_valid(root) and root.get_child_count()>0:root.get_child(root.get_child_count()-1).free()
		elif not watched.is_empty():
			var id=watched.keys()[0];var resource=watched[id];var callback=Callable(self,"source_changed").bind(id)
			if resource.changed.is_connected(callback):resource.changed.disconnect(callback)
			watched.erase(id);material_stamps.erase(id);multimesh_states.erase(id)
		elif not meshes.is_empty():meshes.erase(meshes.keys()[0])
		elif materials!=null and not materials.cache.is_empty():materials.cache.erase(materials.cache.keys()[0])
		else:clear();return true
		count+=1
		if Time.get_ticks_usec()-started>=max_usec:break
	return false
func watch_actor(source):
	if not source is GeometryInstance3D:return
	watch(source.material_override);watch(source.material_overlay)
	var mesh
	if source is MeshInstance3D:
		mesh=source.mesh
		for index in source.get_surface_override_material_count():watch(source.get_surface_override_material(index))
	elif source is MultiMeshInstance3D and source.multimesh!=null:watch(source.multimesh);mesh=source.multimesh.mesh
	if mesh!=null:
		watch(mesh)
		for index in mesh.get_surface_count():watch(mesh.surface_get_material(index))
func begin_prepare(sources:Dictionary):
	if is_instance_valid(root):return fail("Prepared actor snapshots are immutable; create a new candidate")
	errors=[];seen={};meshes={};instances=0;records={};materials=Materials.new(frame);dirty=false;prepared_frame_id=frame.frame_id();update_serial+=1
	root=Node3D.new();root.name="NativeCampaignActors";preparing=true;prepare_queue=[]
	for id in sources:
		var source=sources[id]
		if not id is String or id=="" or not is_instance_valid(source) or not source is Node3D or not source.is_inside_tree():fail("Invalid declared campaign actor root");return false
		declared_roots[id]=weakref(source);prepare_queue.append({"source":weakref(source),"owner":id})
	return true
func prepare_step(max_nodes=16,max_usec=2000):
	if not preparing:return errors.is_empty() and is_instance_valid(root)
	materials.profiling=profiling
	var started=Time.get_ticks_usec();var count=0
	while not prepare_queue.is_empty() and count<max_nodes:
		var item=prepare_queue.pop_back();var source=item.source.get_ref()
		if source==null or not source.is_inside_tree():fail("Source actor disappeared while preparing");break
		if seen.size()+prepare_queue.size()+1+source.get_child_count()>MAX_NODES:fail("Queued actor node budget exceeded");break
		var operation_started=Time.get_ticks_usec()
		watch_actor(source)
		profile_operation("watch",operation_started,source)
		if not errors.is_empty():break
		operation_started=Time.get_ticks_usec()
		if clone_node(source,item.owner,false)==null:break
		profile_operation("clone",operation_started,source)
		for child in source.get_children():prepare_queue.append({"source":weakref(child),"owner":item.owner})
		count+=1
		if Time.get_ticks_usec()-started>=max_usec:break
	if not errors.is_empty():preparing=false;return false
	if prepare_queue.is_empty():preparing=false
	return not preparing
func sync_shader_uniforms():
	# Animation can follow current shader values without querying scene topology
	# or reading back static GPU instance buffers. This does not certify geometry
	# freshness; picking and structural refresh retain their full guards.
	if not is_instance_valid(root) or prepared_frame_id!=frame.frame_id():return false
	var updates=materials.plan_updates(true)
	if updates==null:return false
	materials.apply_updates(updates)
	for update in updates:
		if material_stamps.has(update.id):material_stamps[update.id].stamp=update.stamp
		changed_resources.erase(update.id)
	dirty=not changed_resources.is_empty();update_serial+=1
	last_update_stats={"shaderMaterialsUpdated":updates.size(),"meshesCloned":0,"instanceBuffersCloned":0,"geometryFreshnessChecked":false}
	return true
func _init(coordinates):frame=coordinates
func fail(message):errors.append(message);return null
func stamp(source):
	var value=[source.global_transform,source.is_visible_in_tree(),read_reveal(source)]
	for property in GEOMETRY_PROPERTIES:value.append(source.get(property))
	if source is Label3D:
		for property in LABEL_PROPERTIES:value.append(source.get(property))
		value.append(source.fixed_size)
	elif source is MeshInstance3D:
		value.append_array([source.mesh,source.get_surface_override_material_count(),source.skin])
		for index in source.get_surface_override_material_count():value.append(source.get_surface_override_material(index))
	elif source is MultiMeshInstance3D:
		var mm=source.multimesh
		value.append(mm)
		if mm!=null:value.append_array([mm.mesh,mm.instance_count,mm.visible_instance_count])
	return value
func source_changed(id):dirty=true;changed_resources[id]=true
func watch(resource):
	if resource==null or watched.has(resource.get_instance_id()):return
	var callback=Callable(self,"source_changed").bind(resource.get_instance_id())
	if not resource.changed.is_connected(callback):resource.changed.connect(callback)
	watched[resource.get_instance_id()]=resource
	if resource is Material:
		material_stamps[resource.get_instance_id()]={"source":weakref(resource),"stamp":Materials.state_stamp(resource)}
		watch(resource.next_pass)
	if resource is ImmediateMesh:
		immediate_mesh_states[resource.get_instance_id()]={"source":weakref(resource),"surfaces":resource.get_surface_count()}
	if resource is MultiMesh:
		var id=resource.get_instance_id()
		var data=preloaded_buffers[id] if preloaded_buffers.has(id) else resource.buffer.duplicate()
		var stride=12+(4 if resource.use_colors else 0)+(4 if resource.use_custom_data else 0)
		if resource.transform_format!=MultiMesh.TRANSFORM_3D or data.size()!=resource.instance_count*stride:fail("Captured source instance layout changed");return
		multimesh_states[id]={"source":weakref(resource),"buffer":data,"aabb":resource.custom_aabb}
func buffers_current():
	for item in immediate_mesh_states.values():
		var source=item.source.get_ref()
		# ImmediateMesh.clear_surfaces does not reliably emit Resource.changed.
		if source==null or source.get_surface_count()!=item.surfaces:return false
	for item in multimesh_states.values():
		var source=item.source.get_ref()
		if source==null or source.buffer!=item.buffer or source.custom_aabb!=item.aabb:return false
	return true
func geometry_stamp(source):
	if source is MeshInstance3D:
		var value=[source.mesh,source.skin,source.get_surface_override_material_count()]
		for index in source.get_surface_override_material_count():value.append(source.get_surface_override_material(index))
		return value+[source.material_override,source.material_overlay]
	if source is MultiMeshInstance3D:
		var mm=source.multimesh
		return [mm,mm.mesh,mm.instance_count,mm.visible_instance_count,mm.use_colors,mm.use_custom_data,source.material_override,source.material_overlay] if mm!=null else [null]
	return [source.fixed_size,source.material_override,source.material_overlay]
func topology_current(sources):
	if sources.size()!=declared_roots.size():return false
	for id in declared_roots:
		if not sources.has(id) or not is_instance_valid(sources[id]) or declared_roots[id].get_ref()!=sources[id]:return false
	for item in seen.values():
		var source=item.source.get_ref()
		if source==null or not source.is_inside_tree():return false
		var children=[]
		for child in source.get_children():children.append(child.get_instance_id())
		if children!=item.children:return false
	return true
func plan_incremental(sources):
	last_update_error=""
	if is_instance_valid(root) and root.has_meta("private_grounding_stage"):last_update_error="Private grounded actors require restoration before incremental updates";return {}
	if prepared_frame_id!=frame.frame_id():last_update_error="Actor frame changed";return {}
	if not is_instance_valid(root) or not topology_current(sources):last_update_error="Actor topology changed";return {}
	for id in changed_resources:
		if not watched[id] is Material:last_update_error="Actor geometry resource changed";return {}
	if not buffers_current():last_update_error="Instance buffer changed";return {}
	var updates=materials.plan_updates()
	if updates==null:last_update_error=materials.last_error;return {}
	var nodes=[]
	var stamps={}
	for key in records:
		var record=records[key];var source=record.source.get_ref()
		if source==null or geometry_stamp(source)!=record.geometry or str(source.get_path())!=record.path:last_update_error="Actor geometry or identity changed";return {}
		var current=stamp(source);stamps[key]=current
		if current==record.stamp:continue
		var transform=source.global_transform
		if not transform.is_finite():last_update_error="Nonfinite actor update";return {}
		transform.origin=frame.legacy_to_local(transform.origin);transform.basis=transform.basis.scaled(Vector3.ONE*1000.)
		if not transform.is_finite():last_update_error="Actor update overflow";return {}
		var properties={}
		for property in GEOMETRY_PROPERTIES:
			if property in ["material_override","material_overlay"]:continue
			var value=source.get(property)
			if property in ["extra_cull_margin","visibility_range_begin","visibility_range_end","visibility_range_begin_margin","visibility_range_end_margin"]:value*=1000.
			properties[property]=value
		if source is Label3D:
			for property in LABEL_PROPERTIES:properties[property]=source.get(property)
		nodes.append({"key":key,"transform":transform,"visible":source.is_visible_in_tree(),"properties":properties,"reveal":current[2],"revealChanged":current[2]!=record.stamp[2]})
	return {"owner":get_instance_id(),"serial":update_serial,"frame":frame.frame_id(),"sources":sources.duplicate(),"stamps":stamps,"nodes":nodes,"materials":updates}
func commit_incremental(plan):
	if is_instance_valid(root) and root.has_meta("private_grounding_stage"):return false
	if plan.is_empty() or plan.owner!=get_instance_id() or plan.serial!=update_serial or plan.frame!=frame.frame_id() or not topology_current(plan.sources) or not buffers_current():return false
	for id in changed_resources:
		if not watched[id] is Material:return false
	for key in plan.stamps:
		var source=records[key].source.get_ref()
		if source==null or stamp(source)!=plan.stamps[key] or geometry_stamp(source)!=records[key].geometry or str(source.get_path())!=records[key].path:return false
	var updates=materials.plan_updates()
	if updates==null or updates!=plan.materials:return false
	# No yielding or source mutations between validation and publication.
	materials.apply_updates(updates)
	for update in plan.nodes:
		var node=records[update.key].node
		node.transform=update.transform;node.visible=update.visible
		for property in update.properties:node.set(property,update.properties[property])
		if update.revealChanged:node.set_instance_shader_parameter("scenery_reveal",update.reveal)
	for key in plan.stamps:records[key].stamp=plan.stamps[key]
	for id in material_stamps:material_stamps[id].stamp=Materials.state_stamp(material_stamps[id].source.get_ref())
	dirty=false;changed_resources.clear();update_serial+=1
	last_update_stats={"nodesUpdated":plan.nodes.size(),"materialsUpdated":updates.size(),"meshesCloned":0,"instanceBuffersCloned":0}
	return true
func sources_current():
	if prepared_frame_id!=frame.frame_id():return false
	if dirty:return false
	if not buffers_current():return false
	for item in material_stamps.values():
		var source=item.source.get_ref()
		if source==null or Materials.state_stamp(source)!=item.stamp:return false
	for item in seen.values():
		var source=item.source.get_ref()
		if source==null or not source.is_inside_tree():return false
		var children=[]
		for child in source.get_children():children.append(child.get_instance_id())
		if children!=item.children:return false
	for record in records.values():
		var source=record.source.get_ref()
		if source==null or stamp(source)!=record.stamp or str(source.get_path())!=record.path:return false
	return true
func converted_mesh(source):
	if source==null:return null
	var id=source.get_instance_id()
	if meshes.has(id):return meshes[id]
	var started=Time.get_ticks_usec()
	var copy
	if source is ImmediateMesh:
		if source.get_script()!=null:return fail("Scripted immediate meshes require explicit preparation")
		copy=ArrayMesh.new();copy.resource_name=source.resource_name;copy.resource_local_to_scene=source.resource_local_to_scene
		var surfaces=preloaded_buffers[id].duplicate(true) if preloaded_buffers.has(id) else []
		if not preloaded_buffers.has(id):
			# Synchronous diagnostic preparation only. Scheduled jobs use the
			# retained RID worker capture, including its source-layout guards.
			for index in source.get_surface_count():surfaces.append(preload("res://terrain_multimesh_readback.gd").surface_data(source.get_rid(),index))
		if surfaces.size()!=source.get_surface_count():return fail("Captured immediate mesh surface layout changed")
		for index in surfaces.size():surfaces[index]["material"]=source.surface_get_material(index)
		copy.set("_surfaces",surfaces)
		if copy.get_surface_count()!=source.get_surface_count():return fail("Immediate mesh reconstruction failed")
	elif source is ArrayMesh and source.get_script()==null and preloaded_buffers.has(id):
		copy=ArrayMesh.new()
		# Same stored-property contract as Resource.duplicate, with the expensive
		# surface getter replaced by the render-thread capture from this job.
		for property in source.get_property_list():
			if (int(property.usage)&PROPERTY_USAGE_STORAGE)==0 or property.name=="script":continue
			if property.name=="_surfaces":
				var surfaces=preloaded_buffers[id].duplicate(true)
				if surfaces.size()!=source.get_surface_count():return fail("Captured mesh surface layout changed")
				for index in surfaces.size():
					surfaces[index]["name"]=source.surface_get_name(index)
					surfaces[index]["material"]=source.surface_get_material(index)
				copy.set(property.name,surfaces)
			else:copy.set(property.name,source.get(property.name))
		if copy.get_surface_count()!=source.get_surface_count():return fail("Captured mesh reconstruction failed")
	else:copy=source.duplicate(false)
	profile_operation("mesh_duplicate",started,source)
	if source is ArrayMesh or source is ImmediateMesh:
		for index in source.get_surface_count():
			var original=source.surface_get_material(index);var material=materials.adapt(original)
			if original!=null and material==null:return fail(materials.last_error)
			var binding_started=Time.get_ticks_usec()
			copy.surface_set_material(index,material)
			profile_operation("mesh_surface_material_bind",binding_started,source)
	elif source is PrimitiveMesh:
		var material=materials.adapt(source.material)
		var binding_started=Time.get_ticks_usec()
		copy.material=material
		profile_operation("primitive_material_bind",binding_started,source)
		if source.material!=null and copy.material==null:return fail(materials.last_error)
	else:return fail("Unsupported actor mesh resource")
	meshes[id]=copy;return copy
func geometry_properties(source,copy):
	var scalar_started=Time.get_ticks_usec()
	copy.layers=source.layers;copy.cast_shadow=source.cast_shadow;copy.gi_mode=source.gi_mode
	copy.transparency=source.transparency;copy.extra_cull_margin=source.extra_cull_margin*1000.
	# Bounds remain in the actor's local mesh units; its basis converts once.
	copy.custom_aabb=source.custom_aabb
	copy.visibility_range_begin=source.visibility_range_begin*1000.;copy.visibility_range_end=source.visibility_range_end*1000.
	copy.visibility_range_begin_margin=source.visibility_range_begin_margin*1000.;copy.visibility_range_end_margin=source.visibility_range_end_margin*1000.
	copy.visibility_range_fade_mode=source.visibility_range_fade_mode;copy.lod_bias=source.lod_bias
	profile_operation("geometry_scalar_properties",scalar_started,source)
	var adapted_override=materials.adapt(source.material_override)
	if adapted_override is ShaderMaterial and "migration_coast_identity_frame" in adapted_override.shader.code:return fail("Encoded coast instances require the dedicated identity-frame coast layer")
	var binding_started=Time.get_ticks_usec()
	copy.material_override=adapted_override
	profile_operation("geometry_override_bind",binding_started,source)
	if source.material_override!=null and copy.material_override==null:return false
	var adapted_overlay=materials.adapt(source.material_overlay)
	binding_started=Time.get_ticks_usec()
	copy.material_overlay=adapted_overlay
	profile_operation("geometry_overlay_bind",binding_started,source)
	if source.material_overlay!=null and copy.material_overlay==null:return false
	var reveal_started=Time.get_ticks_usec()
	var reveal=read_reveal(source)
	profile_operation("geometry_reveal_read",reveal_started,source)
	reveal_started=Time.get_ticks_usec()
	if reveal!=null:copy.set_instance_shader_parameter("scenery_reveal",reveal)
	profile_operation("geometry_reveal_write",reveal_started,source)
	return true
func clone_node(source,owner_id,descend=true):
	var operation_started=Time.get_ticks_usec()
	if seen.has(source.get_instance_id()):return fail("Actor roots overlap and would duplicate a source node")
	var children=[]
	for child in source.get_children():children.append(child.get_instance_id())
	seen[source.get_instance_id()]={"source":weakref(source),"children":children}
	if seen.size()>MAX_NODES:return fail("Actor node budget exceeded")
	var copy
	if source is Label3D:
		if source.fixed_size:return fail("Fixed-screen-size label requires explicit adaptation")
		copy=Label3D.new()
		for property in LABEL_PROPERTIES:copy.set(property,source.get(property))
	elif source is MeshInstance3D:
		if source.skin!=null:return fail("Skinned actors require an animation adapter")
		var create_started=Time.get_ticks_usec()
		copy=MeshInstance3D.new()
		profile_operation("mesh_instance_create",create_started,source)
		var mesh=converted_mesh(source.mesh)
		var binding_started=Time.get_ticks_usec()
		copy.mesh=mesh
		profile_operation("mesh_instance_bind",binding_started,source)
		if source.mesh!=null and copy.mesh==null:copy.free();return null
		if source.get_blend_shape_count()>0:copy.free();return fail("Blend-shape actors require explicit adaptation")
		for index in source.get_surface_override_material_count():
			var original=source.get_surface_override_material(index);var material=materials.adapt(original)
			if original!=null and material==null:copy.free();return fail(materials.last_error)
			binding_started=Time.get_ticks_usec()
			copy.set_surface_override_material(index,material)
			profile_operation("mesh_surface_override_bind",binding_started,source)
	elif source is MultiMeshInstance3D:
		var create_started=Time.get_ticks_usec()
		copy=MultiMeshInstance3D.new()
		profile_operation("multimesh_instance_create",create_started,source)
		if source.multimesh!=null:
			var original=source.multimesh
			if original.transform_format!=MultiMesh.TRANSFORM_3D or original.instance_count>MAX_INSTANCES-instances:copy.free();return fail("Unsupported/massive actor MultiMesh")
			var mesh=converted_mesh(original.mesh)
			if original.mesh!=null and mesh==null:copy.free();return null
			var allocation_started=Time.get_ticks_usec()
			var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=original.use_colors;mm.use_custom_data=original.use_custom_data;mm.mesh=mesh;mm.instance_count=original.instance_count
			profile_operation("multimesh_allocate",allocation_started,source)
			# watch_actor captured this resource before cloning; one source read is
			# sufficient, including when several actors share the same MultiMesh.
			var id=original.get_instance_id()
			var upload_started=Time.get_ticks_usec()
			mm.buffer=multimesh_states[id].buffer if multimesh_states.has(id) else original.buffer
			profile_operation("multimesh_upload",upload_started,source)
			var bounds_started=Time.get_ticks_usec()
			mm.visible_instance_count=original.visible_instance_count;mm.custom_aabb=original.custom_aabb
			profile_operation("multimesh_bounds",bounds_started,source)
			var binding_started=Time.get_ticks_usec()
			copy.multimesh=mm
			profile_operation("multimesh_instance_bind",binding_started,source)
			instances+=original.instance_count
	elif source is VisualInstance3D or source is WorldEnvironment or source is Camera3D or source is SubViewport:return fail("Unsupported renderable inside declared actor root: "+source.get_class())
	profile_operation("clone_resources",operation_started,source)
	if copy!=null:
		operation_started=Time.get_ticks_usec()
		if not geometry_properties(source,copy):copy.free();return fail(materials.last_error)
		profile_operation("geometry_properties",operation_started,source)
		operation_started=Time.get_ticks_usec()
		root.add_child(copy);copy.name=source.name
		var transform=source.global_transform
		if not transform.is_finite():return fail("Nonfinite source actor transform")
		transform.origin=frame.legacy_to_local(transform.origin);transform.basis=transform.basis.scaled(Vector3.ONE*1000.)
		if not transform.is_finite():return fail("Converted actor transform overflow")
		copy.transform=transform;copy.visible=source.is_visible_in_tree()
		profile_operation("attach_transform",operation_started,source)
		operation_started=Time.get_ticks_usec()
		var key=owner_id+"/"+str(source.get_path())
		copy.set_meta("campaign_actor_id",key);records[key]={"source":weakref(source),"node":copy,"stamp":stamp(source),"geometry":geometry_stamp(source),"path":str(source.get_path())}
		profile_operation("record_stamp",operation_started,source)
	if descend:
		for child in source.get_children():
			if clone_node(child,owner_id)==null and not errors.is_empty():return null
	return source
func prepare(sources:Dictionary):
	if not begin_prepare(sources):return false
	while preparing:prepare_step(MAX_NODES,1000000000)
	if not errors.is_empty():
		var retained_errors=errors.duplicate();clear();errors=retained_errors;return false
	return true
func clear():
	for resource in watched.values():
		var callback=Callable(self,"source_changed").bind(resource.get_instance_id())
		if resource.changed.is_connected(callback):resource.changed.disconnect(callback)
	watched.clear()
	material_stamps.clear()
	multimesh_states.clear();immediate_mesh_states.clear();changed_resources.clear();declared_roots.clear();update_serial+=1
	if is_instance_valid(root):root.free()
	root=null;records.clear();meshes.clear();seen.clear();materials=null;instances=0;dirty=false;prepared_frame_id="";preparing=false;prepare_queue.clear();preloaded_buffers.clear()
func snapshot():return {"ready":not preparing and errors.is_empty() and is_instance_valid(root),"actors":records.size(),"instances":instances,"errors":errors.duplicate(),"frame":frame.frame_id()}
