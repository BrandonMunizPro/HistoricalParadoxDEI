extends SceneTree
## Preserve the original POC's actual regional mesh vertex heights for the join.
const OUT="res://data/terrain3d/poc-italy/ostia-frontier-v1/"
func _initialize():
	if FileAccess.file_exists(OUT+"manifest.json"):push_error("Retain immutable frontier source");quit(1);return
	var world_path="res://data/world.json";var world=JSON.parse_string(FileAccess.get_file_as_string(world_path));var descriptor={}
	for entry in world.tiles:
		if entry.id=="N41E12":descriptor=entry
	assert(not descriptor.is_empty() and descriptor.width==129 and descriptor.height==129 and descriptor.grid==128)
	var height_path="res://"+descriptor.heights;var values=FileAccess.get_file_as_bytes(height_path).to_float32_array();assert(values.size()==129*129)
	# world.gd::mesh_vertex_height clamps each original vertex before the
	# triangle interpolation. Keep the existing 1.5x presentation in metres.
	for i in values.size():values[i]=maxf(1.,float(values[i])*1.5)
	var image=Image.create_from_data(129,129,false,Image.FORMAT_RF,values.to_byte_array())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT));var texture_path=OUT+"heights.res"
	assert(ResourceSaver.save(ImageTexture.create_from_image(image),texture_path,ResourceSaver.FLAG_COMPRESS)==OK)
	assert(load(texture_path).get_image().get_data()==image.get_data())
	var sources={}
	for path in [world_path,height_path,"res://world.gd","res://terrain_coordinate_frame.gd","res://data/regional/land.png","res://tools/poc-italy-build-frontier.gd",texture_path]:sources[path]=FileAccess.get_sha256(path)
	var manifest={"schemaVersion":1,"id":"ostia-original-poc-frontier-v1","status":"cold_verified_original_poc_frontier_source","sourceTile":descriptor,"heightTexture":texture_path,"sourceLand":"res://data/regional/land.png","sourceLandBounds":[6.,35.,20.,49.],"sourceLandSamplesPerDegree":512,"bandMetres":512.,"heightBytes":image.get_data().size(),"coldBytesEqual":true,"sources":sources,"scope":"Original POC N41E12 regional mesh vertex heights, existing 1.5x presentation/clamp and original land mask, for a narrow join inside the Ostia ownership edge. Triangle interpolation must match world.gd. Interior coastal field unchanged. Not rendered seam acceptance or Italy completion."}
	FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(manifest,"  ",true,true))
	print("POC_ITALY_FRONTIER_BUILT vertices=",values.size()," bytes=",image.get_data().size()," cold_bytes_equal=true");quit()
