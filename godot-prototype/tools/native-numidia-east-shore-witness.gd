extends SceneTree
func _initialize():call_deferred("run")
func run():
	var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/hippo-regius-coast-v1/manifest.json"));var frame=preload("res://terrain_coordinate_frame.gd").new(7.6,35.7);var authoring=preload("res://tools/native-numidia-east-shore-controls.gd").new();var result=authoring.expected(m,frame,2909,1930,4.59747552871704)
	assert(result.authored and absf(result.blend-10./255.)<.000001);var out="res://evidence/terrain3d/native-numidia-east/shore-control-witness-v1.json";assert(not FileAccess.file_exists(out));FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NUMIDIA_EAST_ORIGINAL_SHORE_WITNESS ",JSON.stringify(result));authoring.release();quit()
