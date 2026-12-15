extends SceneTree
const BASE="res://data/terrain3d/native-regions/numidia_east-v2/manifest.json"
const OUT="res://data/terrain3d/native-regions/numidia-east-parent-v3/"
const TEMP="res://../.runtime/terrain3d/numidia-east-parent-"
func _initialize():
	var camera=Camera3D.new();root.add_child(camera);camera.current=true;call_deferred("run")
func terrain(path):
	var t=Terrain3D.new();t.vertex_spacing=100.;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=path;root.add_child(t);t.visible=false
	if t.data.get_regions_active().is_empty():t.region_size=1024
	return t
func run():
	assert(not FileAccess.file_exists(OUT+"manifest.json"),"Retain completed eastern Numidia parent")
	if "--export" in OS.get_cmdline_user_args():
		var source=JSON.parse_string(FileAccess.get_file_as_string(BASE));var t=terrain(source.nativeDirectory);var images=[]
		for kind in [Terrain3DRegion.TYPE_HEIGHT,Terrain3DRegion.TYPE_CONTROL]:
			var image=Image.create(4096,4096,false,Image.FORMAT_RF)
			for region in t.data.get_regions_active():
				var location=region.get_location();var map=region.get_height_map() if kind==Terrain3DRegion.TYPE_HEIGHT else region.get_control_map();image.blit_rect(map,Rect2i(0,0,1024,1024),(location+Vector2i(2,2))*1024)
			FileAccess.open(TEMP+("height.bin" if kind==Terrain3DRegion.TYPE_HEIGHT else "control.bin"),FileAccess.WRITE).store_buffer(image.get_data())
		FileAccess.open(TEMP+"control-bits.json",FileAccess.WRITE).store_string(JSON.stringify({"sand":Terrain3DUtil.enc_base(1),"rock":Terrain3DUtil.enc_base(0),"grassOverlay":Terrain3DUtil.enc_overlay(2),"blendUnit":Terrain3DUtil.enc_blend(1)}));print("NUMIDIA_EAST_PARENT_SOURCE_EXPORTED");t.free();quit();return
	if "--import-staged" in OS.get_cmdline_user_args():
		assert(not FileAccess.file_exists(OUT+"stage.json"));var stage=JSON.parse_string(FileAccess.get_file_as_string(TEMP+"stage.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"));var t=terrain(OUT+"regions")
		var height=Image.create_from_data(int(stage.imageSize[0]),int(stage.imageSize[1]),false,Image.FORMAT_RF,FileAccess.get_file_as_bytes(TEMP+"target.bin"));var control=Image.create_from_data(int(stage.imageSize[0]),int(stage.imageSize[1]),false,Image.FORMAT_RF,FileAccess.get_file_as_bytes(TEMP+"control.bin"));var maps:Array[Image]=[height,control,null];t.data.import_images(maps,Vector3(stage.startMetres[0],0,stage.startMetres[1]));t.data.save_directory(OUT+"regions");FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("NUMIDIA_EAST_PARENT_STAGED");t.free();quit();return
	var stage=JSON.parse_string(FileAccess.get_file_as_string(OUT+"stage.json"));var t=terrain(stage.nativeDirectory);var maximum=0.
	for p in stage.verificationSamples:
		var h=t.data.get_surface_height(Vector3(p[0],0,p[1]));assert(is_finite(h));maximum=maxf(maximum,absf(h-p[2]))
	assert(maximum<.002);stage.importChecks=stage.verificationSamples.size();stage.maximumImportErrorMetres=maximum;stage.erase("verificationSamples");stage.nativeHashes={}
	for name in DirAccess.get_files_at(stage.nativeDirectory):
		if name.ends_with(".res"):stage.nativeHashes[name]=FileAccess.get_sha256(stage.nativeDirectory+"/"+name)
	assert(stage.nativeHashes.size()==int(stage.imageSize[0]/1024)*int(stage.imageSize[1]/1024));stage.status="cold_verified_native_eastern Numidia_parent";FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("NUMIDIA_EAST_PARENT_COLD checks=",stage.importChecks," max=",maximum);t.free();quit()
