extends SceneTree
const BASE="res://data/terrain3d/sicily-native/"
func _initialize():call_deferred("run")
func run():
	var out=BASE+"taormina-v4/"
	assert(not FileAccess.file_exists(out+"stage.json") and not FileAccess.file_exists(out+"manifest.json"),"Retain completed/staged sand revisions")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out+"regions"))
	for name in DirAccess.get_files_at(BASE+"taormina-v3/regions"):
		if name.ends_with(".res"):assert(DirAccess.copy_absolute(BASE+"taormina-v3/regions/"+name,out+"regions/"+name)==OK)
	assert(DirAccess.copy_absolute(BASE+"taormina-v3/shore-type.res",out+"shore-type.res")==OK)
	var stage=JSON.parse_string(FileAccess.get_file_as_string(BASE+"taormina-v3/stage.json"))
	var field=load(out+"shore-type.res").get_image();var start=stage.startMetres;var spacing=stage.spacingMetres
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854)
	var coast=preload("res://coast_catalog.gd").new()
	var t=Terrain3D.new();t.vertex_spacing=spacing;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=out+"regions"
	t.material=Terrain3DMaterial.new();t.material.world_background=0;root.add_child(t);t.visible=false
	var mask=Image.load_from_file(BASE+"sicily-original-land.png")
	var changed=0;var max_error=0.
	for y in field.get_height():
		for x in field.get_width():
			var p=Vector3(start[0]+x*spacing,0,start[1]+y*spacing);var h=t.data.get_height(p)
			if h>=12.:continue
			var legacy=frame.local_to_legacy(p);var sample=coast.nearest(Vector2(legacy.x,legacy.z))
			var target=h
			if sample!=null:
				if sample.distance>0.:target=maxf(h,sample.distance*25.)
			else:
				var geo=frame.local_to_geo(p);var mx=clampi(roundi((geo.lon-11.8)*512.),0,mask.get_width()-1);var my=clampi(roundi((38.6-geo.lat)*512.),0,mask.get_height()-1)
				if mask.get_pixel(mx,my).r>.5:target=maxf(h,5.5)
				elif h>=0.:target=-80.
			var edge=minf(minf(x,field.get_width()-1-x),minf(y,field.get_height()-1-y))*spacing
			target=lerpf(h,target,smoothstep(0.,500.,edge))
			if absf(target-h)>.0001:t.data.set_height(p,target);changed+=1;max_error=maxf(max_error,absf(target-h))
		if y%128==0:print("SICILY_GRADED_SHORE row=",y);await process_frame
	for p in stage.verificationSamples:p[2]=t.data.get_height(Vector3(p[0],0,p[1]))
	t.data.save_directory(out+"regions")
	stage.nativeDirectory=out+"regions";stage.sources.erase(BASE+"taormina-v3/shore-type.res")
	stage.sources[out+"shore-type.res"]=FileAccess.get_sha256(out+"shore-type.res")
	stage.sources[BASE+"taormina-v3/manifest.json"]=FileAccess.get_sha256(BASE+"taormina-v3/manifest.json")
	stage["gradedShore"]={"source":"Original beach-classified low shore, positive signed source coast distance <=120 m, native height <12 m","paintedCells":changed,"maximumAuthoredHeightChangeMetres":max_error,"heightRevision":"taormina-v3","description":"Original source coast datum fixed; minimum 2.5 percent rising land grade and original island mask beyond indexed coast prevent DEM/source shoreline disagreement from creating an inland water channel. Authored presentation, not measured relief."}
	FileAccess.open(out+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true))
	print("SICILY_SAND_REVISION_STAGED cells=",changed," maximumHeightError=",max_error);t.free();quit()
