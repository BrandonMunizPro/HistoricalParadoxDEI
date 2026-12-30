extends SceneTree
## Native support/residency only. The prepared original local field owns height.
const OUT="res://data/terrain3d/poc-italy/roma-shared-v1/"
const SOURCE="res://data/terrain3d/poc-italy/roma-source-v1/manifest.json"
func _initialize():call_deferred("run")
func terrain(directory=""):
	var t=Terrain3D.new();t.visible=false;t.collision_mode=0;t.free_editor_textures=false;t.region_size=2048;t.vertex_spacing=16.;t.material=Terrain3DMaterial.new();t.assets=Terrain3DAssets.new()
	if not directory.is_empty():t.data_directory=directory
	root.add_child(t)
	if t.data.get_region_count()==0:t.region_size=2048
	t.vertex_spacing=16.;return t
func run():
	if FileAccess.file_exists(OUT+"manifest.json"):push_error("Retain completed Roma native support");quit(1);return
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	if "--verify-staged" in OS.get_cmdline_user_args():verify();return
	if FileAccess.file_exists(OUT+"stage.json"):push_error("Cold verify staged support or use a new revision");quit(1);return
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854);var source=preload("res://poc_italy_local_source.gd").new(SOURCE,frame);var r=source.rect
	var start=Vector2(floorf((r.position.x-32.)/16.)*16.,floorf((r.position.y-32.)/16.)*16.);var end=Vector2(ceilf((r.end.x+32.)/16.)*16.,ceilf((r.end.y+32.)/16.)*16.);var size=Vector2i(roundi((end.x-start.x)/16.)+1,roundi((end.y-start.y)/16.)+1)
	var height=Image.create(size.x,size.y,false,Image.FORMAT_RF);var control=Image.create(size.x,size.y,false,Image.FORMAT_RF);var color=Image.create(size.x,size.y,false,Image.FORMAT_RGBA8);color.fill(Color(1,1,1,.5));control.fill(Color(Terrain3DUtil.as_float(Terrain3DUtil.enc_auto(true)),0,0))
	var checks=[]
	for y in size.y:
		for x in size.x:
			var p=Vector3(start.x+x*16.,0.,start.y+y*16.);var h=source.height_at(p);assert(is_finite(h));height.set_pixel(x,y,Color(h,0,0))
			if x%17==0 and y%17==0:checks.append([p.x,p.z,h])
		if y%128==0:await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"));var target=terrain();var maps:Array[Image]=[height,control,color];target.data.import_images(maps,Vector3(start.x,0,start.y));target.data.save_directory(OUT+"regions")
	assert(target.data.get_region_count()>0 and target.data.get_region_count()<=4)
	var hashes={SOURCE:FileAccess.get_sha256(SOURCE)}
	for m in [source.manifest,source.parent.manifest]:
		for path in m.sources:assert(FileAccess.get_sha256(path)==m.sources[path]);hashes[path]=m.sources[path]
	for path in [preload("res://poc_italy_frontier.gd").PATH,"res://poc_italy_local_source.gd","res://poc_italy_frontier.gd","res://tools/poc-italy-build-roma-support.gd"]:hashes[path]=FileAccess.get_sha256(path)
	var stage={"schemaVersion":1,"id":"roma-poc-shared-v1","status":"staged_for_cold_verification","frameOriginLonLat":[15.305,37.854],"metresPerRenderUnit":1.,"spacingMetres":16.,"nativeRegionSize":2048,"nativeRegionCount":target.data.get_region_count(),"nativeDirectory":OUT+"regions","startMetres":[start.x,start.y],"imageSize":[size.x,size.y],"ownershipRectMetres":source.manifest.ownershipRectMetres,"bounds":source.manifest.bounds,"detailManifest":SOURCE,"verificationSamples":checks,"sources":hashes,"maximumNativeResident":4,"regionCutover":false,"scope":"Shared-frame Terrain3D support only for original Roma local source, within the same bounded fine owner. Prepared original geographic triangle height field is authoritative; support resampling is not final terrain. No copied actors, original-boot integration, completion or approval."}
	FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"source"));FileAccess.open(OUT+"source/poc-italy-build-roma-support.gd.txt",FileAccess.WRITE).store_buffer(FileAccess.get_file_as_bytes("res://tools/poc-italy-build-roma-support.gd"))
	print("POC_ROMA_SUPPORT_STAGED regions=",stage.nativeRegionCount," samples=",checks.size());target.free();camera.free();quit()
func verify():
	var m=JSON.parse_string(FileAccess.get_file_as_string(OUT+"stage.json"))
	for path in m.sources:assert(FileAccess.get_sha256(path)==m.sources[path])
	var target=terrain(m.nativeDirectory);var maximum=0.
	for p in m.verificationSamples:
		var h=target.data.get_surface_height(Vector3(p[0],0.,p[1]));assert(is_finite(h));maximum=maxf(maximum,absf(h-p[2]))
	assert(maximum<.002);m.importChecks=m.verificationSamples.size();m.erase("verificationSamples");m.maximumImportErrorMetres=maximum;m.nativeHashes={}
	for name in DirAccess.get_files_at(m.nativeDirectory):
		if name.ends_with(".res"):m.nativeHashes[name]=FileAccess.get_sha256(m.nativeDirectory+"/"+name)
	m.status="cold_verified_original_poc_shared_frame";FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(m,"  ",true,true));print("POC_ROMA_SUPPORT_COLD samples=",m.importChecks," error_metres=",maximum);target.free();quit()
