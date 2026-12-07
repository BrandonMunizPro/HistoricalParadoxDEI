extends SceneTree
const BASE="res://data/terrain3d/sicily-native/"
func _initialize():call_deferred("run")
func run():
	var out=BASE+"taormina-v3/"
	assert(not FileAccess.file_exists(out+"stage.json") and not FileAccess.file_exists(out+"manifest.json"),"Retain completed/staged sand revisions")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out+"regions"))
	for name in DirAccess.get_files_at(BASE+"taormina-v2/regions"):
		if name.ends_with(".res"):assert(DirAccess.copy_absolute(BASE+"taormina-v2/regions/"+name,out+"regions/"+name)==OK)
	assert(DirAccess.copy_absolute(BASE+"taormina-v2/shore-type.res",out+"shore-type.res")==OK)
	var stage=JSON.parse_string(FileAccess.get_file_as_string(BASE+"taormina-v2/stage.json"))
	var field=load(out+"shore-type.res").get_image();var start=stage.startMetres;var spacing=stage.spacingMetres
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854)
	var coast=preload("res://coast_catalog.gd").new()
	var t=Terrain3D.new();t.vertex_spacing=spacing;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=out+"regions"
	t.material=Terrain3DMaterial.new();t.material.world_background=0;root.add_child(t);t.visible=false
	var changed=0;var max_error=0.
	for y in field.get_height():
		for x in field.get_width():
			if field.get_pixel(x,y).r<.8:continue
			var p=Vector3(start[0]+x*spacing,0,start[1]+y*spacing);var h=t.data.get_surface_height(p)
			if h<=0. or h>=12.:continue
			var legacy=frame.local_to_legacy(p);var sample=coast.nearest(Vector2(legacy.x,legacy.z))
			if sample==null or sample.distance<=0. or sample.distance>.12:continue
			t.data.set_control_base_id(p,1);t.data.set_control_auto(p,false);t.data.set_control_blend(p,0.);changed+=1
		if y%128==0:await process_frame
	for p in stage.verificationSamples:max_error=maxf(max_error,absf(t.data.get_surface_height(Vector3(p[0],0,p[1]))-p[2]))
	assert(changed>0 and max_error<.002,"Sand paint must preserve native source heights")
	t.data.save_directory(out+"regions")
	stage.nativeDirectory=out+"regions";stage.sources.erase(BASE+"taormina-v2/shore-type.res")
	stage.sources[out+"shore-type.res"]=FileAccess.get_sha256(out+"shore-type.res")
	stage.sources[BASE+"taormina-v2/manifest.json"]=FileAccess.get_sha256(BASE+"taormina-v2/manifest.json")
	stage["sandSurfacePaint"]={"source":"Original beach-classified low shore, positive signed source coast distance <=120 m, native height <12 m","paintedCells":changed,"maximumHeightChangeMetres":max_error,"heightRevision":"taormina-v2"}
	FileAccess.open(out+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true))
	print("SICILY_SAND_REVISION_STAGED cells=",changed," maximumHeightError=",max_error);t.free();quit()
