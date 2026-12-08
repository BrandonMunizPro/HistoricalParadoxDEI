extends "res://terrain_world_roma_detail.gd"
var material_cache={}
func native_km(view,legacy):
	var p=view.frame.legacy_to_local(legacy);return view.native_terrain_at(p).data.get_surface_height(p)*.001
func material_for(source,frame):
	if source==null:return null
	if material_cache.has(source.get_instance_id()):return material_cache[source.get_instance_id()]
	var material=source.duplicate(false)
	if material is ShaderMaterial:
		var shader=Shader.new();var code=source.shader.code
		# Frozen city shaders were reviewed in the former 100 m render frame.
		code=code.replace("MODEL_MATRIX[3].xz*.1+native_frame_origin_km","MODEL_MATRIX[3].xz*.001+native_frame_origin_km")
		code=code.replace("(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz*.1+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y)","(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz*.001+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y)")
		code=code.replace("world_center.x*.1+native_frame_origin_km.x","world_center.x*.001+native_frame_origin_km.x").replace("world_center.z*.1+native_frame_origin_km.y","world_center.z*.001+native_frame_origin_km.y")
		code=code.replace("native_frame_origin_km.y)*13.)*.0012","native_frame_origin_km.y)*13.)*.12")
		shader.code=code;material.shader=shader;material.set_shader_parameter("native_frame_origin_km",Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1]))
	if source.next_pass!=null:material.next_pass=material_for(source.next_pass,frame)
	material_cache[source.get_instance_id()]=material;return material
func open_original(world,path):
	manifest=JSON.parse_string(FileAccess.get_file_as_string(path))
	if FileAccess.get_sha256(manifest.actorScene)!=manifest.actorSha256:last_error="Original city snapshot changed";return false
	actors=load(manifest.actorScene).instantiate();actors.name=manifest.key.capitalize()+"OriginalLayout";world.add_child(actors)
	if not ground_actors(world.native_view()):actors.free();return false
	for node in actors.get_children():
		var mesh=node.multimesh.mesh if node is MultiMeshInstance3D else node.mesh
		var copy=mesh.duplicate(false)
		for surface in copy.get_surface_count():copy.surface_set_material(surface,material_for(mesh.surface_get_material(surface),world.native_view().frame))
		if node is MultiMeshInstance3D:node.multimesh.mesh=copy
		else:node.mesh=copy
		if node.material_override!=null:node.material_override=material_for(node.material_override,world.native_view().frame)
		node.visibility_range_end=50000.;node.visibility_range_end_margin=1000.
	return true
