extends SceneTree
## Immutable regrid of the qualified donor into the ORIGINAL POC shared frame.
const OUT="res://data/terrain3d/poc-italy/ostia-shared-v2/"
const SPACING=16.
const DONOR="res://data/terrain3d/native-regions/ostia-native-coast-v2/manifest.json"
const RUNTIME="res://data/terrain3d/poc-sicily/v30/runtime.json"
const FRAME=preload("res://terrain_coordinate_frame.gd")
var started=0
func _initialize():call_deferred("run")
func terrain(directory,size,spacing=8.):
	var t=Terrain3D.new();t.visible=false;t.collision_mode=0;t.free_editor_textures=false
	t.region_size=size;t.vertex_spacing=spacing;t.material=Terrain3DMaterial.new();t.assets=Terrain3DAssets.new()
	if not directory.is_empty():t.data_directory=directory
	root.add_child(t)
	if t.data.get_region_count()==0:t.region_size=size
	t.vertex_spacing=spacing
	return t
func checked(value,message):
	if not value:push_error(message);quit(1)
	return value
func run():
	started=Time.get_ticks_msec()
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	if not checked(not FileAccess.file_exists(OUT+"manifest.json"),"Retain completed derivative; choose a new revision"):return
	if "--verify-staged" in OS.get_cmdline_user_args():await verify();return
	if not checked(not FileAccess.file_exists(OUT+"stage.json"),"Retain staged derivative; cold-verify it or choose a new revision"):return
	var donor=JSON.parse_string(FileAccess.get_file_as_string(DONOR));var runtime=JSON.parse_string(FileAccess.get_file_as_string(RUNTIME));var sources={}
	for path in [DONOR,RUNTIME,"res://terrain_coordinate_frame.gd","res://tools/poc-italy-build-ostia-shared.gd"]:sources[path]=FileAccess.get_sha256(path)
	for path in donor.sources:
		if not checked(FileAccess.get_sha256(path)==donor.sources[path],"Donor lineage changed: "+path):return
		sources[path]=donor.sources[path]
	for name in donor.nativeHashes:
		var path=donor.nativeDirectory+"/"+name
		if not checked(FileAccess.get_sha256(path)==donor.nativeHashes[name],"Donor terrain changed: "+path):return
		sources[path]=donor.nativeHashes[name]
	var old_frame=FRAME.new(donor.frameOriginLonLat[0],donor.frameOriginLonLat[1]);var frame=FRAME.new(runtime.frameOriginLonLat[0],runtime.frameOriginLonLat[1])
	var offset=Vector2((old_frame.origin_projected_km[0]-frame.origin_projected_km[0])*1000.,(old_frame.origin_projected_km[1]-frame.origin_projected_km[1])*1000.)
	var source_start=Vector2(donor.startMetres[0],donor.startMetres[1]);var source_end=source_start+Vector2(donor.imageSize[0]-1,donor.imageSize[1]-1)*8.
	var begin=Vector2(floorf((source_start.x+offset.x)/SPACING)*SPACING,floorf((source_start.y+offset.y)/SPACING)*SPACING)
	var end=Vector2(ceilf((source_end.x+offset.x)/SPACING)*SPACING,ceilf((source_end.y+offset.y)/SPACING)*SPACING)
	var dimensions=Vector2i(roundi((end.x-begin.x)/SPACING)+1,roundi((end.y-begin.y)/SPACING)+1)
	var low=Vector2i(floori(begin.x/(2048.*SPACING)),floori(begin.y/(2048.*SPACING)));var high=Vector2i(floori(end.x/(2048.*SPACING)),floori(end.y/(2048.*SPACING)))
	if not checked(low.x>=-16 and low.y>=-16 and high.x<=15 and high.y<=15,"Target exceeds installed native region map"):return
	var source=terrain(donor.nativeDirectory,1024);var source_maps={}
	for region in source.data.get_regions_active():source_maps[region.location]={"control":region.get_control_map(),"color":region.get_color_map()}
	var height=Image.create(dimensions.x,dimensions.y,false,Image.FORMAT_RF)
	var control=Image.create(dimensions.x,dimensions.y,false,Image.FORMAT_RF)
	var color=Image.create(dimensions.x,dimensions.y,false,Image.FORMAT_RGBA8)
	var shore=Image.create(dimensions.x,dimensions.y,false,Image.FORMAT_R8);var old_shore=load(donor.shoreType).get_image();var checks=[];var clamped=0
	for y in dimensions.y:
		for x in dimensions.x:
			var point=Vector3(begin.x+x*SPACING,0.,begin.y+y*SPACING);var q=Vector2(point.x,point.z)-offset
			# The installed triangle sampler needs the next vertex. Its terminal
			# edge is outside the donor's 16 m ownership inset; keep guard-only
			# padding on the last valid interpolation cell.
			var bounded=q.clamp(source_start,source_end-Vector2.ONE*8.)
			if bounded!=q:clamped+=1
			var h=source.data.get_surface_height(Vector3(bounded.x,0.,bounded.y))
			if not checked(is_finite(h),"Nonfinite donor sample at "+str(bounded)):source.free();return
			var vertex=Vector2i(roundi(bounded.x/8.),roundi(bounded.y/8.));var loc=Vector2i(floori(float(vertex.x)/1024.),floori(float(vertex.y)/1024.));var pixel=vertex-loc*1024
			if not checked(source_maps.has(loc),"Missing donor region at "+str(loc)):source.free();return
			var maps=source_maps[loc];height.set_pixel(x,y,Color(h,0,0));control.set_pixel(x,y,maps.control.get_pixelv(pixel))
			color.set_pixel(x,y,maps.color.get_pixelv(pixel) if maps.color!=null and not maps.color.is_empty() else Color(1,1,1,.5))
			var sp=Vector2i(roundi((bounded.x-source_start.x)/8.),roundi((bounded.y-source_start.y)/8.));shore.set_pixel(x,y,Color(old_shore.get_pixelv(sp).r,0,0))
			if x%32==0 and y%32==0:checks.append([point.x,point.z,h])
		if y%128==0:print("POC_ITALY_REGRID row=",y,"/",dimensions.y);await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"))
	var target=terrain("",2048,SPACING);var maps:Array[Image]=[height,control,color]
	target.data.import_images(maps,Vector3(begin.x,0.,begin.y));target.data.save_directory(OUT+"regions")
	if not checked(target.data.get_region_count()>0 and target.data.get_region_count()<=4,"Regrid has no regions or exceeds four-region bound"):target.free();source.free();return
	ResourceSaver.save(ImageTexture.create_from_image(shore),OUT+"shore-type.res",ResourceSaver.FLAG_COMPRESS)
	var r=donor.ownershipRectMetres;var rect=Rect2(r[0]+offset.x,r[1]+offset.y,r[2],r[3]);var bounds={"west":180.,"east":-180.,"south":90.,"north":-90.}
	for px in [rect.position.x,rect.end.x]:
		for pz in [rect.position.y,rect.end.y]:
			var geo=frame.local_to_geo(Vector3(px,0.,pz));bounds.west=minf(bounds.west,geo.lon);bounds.east=maxf(bounds.east,geo.lon);bounds.south=minf(bounds.south,geo.lat);bounds.north=maxf(bounds.north,geo.lat)
	var stage={"schemaVersion":1,"id":"ostia-poc-shared-v2","status":"staged_for_cold_verification","frameOriginLonLat":runtime.frameOriginLonLat,"metresPerRenderUnit":1.,"nativeRegionSize":2048,"spacingMetres":SPACING,"imageSize":[dimensions.x,dimensions.y],"startMetres":[begin.x,begin.y],"ownershipRectMetres":[rect.position.x,rect.position.y,rect.size.x,rect.size.y],"bounds":bounds,"nativeDirectory":OUT+"regions","shoreType":OUT+"shore-type.res","sourceOffsetMetres":[offset.x,offset.y],"sources":sources,"verificationSamples":checks,"clampedGuardSamples":clamped,"maximumNativeResident":4,"nativeRegionCount":target.data.get_region_count(),"rawMapBytes":target.data.get_region_count()*2048*2048*12,"buildWallMs":Time.get_ticks_msec()-started,"regionCutover":false,"scope":"Resample existing qualified 8 m Ostia donor to 16 m native samples into the actual original POC shared metre frame. Control/colour/shore labels retain nearest donor vertices; heights use installed native interpolation. Exterior guard samples clamp to the valid donor interpolation boundary, outside its retained ownership inset. Not measured 8 m survey, current-POC contact parity, rendered integration or whole-Italy completion."}
	FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true))
	var archive=OUT+"source/poc-italy-build-ostia-shared.gd.txt";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(archive.get_base_dir()));FileAccess.open(archive,FileAccess.WRITE).store_buffer(FileAccess.get_file_as_bytes("res://tools/poc-italy-build-ostia-shared.gd"))
	print("POC_ITALY_REGRID_STAGED regions=",target.data.get_region_count()," checks=",checks.size()," ms=",stage.buildWallMs)
	target.free();source.free();quit()
func verify():
	var stage=JSON.parse_string(FileAccess.get_file_as_string(OUT+"stage.json"))
	for path in stage.sources:
		if not checked(FileAccess.get_sha256(path)==stage.sources[path],"Staged source changed: "+path):return
	var target=terrain(stage.nativeDirectory,2048,stage.spacingMetres);var maximum=0.
	for p in stage.verificationSamples:
		var h=target.data.get_surface_height(Vector3(p[0],0.,p[1]))
		if not checked(is_finite(h),"Cold regrid height is not finite"):target.free();return
		maximum=maxf(maximum,absf(h-p[2]))
	if not checked(maximum<.002,"Cold regrid height differs by "+str(maximum)+" m"):target.free();return
	stage.importChecks=stage.verificationSamples.size();stage.maximumImportErrorMetres=maximum;stage.erase("verificationSamples");stage.nativeHashes={}
	for name in DirAccess.get_files_at(stage.nativeDirectory):
		if name.ends_with(".res"):stage.nativeHashes[name]=FileAccess.get_sha256(stage.nativeDirectory+"/"+name)
	stage.sources[stage.shoreType]=FileAccess.get_sha256(stage.shoreType);stage.status="cold_verified_original_poc_shared_frame";stage.coldVerificationWallMs=Time.get_ticks_msec()-started
	FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true))
	print("POC_ITALY_REGRID_COLD_PASS checks=",stage.importChecks," max_metres=",maximum," regions=",target.data.get_region_count())
	target.free();quit()
