extends SceneTree
## Preserve the original local Pellaro beach profile over the global coast proxy.
const BASE="res://data/terrain3d/native-regions/calabria-strait-v2/"
const OUT="res://data/terrain3d/native-regions/calabria-strait-v3/"
const CONFIG="res://data/coastal-focus/pellaro.json"
func _initialize():
	var camera=Camera3D.new();root.add_child(camera);camera.current=true;call_deferred("run")
func terrain(path):
	var t=Terrain3D.new();t.vertex_spacing=8.;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=path;root.add_child(t);t.visible=false;return t
func run():
	assert(not FileAccess.file_exists(OUT+"manifest.json"),"Retain completed beach revisions")
	if "--verify-staged" in OS.get_cmdline_user_args():
		var stage=JSON.parse_string(FileAccess.get_file_as_string(OUT+"stage.json"));var t=terrain(stage.nativeDirectory);var maximum=0.
		for p in stage.verificationSamples:
			var h=t.data.get_surface_height(Vector3(p[0],0,p[1]));assert(is_finite(h));maximum=maxf(maximum,absf(h-p[2]))
		assert(maximum<.002);stage.importChecks=stage.verificationSamples.size();stage.maximumImportErrorMetres=maximum;stage.erase("verificationSamples");stage.nativeHashes={}
		for name in DirAccess.get_files_at(stage.nativeDirectory):
			if name.ends_with(".res"):stage.nativeHashes[name]=FileAccess.get_sha256(stage.nativeDirectory+"/"+name)
		assert(stage.nativeHashes.size()==6);stage.status="cold_verified_native_coast_with_original_pellaro_beach";FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("SOUTH_PELLARO_COLD checks=",stage.importChecks," max=",maximum);t.free();quit();return
	assert(not FileAccess.file_exists(OUT+"stage.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"))
	var stage=JSON.parse_string(FileAccess.get_file_as_string(BASE+"manifest.json"));var config=JSON.parse_string(FileAccess.get_file_as_string(CONFIG));var t=terrain(stage.nativeDirectory);var frame=preload("res://terrain_coordinate_frame.gd").new(16.,39.2)
	var helper=preload("res://tools/terrain3d-build-south-coast.gd").new();helper.join_dem(JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/calabria-strait-v1/source/manifest.json")))
	var distance=Image.create_from_data(int(config.size),int(config.size),false,Image.FORMAT_RF,FileAccess.get_file_as_bytes("res://data/coastal-focus/distance.bin"));var coverage=Image.create_from_data(int(config.size),int(config.size),false,Image.FORMAT_RF,FileAccess.get_file_as_bytes("res://data/coastal-focus/coverage.bin"));var shore=load(stage.shoreType).get_image();var bounds=config.bounds
	var offset=frame.origin_projected_km;var start=Vector2(floorf((bounds[0]-offset[0])*1000./8.)*8.,floorf((bounds[1]-offset[1])*1000./8.)*8.);var end=Vector2(ceilf((bounds[2]-offset[0])*1000./8.)*8.,ceilf((bounds[3]-offset[1])*1000./8.)*8.)
	var samples=[];var edits=0
	for z in range(int(start.y),int(end.y)+1,8):
		for x in range(int(start.x),int(end.x)+1,8):
			var p=Vector3(x,0,z);var legacy=frame.local_to_legacy(p);var uv=(Vector2(legacy.x,legacy.z)-Vector2(bounds[0],bounds[1]))/Vector2(bounds[2]-bounds[0],bounds[3]-bounds[1])
			if uv.x<=0. or uv.y<=0. or uv.x>=1. or uv.y>=1.:continue
			if preload("res://environment_rules.gd").sample_image(coverage,uv).r<.999:continue
			var d=preload("res://environment_rules.gd").sample_image(distance,uv).r*1000.
			if absf(d)>180.:continue
			var edge=minf(minf(uv.x,1.-uv.x)*(bounds[2]-bounds[0]),minf(uv.y,1.-uv.y)*(bounds[3]-bounds[1]))*1000.;var weight=smoothstep(0.,200.,edge)*(1.-smoothstep(120.,180.,absf(d)))
			if weight<=0.:continue
			var geo=frame.local_to_geo(p);var raw=maxf(.2,helper.relief(geo));assert(is_finite(raw));var h=maxf(minf(5.5,d*.03),raw*smoothstep(0.,600.,d)) if d>=0. else -80.*(1.-exp(d/200.));h=lerpf(t.data.get_surface_height(p),h,weight)
			t.data.set_height(p,h)
			if weight>.95 and d<100.:t.data.set_control(p,Terrain3DUtil.enc_base(1)|Terrain3DUtil.enc_overlay(2)|Terrain3DUtil.enc_blend(roundi(smoothstep(25.,100.,maxf(0.,d))*255.)))
			var pixel=Vector2i(roundi((x-stage.startMetres[0])/8.),roundi((z-stage.startMetres[1])/8.));shore.set_pixelv(pixel,Color(lerpf(shore.get_pixelv(pixel).r,1.-smoothstep(120.,300.,absf(d)),weight),0,0));edits+=1
			if x%40==0 and z%40==0:samples.append([p.x,p.z,h])
		if z%256==0:await process_frame
	assert(edits>1000)
	for region in t.data.get_regions_active():region.set_modified(true)
	t.data.save_directory(OUT+"regions");ResourceSaver.save(ImageTexture.create_from_image(shore),OUT+"shore-type.res",ResourceSaver.FLAG_COMPRESS)
	# Retain the independent full-window original reference samples and add dense
	# explicit beach checks; only edited sample heights change.
	var old_stage=JSON.parse_string(FileAccess.get_file_as_string(BASE+"stage.json"))
	for p in old_stage.verificationSamples:
		var actual=t.data.get_surface_height(Vector3(p[0],0,p[1]));samples.append([p[0],p[1],actual])
	stage.erase("nativeHashes");stage.erase("status");stage.erase("importChecks");stage.erase("maximumImportErrorMetres");stage.verificationSamples=samples;stage.nativeDirectory=OUT+"regions";stage.shoreType=OUT+"shore-type.res";stage.sources[BASE+"manifest.json"]=FileAccess.get_sha256(BASE+"manifest.json")
	for path in [CONFIG,"res://data/coastal-focus/distance.bin","res://data/coastal-focus/coverage.bin",OUT+"shore-type.res"]:stage.sources[path]=FileAccess.get_sha256(path)
	stage.originalPellaroBeach={"config":CONFIG,"changedVertices":edits,"profile":"Original high-resolution local signed coastline/coverage and 100 m beach extent supersede the global rock proxy. Native Sicily sand/submerged grading, with 200 m lateral and 120-180 m strip transitions. No new shoreline points or actor anchors."}
	FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("SOUTH_PELLARO_STAGED edits=",edits," checks=",samples.size());helper.nearest_helper.free();helper.free();t.free();quit()
