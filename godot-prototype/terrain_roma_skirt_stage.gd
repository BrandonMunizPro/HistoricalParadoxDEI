extends RefCounted
## Private replacement of the existing one-box-per-contact Roma foundation mesh.
## Keeps authored horizontal vertices, topology, normals, UVs and material bindings.
var grounding
var source_ref:WeakRef
var target_ref:WeakRef
var source_mesh
var before
var after
var source_arrays=[]
var after_arrays=[]
var pose=Transform3D.IDENTITY
var expected=[]
var committed=false
var last_error=""
func reject(reason):last_error=reason;return false
func prepare(owner,source,contacts,floors,lows):
	if grounding!=null:return reject("Skirt stage is single use")
	if not owner.current() or not source is MeshInstance3D or source.global_transform!=Transform3D.IDENTITY:return reject("Current grounding and identity source skirt required")
	if contacts.is_empty() or contacts.size()!=floors.size() or contacts.size()!=lows.size():return reject("Complete skirt support records required")
	var target
	for record in owner.actors.records.values():
		if record.source.get_ref()==source:target=record.node;break
	if target==null or not target is MeshInstance3D or target.mesh==source.mesh:return reject("Independent private skirt actor required")
	if not source.mesh is ArrayMesh or source.mesh.get_surface_count()!=1 or source.mesh.get_blend_shape_count()!=0 or source.mesh.surface_get_primitive_type(0)!=Mesh.PRIMITIVE_TRIANGLES:return reject("Single static triangle skirt surface required")
	if target.custom_aabb!=AABB() or target.mesh.custom_aabb!=AABB():return reject("Explicit skirt culling bounds require adaptation")
	var arrays=source.mesh.surface_get_arrays(0)
	var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX].duplicate()
	if vertices.size()!=contacts.size()*36 or (arrays[Mesh.ARRAY_INDEX]!=null and arrays[Mesh.ARRAY_INDEX].size()!=0):return reject("Existing 36-vertex box-per-contact topology required")
	var private_arrays=target.mesh.surface_get_arrays(0)
	if private_arrays!=arrays:return reject("Private skirt attributes differ from original")
	var heights=[]
	for i in contacts.size():
		if not is_finite(floors[i]) or not is_finite(lows[i]) or lows[i]>floors[i]:return reject("Finite ordered skirt support heights required")
		var contact=contacts[i];var old_top=contact.center.y;var old_bottom=old_top-maxf(.0003,old_top-contact.low+.0003)
		var top=floors[i]*.001;var bottom=top-maxf(.0003,top-lows[i]*.001+.0003)
		for j in 36:
			var slot=i*36+j;var vertex=vertices[slot];var upper=abs(vertex.y-old_top)<.0000002;var lower=abs(vertex.y-old_bottom)<.0000002
			if not upper and not lower:return reject("Source skirt vertex no longer matches authored support box")
			vertex.y=top if upper else bottom;vertices[slot]=vertex;heights.append((top if upper else bottom)*1000.)
	return finish_prepare(owner,source,target,arrays,vertices,heights)
func prepare_wall(owner,source,center:Vector3,source_height:Callable,wall_height_km:float):
	if grounding!=null:return reject("Support stage is single use")
	if not owner.current() or not source is MeshInstance3D or source.global_transform!=Transform3D.IDENTITY or not source_height.is_valid():return reject("Current grounding and original wall source required")
	var target
	for record in owner.actors.records.values():
		if record.source.get_ref()==source:target=record.node;break
	if target==null or target.mesh==source.mesh or not source.mesh is ArrayMesh or source.mesh.get_surface_count()!=1 or source.mesh.get_blend_shape_count()!=0:return reject("Independent single-surface wall required")
	if target.custom_aabb!=AABB() or target.mesh.custom_aabb!=AABB():return reject("Explicit wall culling bounds require adaptation")
	var arrays=source.mesh.surface_get_arrays(0);var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX].duplicate();var heights=[];var samples={}
	if vertices.is_empty() or target.mesh.surface_get_arrays(0)!=arrays:return reject("Original wall attributes required")
	for i in vertices.size():
		var vertex=vertices[i];var step=roundi((vertex.z-center.z+.25)/.008)
		if step<0 or step>62:return reject("Wall vertex leaves original authored alignment")
		var z=-.25+step*.008;var point=Vector3(.355+sin(z*5)*.004,0,z)
		if abs(vertex.z-(center.z+point.z))>.00001 or abs(vertex.x-(center.x+point.x))>.00161:return reject("Wall vertex no longer matches authored curtain")
		if not samples.has(step):
			var old=source_height.call(point);var geo=owner.context.unproject(center+point);var sampled=owner.context.sample_placement_surface(geo.x,geo.y)
			if not is_finite(old) or sampled.status!="ready" or not sampled.land:return reject("Wall terrain contact unavailable")
			samples[step]={"old":old,"height":sampled.height}
		var sample=samples[step];var offset=vertex.y-sample.old
		if minf(abs(offset+.0004),abs(offset-wall_height_km))>.0000002:return reject("Wall height no longer matches source base/top policy")
		vertex.y=sample.height+offset;vertices[i]=vertex;heights.append((sample.height+offset)*1000.)
	return finish_prepare(owner,source,target,arrays,vertices,heights)
func finish_prepare(owner,source,target,arrays,vertices,heights):
	# Preserve the original encoded normal/tangent/UV buffers byte for byte.
	# Decoding and re-encoding octahedral normals can introduce rounding drift.
	var stored=target.mesh.get("_surfaces").duplicate(true);var surface=stored[0];var format=int(surface.format)
	if (format&(Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES|Mesh.ARRAY_FLAG_USE_2D_VERTICES))!=0:return reject("Uncompressed 3D skirt positions required")
	var stride=RenderingServer.mesh_surface_get_format_vertex_stride(format,vertices.size())
	var offset=RenderingServer.mesh_surface_get_format_offset(format,vertices.size(),Mesh.ARRAY_VERTEX)
	if stride!=12:return reject("Unsupported skirt position layout")
	var data:PackedByteArray=surface.vertex_data.duplicate();var bounds=AABB(vertices[0],Vector3.ZERO)
	for i in vertices.size():data.encode_float(offset+i*stride+4,vertices[i].y);bounds=bounds.expand(vertices[i])
	surface.vertex_data=data;surface.aabb=bounds
	var mesh=ArrayMesh.new();mesh.set("_surfaces",stored)
	grounding=owner;source_ref=weakref(source);target_ref=weakref(target);source_mesh=source.mesh;before=target.mesh;after=mesh;pose=target.global_transform
	source_arrays=arrays.duplicate(true);after_arrays=mesh.surface_get_arrays(0).duplicate(true);expected=heights
	return dependencies_current()
func dependencies_current():
	if grounding==null or not grounding.current():return false
	var source=source_ref.get_ref();var target=target_ref.get_ref()
	return source!=null and target!=null and source.mesh==source_mesh and source_mesh.get_surface_count()==1 and source_mesh.surface_get_arrays(0)==source_arrays and target.global_transform==pose
func commit():
	if committed or not dependencies_current() or target_ref.get_ref().mesh!=before:return reject("Skirt changed before publication")
	target_ref.get_ref().mesh=after;committed=true;return current()
func current():return committed and dependencies_current() and target_ref.get_ref().mesh==after and after.surface_get_arrays(0)==after_arrays
func maximum_height_error():
	if not current():return INF
	var vertices:PackedVector3Array=after_arrays[Mesh.ARRAY_VERTEX];var error=0.
	for i in vertices.size():error=maxf(error,abs((pose*vertices[i]).y-expected[i]))
	return error
func rollback():
	var target=target_ref.get_ref() if target_ref!=null else null
	if not committed or target==null or target.mesh!=after or after.surface_get_arrays(0)!=after_arrays:return reject("Foreign skirt edit prevents rollback")
	target.mesh=before;committed=false;return target.mesh==before
