extends RefCounted
## Uniform unit conversion only. Materials must already be unit-independent.
var last_error=""
func bake(source:ArrayMesh,metres_per_unit:float,allowed_shaders:Array):
	last_error=""
	if source==null or source.get_surface_count()==0 or source.get_blend_shape_count()!=0 or not is_finite(metres_per_unit) or metres_per_unit<=0.:
		last_error="Unsupported source mesh/unit conversion";return null
	var result=ArrayMesh.new()
	for index in source.get_surface_count():
		if source.surface_get_primitive_type(index)!=Mesh.PRIMITIVE_TRIANGLES:last_error="Only triangle meshes are supported";return null
		var material=source.surface_get_material(index)
		if material is ShaderMaterial and (material.shader==null or not material.shader.resource_path in allowed_shaders):
			last_error="Shader needs an explicit metre-space review";return null
		if material is StandardMaterial3D and not material.resource_path in allowed_shaders:last_error="Material needs an explicit metre-space review";return null
		if material!=null and not (material is ShaderMaterial or material is StandardMaterial3D):last_error="Unsupported source material";return null
		var arrays=source.surface_get_arrays(index).duplicate(true);var vertices=arrays[Mesh.ARRAY_VERTEX]
		if not vertices is PackedVector3Array:last_error="Source vertices unavailable";return null
		for vertex in vertices.size():
			vertices[vertex]*=metres_per_unit
			if not vertices[vertex].is_finite():last_error="Unit conversion overflow";return null
		arrays[Mesh.ARRAY_VERTEX]=vertices
		# Positive uniform scale preserves normals, tangents, UVs and winding.
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		result.surface_set_material(index,material)
	return result
func packed_asset(mesh:ArrayMesh,name:String):
	if mesh==null:return null
	var root=Node3D.new();root.name=name
	var instance=MeshInstance3D.new();instance.name=name+"LOD0";instance.mesh=mesh;root.add_child(instance);instance.owner=root
	var scene=PackedScene.new();var status=scene.pack(root);root.free()
	if status!=OK:last_error="Cannot pack unit-converted asset";return null
	return scene
