extends SceneTree
func _initialize():
	for type in ["Terrain3DRegion","Terrain3DData"]:
		for method in ClassDB.class_get_method_list(type,true):
			if "map" in method.name or "region" in method.name:print(type," ",JSON.stringify(method))
	quit()
