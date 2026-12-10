extends SceneTree
const SOURCE="res://data/terrain3d/native-regions/ptolemais-cyrenaica-v1/"
const OUT="res://data/terrain3d/native-regions/ptolemais-cyrenaica-v2/"
func terrain(path):
	var t=Terrain3D.new();t.vertex_spacing=8.;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=path;root.add_child(t);t.visible=false
	if t.data.get_regions_active().is_empty():t.region_size=2048
	return t
func _initialize():
	var camera=Camera3D.new();root.add_child(camera);camera.current=true;call_deferred("run")
func run():
	assert(not FileAccess.file_exists(OUT+"manifest.json"));var m=JSON.parse_string(FileAccess.get_file_as_string(SOURCE+"manifest.json"));var source=terrain(m.nativeDirectory)
	if "--verify-staged" in OS.get_cmdline_user_args():
		var stage=JSON.parse_string(FileAccess.get_file_as_string(OUT+"stage.json"));var target=terrain(stage.nativeDirectory);var original={};var maximum=0.;var control_hashes={}
		for region in source.data.get_regions_active():original[region.get_location()]=region
		for region in target.data.get_regions_active():
			assert(region.get_height_map().get_data()==original[region.get_location()].get_height_map().get_data(),"Rock control authoring must preserve every source height byte")
		for point in stage.verificationSamples:maximum=maxf(maximum,absf(target.data.get_surface_height(Vector3(point[0],0,point[1]))-point[2]))
		assert(maximum<.002);stage.nativeHashes={}
		for name in DirAccess.get_files_at(stage.nativeDirectory):
			if name.ends_with(".res"):stage.nativeHashes[name]=FileAccess.get_sha256(stage.nativeDirectory+"/"+name)
		stage.importChecks=stage.verificationSamples.size();stage.maximumImportErrorMetres=maximum;stage.erase("verificationSamples");stage.status="cold_verified_native_coast_original_rock_controls";FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("CYRENAICA_ROCK_CONTROLS_COLD checks=",stage.importChecks," max=",maximum," all_height_bytes_unchanged=true");source.free();target.free();quit();return
	assert(not FileAccess.file_exists(OUT+"stage.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"));var heights=Image.create(4096,4096,false,Image.FORMAT_RF);var controls=Image.create(4096,4096,false,Image.FORMAT_RF)
	for region in source.data.get_regions_active():
		var location=region.get_location();var offset=location*2048-Vector2i(int(m.startMetres[0]/8.),int(m.startMetres[1]/8.));heights.blit_rect(region.get_height_map(),Rect2i(0,0,2048,2048),offset);controls.blit_rect(region.get_control_map(),Rect2i(0,0,2048,2048),offset)
	var candidates={};var original_controls=controls.get_data();var shore=load(m.shoreType).get_image();var frame=preload("res://terrain_coordinate_frame.gd").new(22.,32.);var catalog=preload("res://coast_catalog.gd").new();var helper=preload("res://tools/terrain3d-build-sicily-native.gd").new()
	for point in m.coastSamples:
		if absf(point[2])>300. or point[3]>.4 or point[4]<800.:continue
		var center=Vector2i(roundi((point[0]-m.startMetres[0])/8.),roundi((point[1]-m.startMetres[1])/8.))
		for y in range(maxi(64,center.y-31),mini(4032,center.y+32)):
			for x in range(maxi(64,center.x-31),mini(4032,center.x+32)):candidates[Vector2i(x,y)]=true
	var changed=0;var samples=0;var base_mask=Terrain3DUtil.enc_base(31)
	for cell in candidates:
		if heights.get_pixelv(cell).r<=0. or shore.get_pixelv(cell).r>.4:continue
		var p=Vector3(m.startMetres[0]+cell.x*8.,0,m.startMetres[1]+cell.y*8.);var legacy=frame.local_to_legacy(p);var nearest=helper.source_nearest(catalog,Vector2(legacy.x,legacy.z))
		if nearest==null or absf(nearest.distance)>.12:continue
		var bits=original_controls.decode_u32((cell.y*4096+cell.x)*4);var next=bits&~base_mask
		if bits==next:continue
		controls.set_pixelv(cell,Color(Terrain3DUtil.as_float(next),0,0));changed+=1;samples+=1
		if samples%1024==0:await process_frame
	assert(changed>100);var target=terrain(OUT+"regions");var maps:Array[Image]=[heights,controls,null];target.data.import_images(maps,Vector3(m.startMetres[0],0,m.startMetres[1]));target.data.save_directory(OUT+"regions")
	m.originalFineDirectory=SOURCE;m.nativeDirectory=OUT+"regions";m.sources[SOURCE+"manifest.json"]=FileAccess.get_sha256(SOURCE+"manifest.json");m.sources[m.shoreType]=FileAccess.get_sha256(m.shoreType);m.sources["res://tools/terrain3d-cyrenaica-rock-controls.gd"]=FileAccess.get_sha256("res://tools/terrain3d-cyrenaica-rock-controls.gd");m.rockControlAuthoring={"changedVertices":changed,"shoreWidthMetres":120.,"maximumSandWeight":.4,"heightBytesChanged":false,"habitatBlendOrOverlayChanged":false,"scope":"Original rocky coastline material assignment only; original source classification/shore type, geometry, authored profiles, habitat blends and ocean unchanged."};m.verificationSamples=JSON.parse_string(FileAccess.get_file_as_string(SOURCE+"stage.json")).verificationSamples;m.erase("nativeHashes");m.erase("importChecks");m.erase("maximumImportErrorMetres");FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(m,"  ",true,true));print("CYRENAICA_ROCK_CONTROLS_STAGED changed=",changed);source.free();target.free();helper.free();quit()
