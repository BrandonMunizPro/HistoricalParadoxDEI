extends SceneTree
class BookmarkProbe:
	extends "res://native_levant_map.gd"
	func _ready():pass
	func update_camera():pass
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/native-levant-cyprus/bookmark-preflight.json";assert(not FileAccess.file_exists(out));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	var view=BookmarkProbe.new();root.add_child(view);view.frame=preload("res://terrain_coordinate_frame.gd").new(35.,34.5)
	for id in ["byblos-berytus-v1","kourion-cyprus-v1"]:
		var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/"+id+"/manifest.json"));view.patches.append(m)
		var t=Terrain3D.new();t.vertex_spacing=8.;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=m.nativeDirectory;root.add_child(t);view.patch_nodes.append(t)
	view.parent_terrain=view.patch_nodes[0];view.terrain=view.parent_terrain;view.native_ready=true
	var result={"passed":true,"bookmarks":[],"scope":"Headless actual runtime rocky/sandy bookmark methods against both saved native coasts; not a GPU quality or campaign publication claim."}
	for cyprus in [false,true]:
		for sandy in [false,true]:
			if sandy:view.inspect_beach(cyprus)
			else:view.inspect_rock(cyprus)
			var t=view.native_terrain_at(view.focus);var sand=t.data.get_control_base_id(view.focus)==1 and not t.data.get_control_auto(view.focus) and t.data.get_control_blend(view.focus)<.5
			var valid=t==view.patch_nodes[1 if cyprus else 0] and view.review_title.contains("sandy" if sandy else "rocky") and ((sand and view.focus.y>.05 and view.focus.y<12.) if sandy else (not sand and view.focus.y>=16. and view.focus.y<=120.))
			result.passed=result.passed and valid;result.bookmarks.append({"cyprus":cyprus,"sandy":sandy,"valid":valid,"geo":view.frame.local_to_geo(view.focus),"heightMetres":view.focus.y,"yaw":view.yaw,"title":view.review_title})
	FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("LEVANT_CYPRUS_BOOKMARK_PREFLIGHT ",JSON.stringify(result));view.native_ready=false
	for t in view.patch_nodes:t.free()
	view.free();quit(0 if result.passed else 1)
