extends "res://native_region_map.gd"
func area_manifest_path():return "res://data/terrain3d/native-regions/macedonia-v1/manifest.json"
func area_origin():return [22.8,41.4]
func city_terrain_manifest_path():return ""
func fine_manifest_paths():return []
func area_title():return "Macedonia and Thasos"
func create_original_details():return preload("res://native_macedonia_details.gd").new()
func initial_view():set_pose(22.049,40.802,12000.,48.,70.,"Edessa - original Macedonia and Thasos terrain")
func make_ui():
	# Internal scene for the continuous campaign; no new launcher or menu route.
	info=Label.new();detail_status=Label.new();settlement_selector=OptionButton.new()
	for node in [info,detail_status,settlement_selector]:add_child(node);node.hide()
func update_camera():
	if not native_ready:return
	parent_terrain.ocean_enabled=true
	var direction=Vector3(0,sin(deg_to_rad(pitch)),cos(deg_to_rad(pitch))).rotated(Vector3.UP,deg_to_rad(yaw))
	camera.position=focus+direction*distance;camera.look_at(focus);camera.near=maxf(.5,distance*.0005);camera.far=maxf(20000.,distance*4.)
