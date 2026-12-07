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
	var scene_path="res://sicily_native.tscn" if sicily else "res://terrain3d_world.tscn"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--window-evidence="):output=arg.trim_prefix("--window-evidence=")
	# Exercise the real campaign UI window methods with only their processing
	# owner supplied; this does not certify full gameplay inside the new map.
	var world=Node3D.new();root.add_child(world);world.set_process(true)
	var ui=preload("res://ui/campaign_ui.gd").new();root.add_child(ui)
	ui.world=world;ui.root=Control.new();ui.add_child(ui.root)
	var before_disabled=root.disable_3d
	for i in 2:
		ui.show_terrain3d_map(scene_path)
		var window=ui.terrain_map_window
		check(is_instance_valid(window) and window.title==("Sicily · native Terrain3D ground and ocean" if sicily else "Terrain3D · Campaign world areas"),"Native map opens with its own title")
		check(not world.is_processing() and root.disable_3d,"Campaign processing/rendering pauses")
		var view=window.get_child(0)
		if sicily:
			check(view.native_ready and view.terrain.data.get_regions_active().size()==4 and view.terrain.ocean_enabled,"Actual Sicily native terrain and ocean load inside the campaign window")
		else:
			while view.busy or view.current_area.is_empty():await process_frame
			check(view.current_area.id=="world" and view.terrain.data.get_regions_active().size()==20,"Whole native map loads inside the campaign window")
		if inspect_roma:
			await view.inspect_roma();check(is_instance_valid(view.roma_detail.actors) and view.roma_detail.grounded_instances==121,"Roma city loads inside the actual campaign map window")
		ui.show_terrain3d_map(scene_path)
		check(ui.terrain_map_window==window,"Repeated open keeps the existing window")
		view.return_requested.emit();await process_frame
		check(ui.terrain_map_window==null,"Return releases the map window")
		check(world.is_processing() and root.disable_3d==before_disabled,"Return restores exact prior campaign processing/rendering")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Actual campaign UI map-window methods, two open/load/reopen/return cycles with a minimal processing owner; not a full campaign or gameplay parity test"}
	FileAccess.open(output,FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("WORLD_WINDOW_VALIDATION ",JSON.stringify(report));ui.free();world.free();quit(0 if failures.is_empty() else 1)
