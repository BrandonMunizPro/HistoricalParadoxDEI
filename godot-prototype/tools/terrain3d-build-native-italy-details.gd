extends SceneTree
const OUT="res://data/terrain3d/native-regions/italy-central-details-v2/"
const INPUTS={"roma":"res://data/terrain3d/italy-details/roma-v3/manifest.json","ostia":"res://data/terrain3d/italy-coast/ostia-v3/manifest.json","aricia":"res://data/terrain3d/italy-details/aricia-v1/manifest.json"}
func _initialize():
	var camera=Camera3D.new();root.add_child(camera);camera.current=true;call_deferred("run")
func node_for(path,spacing):
	var t=Terrain3D.new();t.vertex_spacing=spacing;t.free_editor_textures=false;t.collision_mode=0;t.data_directory=path;root.add_child(t);t.visible=false
	if t.data.get_regions_active().is_empty():t.region_size=512
	return t
func run():
	assert(not FileAccess.file_exists(OUT+"manifest.json"),"Retain completed derivatives")
	if "--verify-staged" in OS.get_cmdline_user_args():
		var stage=JSON.parse_string(FileAccess.get_file_as_string(OUT+"stage.json"))
		for entry in stage.patches:
			var t=node_for(entry.nativeDirectory,25.);var maximum=0.
			var source=JSON.parse_string(FileAccess.get_file_as_string(entry.sourceManifest));var old_frame=preload("res://terrain_coordinate_frame.gd").new(source.frameOriginLonLat[0],source.frameOriginLonLat[1]);var native_frame=preload("res://terrain_coordinate_frame.gd").new(13.5,41.5)
			var geo=old_frame.local_to_geo(Vector3(source.startRenderUnits[0]*100.+50.,0,source.startRenderUnits[1]*100.+50.));var corner=native_frame.geo_to_local(geo.lon,geo.lat)
			var source_rect=Rect2(corner.x,corner.z,(source.imageSize[0]-4)*25.,(source.imageSize[1]-4)*25.)
			var data_rect=Rect2(entry.startMetres[0]+50.,entry.startMetres[1]+50.,(entry.imageSize[0]-4)*25.,(entry.imageSize[1]-4)*25.);var rect=source_rect.intersection(data_rect)
			entry.ownershipRectMetres=[rect.position.x,rect.position.y,rect.size.x,rect.size.y]
			for p in entry.verificationSamples:maximum=maxf(maximum,absf(t.data.get_surface_height(Vector3(p[0],0,p[1]))-p[2]))
			assert(is_finite(maximum) and maximum<.002);entry.importChecks=entry.verificationSamples.size();entry.maximumImportErrorMetres=maximum;entry.erase("verificationSamples");entry.nativeHashes={}
			for name in DirAccess.get_files_at(entry.nativeDirectory):
				if name.ends_with(".res"):entry.nativeHashes[name]=FileAccess.get_sha256(entry.nativeDirectory+"/"+name)
			print("NATIVE_ITALY_DETAIL_COLD ",entry.id," samples=",entry.importChecks," max=",maximum);t.free()
		stage.status="cold_verified_native_city_patches";FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));quit();return
	assert(not FileAccess.file_exists(OUT+"stage.json"))
	var frame=preload("res://terrain_coordinate_frame.gd").new(13.5,41.5)
	var parent_path="res://data/terrain3d/native-regions/italy_central-v1/manifest.json";var parent_manifest=JSON.parse_string(FileAccess.get_file_as_string(parent_path));var parent=node_for(parent_manifest.nativeDirectory,100.)
	var patches=[];var sources={parent_path:FileAccess.get_sha256(parent_path)}
	for key in INPUTS:
		var path=INPUTS[key];sources[path]=FileAccess.get_sha256(path);var source=JSON.parse_string(FileAccess.get_file_as_string(path))
		var old_frame=preload("res://terrain_coordinate_frame.gd").new(source.frameOriginLonLat[0],source.frameOriginLonLat[1]);var old=node_for(source.nativeDirectory,.25)
		var begin=source.startRenderUnits;var size=source.imageSize
		var old_rect=Rect2(begin[0]+.5,begin[1]+.5,(size[0]-4)*.25,(size[1]-4)*.25)
		var old_center=Vector3(old_rect.get_center().x*100.,0,old_rect.get_center().y*100.);var geo=old_frame.local_to_geo(old_center);var center=frame.geo_to_local(geo.lon,geo.lat)
		# 512-vertex regions keep western Ostia inside the native region map bounds.
		var start=Vector2(floorf(center.x/12800.)*12800.-12800.,floorf(center.z/12800.)*12800.-12800.);var pixels=1024
		var height=Image.create(pixels,pixels,false,Image.FORMAT_RF);var control=Image.create(pixels,pixels,false,Image.FORMAT_RF);var samples=[];var source_count=0
		for y in pixels:
			for x in pixels:
				var point=Vector3(start.x+x*25.,0,start.y+y*25.);geo=frame.local_to_geo(point);var op=old_frame.geo_to_local(geo.lon,geo.lat)/100.;var h=parent.data.get_surface_height(point)
				if old_rect.has_point(Vector2(op.x,op.z)):
					var edge=minf(minf(op.x-old_rect.position.x,old_rect.end.x-op.x),minf(op.z-old_rect.position.y,old_rect.end.y-op.z))*100.
					h=lerpf(h,old.data.get_surface_height(op)*100.,smoothstep(0.,500.,edge));source_count+=1
				height.set_pixel(x,y,Color(h,0,0));control.set_pixel(x,y,Color(Terrain3DUtil.as_float(Terrain3DUtil.enc_auto(h>=0.)),0,0))
				if x%23==0 and y%23==0:samples.append([point.x,point.z,h])
			if y%64==0:await process_frame
		var directory=OUT+key+"/regions";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory));var native=node_for(directory,25.);var maps:Array[Image]=[height,control,null];native.data.import_images(maps,Vector3(start.x,0,start.y));native.data.save_directory(directory)
		patches.append({"id":key,"frameOriginLonLat":[13.5,41.5],"metresPerRenderUnit":1.,"nativeDirectory":directory,"spacingMetres":25.,"startMetres":[start.x,start.y],"imageSize":[pixels,pixels],"sourceManifest":path,"sourceVertices":source_count,"verificationSamples":samples})
		for name in source.nativeHashes:sources[source.nativeDirectory+"/"+name]=source.nativeHashes[name]
		native.free();old.free();print("NATIVE_ITALY_DETAIL_STAGED ",key)
	parent.free();FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify({"schemaVersion":1,"regionCutover":false,"sources":sources,"patches":patches,"scope":"Metre-space derivatives of existing 25 m Roma/Aricia and Ostia coast height assets, reprojected into central Italy frame with 500 m source edge blending. Outside captured source coverage uses the native parent, not invented detail."},"  ",true,true));quit()
