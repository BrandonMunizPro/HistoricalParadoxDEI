extends SceneTree
const OUT="res://data/terrain3d/poc-italy/ostia-detail-v1/"
const SOURCE="res://data/terrain3d/native-regions/ostia-native-coast-v2/manifest.json"
const BASE="res://data/terrain3d/poc-italy/ostia-shared-v2/manifest.json"
func _initialize():call_deferred("run")
func run():
	if FileAccess.file_exists(OUT+"manifest.json"):push_error("Retain immutable detail field");quit(1);return
	var source=JSON.parse_string(FileAccess.get_file_as_string(SOURCE));var base=JSON.parse_string(FileAccess.get_file_as_string(BASE));var image=Image.create(2048,2048,false,Image.FORMAT_RF);var hashes={SOURCE:FileAccess.get_sha256(SOURCE),BASE:FileAccess.get_sha256(BASE)}
	var start=Vector2i(roundi(source.startMetres[0]/8.),roundi(source.startMetres[1]/8.));var copied=0
	for name in source.nativeHashes:
		var path=source.nativeDirectory+"/"+name
		if FileAccess.get_sha256(path)!=source.nativeHashes[name]:push_error("Native detail input changed");quit(1);return
		hashes[path]=source.nativeHashes[name];var region=load(path);var height=region.get_height_map()
		image.blit_rect(height,Rect2i(0,0,1024,1024),region.location*1024-start);copied+=1024*1024
	assert(copied==2048*2048)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var path=OUT+"height.res";var error=ResourceSaver.save(ImageTexture.create_from_image(image),path,ResourceSaver.FLAG_COMPRESS)
	if error!=OK:push_error("Could not save lossless detail height field");quit(1);return
	var cold=load(path).get_image()
	if cold.get_data()!=image.get_data():push_error("Detail field cold bytes differ");quit(1);return
	var offset=base.sourceOffsetMetres;var shared_start=[source.startMetres[0]+offset[0],source.startMetres[1]+offset[1]]
	hashes[path]=FileAccess.get_sha256(path);hashes["res://tools/poc-italy-build-ostia-detail.gd"]=FileAccess.get_sha256("res://tools/poc-italy-build-ostia-detail.gd")
	var manifest={"schemaVersion":1,"id":"ostia-lossless-detail-v1","baseManifest":BASE,"frameOriginLonLat":base.frameOriginLonLat,"heightTexture":path,"startMetres":shared_start,"spacingMetres":8.,"imageSize":[2048,2048],"heightBytes":image.get_data().size(),"copiedVertices":copied,"coldBytesEqual":true,"sources":hashes,"scope":"Lossless stitch of the original four native 8 m Ostia height maps. Drives native fine shader height and the shared CPU sampler; the 16 m native grid is support/residency data only. Not new survey detail, standalone rendering or whole-Italy acceptance."}
	FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(manifest,"  ",true,true));print("POC_ITALY_DETAIL_PASS cold_bytes_equal=true vertices=",copied," bytes=",image.get_data().size());quit()
