extends SceneTree
const OUT="res://data/terrain3d/native-regions/central-maghreb-parent-v1/"
const TEMP="res://../.runtime/terrain3d/central-maghreb-parent-"
func _initialize():
	var camera=Camera3D.new();root.add_child(camera);camera.current=true;call_deferred("run")
func terrain(path):
	var t=Terrain3D.new();t.vertex_spacing=100.;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=path;root.add_child(t);t.visible=false
	if t.data.get_regions_active().is_empty():t.region_size=1024
	return t
func run():
	if "--export-bits" in OS.get_cmdline_user_args():
		FileAccess.open(TEMP+"control-bits.json",FileAccess.WRITE).store_string(JSON.stringify({"sand":Terrain3DUtil.enc_base(1),"rock":Terrain3DUtil.enc_base(0),"grassOverlay":Terrain3DUtil.enc_overlay(2),"blendUnit":Terrain3DUtil.enc_blend(1)}));print("CENTRAL_MAGHREB_CONTROL_BITS");quit();return
	assert(not FileAccess.file_exists(OUT+"manifest.json"),"Retain completed native parent")
	if "--import-staged" in OS.get_cmdline_user_args():
		assert(not FileAccess.file_exists(OUT+"stage.json"));var stage=JSON.parse_string(FileAccess.get_file_as_string(TEMP+"stage.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"));var t=terrain(OUT+"regions")
		var height=Image.create_from_data(4096,4096,false,Image.FORMAT_RF,FileAccess.get_file_as_bytes(TEMP+"target.bin"));var control=Image.create_from_data(4096,4096,false,Image.FORMAT_RF,FileAccess.get_file_as_bytes(TEMP+"control.bin"));var maps:Array[Image]=[height,control,null];t.data.import_images(maps,Vector3(-204800,0,-204800));assert(t.data.get_regions_active().size()==16);t.data.save_directory(OUT+"regions");FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("CENTRAL_MAGHREB_PARENT_STAGED");t.free();quit();return
	var stage=JSON.parse_string(FileAccess.get_file_as_string(OUT+"stage.json"));var t=terrain(stage.nativeDirectory);var maximum=0.
	for p in stage.verificationSamples:
		var h=t.data.get_surface_height(Vector3(p[0],0,p[1]));assert(is_finite(h));maximum=maxf(maximum,absf(h-p[2]))
	assert(maximum<.002);stage.importChecks=stage.verificationSamples.size();stage.maximumImportErrorMetres=maximum;stage.erase("verificationSamples");stage.nativeHashes={}
	for name in DirAccess.get_files_at(stage.nativeDirectory):
		if name.ends_with(".res"):stage.nativeHashes[name]=FileAccess.get_sha256(stage.nativeDirectory+"/"+name)
	assert(stage.nativeHashes.size()==16);stage.status="cold_verified_native_original_central_maghreb_parent";FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("CENTRAL_MAGHREB_PARENT_COLD checks=",stage.importChecks," max=",maximum);t.free();quit()
