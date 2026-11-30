extends SceneTree
func _initialize():call_deferred("run")
func run():
	var terrain=Terrain3D.new();terrain.collision_mode=0;root.add_child(terrain)
	print("TERRAIN3D_VERSION ",terrain.version)
	for resource in [terrain.material,terrain.assets]:
		var names=[]
		for method in resource.get_method_list():
			if "shader" in method.name or "texture" in method.name:names.append(method.name)
		print(resource.get_class()," METHODS ",names)
	terrain.material.auto_shader_enabled=true
	var uniforms=[]
	for property in terrain.material.get_property_list():
		if "auto" in property.name or "macro" in property.name:uniforms.append(property.name)
	print("MATERIAL_PROPERTIES ",uniforms)
	terrain.free();quit()
