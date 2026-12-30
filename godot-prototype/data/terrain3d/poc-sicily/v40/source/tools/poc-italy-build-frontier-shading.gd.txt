extends SceneTree
const OUT="res://data/terrain3d/poc-italy/ostia-frontier-shading-v1/"
func _initialize():
	if FileAccess.file_exists(OUT+"manifest.json"):push_error("Retain immutable frontier shading source");quit(1);return
	var path="res://data/regional/N41E12.normal";var values=FileAccess.get_file_as_bytes(path).to_vector3_array();assert(values.size()==129*129)
	var image=Image.create(129,129,false,Image.FORMAT_RGBAF)
	for y in 129:
		for x in 129:
			var n=values[y*129+x];assert(n.is_finite() and n.length()>.1);image.set_pixel(x,y,Color(n.x,n.y,n.z,1.))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT));var target=OUT+"normals.res";assert(ResourceSaver.save(ImageTexture.create_from_image(image),target,ResourceSaver.FLAG_COMPRESS)==OK)
	assert(load(target).get_image().get_data()==image.get_data())
	var sources={}
	for file in [path,"res://world.gd","res://italy_sicily_surface.gdshaderinc","res://tools/poc-italy-build-frontier-shading.gd",target]:sources[file]=FileAccess.get_sha256(file)
	var manifest={"schemaVersion":1,"id":"ostia-frontier-original-shading-v1","status":"cold_verified_original_normal_field","normalTexture":target,"vertexCount":values.size(),"imageSize":[129,129],"coldBytesEqual":true,"sources":sources,"scope":"Exact original N41E12 per-vertex shading normals, for matching the original campaign PBR response at the narrow native frontier. Does not change height, placement normals or source assets. Close material matching requires actual rendered proof."}
	FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(manifest,"  ",true,true));print("POC_FRONTIER_SHADING_BUILT vertices=",values.size()," cold_bytes_equal=true");quit()
