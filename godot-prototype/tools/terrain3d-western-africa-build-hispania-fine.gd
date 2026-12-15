extends SceneTree
var OUT=""
var config={}
var config_path=""
var SOURCE=""
var PARENT=""
const Frame=preload("res://terrain_coordinate_frame.gd")
var frame
var nearest_helper=preload("res://tools/terrain3d-build-sicily-native.gd").new()
var dem:PackedFloat32Array
var dem_width=0
var dem_height=0
var dem_first=PackedFloat64Array()
var dem_step=PackedFloat64Array()
func _initialize():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--config="):config_path=arg.trim_prefix("--config=")
	assert(not config_path.is_empty(),"Explicit bounded coast configuration required")
	config=read(config_path);OUT=config.output;SOURCE=OUT+"source/manifest.json";PARENT=config.parentManifest;frame=Frame.new(config.frameOriginLonLat[0],config.frameOriginLonLat[1])
	var camera=Camera3D.new();root.add_child(camera);camera.current=true;call_deferred("run")
func read(path):return JSON.parse_string(FileAccess.get_file_as_string(path))
func terrain(directory,spacing):
	var t=Terrain3D.new();t.vertex_spacing=spacing;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=directory;root.add_child(t);t.visible=false
	if t.data.get_regions_active().is_empty():t.region_size=int(config.nativeRegionSize)
	return t
func join_dem(source):
	var west=INF;var east=-INF;var north=-INF;var south=INF;dem_step=PackedFloat64Array(source.layers[0].pixelStepLonLat)
	for layer in source.layers:
		assert(absf(layer.pixelStepLonLat[0]-dem_step[0])<1e-9 and absf(layer.pixelStepLonLat[1]-dem_step[1])<1e-9)
		west=minf(west,layer.firstSampleLonLat[0]);east=maxf(east,layer.firstSampleLonLat[0]+(layer.width-1)*dem_step[0]);north=maxf(north,layer.firstSampleLonLat[1]);south=minf(south,layer.firstSampleLonLat[1]+(layer.height-1)*dem_step[1])
	dem_first=PackedFloat64Array([west,north]);dem_width=roundi((east-west)/dem_step[0])+1;dem_height=roundi((south-north)/dem_step[1])+1;dem.resize(dem_width*dem_height);dem.fill(NAN)
	var maximum=0.;var overlap=0
	for layer in source.layers:
		assert(FileAccess.get_sha256(layer.path)==layer.sha256);var values=FileAccess.get_file_as_bytes(layer.path).to_float32_array();var row=roundi((layer.firstSampleLonLat[1]-north)/dem_step[1]);var col=roundi((layer.firstSampleLonLat[0]-west)/dem_step[0]);var w=int(layer.width)
		for y in int(layer.height):
			for x in w:
				var i=(row+y)*dem_width+col+x;var h=values[y*w+x]
				if is_finite(dem[i]):maximum=maxf(maximum,absf(dem[i]-h));overlap+=1
				dem[i]=h
	for h in dem:assert(is_finite(h),"Joined original DEM must not contain holes")
	assert(maximum<.01,"Original point-lattice tile seam changed")
	return {"overlapSamples":overlap,"maximumSharedPointDifferenceMetres":maximum,"width":dem_width,"height":dem_height}
func relief(geo):
	var px=(geo.lon-dem_first[0])/dem_step[0];var py=(geo.lat-dem_first[1])/dem_step[1]
	if px<0. or py<0. or px>=dem_width-1 or py>=dem_height-1:return NAN
	var x=int(px);var y=int(py);var u=px-x;var v=py-y
	return lerpf(lerpf(dem[y*dem_width+x],dem[y*dem_width+x+1],u),lerpf(dem[(y+1)*dem_width+x],dem[(y+1)*dem_width+x+1],u),v)*1.5
var lake_grading:PackedFloat32Array
var lake_nodes=0
var egypt_alluvium=Image.load_from_file("res://data/egypt/alluvium.png")
var habitat_blends:PackedByteArray
func cyrenaica_controls(x,y,height):
	return Terrain3DUtil.enc_base(0 if height>120. else 1)|Terrain3DUtil.enc_overlay(2)|Terrain3DUtil.enc_blend(int(habitat_blends[y*int(config.imageSize[0])+x]))

func expected_regions():
	var start=config.startMetres;var size=config.imageSize;var cell=float(config.nativeRegionSize)*8.
	return (floori((start[0]+(size[0]-1)*8.)/cell)-floori(start[0]/cell)+1)*(floori((start[1]+(size[1]-1)*8.)/cell)-floori(start[1]/cell)+1)
func run():
	if FileAccess.file_exists(OUT+"manifest.json"):push_error("Retain completed regional native coast");quit(1);return
	if "--verify-staged" in OS.get_cmdline_user_args():
		var stage=read(OUT+"stage.json");var native=terrain(stage.nativeDirectory,8.);var maximum=0.
		for p in stage.verificationSamples:
			var h=native.data.get_surface_height(Vector3(p[0],0,p[1]));assert(is_finite(h));maximum=maxf(maximum,absf(h-p[2]))
		assert(maximum<.002);stage.importChecks=stage.verificationSamples.size();stage.maximumImportErrorMetres=maximum;stage.erase("verificationSamples");stage.nativeHashes={}
		var catalog=read("res://data/world-coasts/manifest.json")
		for chunk in catalog.chunks:stage.sources["res://data/world-coasts/"+chunk.file]=FileAccess.get_sha256("res://data/world-coasts/"+chunk.file)
		for name in DirAccess.get_files_at(stage.nativeDirectory):
			if name.ends_with(".res"):stage.nativeHashes[name]=FileAccess.get_sha256(stage.nativeDirectory+"/"+name)
		assert(stage.nativeHashes.size()==expected_regions());stage.status="cold_verified_native_coast";FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("REGION_NATIVE_COLD checks=",stage.importChecks," max=",maximum);native.free();nearest_helper.free();quit();return
	assert(not FileAccess.file_exists(OUT+"stage.json"))
	habitat_blends=FileAccess.get_file_as_bytes("res://../.runtime/terrain3d/"+config.id+"-wet.r8");assert(habitat_blends.size()==int(config.imageSize[0])*int(config.imageSize[1]))
	if config.id=="numidia_east_lake":lake_grading=FileAccess.get_file_as_bytes("res://../.runtime/terrain3d/numidia-east-lake-grading-v2.rf").to_float32_array();assert(lake_grading.size()==int(config.imageSize[0])*int(config.imageSize[1]))
	var source=read(SOURCE);var join=join_dem(source);var mask_meta=read(OUT+"coast/manifest.json");var mask=FileAccess.get_file_as_bytes(OUT+"coast/land.r8")
	assert(FileAccess.get_sha256(config.get("sourceBuildConfig",config_path))==source.configSha256,"Original crop configuration must remain bound")
	assert(FileAccess.get_sha256(OUT+"coast/land.r8")==mask_meta.maskSha256)
	var start=Vector2(mask_meta.startMetres[0],mask_meta.startMetres[1]);var width=int(mask_meta.imageSize[0]);var height=int(mask_meta.imageSize[1]);var parent_manifest=read(PARENT);var parent=terrain(parent_manifest.nativeDirectory,100.)
	var coast=preload("res://coast_catalog.gd").new();var field=Image.create(width/4+1,height/4+1,false,Image.FORMAT_RGBF)
	for y in field.get_height():
		for x in field.get_width():
			var p=Vector3(start.x+x*32.,0,start.y+y*32.);var legacy=frame.local_to_legacy(p);var nearest=nearest_helper.source_nearest(coast,Vector2(legacy.x,legacy.z));var value=Color(2000.,0.,0.)
			if nearest!=null:
				var inward=nearest.coast_point+nearest.normal*.3;var shore=relief(Frame.unproject_precise(inward.x,inward.y))
				if not is_finite(shore):shore=maxf(0.,parent.data.get_surface_height(p))
				value=Color(absf(nearest.distance)*1000.,minf(nearest.beach,1.-smoothstep(25.,85.,shore)),maxf(0.,shore))
			field.set_pixel(x,y,value)
		if y%32==0:print("REGION_NATIVE_COAST_FIELD row=",y,"/",field.get_height());await process_frame
	var heights=Image.create(width,height,false,Image.FORMAT_RF);var control=Image.create(width,height,false,Image.FORMAT_RF);var shore_type=Image.create(width,height,false,Image.FORMAT_RF)
	var samples=[];var coast_samples=[];var fallbacks=0;var minimum=INF;var maximum=-INF;var land_count=0
	for y in height:
		for x in width:
			var p=Vector3(start.x+x*8.,0,start.y+y*8.);var geo=frame.local_to_geo(p);var land=mask[y*width+x]>127;var raw=relief(geo)
			if not is_finite(raw):raw=parent.data.get_surface_height(p);fallbacks+=1
			raw=maxf(.2,raw);var value=preload("res://environment_rules.gd").sample_image(field,Vector2(float(x)/(width),float(y)/(height)));var d=value.r;var sand=value.g;var inland=value.b
			# Keep precise segment distance in the actual coast strip. The 32 m
			# classification field bounds work farther inland/offshore.
			if d<96.:
				var legacy=frame.local_to_legacy(p);var nearest=nearest_helper.source_nearest(coast,Vector2(legacy.x,legacy.z))
				if nearest!=null:d=absf(nearest.distance)*1000.
			d*=1. if land else -1.
			var h=maxf(5.5,raw) if land else -80.
			if absf(d)<1999.:
				if land:
					var sandy=maxf(minf(5.5,d*.03),raw*smoothstep(0.,600.,d));var rocky=maxf(raw,clampf(inland*.35,8.,55.)*(1.-smoothstep(80.,350.,d)))*smoothstep(0.,24.,d);h=lerpf(rocky,sandy,sand)
				else:h=-80.*(1.-exp(d/lerpf(60.,200.,sand)))
			var edge=minf(minf(x,width-1-x),minf(y,height-1-y))*8.;
			if edge<500.:h=lerpf(parent.data.get_surface_height(Vector3(clampf(p.x,-204800.,204600.),0.,clampf(p.z,-204800.,204600.))),h,smoothstep(0.,500.,edge))
			if not lake_grading.is_empty():
				var grading=lake_grading[y*width+x]
				if grading>0.:h=2.-25.*smoothstep(0.,100.,grading-1.);lake_nodes+=1
				elif grading<0.:h=maxf(2.15,2.15+(h-2.15)*smoothstep(0.,150.,-grading-1.));lake_nodes+=1
			var bits=cyrenaica_controls(x,y,h) if land else Terrain3DUtil.enc_base(0)
			if land and d<120. and sand<.4:bits&=~Terrain3DUtil.enc_base(31)
			if d<120. and sand>.5 and h<12.:bits=Terrain3DUtil.enc_base(1)|Terrain3DUtil.enc_overlay(2)|Terrain3DUtil.enc_blend(roundi(smoothstep(25.,100.,maxf(0.,d))*255.))
			heights.set_pixel(x,y,Color(h,0,0));control.set_pixel(x,y,Color(Terrain3DUtil.as_float(bits),0,0));shore_type.set_pixel(x,y,Color(sand*(1.-smoothstep(120.,300.,absf(d))),0,0))
			assert(is_finite(h),"Fine height and parent-edge blend must be finite before import");minimum=minf(minimum,h);maximum=maxf(maximum,h)
			if land:land_count+=1
			if x%63==0 and y%63==0:samples.append([p.x,p.z,h])
			if x%31==0 and y%31==0 and absf(d)<300.:coast_samples.append([p.x,p.z,d,sand,edge])
		if y%64==0:print("REGION_NATIVE_COAST_BUILD row=",y,"/",height);await process_frame
	assert(fallbacks==0,"Original DEM must cover the entire fine terrain")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"));var native=terrain(OUT+"regions",8.);var maps:Array[Image]=[heights,control,null];native.data.import_images(maps,Vector3(start.x,0,start.y));assert(native.data.get_regions_active().size()==expected_regions(),"Actual imported native region count must match the complete fine grid");native.data.save_directory(OUT+"regions")
	var smooth_field=shore_type.duplicate();smooth_field.resize(width/16,height/16,Image.INTERPOLATE_LANCZOS);smooth_field.resize(width,height,Image.INTERPOLATE_CUBIC);ResourceSaver.save(ImageTexture.create_from_image(smooth_field),OUT+"shore-type.res",ResourceSaver.FLAG_COMPRESS)
	var sources={config_path:FileAccess.get_sha256(config_path),PARENT:FileAccess.get_sha256(PARENT),SOURCE:FileAccess.get_sha256(SOURCE),OUT+"coast/manifest.json":FileAccess.get_sha256(OUT+"coast/manifest.json"),OUT+"coast/land.r8":FileAccess.get_sha256(OUT+"coast/land.r8"),OUT+"coast/rings.json":FileAccess.get_sha256(OUT+"coast/rings.json"),OUT+"shore-type.res":FileAccess.get_sha256(OUT+"shore-type.res"),"res://data/world-coasts/manifest.json":FileAccess.get_sha256("res://data/world-coasts/manifest.json")}
	sources["res://data/egypt/alluvium.png"]=FileAccess.get_sha256("res://data/egypt/alluvium.png");sources["res://data/egypt/alluvium-rules.json"]=FileAccess.get_sha256("res://data/egypt/alluvium-rules.json")
	for path in ["res://tools/terrain3d-western-africa-fine-habitat.mjs","res://native_western_africa_habitat.gd","res://native_africa_habitat.gd","res://data/africa_maghreb_east/oases.png","res://data/africa-regions.json"]:sources[path]=FileAccess.get_sha256(path)
	for path in ["res://tools/terrain3d-numidia-east-lake-grading-v2.mjs","res://tools/terrain3d-lake-raster.mjs","res://native_punic_africa_frontier_habitat.gd","res://data/terrain3d/native-regions/hispania-south-parent-v1/lakes.json","res://data/mediterranean_islands/oases.png","res://data/mediterranean_islands/coverage.png","res://frontier_regions.gd","res://tools/terrain3d-western-africa-build-hispania-fine.gd"]:sources[path]=FileAccess.get_sha256(path)
	for layer in source.layers:sources[layer.path]=layer.sha256
	if config.has("sourceBuildConfig"):sources[config.sourceBuildConfig]=FileAccess.get_sha256(config.sourceBuildConfig)
	for chunk in coast.chunks:sources["res://data/world-coasts/"+coast.manifest.chunks[chunk].file]=FileAccess.get_sha256("res://data/world-coasts/"+coast.manifest.chunks[chunk].file)
	for name in ["cells.bin","indices.bin"]:sources["res://data/world-coasts/"+name]=FileAccess.get_sha256("res://data/world-coasts/"+name)
	sources["res://data/africa_tripolitania/oases.png"]=FileAccess.get_sha256("res://data/africa_tripolitania/oases.png")
	for path in ["res://tools/terrain3d-western-africa-sources.mjs","res://hispania_regions.gd","res://data/hispania-region.json","res://data/hispania/oases.png","res://data/africa_maghreb_west/oases.png"]:sources[path]=FileAccess.get_sha256(path)
	var stage={"schemaVersion":1,"id":config.id,"frameOriginLonLat":config.frameOriginLonLat,"metresPerRenderUnit":1.,"spacingMetres":8.,"nativeRegionSize":config.nativeRegionSize,"imageSize":[width,height],"startMetres":[start.x,start.y],"ownershipRectMetres":[start.x+16.,start.y+16.,minf((width-4)*8.,204600.-start.x-16.),(height-4)*8.],"nativeDirectory":OUT+"regions","shoreType":OUT+"shore-type.res","sources":sources,"verificationSamples":samples,"coastSamples":coast_samples,"landPixels":land_count,"heightRangeMetres":[minimum,maximum],"authoredLakeGradingNodes":lake_nodes,"sourceFallbacks":fallbacks,"sourceJoin":join,"regionCutover":false,"scope":"Actual metre-native regional coast at 8 m interpolation of original GLO-30 samples, closed original coast rings for exact land containment, same accepted Sicily high-coast/sand/submerged grading and 500 m parent edge blend. Authored relief/bathymetric presentation, not measured 8 m terrain or ancient bare earth. Shared private visual authority; no gameplay cutover."}
	FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("REGION_NATIVE_COAST_STAGED source_fallbacks=",fallbacks," height=",[minimum,maximum]);native.free();parent.free();nearest_helper.free();quit()
