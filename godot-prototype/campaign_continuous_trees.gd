extends "res://native_region_trees.gd"
## Keep original placements/proxies; reserve full source meshes for large crowns.
const MODEL_BUDGET=96
const ENTER_PIXELS=20.
const KEEP_PIXELS=16.
var heights={}
var last_tick_ms=0.
const PREPARED_ROOT="res://assets/terrain3d/campaign-trees-v1/"
var prepared_manifest={}
var prepared_checked=false
var prepared_loads=0
var prepared_fallbacks=0
var pending_models=false
var failed_models={}
var max_models_built_in_tick=0
static var preparation_requested=false
static var prepared_geometry={}
static var pending_preparations={}
static func request_prepared():
	if preparation_requested:return
	preparation_requested=true
	for file in ["20.res","24.res"]:
		var path=PREPARED_ROOT+file
		if FileAccess.file_exists(path) and ResourceLoader.load_threaded_request(path,"ArrayMesh")==OK:pending_preparations[path]=true
static func collect_prepared():
	# Claim every completed request, including pine when only olive was visible.
	# An unclaimed threaded result survives until engine exit and leaks its RID.
	for path in pending_preparations.keys():
		var status=ResourceLoader.load_threaded_get_status(path)
		if status==ResourceLoader.THREAD_LOAD_LOADED:
			prepared_geometry[path]=ResourceLoader.load_threaded_get(path);pending_preparations.erase(path)
		elif status!=ResourceLoader.THREAD_LOAD_IN_PROGRESS:pending_preparations.erase(path)
	return pending_preparations.size()
func asset_for(index):
	if assets.has(index):return assets[index]
	if "--tree-bake-source" in OS.get_cmdline_user_args():return super.asset_for(index)
	if not prepared_checked:
		prepared_checked=true
		var path=PREPARED_ROOT+"manifest.json"
		if FileAccess.file_exists(path):
			var candidate=JSON.parse_string(FileAccess.get_file_as_string(path))
			if candidate is Dictionary and candidate.get("revision","")=="campaign-tree-geometry-1":
				var valid=true
				for source in candidate.sources:
					if FileAccess.get_sha256(source)!=candidate.sources[source]:valid=false;break
				if valid:prepared_manifest=candidate
	var record=prepared_manifest.get("meshes",{}).get(str(index),{})
	if not record.is_empty() and FileAccess.get_sha256(PREPARED_ROOT+record.file)==record.sha256:
		var path=PREPARED_ROOT+record.file
		var source
		collect_prepared()
		if prepared_geometry.has(path):source=prepared_geometry[path]
		else:source=load(path)
		prepared_geometry[path]=source
		# Geometry and texture data are immutable. Own the mesh/material containers
		# without copying large texture images for each camera/region tree owner.
		var mesh=source.duplicate(false)
		for surface in mesh.get_surface_count():
			var material=mesh.surface_get_material(surface).duplicate(false)
			if material is ShaderMaterial:material.shader=shader
			mesh.surface_set_material(surface,material)
		var model=Node3D.new();var lod=MeshInstance3D.new();lod.name="Tree_LOD0";lod.mesh=mesh;model.add_child(lod);lod.owner=model
		var packed=PackedScene.new();packed.pack(model);model.free()
		var asset=Terrain3DMeshAsset.new();asset.name="Original regional tree "+str(index);asset.scene_file=packed;asset.height_offset=0.;asset.last_lod=0;asset.last_shadow_lod=0;asset.lod0_range=5500.
		assets[index]=asset;prepared_loads+=1;return asset
	prepared_fallbacks+=1
	return super.asset_for(index)
func bake(source,pose,scale_value):
	var mesh=ArrayMesh.new()
	# The source implementation inverted/transposed this same basis for every
	# vertex normal. Its value is constant across the entire imported tree.
	var normal_basis=pose.basis.inverse().transposed()
	for surface in source.get_surface_count():
		var arrays=source.surface_get_arrays(surface);var points=arrays[Mesh.ARRAY_VERTEX];var normals=arrays[Mesh.ARRAY_NORMAL]
		for i in points.size():points[i]=(pose*points[i])*scale_value
		for i in normals.size():normals[i]=(normal_basis*normals[i]).normalized()
		arrays[Mesh.ARRAY_VERTEX]=points;arrays[Mesh.ARRAY_NORMAL]=normals
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var material=source.surface_get_material(surface)
		if material is ShaderMaterial:material=material.duplicate(false);material.shader=shader
		mesh.surface_set_material(surface,material)
	return mesh
func tree_height(species):
	if heights.has(species):return heights[species]
	var height=14.
	if species<20:height=world.scenery.quality.detail_mesh_for(species).get_aabb().size.y*1000.
	elif species>=24 and species<28:height=30.
	elif species>=28:height=18.
	heights[species]=height;return height
func tick():
	var began=Time.get_ticks_usec();update_trees();last_tick_ms=(Time.get_ticks_usec()-began)/1000.
func update_trees():
	var view=world.native_view();var roots=world.scenery.local_roots.values();var signature=[]
	for asset in assets.values():
		var mesh=asset.get_mesh(0)
		for surface in mesh.get_surface_count():
			var material=mesh.surface_get_material(surface)
			if material is ShaderMaterial:material.set_shader_parameter("foliage_time",world.water_time)
	for root in roots:
		if root.get_meta("ready",false):signature.append(str(root.get_instance_id())+"/"+str(root.get_meta("campaign_adaptation_revision",0)))
	signature.sort()
	var domain=str(floori(view.distance/200.))+"/"+str(view.fine_active)+"/"+str(view.etna_active)+"/"+str(view.camera.get_viewport().get_visible_rect().size.y)
	if not pending_models and view.focus.distance_to(last_focus)<400. and signature==last_roots and domain==last_domain:return
	last_focus=view.focus;last_roots=signature;last_domain=domain
	var previous={}
	for item in hidden:
		var node=item.node.get_ref()
		if is_instance_valid(node):previous[str(node.get_instance_id())+"/"+str(item.index)]=true
	restore()
	pending_models=false
	if view.distance>4500.:return
	var indices={};var candidates=[]
	for key in world.scenery.quality.sprite_cache:
		if key.ends_with("-sprite"):indices[world.scenery.quality.sprite_cache[key].get_instance_id()]=int(key.trim_suffix("-sprite"))
	var pixel_scale=view.camera.get_viewport().get_visible_rect().size.y/(2.*tan(deg_to_rad(view.camera.fov)*.5))
	for root in roots:
		if not root.visible or not root.get_meta("ready",false):continue
		for node in root.get_children():
			if not node is MultiMeshInstance3D or not node.visible or node.get_meta("campaign_adapting",false) or not node.has_meta("native_sicily_adapted"):continue
			var species=indices.get(node.multimesh.mesh.get_instance_id(),-1)
			if species<0:
				for source_id in world.adapted_meshes:
					if world.adapted_meshes[source_id]==node.multimesh.mesh:species=indices.get(source_id,-1);break
			if species<0 or species>=32:continue
			var height=tree_height(species)
			for i in node.multimesh.instance_count:
				var pose=node.multimesh.get_instance_transform(i);var point=node.global_transform*pose.origin
				if Vector2(point.x-view.focus.x,point.z-view.focus.z).length_squared()>=RADIUS*RADIUS:continue
				var distance_to_camera=point.distance_to(view.camera.global_position)
				var pixels=height*(node.global_basis*pose.basis).y.length()*.001*pixel_scale/maxf(1.,distance_to_camera)
				var key=str(node.get_instance_id())+"/"+str(i)
				if pixels<(KEEP_PIXELS if previous.has(key) else ENTER_PIXELS):continue
				candidates.append({"node":node,"index":i,"pose":pose,"point":point,"distance":distance_to_camera,"species":species})
	candidates.sort_custom(func(a,b):return a.distance<b.distance)
	var selected=candidates.slice(0,MODEL_BUDGET);var built=0
	# Keep original proxies until each model is ready. Never build several new
	# full source models in one update when a new cell or zoom exposes species.
	for item in selected:
		if assets.has(item.species) or failed_models.has(item.species):continue
		if built>=1:pending_models=true;continue
		built+=1
		if asset_for(item.species)==null:failed_models[item.species]=true
	max_models_built_in_tick=maxi(max_models_built_in_tick,built)
	var batches={}
	for item in selected:
		var asset=assets.get(item.species)
		if asset==null:continue
		if not slots.has(item.species):
			if slots.size()>=20:continue
			slots[item.species]=slots.size()
		var terrain=view.native_terrain_at(item.point)
		if not terrains.has(terrain):terrains.append(terrain)
		var slot=slots[item.species]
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
