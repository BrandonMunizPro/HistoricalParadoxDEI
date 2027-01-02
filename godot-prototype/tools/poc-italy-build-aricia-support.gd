extends SceneTree
## Support/residency only; original N41E12 detail and inland lakes remain separate.
const OUT="res://data/terrain3d/poc-italy/aricia-shared-v1/"
const SOURCE="res://data/terrain3d/poc-italy/aricia-source-v1/manifest.json"
func _initialize():call_deferred("run")
func terrain(directory=""):
	var t=Terrain3D.new();t.visible=false;t.collision_mode=0;t.free_editor_textures=false;t.region_size=2048;t.vertex_spacing=16.;t.material=Terrain3DMaterial.new();t.assets=Terrain3DAssets.new()
	if not directory.is_empty():t.data_directory=directory
	root.add_child(t)
	if t.data.get_region_count()==0:t.region_size=2048
	t.vertex_spacing=16.;return t
func run():
	if FileAccess.file_exists(OUT+"manifest.json"):push_error("Retain completed Aricia support");quit(1);return
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	if "--verify-staged" in OS.get_cmdline_user_args():verify();return
	if FileAccess.file_exists(OUT+"stage.json"):push_error("Cold verify staged support or choose a new revision");quit(1);return
	var m=JSON.parse_string(FileAccess.get_file_as_string(SOURCE));assert(m.status=="cold_verified_original_poc_parent_source" and m.originalLandMaskCutoutRequired and m.sourceTile.id=="N41E12")
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854);var r=m.ownershipRectMetres;var rect=Rect2(r[0],r[1],r[2],r[3]);var source=preload("res://poc_italy_frontier.gd").new(frame,rect)
	# One 16 m support sample beyond each edge. The footprint is 32 m inside
	# the north native-cell boundary; avoid importing an unused third row.
	var start=rect.position-Vector2.ONE*16.;var size=Vector2i(515,515)
	var height=Image.create(size.x,size.y,false,Image.FORMAT_RF);var control=Image.create(size.x,size.y,false,Image.FORMAT_RF);var color=Image.create(size.x,size.y,false,Image.FORMAT_RGBA8);color.fill(Color(1,1,1,.5));control.fill(Color(Terrain3DUtil.as_float(Terrain3DUtil.enc_auto(true)),0,0))
	var samples=[]
	for y in size.y:
		for x in size.x:
			var p=Vector3(start.x+x*16.,0.,start.y+y*16.);var geo=frame.local_to_geo(p);var h=source.source_height(geo.lon,geo.lat);assert(is_finite(h));height.set_pixel(x,y,Color(h,0,0))
			if x%23==0 and y%23==0:samples.append([p.x,p.z,h])
		if y%128==0:await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"));var t=terrain();var maps:Array[Image]=[height,control,color];t.data.import_images(maps,Vector3(start.x,0,start.y));t.data.save_directory(OUT+"regions")
	assert(t.data.get_region_count()==2 and t.data.has_region(Vector2i(-8,-14)) and t.data.has_region(Vector2i(-7,-14)))
	var hashes={SOURCE:FileAccess.get_sha256(SOURCE)}
	for file in m.sources:assert(FileAccess.get_sha256(file)==m.sources[file]);hashes[file]=m.sources[file]
	for file in [preload("res://poc_italy_frontier.gd").PATH,"res://poc_italy_frontier.gd","res://tools/poc-italy-build-aricia-support.gd"]:hashes[file]=FileAccess.get_sha256(file)
	var stage={"schemaVersion":1,"id":"aricia-poc-shared-v1","status":"staged_for_cold_verification","frameOriginLonLat":m.frameOriginLonLat,"metresPerRenderUnit":1.,"spacingMetres":16.,"nativeRegionSize":2048,"nativeRegionCount":2,"nativeDirectory":OUT+"regions","startMetres":[start.x,start.y],"imageSize":[size.x,size.y],"ownershipRectMetres":r,"bounds":m.bounds,"detailManifest":SOURCE,"verificationSamples":samples,"sources":hashes,"maximumNativeResident":4,"regionCutover":false,"wholeItalyImplemented":false,"userApproved":false,"scope":"Native support/residency for prepared ordinary original Aricia field, two cells compatible with a three-cell shared Tiber row. Original height field, land-mask lake cutouts and inland lake mesh/levels remain required. Not active integration, rendered features/lakes, completion or approval."}
	FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"source"));FileAccess.open(OUT+"source/poc-italy-build-aricia-support.gd.txt",FileAccess.WRITE).store_buffer(FileAccess.get_file_as_bytes("res://tools/poc-italy-build-aricia-support.gd"));print("ARICIA_SUPPORT_STAGED cells=2 samples=",samples.size());t.free();camera.free();quit()
func verify():
	var m=JSON.parse_string(FileAccess.get_file_as_string(OUT+"stage.json"))
	for file in m.sources:assert(FileAccess.get_sha256(file)==m.sources[file])
	var t=terrain(m.nativeDirectory);var maximum=0.
	for p in m.verificationSamples:
		var h=t.data.get_surface_height(Vector3(p[0],0.,p[1]));assert(is_finite(h));maximum=maxf(maximum,absf(h-p[2]))
	assert(maximum<.002);m.importChecks=m.verificationSamples.size();m.maximumImportErrorMetres=maximum;m.erase("verificationSamples");m.nativeHashes={}
	for name in DirAccess.get_files_at(m.nativeDirectory):
		if name.ends_with(".res"):m.nativeHashes[name]=FileAccess.get_sha256(m.nativeDirectory+"/"+name)
	m.status="cold_verified_original_poc_shared_frame";FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(m,"  ",true,true));print("ARICIA_SUPPORT_COLD checks=",m.importChecks," error_metres=",maximum);t.free();quit()
