extends "res://native_region_map.gd"
func _init():area_rect=Rect2(-307200,-204800,614400,409600)
func area_manifest_path():return "res://data/terrain3d/native-regions/pontus-v1/manifest.json"
func area_origin():return [34.,41.2]
func city_terrain_manifest_path():return ""
func fine_manifest_paths():return []
func area_title():return "Northern Anatolia and Black Sea"
func create_original_details():return preload("res://native_pontus_details.gd").new()
func initial_view():set_pose(31.42,41.29,12000.,48.,70.,"Heraclea Pontica - original Northern Anatolia and Black Sea terrain")
func make_ui():
	# Internal scene for the continuous campaign; no new launcher or menu route.
	info=Label.new();detail_status=Label.new();settlement_selector=OptionButton.new()
	for node in [info,detail_status,settlement_selector]:add_child(node);node.hide()
func update_camera():
	if not native_ready:return
	parent_terrain.ocean_enabled=true
	var direction=Vector3(0,sin(deg_to_rad(pitch)),cos(deg_to_rad(pitch))).rotated(Vector3.UP,deg_to_rad(yaw))
	camera.position=focus+direction*distance;camera.look_at(focus);camera.near=maxf(.5,distance*.0005);camera.far=maxf(20000.,distance*4.)
