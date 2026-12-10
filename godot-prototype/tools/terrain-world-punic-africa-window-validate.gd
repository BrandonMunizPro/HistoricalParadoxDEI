extends SceneTree
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var output="res://evidence/terrain3d/world-original-material/window-validation.json"
	var inspect_roma="--inspect-roma" in OS.get_cmdline_user_args()
	var sicily="--sicily-native" in OS.get_cmdline_user_args()
	var italy="--native-italy" in OS.get_cmdline_user_args()
	var south="--native-south" in OS.get_cmdline_user_args()
	var north="--native-north" in OS.get_cmdline_user_args()
	var adriatic="--native-adriatic" in OS.get_cmdline_user_args()
	var greece="--native-greece" in OS.get_cmdline_user_args()
	var aegean="--native-aegean" in OS.get_cmdline_user_args()
	var west_anatolia="--native-west-anatolia" in OS.get_cmdline_user_args()
	var central_anatolia="--native-central-anatolia" in OS.get_cmdline_user_args()
	var east_anatolia="--native-east-anatolia" in OS.get_cmdline_user_args()
	var levant="--native-levant" in OS.get_cmdline_user_args()
	var egypt="--native-egypt" in OS.get_cmdline_user_args()
	var punic_africa="--native-punic-africa" in OS.get_cmdline_user_args()
	var siwa="--native-siwa" in OS.get_cmdline_user_args()
	var cyrenaica="--native-cyrenaica" in OS.get_cmdline_user_args()
	var nubia="--native-nubia" in OS.get_cmdline_user_args()
	var egypt_south="--native-egypt-south" in OS.get_cmdline_user_args()
	var scene_path="res://native_punic_africa.tscn" if punic_africa else "res://native_siwa.tscn" if siwa else "res://native_cyrenaica.tscn" if cyrenaica else "res://native_nubia.tscn" if nubia else "res://native_egypt_south.tscn" if egypt_south else "res://native_egypt.tscn" if egypt else "res://native_levant.tscn" if levant else "res://native_anatolia_east.tscn" if east_anatolia else "res://native_anatolia_central.tscn" if central_anatolia else "res://native_anatolia_west.tscn" if west_anatolia else "res://native_aegean.tscn" if aegean else "res://native_greece.tscn" if greece else "res://native_adriatic.tscn" if adriatic else "res://native_north.tscn" if north else ("res://native_south.tscn" if south else ("res://native_region.tscn" if italy else ("res://sicily_native.tscn" if sicily else "res://terrain3d_world.tscn")))
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--window-evidence="):output=arg.trim_prefix("--window-evidence=")
	if FileAccess.file_exists(output):push_error("Retain completed window evidence; choose a new output");quit(1);return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output.get_base_dir()))
	# Exercise the real campaign UI window methods with only their processing
	# owner supplied; this does not certify full gameplay inside the new map.
	var world=Node3D.new();root.add_child(world);world.set_process(true)
	var ui=preload("res://ui/campaign_ui.gd").new();root.add_child(ui)
	ui.world=world;ui.root=Control.new();ui.add_child(ui.root)
	var before_disabled=root.disable_3d
	for i in 2:
		ui.show_terrain3d_map(scene_path)
		var window=ui.terrain_map_window
		check(is_instance_valid(window) and window.title==("Punic Africa / Carthage - native Terrain3D landscape" if punic_africa else "Eastern Cyrenaica and Siwa - native Terrain3D landscape" if siwa else "Cyrenaica - native Terrain3D landscape" if cyrenaica else "Nubia and Kush - native Terrain3D landscape" if nubia else "Southern Egypt - native Terrain3D landscape" if egypt_south else "Egypt delta and Nile - native Terrain3D landscape" if egypt else "Levant and Cyprus - native Terrain3D landscape" if levant else "Eastern Anatolia - native Terrain3D landscape" if east_anatolia else "Central Anatolia - native Terrain3D landscape" if central_anatolia else "Western Anatolia - native Terrain3D landscape" if west_anatolia else "Aegean - native Terrain3D landscape" if aegean else "Western Greece - native Terrain3D landscape" if greece else "Adriatic - native Terrain3D landscape" if adriatic else "Northern Italy - native Terrain3D landscape" if north else ("Southern Italy - native Terrain3D landscape" if south else ("Italy - native Terrain3D landscape" if italy else ("Sicily · native Terrain3D ground and ocean" if sicily else "Terrain3D · Campaign world areas")))),"Native map opens with its own title")
		check(not world.is_processing() and root.disable_3d,"Campaign processing/rendering pauses")
		var view=window.get_child(0)
		if sicily or italy or south or north or adriatic or greece or aegean or west_anatolia or central_anatolia or east_anatolia or levant or egypt or egypt_south or nubia or cyrenaica or siwa or punic_africa:
			check(view.native_ready and view.terrain.data.get_regions_active().size()==(28 if egypt_south else 20 if levant else 24 if north or adriatic or west_anatolia else (16 if italy or south or greece or aegean or west_anatolia or central_anatolia or east_anatolia or levant or egypt or egypt_south or nubia or cyrenaica or siwa or punic_africa else 4)) and ((not view.parent_terrain.ocean_enabled and not view.patch_nodes[0].ocean_enabled) if egypt_south or nubia or siwa else ((not view.patch_nodes[0].ocean_enabled and not view.parent_terrain.ocean_enabled) if east_anatolia else ((not view.patch_nodes[0].ocean_enabled and view.original_lakes.records.size()==4) if central_anatolia else (view.patch_nodes[0].ocean_enabled if south or north or adriatic or greece or aegean or west_anatolia or levant or egypt or egypt_south or nubia or cyrenaica or siwa or punic_africa else view.terrain.ocean_enabled)))),"Actual native terrain and ocean load inside the campaign window")
			for frame in 6:await process_frame
			check(window.force_native and not window.is_embedded() and not window.transient and not window.popup_window and not window.unresizable,"Sicily has a native resizable OS window with normal minimize/maximize controls")
			check(window.mode==Window.MODE_MAXIMIZED,"Sicily opens maximized")
			window.mode=Window.MODE_MINIMIZED
			for frame in 4:await process_frame
			check(window.mode==Window.MODE_MINIMIZED,"Native Sicily window minimizes")
			window.mode=Window.MODE_MAXIMIZED
			for frame in 4:await process_frame
			var key=InputEventKey.new();key.pressed=true;key.keycode=KEY_F11;window.push_input(key)
			for frame in 6:await process_frame
			check(view.is_fullscreen() and DisplayServer.window_get_mode(window.get_window_id())==DisplayServer.WINDOW_MODE_FULLSCREEN,"F11 enters actual OS fullscreen")
			key=InputEventKey.new();key.pressed=true;key.keycode=KEY_ESCAPE;window.push_input(key)
			for frame in 4:await process_frame
			check(is_instance_valid(ui.terrain_map_window) and window.mode==Window.MODE_MAXIMIZED,"Escape restores maximized mode without closing Sicily")
			view.fullscreen_button.pressed.emit()
			for frame in 4:await process_frame
			check(view.is_fullscreen(),"On-screen fullscreen button works")
			view.fullscreen_button.pressed.emit()
			for frame in 4:await process_frame
			check(window.mode==Window.MODE_MAXIMIZED,"Fullscreen button restores prior window mode")
		else:
			while view.busy or view.current_area.is_empty():await process_frame
			check(view.current_area.id=="world" and view.terrain.data.get_regions_active().size()==20,"Whole native map loads inside the campaign window")
		if inspect_roma:
			await view.inspect_roma();check(is_instance_valid(view.roma_detail.actors) and view.roma_detail.grounded_instances==121,"Roma city loads inside the actual campaign map window")
		ui.show_terrain3d_map(scene_path)
		check(ui.terrain_map_window==window,"Repeated open keeps the existing window")
		if (sicily or italy or south or north or adriatic or greece or aegean or west_anatolia or central_anatolia or east_anatolia or levant or egypt or egypt_south or nubia or cyrenaica or siwa or punic_africa) and i==1:window.close_requested.emit()
		else:view.return_requested.emit()
		for frame in 180:
			await process_frame
			if ui.terrain_map_window==null:break
		check(ui.terrain_map_window==null,"Return releases the map window")
		check(world.is_processing() and root.disable_3d==before_disabled,"Return restores exact prior campaign processing/rendering")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Actual campaign UI map-window methods, two open/load/reopen/return cycles with a minimal processing owner; not a full campaign or gameplay parity test"}
	FileAccess.open(output,FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("WORLD_WINDOW_VALIDATION ",JSON.stringify(report));ui.free();world.free();quit(0 if failures.is_empty() else 1)
