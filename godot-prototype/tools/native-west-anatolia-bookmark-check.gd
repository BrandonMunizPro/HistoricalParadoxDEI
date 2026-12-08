extends SceneTree
class BookmarkProbe:
	extends "res://native_anatolia_west_map.gd"
	func _ready():pass
	func update_camera():pass
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/native-anatolia-west/bookmark-preflight-v2.json";assert(not FileAccess.file_exists(out));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/ephesus-kusadasi-v1/manifest.json"));var t=Terrain3D.new();t.vertex_spacing=8.;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=m.nativeDirectory;root.add_child(t)
	var view=BookmarkProbe.new();root.add_child(view);view.frame=preload("res://terrain_coordinate_frame.gd").new(28.5,38.5);view.patches=[m];view.patch_nodes=[t];view.parent_terrain=t;view.terrain=t;view.native_ready=true
	var result={"passed":true,"bookmarks":[],"scope":"Headless preflight of the actual runtime shore-selection methods against saved fine native geometry; no viewer quality or campaign publication claim."}
	for sandy in [false,true]:
		if sandy:view.inspect_beach()
		else:view.inspect_rock()
		var geo=view.frame.local_to_geo(view.focus);var sand=t.data.get_control_base_id(view.focus)==1 and not t.data.get_control_auto(view.focus) and t.data.get_control_blend(view.focus)<.5
		var valid=view.review_title.contains("sandy" if sandy else "rocky") and ((sand and view.focus.y>.05 and view.focus.y<12.) if sandy else (not sand and view.focus.y>=16. and view.focus.y<=120.))
		result.passed=result.passed and valid;result.bookmarks.append({"sandy":sandy,"valid":valid,"geo":geo,"heightMetres":view.focus.y,"yaw":view.yaw,"title":view.review_title})
	FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("WEST_ANATOLIA_BOOKMARK_PREFLIGHT ",JSON.stringify(result));view.native_ready=false;view.free();t.free();quit(0 if result.passed else 1)
