extends SceneTree
## Preserve completed fine candidates; only update their 500 m parent transition.
const ROOT="res://data/terrain3d/native-regions/"
const OLD_PARENT=ROOT+"egypt-delta-parent-v2/manifest.json"
const NEW_PARENT=ROOT+"egypt-delta-parent-v3/manifest.json"
var id=""
func _initialize():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--fine="):id=arg.trim_prefix("--fine=")
	assert(id in ["alexandria-canopus","memphis-nile"]);call_deferred("run")
func read(path):return JSON.parse_string(FileAccess.get_file_as_string(path))
func terrain(path,spacing,size):
	var t=Terrain3D.new();t.vertex_spacing=spacing;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=path;root.add_child(t);t.visible=false
	if t.data.get_regions_active().is_empty():t.region_size=size
	return t
func run():
	var out=ROOT+id+"-v2/";assert(not FileAccess.file_exists(out+"manifest.json"))
	if "--verify-staged" in OS.get_cmdline_user_args():
		var m=read(out+"stage.json");var t=terrain(m.nativeDirectory,8.,int(m.nativeRegionSize));var maximum=0.
		for p in m.verificationSamples:
			var h=t.data.get_surface_height(Vector3(p[0],0,p[1]));assert(is_finite(h));maximum=maxf(maximum,absf(h-p[2]))
		assert(maximum<.002);m.importChecks=m.verificationSamples.size();m.maximumImportErrorMetres=maximum;m.erase("verificationSamples");m.nativeHashes={}
		for f in DirAccess.get_files_at(m.nativeDirectory):
			if f.ends_with(".res"):m.nativeHashes[f]=FileAccess.get_sha256(m.nativeDirectory+"/"+f)
		m.status="cold_verified_egypt_fine_parent_edge_rebase";FileAccess.open(out+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(m,"  ",true,true));print("EGYPT_EDGE_REBASE_COLD ",id," checks=",m.importChecks," max=",maximum);t.free();quit();return
	assert(not FileAccess.file_exists(out+"stage.json"));var old_path=ROOT+id+"-v1/manifest.json";var m=read(old_path);var stage=read(ROOT+id+"-v1/stage.json");var original=terrain(m.nativeDirectory,8.,int(m.nativeRegionSize));var old=terrain(read(OLD_PARENT).nativeDirectory,100.,1024);var current=terrain(read(NEW_PARENT).nativeDirectory,100.,1024)
	var width=int(m.imageSize[0]);var height=int(m.imageSize[1]);var size=int(m.nativeRegionSize);var heights=Image.create(width,height,false,Image.FORMAT_RF);var controls=Image.create(width,height,false,Image.FORMAT_RF)
	for r in original.data.get_regions_active():
		var location=r.get_location();var offset=Vector2i(location.x*size-int(m.startMetres[0]/8.),location.y*size-int(m.startMetres[1]/8.));heights.blit_rect(r.get_height_map(),Rect2i(0,0,size,size),offset);controls.blit_rect(r.get_control_map(),Rect2i(0,0,size,size),offset)
	var maximum=0.;var changed=0
	for y in height:
		for x in width:
			var edge=minf(minf(x,width-1-x),minf(y,height-1-y))*8.
			if edge>=500.:continue
			var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var delta=(current.data.get_surface_height(p)-old.data.get_surface_height(p))*(1.-smoothstep(0.,500.,edge));maximum=maxf(maximum,absf(delta));heights.set_pixel(x,y,Color(heights.get_pixel(x,y).r+delta,0,0))
			if delta!=0.:changed+=1
		if y%128==0:await process_frame
	for sample in stage.verificationSamples:
		var x=(sample[0]-m.startMetres[0])/8.;var y=(sample[1]-m.startMetres[1])/8.;var edge=minf(minf(x,width-1-x),minf(y,height-1-y))*8.;var p=Vector3(sample[0],0,sample[1])
		sample[2]+=(current.data.get_surface_height(p)-old.data.get_surface_height(p))*(1.-smoothstep(0.,500.,edge))
	var low=INF;var high=-INF
	for h in heights.get_data().to_float32_array():low=minf(low,h);high=maxf(high,h)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out+"regions"));var target=terrain(out+"regions",8.,size);var maps:Array[Image]=[heights,controls,null];target.data.import_images(maps,Vector3(m.startMetres[0],0,m.startMetres[1]));target.data.save_directory(out+"regions")
	m.originalFineDirectory=m.nativeDirectory.trim_suffix("regions");m.nativeDirectory=out+"regions";m.sources[old_path]=FileAccess.get_sha256(old_path);m.sources[NEW_PARENT]=FileAccess.get_sha256(NEW_PARENT);m.sources["res://tools/terrain3d-egypt-edge-rebase.gd"]=FileAccess.get_sha256("res://tools/terrain3d-egypt-edge-rebase.gd");m.parentEdgeRebase={"originalParent":OLD_PARENT,"currentParent":NEW_PARENT,"edgeWidthMetres":500.,"changedVertices":changed,"maximumAppliedCorrectionMetres":maximum,"interiorChanged":false,"controlsChanged":false};m.heightRangeMetres=[low,high];m.verificationSamples=stage.verificationSamples;m.erase("nativeHashes");m.erase("importChecks");m.erase("maximumImportErrorMetres")
	FileAccess.open(out+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(m,"  ",true,true));print("EGYPT_EDGE_REBASE_STAGED ",id," changed=",changed," max=",maximum)
	for t in [original,old,current,target]:t.free()
	quit()
