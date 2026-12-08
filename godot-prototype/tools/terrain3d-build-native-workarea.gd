extends SceneTree
const ROOT="res://data/terrain3d/native-regions/"
const AREAS={
	"italy_central":{"name":"Italy - Roma, Ostia and Neapolis","origin":[13.5,41.5],"source":{"id":"italy"}},
	"italy_south":{"name":"Italy - southern peninsula","origin":[16.,39.2],"source":{"id":"italy"}},
	"italy_north":{"name":"Italy - northern peninsula","origin":[10.5,44.5],"source":{"id":"italy"}},
	"italy_adriatic":{"name":"Italy - Adriatic coast","origin":[15.7,42.7],"source":{"id":"italy"}},
	"greece_west":{"name":"Greece - western mainland","origin":[22.,38.5],"source":{"id":"balkans"}},
	"greece_east":{"name":"Greece - Aegean","origin":[25.,38.5],"source":{"id":"balkans"}},
	"anatolia_west":{"name":"Anatolia - western coast","origin":[28.5,38.5],"source":{"id":"anatolia"}},
	"anatolia_central":{"name":"Anatolia - central","origin":[33.,39.],"source":{"id":"anatolia"}},
	"anatolia_east":{"name":"Anatolia - eastern","origin":[37.,39.],"source":{"id":"anatolia"}}
}
func _initialize():
	var camera=Camera3D.new();root.add_child(camera);camera.current=true;call_deferred("run")
func make_terrain(directory):
	var node=Terrain3D.new();node.vertex_spacing=100.;node.collision_mode=0;node.free_editor_textures=false;node.data_directory=directory;root.add_child(node);node.visible=false
	if node.data.get_regions_active().is_empty():node.region_size=1024
	return node
func run():
	var key="italy_central"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--area="):key=arg.trim_prefix("--area=")
	assert(AREAS.has(key),"Unknown authorized work area")
	var out=ROOT+key+"-v1/"
	if FileAccess.file_exists(out+"manifest.json"):push_error("Retain completed work areas; use a new revision");quit(1);return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out+"regions"))
	if "--verify-staged" in OS.get_cmdline_user_args():
		var stage=JSON.parse_string(FileAccess.get_file_as_string(out+"stage.json"));var node=make_terrain(out+"regions");var maximum=0.
		for p in stage.verificationSamples:
			var value=node.data.get_surface_height(Vector3(p[0],0,p[1]));assert(is_finite(value));maximum=maxf(maximum,absf(value-p[2]))
		assert(maximum<.002)
		stage["nativeHashes"]={}
		for name in DirAccess.get_files_at(out+"regions"):
			if name.ends_with(".res"):stage.nativeHashes[name]=FileAccess.get_sha256(out+"regions/"+name)
		assert(stage.nativeHashes.size()==16)
		stage["importChecks"]=stage.verificationSamples.size();stage["maximumImportErrorMetres"]=maximum;stage.erase("verificationSamples");stage["status"]="cold_verified_native_parent"
		FileAccess.open(out+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("NATIVE_WORKAREA_COLD ",key," checks=",stage.importChecks," max=",maximum);node.free();quit();return
	if FileAccess.file_exists(out+"stage.json"):push_error("Verify staged work area; do not overwrite it");quit(1);return
	var definition=AREAS[key];var frame=preload("res://terrain_coordinate_frame.gd").new(definition.origin[0],definition.origin[1])
	var sampler=preload("res://terrain_world_area_sources.gd").new();sampler.configure(definition.source)
	var italy=Image.load_from_file("res://data/regional/land.png")
	var height=Image.create(4096,4096,false,Image.FORMAT_RF);var control=Image.create(4096,4096,false,Image.FORMAT_RF)
	var auto=Terrain3DUtil.as_float(Terrain3DUtil.enc_auto(true));var rock=Terrain3DUtil.as_float(Terrain3DUtil.enc_base(0));var checks=[];var minimum=INF;var maximum=-INF;var land_count=0
	for y in 4096:
		for x in 4096:
			var p=Vector3(-204800.+x*100.,0,-204800.+y*100.);var geo=frame.local_to_geo(p);var land=sampler.is_land(geo.lon,geo.lat)
			if geo.lon>=6. and geo.lon<=20. and geo.lat>=35. and geo.lat<=49.:land=italy.get_pixel(clampi(roundi((geo.lon-6.)*512.),0,italy.get_width()-1),clampi(roundi((49.-geo.lat)*512.),0,italy.get_height()-1)).r>.5
			var h=sampler.height_metres(geo.lon,geo.lat) if land else -80.
			height.set_pixel(x,y,Color(h,0,0));control.set_pixel(x,y,Color(auto if land else rock,0,0));minimum=minf(minimum,h);maximum=maxf(maximum,h)
			if land:land_count+=1
			if x%63==0 and y%63==0:checks.append([p.x,p.z,h])
		if y%64==0:print("NATIVE_WORKAREA_BUILD ",key," row=",y);await process_frame
	var node=make_terrain(out+"regions");var maps:Array[Image]=[height,control,null];node.data.import_images(maps,Vector3(-204800,0,-204800));node.data.save_directory(out+"regions")
	var sources={"res://data/regional/land.png":FileAccess.get_sha256("res://data/regional/land.png")}
	for input in sampler.sources:sources[input.path]=input.sha256
	var stage={"schemaVersion":1,"id":key,"name":definition.name,"frameOriginLonLat":definition.origin,"metresPerRenderUnit":1.,"spacingMetres":100.,"nativeRegionSize":1024,"imageSize":[4096,4096],"startMetres":[-204800,-204800],"nativeDirectory":out+"regions","heightPresentationScale":1.5,"heightRangeMetres":[minimum,maximum],"landPixels":land_count,"sources":sources,"verificationSamples":checks,"regionCutover":false,"overlapPolicy":"Alternative local rendering windows of the same original geography; only one window is active. Canonical IDs/anchors are not duplicated into campaign state.","scope":"Actual metre-native 100 m parent grid interpolating existing original source relief, not measured 100 m detail. Original land masks retained. Fine local terrain and original actors are separate bound layers. No gameplay publication or visual-quality claim from this manifest."}
	FileAccess.open(out+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("NATIVE_WORKAREA_STAGED ",key);node.free();quit()
