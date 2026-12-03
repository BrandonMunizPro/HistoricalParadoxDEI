extends RefCounted
## Private coast layer. Immutable encoded instance assets are shared, not scaled
## or duplicated through the spatial actor bridge. No publication eligibility.
const Materials=preload("res://terrain_campaign_materials.gd")
const Readback=preload("res://terrain_multimesh_readback.gd")
const Digest=preload("res://terrain_candidate_land_mask.gd")
var phase="idle"
var last_error=""
var root:Node3D
var frame
var frame_id=""
var baseline
var materials
var converted_material
var rows=[]
var watched={}
var cursor=0
var readback
var source_directory=""
var manifest_sha256=""
var instances=0
var verified_bytes=0
var peak_capture_bytes=0
var dirty=false
func reject(message):last_error=message;return false
func changed():dirty=true
func watch(resource):
	if watched.has(resource.get_instance_id()):return
	resource.changed.connect(Callable(self,"changed"));watched[resource.get_instance_id()]=resource
func source_layout(node):
	var mm=node.multimesh
	return [node.global_transform,node.layers,node.cast_shadow,mm,mm.mesh,mm.transform_format,mm.use_colors,mm.use_custom_data,mm.instance_count,mm.visible_instance_count,mm.custom_aabb]
func begin(source_baseline,coordinates,parent,source_root="res://data/world-coast-baseline"):
	if phase!="idle":return reject("Coast staging is single use")
	phase="configuring"
	if source_baseline==null or source_baseline.get_script()!=preload("res://coast_baseline.gd") or not source_baseline.ready:return reject("Initialized original fixed-coast baseline required")
	if not is_instance_valid(parent) or not parent is Node3D or not parent.is_inside_tree() or parent.global_transform!=Transform3D.IDENTITY:return reject("Native identity-frame parent required")
	var manifest=JSON.parse_string(FileAccess.get_file_as_string(source_root.path_join("manifest.json")))
	if not manifest is Dictionary or manifest.get("version")!=3 or manifest.get("strideFloats")!=20 or not manifest.get("chunks") is Array:return reject("Fixed-coast source descriptor invalid")
	if manifest.chunks.is_empty() or manifest.chunks.size()>2048 or manifest.chunks.size()!=source_baseline.nodes.size() or manifest.get("instances",0)>3000000:return reject("Fixed-coast source layout exceeds the bounded dataset contract")
	var total=0;var names={}
	for index in manifest.chunks.size():
		var row=manifest.chunks[index];var node=source_baseline.nodes[index]
		if not row is Dictionary or not row.get("file") is String or row.file.get_file()!=row.file or names.has(row.file):return reject("Unique fixed-coast instance files required")
		if not is_instance_valid(node) or not node is MultiMeshInstance3D or node.global_transform!=Transform3D.IDENTITY or node.material_override!=source_baseline.material:return reject("Fixed-coast source node/frame changed")
		var mm=node.multimesh
		if mm==null or mm.transform_format!=MultiMesh.TRANSFORM_3D or not mm.use_colors or not mm.use_custom_data or mm.instance_count!=row.get("count") or mm.mesh==null:return reject("Encoded fixed-coast instance layout changed")
		if mm.instance_count<=0 or mm.instance_count>65536:return reject("Fixed-coast chunk must remain bounded")
		rows.append({"source":weakref(node),"asset":mm,"layout":source_layout(node),"file":row.file,"sha256":""});total+=mm.instance_count;names[row.file]=true
	if total!=manifest.get("instances") or total!=manifest.get("segments") or total*80!=manifest.get("instanceBytes"):return reject("Fixed-coast source census differs")
	frame=coordinates;frame_id=frame.frame_id();baseline=source_baseline;source_directory=source_root
	manifest_sha256=FileAccess.get_sha256(source_directory.path_join("manifest.json"))
	materials=Materials.new(frame);converted_material=materials.adapt(baseline.material)
	if converted_material==null:return reject(materials.last_error)
	if not "migration_coast_identity_frame" in converted_material.shader.code:return reject("Reviewed encoded-coast material required")
	root=Node3D.new();root.name="PrivateImmutableCoast";root.visible=false;parent.add_child(root)
	for row in rows:watch(row.asset);watch(row.asset.mesh)
	phase="capture";return true
func fast_current():
	return phase in ["capture","ready"] and not dirty and baseline!=null and baseline.ready and baseline.nodes.size()==rows.size() and frame!=null and frame.frame_id()==frame_id and is_instance_valid(root) and root.global_transform==Transform3D.IDENTITY
func step():
	if phase=="ready":return true
	if not fast_current():phase="failed";return reject("Fixed-coast source/frame changed during staging")
	if cursor>=rows.size():phase="ready";return sync_uniforms()
	var row=rows[cursor];var node=row.source.get_ref()
	if not is_instance_valid(node) or source_layout(node)!=row.layout:phase="failed";return reject("Fixed-coast instance source changed")
	if readback==null:
		readback=Readback.new()
		if not readback.request([row.asset]):phase="failed";return reject("Cannot capture fixed-coast source asset")
		return true
	var captured=readback.poll()
	if captured.cancelled:phase="failed";return reject("Fixed-coast capture was cancelled")
	if not captured.done:return true
	var buffer=captured.buffers.get(row.asset.get_instance_id())
	if not buffer is PackedFloat32Array or buffer.size()!=row.asset.instance_count*20:phase="failed";return reject("Fixed-coast captured buffer differs")
	var expected=FileAccess.get_file_as_bytes(source_directory.path_join(row.file))
	if expected.size()!=row.asset.instance_count*80 or buffer.to_byte_array()!=expected:phase="failed";return reject("Fixed-coast GPU buffer differs from its immutable source file")
	row.sha256=Digest.digest(expected);verified_bytes+=expected.size();peak_capture_bytes=maxi(peak_capture_bytes,expected.size())
	var copy=MultiMeshInstance3D.new();copy.name="CoastChunk"+str(cursor);copy.multimesh=row.asset;copy.material_override=converted_material
	copy.cast_shadow=node.cast_shadow;copy.layers=node.layers
	# Instance matrices encode attributes. Keep identity, and explicitly convert
	# only the complete chunk's geographic culling bounds into the native frame.
	var bounds=row.asset.custom_aabb
	copy.custom_aabb=AABB(frame.legacy_to_local(bounds.position),bounds.size*1000.)
	root.add_child(copy);instances+=row.asset.instance_count
	readback=null;cursor+=1
	if cursor==rows.size():phase="ready";return sync_uniforms()
	return true
func sync_uniforms():
	if phase!="ready" or not fast_current():return reject("Fixed-coast stage is unavailable")
	var updates=materials.plan_updates(true)
	if updates==null:return reject(materials.last_error)
	materials.apply_updates(updates);root.visible=baseline.detail_enabled;return true
func current():
	# Explicit publication/diagnostic handoff check, never called per frame.
	if phase!="ready" or not fast_current() or FileAccess.get_sha256(source_directory.path_join("manifest.json"))!=manifest_sha256:return false
	if materials.plan_updates(true)==null:return false
	for row in rows:
		var node=row.source.get_ref()
		if not is_instance_valid(node) or source_layout(node)!=row.layout or FileAccess.get_sha256(source_directory.path_join(row.file))!=row.sha256:return false
	return instances==baseline.manifest.instances and root.get_child_count()==rows.size()
func snapshot():
	return {"phase":phase,"privateOnly":true,"eligibleForPublication":false,"frame":frame_id,"chunks":cursor,"instances":instances,"verifiedSourceBytes":verified_bytes,"peakChunkCaptureBytes":peak_capture_bytes,"copiedInstanceBufferBytes":0,"sharedImmutableAssets":true}
func close():
	if readback!=null:readback.cancel();readback=null
	for resource in watched.values():
		if resource.changed.is_connected(Callable(self,"changed")):resource.changed.disconnect(Callable(self,"changed"))
	watched.clear()
	if is_instance_valid(root):root.free()
	root=null;rows.clear();baseline=null;materials=null;converted_material=null;phase="closed"
