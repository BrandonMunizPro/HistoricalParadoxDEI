extends SceneTree
const OUT="res://data/terrain3d/native-regions/ostia-native-coast-v2/"
const SOURCE="res://data/terrain3d/italy-coast/ostia-v3/manifest.json"
func _initialize():
	var camera=Camera3D.new();root.add_child(camera);camera.current=true;call_deferred("run")
func terrain(directory,spacing):
	var t=Terrain3D.new();t.vertex_spacing=spacing;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=directory;root.add_child(t);t.visible=false
	if t.data.get_regions_active().is_empty():t.region_size=1024
	return t
func run():
	assert(not FileAccess.file_exists(OUT+"manifest.json"))
	if "--verify-staged" in OS.get_cmdline_user_args():
		var stage=JSON.parse_string(FileAccess.get_file_as_string(OUT+"stage.json"));var t=terrain(stage.nativeDirectory,8.);var maximum=0.
		for p in stage.verificationSamples:
			var h=t.data.get_surface_height(Vector3(p[0],0,p[1]));assert(is_finite(h));maximum=maxf(maximum,absf(h-p[2]))
		assert(maximum<.002);stage.importChecks=stage.verificationSamples.size();stage.maximumImportErrorMetres=maximum;stage.erase("verificationSamples");stage.nativeHashes={}
		for name in DirAccess.get_files_at(stage.nativeDirectory):
			if name.ends_with(".res"):stage.nativeHashes[name]=FileAccess.get_sha256(stage.nativeDirectory+"/"+name)
		stage.status="cold_verified_native_coast";FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("NATIVE_OSTIA_COLD samples=",stage.importChecks," max=",maximum);t.free();quit();return
	assert(not FileAccess.file_exists(OUT+"stage.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"))
	var source=JSON.parse_string(FileAccess.get_file_as_string(SOURCE));var field=load(source.field).get_image();var bounds=source.fieldBounds
	var frame=preload("res://terrain_coordinate_frame.gd").new(13.5,41.5)
	var original_path="res://data/terrain3d/italy-details/ostia-v1/manifest.json";var original=JSON.parse_string(FileAccess.get_file_as_string(original_path));var old=terrain(original.nativeDirectory,.25);var old_frame=preload("res://terrain_coordinate_frame.gd").new(13.,42.)
	var parent_path="res://data/terrain3d/native-regions/italy_central-v1/manifest.json";var parent_manifest=JSON.parse_string(FileAccess.get_file_as_string(parent_path));var parent=terrain(parent_manifest.nativeDirectory,100.)
	var mask=Image.load_from_file("res://data/regional/land.png")
	var height=Image.create(2048,2048,false,Image.FORMAT_RF);var control=Image.create(2048,2048,false,Image.FORMAT_RF);var shore=Image.create(2048,2048,false,Image.FORMAT_RF)
	var center=frame.geo_to_local(12.235,41.75);var start=Vector2(floorf((center.x-8192.)/8192.)*8192.,floorf((center.z-8192.)/8192.)*8192.);var checks=[];var coast_samples=[]
	for y in 2048:
		for x in 2048:
			var point=Vector3(start.x+x*8.,0,start.y+y*8.);var geo=frame.local_to_geo(point);var uv=(Vector2(point.x,point.z)*.001-Vector2(bounds[0],bounds[1]))/Vector2(bounds[2],bounds[3]);var h=parent.data.get_surface_height(point);var sand=0.;var bits=Terrain3DUtil.enc_auto(h>=0.)
			var old_point=old_frame.geo_to_local(geo.lon,geo.lat)/100.;var old_start=original.startRenderUnits
			var old_rect=Rect2(old_start[0]+.5,old_start[1]+.5,(original.imageSize[0]-4)*.25,(original.imageSize[1]-4)*.25)
			if old_rect.has_point(Vector2(old_point.x,old_point.z)):
				var edge=minf(minf(old_point.x-old_rect.position.x,old_rect.end.x-old_point.x),minf(old_point.z-old_rect.position.y,old_rect.end.y-old_point.z))*100.
				h=lerpf(h,old.data.get_surface_height(old_point)*100.,smoothstep(0.,500.,edge));bits=Terrain3DUtil.enc_auto(h>=0.)
			if uv.x>0. and uv.y>0. and uv.x<1. and uv.y<1.:
				var value=preload("res://environment_rules.gd").sample_image(field,uv);var d=value.r*1000.;sand=clampf(value.b,0.,1.)
				var land=d>=0.
				if absf(d)>220.:land=mask.get_pixel(roundi((geo.lon-6.)*512.),roundi((49.-geo.lat)*512.)).r>.5
				d=absf(d)*(1. if land else -1.)
				if absf(d)<1800.:
					var op=old_frame.geo_to_local(geo.lon,geo.lat)/100.;var raw=old.data.get_surface_height(op)
					if not is_finite(raw):raw=maxf(0.,h)*.01
					raw=maxf(.2,raw*100.)
					var sandy=maxf(minf(5.5,d*.03),raw*smoothstep(0.,600.,d))
					var rocky=maxf(raw,8.*(1.-smoothstep(80.,350.,d)))*smoothstep(0.,24.,d)
					var graded=lerpf(rocky,sandy,sand) if land else -80.*(1.-exp(d/lerpf(60.,200.,sand)))
					var edge=minf(minf(uv.x,1.-uv.x)*bounds[2],minf(uv.y,1.-uv.y)*bounds[3])*1000.
					var tile_edge=minf(minf(x,2047-x),minf(y,2047-y))*8.;h=lerpf(h,graded,smoothstep(0.,500.,minf(edge,tile_edge)))
					bits=Terrain3DUtil.enc_auto(h>=0.)
					if d<120. and sand>.5:bits=Terrain3DUtil.enc_base(1)|Terrain3DUtil.enc_overlay(2)|Terrain3DUtil.enc_blend(roundi(smoothstep(25.,100.,maxf(0.,d))*255.))
					if x%31==0 and y%31==0:coast_samples.append([point.x,point.z,d,sand])
				shore.set_pixel(x,y,Color(sand*(1.-smoothstep(120.,300.,absf(d))),0,0))
			height.set_pixel(x,y,Color(h,0,0));control.set_pixel(x,y,Color(Terrain3DUtil.as_float(bits),0,0))
			if x%31==0 and y%31==0:checks.append([point.x,point.z,h])
		if y%64==0:print("NATIVE_OSTIA_BUILD row=",y);await process_frame
	var t=terrain(OUT+"regions",8.);var maps:Array[Image]=[height,control,null];t.data.import_images(maps,Vector3(start.x,0,start.y));t.data.save_directory(OUT+"regions");ResourceSaver.save(ImageTexture.create_from_image(shore),OUT+"shore-type.res",ResourceSaver.FLAG_COMPRESS)
	var sources={SOURCE:FileAccess.get_sha256(SOURCE),source.field:source.fieldSha256,original_path:FileAccess.get_sha256(original_path),parent_path:FileAccess.get_sha256(parent_path),"res://data/regional/land.png":FileAccess.get_sha256("res://data/regional/land.png"),OUT+"shore-type.res":FileAccess.get_sha256(OUT+"shore-type.res")}
	for name in original.nativeHashes:sources[original.nativeDirectory+"/"+name]=original.nativeHashes[name]
	var stage={"schemaVersion":1,"id":"ostia_coast","frameOriginLonLat":[13.5,41.5],"metresPerRenderUnit":1.,"spacingMetres":8.,"imageSize":[2048,2048],"startMetres":[start.x,start.y],"ownershipRectMetres":[start.x+16.,start.y+16.,16352.,16352.],"nativeDirectory":OUT+"regions","sources":sources,"verificationSamples":checks,"coastSamples":coast_samples,"shoreType":OUT+"shore-type.res","regionCutover":false,"scope":"Actual native 8 m interpolation of existing original Ostia 25 m relief/coast field. Original signed shoreline/shore type retained within 220 m, original land mask beyond. Authored beach/cliff and submerged grading match the Sicily native method; not measured 8 m terrain or bathymetry. Parent blend at edges. No campaign publication."}
	FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));t.free();old.free();parent.free();quit()
