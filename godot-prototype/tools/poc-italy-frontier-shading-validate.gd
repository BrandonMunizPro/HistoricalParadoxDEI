extends "res://tools/campaign-native-owner-validate.gd"
func _initialize():call_deferred("run")
func run():
	out="res://evidence/terrain3d/poc-italy-frontier-shading/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var path="res://data/terrain3d/poc-italy/ostia-frontier-shading-v1/manifest.json";var m=JSON.parse_string(FileAccess.get_file_as_string(path));var image=load(m.normalTexture).get_image();var source=FileAccess.get_file_as_bytes("res://data/regional/N41E12.normal").to_vector3_array()
	var world=preload("res://world.gd").new();var mesh=world.mesh_from_file("data/tiles/N41E12-128.bin","res://data/regional/N41E12.parent");var actual=mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL];var largest=0.
	check(actual.size()==source.size(),"Source normal field covers the original actual mesh")
	for i in source.size():
		var color=image.get_pixel(i%129,i/129);var n=Vector3(color.r,color.g,color.b)
		check(n==source[i],"Immutable shading field preserves original normal bytes")
		largest=maxf(largest,n.distance_to(actual[i]));check(n.distance_to(actual[i])<.001,"Shading field matches decoded original mesh normal within quantization")
	var hashes={path:FileAccess.get_sha256(path),"res://tools/poc-italy-frontier-shading-validate.gd":FileAccess.get_sha256("res://tools/poc-italy-frontier-shading-validate.gd"),"res://tools/campaign-native-owner-validate.gd":FileAccess.get_sha256("res://tools/campaign-native-owner-validate.gd")}
	for file in m.sources:check(FileAccess.get_sha256(file)==m.sources[file],"Original shading source retained: "+file);hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://data/tiles/N41E12-128.bin","res://data/regional/N41E12.parent","res://data/regional/N41E12.pnormal"]:hashes[file]=FileAccess.get_sha256(file)
	world.free();mesh=null
	finish({"entry":"resource-only-original-frontier-shading-normals","sourceHashes":hashes,"vertices":source.size(),"maximumDecodedMeshNormalDifference":largest,"scope":"Original N41E12 normal texture byte parity and actual original mesh attribute decode comparison, including packed-normal quantization. No new height, geometry or placement normal. Not actual rendered colour continuity, Italy completion or approval."})
