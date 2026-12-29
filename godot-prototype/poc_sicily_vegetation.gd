extends RefCounted
## Original scatter -> real Terrain3D instancer. Coordinates and geometry are metres;
## source buffers remain in gameplay kilometres. No separate world or scatter.
const InstanceSource=preload("res://terrain_instance_source.gd")
var plugin
var world
var entries={}
var assets={}
var slots={}
var materials=[]
var pending=[]
var publication=-1
var next_scan=0
var active_count=0
var updates=0
var last_work_ms=0.
var max_work_ms=0.
var errors=[]
func _init(owner):
	plugin=owner;world=plugin.world
	plugin.coarse.instancer.mode=1
func material_for(source,stand,impostor=false):
	var material=source.duplicate(false)
	if material is ShaderMaterial:
		var code=source.shader.code
		# Native Terrain3D spatial cells do not need the original per-node reveal
		# allocation. Batches are promoted only after their reveal is complete.
		code=code.replace('#include "res://scenery_fade.gdshaderinc"',FileAccess.get_file_as_string("res://scenery_fade.gdshaderinc").replace("instance uniform","uniform"))
		code=code.replace("INSTANCE_CUSTOM.x","1." if stand else "0.").replace("INSTANCE_CUSTOM.y","0." if stand else "1.")
		code=code.replace("INSTANCE_CUSTOM.z","0.").replace("INSTANCE_CUSTOM.w","0.")
		code=code.replace("anchor.x*17.+anchor.y*13.","anchor.x*.017+anchor.y*.013")
		code=code.replace("world_center.x*17.+world_center.z*13.","world_center.x*.017+world_center.z*.013")
		code=code.replace(".00006+(woody?0.:.00009)",".06+(woody?0.:.09)").replace("VERTEX.y*2500.","VERTEX.y*2.5").replace("*.00012*flexibility","*.12*flexibility")
		code=code.replace("smoothstep(.002,.020,height)","smoothstep(2.,20.,height)")
		if impostor:
			material.set_shader_parameter("asset_width",source.get_shader_parameter("asset_width")*1000.)
			material.set_shader_parameter("asset_center",source.get_shader_parameter("asset_center")*1000.)
		var shader=Shader.new();shader.code=code;material.shader=shader;materials.append(material)
	return material
func geometry(source,factor,stand=false,impostor=false):
	var mesh=ArrayMesh.new()
	for surface in source.get_surface_count():
		var arrays=source.surface_get_arrays(surface);var points=arrays[Mesh.ARRAY_VERTEX]
		for i in points.size():points[i]*=factor
		arrays[Mesh.ARRAY_VERTEX]=points
		if impostor:
			var offsets=arrays[Mesh.ARRAY_TEX_UV2]
			for i in offsets.size():offsets[i]*=1000.
			arrays[Mesh.ARRAY_TEX_UV2]=offsets
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		mesh.surface_set_material(surface,material_for(source.surface_get_material(surface),stand,impostor))
	if impostor:mesh.custom_aabb=AABB(source.get_aabb().position*factor,source.get_aabb().size*factor)
	return mesh
func merge_prepared(source):
	# The original olive has 94 submeshes but only five materials. Merge matching
	# materials before instancing, reducing each close olive to five draw surfaces.
	var groups={}
	for surface in source.get_surface_count():
		var material=source.surface_get_material(surface);var id=material.get_instance_id()
		if not groups.has(id):groups[id]={"material":material,"vertices":PackedVector3Array(),"normals":PackedVector3Array(),"uv":PackedVector2Array(),"indices":PackedInt32Array()}
		var group=groups[id];var arrays=source.surface_get_arrays(surface);var offset=group.vertices.size()
		group.vertices.append_array(arrays[Mesh.ARRAY_VERTEX]);group.normals.append_array(arrays[Mesh.ARRAY_NORMAL])
		group.uv.append_array(arrays[Mesh.ARRAY_TEX_UV])
		var indices=arrays[Mesh.ARRAY_INDEX]
		if indices==null or indices.is_empty():
			indices=PackedInt32Array();for i in arrays[Mesh.ARRAY_VERTEX].size():indices.append(i)
		for i in indices:group.indices.append(i+offset)
	var mesh=ArrayMesh.new()
	for group in groups.values():
		var arrays=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=group.vertices;arrays[Mesh.ARRAY_NORMAL]=group.normals;arrays[Mesh.ARRAY_TEX_UV]=group.uv;arrays[Mesh.ARRAY_INDEX]=group.indices
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays);mesh.surface_set_material(mesh.get_surface_count()-1,group.material)
	return mesh
func reduced_tree(index,level,stand=false):
	# Read the authored reduced triangle sets; scaling a full mesh is not an LOD.
	var source_index=index if index<20 else (4+index%4 if index>=24 else index%4)
	var kits=world.scenery.quality.kits;var species=source_index/4
	var file=FileAccess.open("res://assets/vegetation-quality/"+kits[species]+"-"+str(source_index%4)+".bin",FileAccess.READ)
	assert(file!=null and file.get_32()==0x31544756)
	var count=file.get_32();var levels=file.get_32();var mesh=ArrayMesh.new()
	for surface in count:
		var arrays=[];arrays.resize(Mesh.ARRAY_MAX);var vertices=file.get_32()
		var points=file.get_buffer(vertices*12).to_vector3_array()
		for i in points.size():
			var p=points[i]*1000.
			if index in range(20,24):p*=Vector3(.8,.55,.8)
			if index in range(28,32):
				var crown=smoothstep(7.,14.,p.y);p.x*=lerpf(.48,1.35,crown);p.z*=lerpf(.48,1.35,crown)
				p.y=17.+(p.y-16.)*.32 if surface==1 else lerpf(p.y*1.5,16.5+(p.y-11.)*.30,crown)
			points[i]=p
		arrays[Mesh.ARRAY_VERTEX]=points;arrays[Mesh.ARRAY_NORMAL]=file.get_buffer(vertices*12).to_vector3_array();arrays[Mesh.ARRAY_TEX_UV]=file.get_buffer(vertices*8).to_vector2_array()
		var colors=PackedColorArray();colors.resize(vertices)
		for i in vertices:colors[i]=Color(smoothstep(1.,24.,points[i].y),0,0,1)
		arrays[Mesh.ARRAY_COLOR]=colors
		for lod in levels:
			var indices=file.get_buffer(file.get_32()*4).to_int32_array()
			if lod==mini(level,levels-1):arrays[Mesh.ARRAY_INDEX]=indices
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays);mesh.surface_set_material(surface,material_for(world.scenery.quality.materials[species][surface],stand))
	return mesh
func grove_geometry(index):
	var source=reduced_tree(index,2,true);var mesh=ArrayMesh.new()
	for surface in source.get_surface_count():
		var src=source.surface_get_arrays(surface);var used={};var selected=PackedInt32Array()
		var source_indices=src[Mesh.ARRAY_INDEX]
		# Keep the authored woody silhouette. At campaign distance use one in four
		# complete leaf cards; never take arbitrary triangles out of a leaf card.
		for i in source_indices.size():
			if surface==1 and (i/6)%4!=0:continue
			var id=source_indices[i]
			if not used.has(id):used[id]=used.size()
			selected.append(used[id])
		var points=PackedVector3Array();var normals=PackedVector3Array();var uv=PackedVector2Array();var colors=PackedColorArray();var indices=PackedInt32Array()
		for tree in 24:
			var angle=tree*2.399963+(index%4)*.6;var radius=sqrt((tree+.5)/24.)*44.
			var offset=Vector3(cos(angle)*radius,0,sin(angle)*radius);var start=points.size()
			for id in used:
				points.append(src[Mesh.ARRAY_VERTEX][id]*.55+offset);normals.append(src[Mesh.ARRAY_NORMAL][id]);uv.append(src[Mesh.ARRAY_TEX_UV][id]);colors.append(src[Mesh.ARRAY_COLOR][id])
			for id in selected:indices.append(start+id)
		var arrays=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=points;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_TEX_UV]=uv;arrays[Mesh.ARRAY_COLOR]=colors;arrays[Mesh.ARRAY_INDEX]=indices
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays);mesh.surface_set_material(surface,source.surface_get_material(surface))
	return mesh
func asset_for(index,stand):
	var key=index+(64 if stand else 0)
	if slots.has(key):return slots[key]
	var slot=assets.size()
	var model=Node3D.new();var meshes=[]
	var source=world.scenery.quality.mesh_for(index,stand)
	if stand:meshes.append(grove_geometry(index));meshes.append(geometry(source,1000.,true,true))
	else:
		if index in range(20,28):
			var path="res://assets/terrain3d/campaign-trees-v1/"+("20" if index<24 else "24")+".res"
			meshes.append(merge_prepared(load(path)))
		else:meshes.append(reduced_tree(index,0))
		meshes.append(reduced_tree(index,2));meshes.append(geometry(source,1000.,false,true))
	for lod in meshes.size():
		var child=MeshInstance3D.new();child.name="SicilyTree_LOD"+str(lod);child.mesh=meshes[lod];child.visible=lod==0;model.add_child(child);child.owner=model
	var scene=PackedScene.new();scene.pack(model);model.free()
	var asset=Terrain3DMeshAsset.new();asset.name="POC Sicily "+str(index)+(" grove" if stand else " tree");asset.scene_file=scene;asset.height_offset=0.
	asset.last_lod=1 if stand else 2;asset.last_shadow_lod=0;asset.cast_shadows=0 if stand else 1
	asset.lod0_range=35000. if stand else 850.;asset.lod1_range=240000. if stand else 16000.;asset.lod2_range=42000.;asset.fade_margin=20.
	asset.set_meta("source_index",index);asset.set_meta("stand",stand)
	plugin.coarse.assets.set_mesh_asset(slot,asset);assets[slot]=asset;slots[key]=slot
	return slot
func restore_entry(entry):
	var node=entry.node.get_ref()
	if is_instance_valid(node):
		for item in entry.hidden:node.multimesh.set_instance_transform(item.index,item.pose)
func publish(slots):
	for slot in slots:
		if slot<0:continue
		plugin.coarse.instancer.clear_by_mesh(slot)
		var poses:Array[Transform3D]=[];var colors:Array[Color]=[]
		for entry in entries.values():
			if entry.slot==slot:poses.append_array(entry.poses);colors.append_array(entry.colors)
		if not poses.is_empty():plugin.coarse.instancer.add_transforms(slot,poses,colors)
	active_count=0
	for entry in entries.values():active_count+=entry.poses.size()
	updates+=1
func scan():
	var wanted={};var indices={}
	for key in world.scenery.quality.sprite_cache:
		var stand=key.ends_with("-stand");var index=int(key.split("-")[0])
		if index<32:indices[world.scenery.quality.sprite_cache[key].get_instance_id()]={"index":index,"stand":stand}
	for root in world.scenery.local_roots.values()+world.scenery.roots.values():
		if not is_instance_valid(root) or not root.is_inside_tree() or root.is_queued_for_deletion() or not root.get_meta("ready",false) or root.get_meta("reveal",0.)<.999:continue
		for node in root.get_children():
			if not node is MultiMeshInstance3D:continue
			var mesh=plugin.render_space.original_mesh(node.multimesh.mesh);var kind=indices.get(mesh.get_instance_id(),{})
			if kind.is_empty():continue # Rocks and other original scenery stay original.
			# Zoom visibility is not residency. Keep already-prepared native data
			# while its original source cell remains cached; promote new batches
			# only when their source is visible.
			if not root.visible and not entries.has(node.get_instance_id()):continue
			wanted[node.get_instance_id()]={"node":weakref(node),"kind":kind}
	var dirty={}
	for id in entries.keys():
		if not wanted.has(id) or publication!=plugin.publications:
			var entry=entries[id];restore_entry(entry);dirty[entry.slot]=true;entries.erase(id)
	pending.clear()
	for id in wanted:
		if not entries.has(id):pending.append(wanted[id])
	publication=plugin.publications
	if not dirty.is_empty():publish(dirty)
func build(item,publish_now=true,allow_hidden=false):
	var node=item.node.get_ref()
	if not is_instance_valid(node) or not node.is_inside_tree() or node.is_queued_for_deletion():return
	if not allow_hidden and not node.is_visible_in_tree():return
	var snapshot=InstanceSource.snapshot(node.multimesh)
	if snapshot.is_empty():errors.append("Missing immutable source upload");return
	var entry={"node":weakref(node),"kind":item.kind,"slot":-1,"poses":[],"colors":[],"hidden":[]}
	var data=snapshot.data;var stride=20
	for i in node.multimesh.instance_count:
		var k=i*stride
		var pose=Transform3D(Basis(Vector3(data[k],data[k+4],data[k+8]),Vector3(data[k+1],data[k+5],data[k+9]),Vector3(data[k+2],data[k+6],data[k+10])),Vector3(data[k+3],data[k+7],data[k+11]))
		var point=node.global_transform*pose.origin;var geo=world.unproject(point)
		if not plugin.owns(geo.x,geo.y):continue
		var sample=world.terrain_surface_authority.sample_surface(geo.x,geo.y)
		if sample.status!="ready" or sample.land_or_water!="land":continue
		var native=plugin.frame.legacy_to_local(point);native.y=sample.elevation_metres
		var basis=node.global_basis*pose.basis
		if item.kind.stand:
			# Preserve the original grove footprint's tangent-plane shear.
			basis.x+=basis.y*data[k+18];basis.z+=basis.y*data[k+19]
		entry.poses.append(Transform3D(basis,native))
		entry.colors.append(Color(data[k+12],data[k+13],data[k+14],data[k+15]));entry.hidden.append({"index":i,"pose":pose})
	if entry.poses.is_empty():entries[node.get_instance_id()]=entry;return
	entry.slot=asset_for(item.kind.index,item.kind.stand)
	entries[node.get_instance_id()]=entry
	if publish_now:publish({entry.slot:true})
	world.scenery.actor_revision.begin()
	for hidden in entry.hidden:node.multimesh.set_instance_transform(hidden.index,Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO),hidden.pose.origin))
	world.scenery.actor_revision.end()
func recontact_cached(changed):
	# Original CPU uploads already contain the new heights. Rebuild affected
	# cached batches together, including hidden resident cells, before drawing.
	var dirty={};var rebuild=[]
	for id in entries.keys():
		var entry=entries[id];var node=entry.node.get_ref()
		if node==null or not node.is_inside_tree() or node.is_queued_for_deletion():
			dirty[entry.slot]=true;entries.erase(id)
		elif changed.has(id):
			dirty[entry.slot]=true;rebuild.append({"node":weakref(node),"kind":entry.kind});entries.erase(id)
	for item in rebuild:
		build(item,false,true)
		var node=item.node.get_ref()
		if node!=null and entries.has(node.get_instance_id()):dirty[entries[node.get_instance_id()].slot]=true
	publication=plugin.publications;pending.clear();next_scan=0
	if not dirty.is_empty():publish(dirty)
func tick():
	var start=Time.get_ticks_usec()
	for material in materials:
		material.set_shader_parameter("camera_distance",world.distance);material.set_shader_parameter("foliage_time",world.water_time)
	for asset in assets.values():
		var stand=asset.get_meta("stand",false)
		var domain=world.distance>8. and world.distance<190. if stand else world.distance<37.
		var enabled=domain and world.political_map.blend<.45 and world.vegetation_root.is_visible_in_tree()
		if asset.enabled!=enabled:asset.enabled=enabled
	if publication!=plugin.publications or Time.get_ticks_msec()>=next_scan:
		next_scan=Time.get_ticks_msec()+500;scan()
	if not pending.is_empty():build(pending.pop_front())
	last_work_ms=(Time.get_ticks_usec()-start)/1000.;max_work_ms=maxf(max_work_ms,last_work_ms)
func snapshot():return {"renderer":"Terrain3DInstancer","activeOriginalAnchors":active_count,"nativeAssets":assets.size(),"sourceBatches":entries.size(),"pendingBatches":pending.size(),"updates":updates,"lastWorkMs":last_work_ms,"maxWorkMs":max_work_ms,"errors":errors,"scope":"Sicily original scatter only; full geometry and reduced triangle LODs near, directional atlas LODs far"}
func shutdown():
	for entry in entries.values():restore_entry(entry)
	if is_instance_valid(plugin.coarse) and plugin.coarse.instancer!=null:
		for slot in assets:plugin.coarse.instancer.clear_by_mesh(slot)
	entries.clear();assets.clear();slots.clear();pending.clear();materials.clear();world=null;plugin=null
