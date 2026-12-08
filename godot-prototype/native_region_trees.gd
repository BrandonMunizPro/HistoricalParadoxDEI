extends RefCounted
## Bounded native Terrain3D instances replacing the same original near-tree anchors.
## Native instancer has no original INSTANCE_CUSTOM fade/shear protocol.
const LIMIT=256
const RADIUS=1600.
var world
var slots={}
var assets={}
var hidden=[]
var terrains=[]
var last_focus=Vector3(INF,INF,INF)
var last_roots=[]
var last_domain=""
var active_count=0
var last_error=""
var shader
func _init(source):
	world=source
	var code=FileAccess.get_file_as_string("res://vegetation_quality.gdshader")
	code=code.replace("VERTEX*=mix(1.,proxy,INSTANCE_CUSTOM.x);","")
	code=code.replace("VERTEX*=mix(1.,1.-smoothstep(local_transition_km.x,local_transition_km.y,camera_distance),INSTANCE_CUSTOM.y);","")
	code=code.replace("VERTEX.y+=VERTEX.x*INSTANCE_CUSTOM.z+VERTEX.z*INSTANCE_CUSTOM.w;","")
	code=code.replace("anchor.x*17.+anchor.y*13.","anchor.x*.017+anchor.y*.013")
	code=code.replace(".00006+(woody?0.:.00009)",".06+(woody?0.:.09)").replace("VERTEX.y*2500.","VERTEX.y*2.5")
	code=code.replace("smoothstep(.002,.020,height)","smoothstep(2.,20.,height)")
	shader=Shader.new();shader.code=code
func bake(source,pose,scale_value):
	var mesh=ArrayMesh.new()
	for surface in source.get_surface_count():
		var arrays=source.surface_get_arrays(surface);var points=arrays[Mesh.ARRAY_VERTEX];var normals=arrays[Mesh.ARRAY_NORMAL]
		for i in points.size():points[i]=(pose*points[i])*scale_value
		for i in normals.size():normals[i]=(pose.basis.inverse().transposed()*normals[i]).normalized()
		arrays[Mesh.ARRAY_VERTEX]=points;arrays[Mesh.ARRAY_NORMAL]=normals
		# Close assets retain full source triangles; native visibility bounds the cost.
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var material=source.surface_get_material(surface)
		if material is ShaderMaterial:
			material=material.duplicate(false);material.shader=shader
		mesh.surface_set_material(surface,material)
	return mesh
func asset_for(index):
	if assets.has(index):return assets[index]
	var model=Node3D.new()
	if index>=20 and index<28:
		var document=GLTFDocument.new();var state=GLTFState.new()
		if document.append_from_file("res://assets/regional-vegetation/"+("olive" if index<24 else "scots-pine")+".glb",state)!=OK:last_error="Original regional tree cannot load";model.free();return null
		var imported=document.generate_scene(state);world.get_tree().root.add_child(imported)
		var box=AABB();var first=true
		for child in imported.find_children("*","MeshInstance3D",true,false):
			var b=child.global_transform*child.mesh.get_aabb();box=b if first else box.merge(b);first=false
		var factor=(14. if index<24 else 30.)/box.size.y
		for child in imported.find_children("*","MeshInstance3D",true,false):
			var pose=child.global_transform;pose.origin.y-=box.position.y
			var node=MeshInstance3D.new();node.mesh=bake(child.mesh,pose,factor);model.add_child(node);node.owner=model
		imported.free()
	elif index<20 or index in range(28,32):
		var source=world.scenery.quality.detail_mesh_for(index if index<20 else 4+index%4)
		var node=MeshInstance3D.new();node.mesh=bake(source,Transform3D.IDENTITY,1000.);model.add_child(node);node.owner=model
		if index>=28:
			# Match the original artistic umbrella-pine family in metre space.
			for surface in node.mesh.get_surface_count():
				var arrays=node.mesh.surface_get_arrays(surface);var points=arrays[Mesh.ARRAY_VERTEX]
				for i in points.size():
					var p=points[i];var crown=smoothstep(7.,14.,p.y);p.x*=lerpf(.48,1.35,crown);p.z*=lerpf(.48,1.35,crown)
					p.y=17.+(p.y-16.)*.32 if surface==1 else lerpf(p.y*1.5,16.5+(p.y-11.)*.30,crown);points[i]=p
				arrays[Mesh.ARRAY_VERTEX]=points
				var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays);mesh.surface_set_material(0,node.mesh.surface_get_material(surface))
				var part=MeshInstance3D.new();part.mesh=mesh;model.add_child(part);part.owner=model
			node.free()
	else:model.free();return null # Existing palm proxies remain until a bound native palm is supplied.
	# The instancer reads one LOD mesh: combine all trunks/crowns as surfaces.
	var combined=ArrayMesh.new()
	for child in model.get_children():
		for surface in child.mesh.get_surface_count():
			combined.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,child.mesh.surface_get_arrays(surface))
			combined.surface_set_material(combined.get_surface_count()-1,child.mesh.surface_get_material(surface))
	for child in model.get_children():child.free()
	var lod=MeshInstance3D.new();lod.name="Tree_LOD0";lod.mesh=combined;model.add_child(lod);lod.owner=model
	var packed=PackedScene.new();packed.pack(model);model.free()
	var asset=Terrain3DMeshAsset.new();asset.name="Original regional tree "+str(index);asset.scene_file=packed;asset.height_offset=0.;asset.last_lod=0;asset.last_shadow_lod=0;asset.lod0_range=5500.
	assets[index]=asset;return asset
func restore():
	for item in hidden:
		var node=item.node.get_ref()
		if is_instance_valid(node):node.multimesh.set_instance_transform(item.index,item.pose)
	hidden.clear()
	for terrain in terrains:
		if is_instance_valid(terrain):
			for slot in slots.values():
				if slot<terrain.assets.get_mesh_count():terrain.instancer.clear_by_mesh(slot)
	active_count=0
func tick():
	var view=world.native_view();var roots=world.scenery.local_roots.values();var signature=[]
	for asset in assets.values():
		var mesh=asset.get_mesh(0)
		for surface in mesh.get_surface_count():
			var material=mesh.surface_get_material(surface)
			if material is ShaderMaterial:material.set_shader_parameter("foliage_time",world.water_time)
	for root in roots:
		if root.get_meta("ready",false):signature.append(root.get_instance_id())
	var domain=str(view.distance<=4500.)+"/"+str(view.fine_active)+"/"+str(view.etna_active)
	if view.focus.distance_to(last_focus)<250. and signature==last_roots and domain==last_domain:return
	last_focus=view.focus;last_roots=signature;last_domain=domain;restore()
	if view.distance>4500.:return
	var candidates=[];var indices={}
	for key in world.scenery.quality.sprite_cache:
		if key.ends_with("-sprite"):indices[world.scenery.quality.sprite_cache[key].get_instance_id()]=int(key.trim_suffix("-sprite"))
	for root in roots:
		if not root.get_meta("ready",false):continue
		for node in root.get_children():
			if not node is MultiMeshInstance3D or not node.has_meta("native_sicily_adapted"):continue
			var index=indices.get(node.multimesh.mesh.get_instance_id(),-1)
			# Adapted source mesh is cloned; recover its original cached identity.
			if index<0:
				for source_id in world.adapted_meshes:
					if world.adapted_meshes[source_id]==node.multimesh.mesh:index=indices.get(source_id,-1);break
			if index<0 or index>=32:continue
			for i in node.multimesh.instance_count:
				var pose=node.multimesh.get_instance_transform(i);var point=node.global_transform*pose.origin
				var d=Vector2(point.x-view.focus.x,point.z-view.focus.z).length_squared()
				if d<RADIUS*RADIUS:candidates.append({"node":node,"index":i,"pose":pose,"point":point,"distance":d,"species":index})
	candidates.sort_custom(func(a,b):return a.distance<b.distance)
	var batches={}
	for item in candidates.slice(0,LIMIT):
		var asset=asset_for(item.species)
		if asset==null:continue
		if not slots.has(item.species):
			if slots.size()>=20:continue
			slots[item.species]=slots.size()
		var terrain=view.native_terrain_at(item.point)
		if not terrains.has(terrain):terrains.append(terrain)
		var slot=slots[item.species]
		# Native slots are contiguous per terrain; a newly entered patch can first
		# encounter species 11 even though species 0..10 were seen elsewhere.
		for species in slots:
			var native_slot=slots[species]
			if native_slot>=terrain.assets.get_mesh_count() or terrain.assets.get_mesh_asset(native_slot)!=assets[species]:terrain.assets.set_mesh_asset(native_slot,assets[species])
		terrain.instancer.mode=1
		var geo=view.frame.local_to_geo(item.point);var sample=world.terrain_surface_authority.sample_surface(geo.lon,geo.lat)
		if sample.status!="ready" or sample.land_or_water!="land":continue
		var point=item.point;point.y=sample.elevation_metres
		var pose=Transform3D((item.node.global_basis*item.pose.basis).scaled(Vector3.ONE*.001),point)
		if not batches.has(terrain):batches[terrain]={}
		if not batches[terrain].has(slot):batches[terrain][slot]=[]
		batches[terrain][slot].append(pose)
		hidden.append({"node":weakref(item.node),"index":item.index,"pose":item.pose})
		item.node.multimesh.set_instance_transform(item.index,Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO),item.pose.origin));active_count+=1
	for terrain in batches:
		for slot in batches[terrain]:
			var poses:Array[Transform3D]=[];poses.assign(batches[terrain][slot]);terrain.instancer.add_transforms(slot,poses)
func shutdown():restore();assets.clear();slots.clear();terrains.clear();world=null
