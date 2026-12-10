extends SceneTree
func _initialize():
	print("GODOT_USER_DATA ",OS.get_user_data_dir())
	for property in ProjectSettings.get_property_list():
		if "shader" in property.name and "cache" in property.name:print("GODOT_SHADER_SETTING ",property.name,"=",ProjectSettings.get_setting(property.name))
	quit()
