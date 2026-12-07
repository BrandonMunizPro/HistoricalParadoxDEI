extends SceneTree
## Builds new strategic Terrain3D derivatives for every existing source work area.
const Sources=preload("res://terrain_world_area_sources.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var reports=[]
var regional=false
var output_root=Sources.ROOT
var defer_index=false
func _initialize():call_deferred("run")
func run():
	var only=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--area="):only=arg.trim_prefix("--area=")
		if arg=="--regional-v2":regional=true;output_root=Sources.REGIONAL_ROOT
		if arg=="--defer-index":defer_index=true
	var catalog=Sources.regional_catalog() if regional else Sources.catalog()
	var selected=only.split(",",false)
	for id in selected:
		if not catalog.any(func(area):return area.id==id):push_error("Unknown area: "+id);quit(1);return
	for area in catalog:
		if not selected.is_empty() and area.id not in selected:continue
		# Retain the lightweight whole-map overview. Regional density is loaded
		# only after selecting an area; it is never allocated continent-wide.
		# Frozen Italy city edges target v1. Regridding opened a 60.916 m Aricia
		# gap; retain that parent until replacement city-edge blends are verified.
		if regional and area.id in ["world","italy"]:
			print("AREA_BASELINE_RETAINED ",area.id);continue
		var output=output_root+area.id+"/"
		# Existing valid generated areas are retained on resume. Rebuild under a new
		# derivative revision when the source or algorithm changes.
		if FileAccess.file_exists(output+"manifest.json"):
			var saved=Sources.read(output+"manifest.json")
			if not valid_retained_area(area,saved):push_error("Retained area changed; preserve it and use a new derivative revision: "+area.id);quit(1);return
			reports.append(saved);print("AREA_RETAINED ",area.id);continue
		await build(area,output)
		if not FileAccess.file_exists(output+"manifest.json"):
			push_error("Area build did not finish: "+area.id);quit(1);return
	if defer_index:print("WORLD_AREAS_INDEX_DEFERRED ",reports.size());quit();return
	var index={"schemaVersion":1,"status":"strategic_visual_base","metresPerRenderUnit":Sources.METRES_PER_UNIT,"areas":[]}
	for area in catalog:
		var path=output_root+area.id+"/manifest.json"
		if regional and area.id in ["world","italy"]:path=Sources.ROOT+area.id+"/manifest.json"
		if regional and not FileAccess.file_exists(path):path=Sources.ROOT+area.id+"/manifest.json"
		if not FileAccess.file_exists(path):push_error("Missing area manifest: "+area.id);quit(1);return
		index.areas.append(Sources.read(path))
	index["profile"]="regional-v2" if regional else "strategic-v1"
	FileAccess.open(output_root+"index.json",FileAccess.WRITE).store_string(JSON.stringify(index,"  ",true,true))
	print("WORLD_AREAS_BUILT ",index.areas.size());quit()
func valid_retained_area(area,saved):
	if not saved is Dictionary or saved.get("id","")!=area.id or saved.get("bounds",{})!=area.bounds:return false
	if regional and (saved.get("profile","")!="regional-v2" or saved.get("vertexSpacingRenderUnits",0.)!=regional_spacing(area.id)):return false
	if FileAccess.get_sha256("res://data/settlement-presentation.json")!=saved.get("settlementSourceSha256",""):return false
	if saved.get("nativeRegionHashes",{}).is_empty() or saved.get("sources",[]).is_empty():return false
	for name in saved.nativeRegionHashes:
		if FileAccess.get_sha256(saved.dataDirectory+"/"+name)!=saved.nativeRegionHashes[name]:return false
	for source in saved.sources:
		if FileAccess.get_sha256(source.path)!=source.sha256:return false
	return true
func regional_spacing(id):return 24. if id in ["africa","east"] else (4. if id=="sicily" else 8.)
func build(area,output):
	print("AREA_BUILD_BEGIN ",area.id)
	var sampler=Sources.new();sampler.configure(area)
	var b=area.bounds;var frame=Frame.new((b.west+b.east)*.5,(b.south+b.north)*.5)
	var low=Vector2(INF,INF);var high=Vector2(-INF,-INF)
	for i in 33:
		var f=float(i)/32.
		for geo in [Vector2(lerpf(b.west,b.east,f),b.south),Vector2(lerpf(b.west,b.east,f),b.north),Vector2(b.west,lerpf(b.south,b.north,f)),Vector2(b.east,lerpf(b.south,b.north,f))]:
			var p=frame.geo_to_local(geo.x,geo.y)/Sources.METRES_PER_UNIT
			low=low.min(Vector2(p.x,p.z));high=high.max(Vector2(p.x,p.z))
	var spacing=ceilf(maxf(high.x-low.x,high.y-low.y)/1000.)
	if regional:spacing=regional_spacing(area.id)
	assert(spacing<=100. and spacing>=.25,"Area exceeds native spacing contract")
	var start=Vector2(floorf(low.x/(256.*spacing)),floorf(low.y/(256.*spacing)))*256.*spacing
	var width=int(ceilf((high.x-start.x)/spacing/256.))*256
	var height=int(ceilf((high.y-start.y)/spacing/256.))*256
	var heights=Image.create(width,height,false,Image.FORMAT_RF)
	var colors=Image.create(width,height,false,Image.FORMAT_RGBA8)
	var minimum=INF;var maximum=-INF;var land_pixels=0
	for z in height:
		for x in width:
			var p=Vector3(start.x+x*spacing,0,start.y+z*spacing)
			var geo=frame.local_to_geo(p*Sources.METRES_PER_UNIT)
			var on_land=sampler.is_land(geo.lon,geo.lat)
			var elevation=sampler.height_metres(geo.lon,geo.lat) if on_land else -2.
			minimum=minf(minimum,elevation);maximum=maxf(maximum,elevation)
			heights.set_pixel(x,z,Color(elevation/Sources.METRES_PER_UNIT,0,0))
			colors.set_pixel(x,z,sampler.color_at(geo.lon,geo.lat,elevation) if on_land else Color(.035,.15,.22,0.))
			if on_land:land_pixels+=1
		if z%32==0:await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output+"regions"))
	var terrain=Terrain3D.new();terrain.region_size=256;terrain.vertex_spacing=spacing;terrain.collision_mode=0;terrain.material=Terrain3DMaterial.new();terrain.free_editor_textures=false
	terrain.material.world_background=0;terrain.data_directory=output+"regions";root.add_child(terrain)
	var maps:Array[Image]=[heights,null,colors]
	terrain.data.import_images(maps,Vector3(start.x,0,start.y))
	terrain.data.save_directory(output+"regions")
	var hashes={}
	for name in DirAccess.get_files_at(output+"regions"):
		if name.ends_with(".res"):hashes[name]=FileAccess.get_sha256(output+"regions/"+name)
	assert(not hashes.is_empty(),"No native area regions saved")
	var settlements=[]
	for record in Sources.read("res://data/settlement-presentation.json").records:
		if Sources.contains(b,record.lon,record.lat):settlements.append({"id":record.id,"name":record.name,"key":record.get("key",""),"lon":record.lon,"lat":record.lat,"approved":record.approved})
	var report=area.duplicate(true)
	report.merge({"schemaVersion":1,"status":"strategic_visual_base","regionCutover":false,"originLonLat":[frame.origin_lon,frame.origin_lat],"metresPerRenderUnit":Sources.METRES_PER_UNIT,"heightPresentationScale":1.5,"vertexSpacingRenderUnits":spacing,"effectiveVertexSpacingMetres":spacing*Sources.METRES_PER_UNIT,"nativeRegionSize":256,"nativeRegionHashes":hashes,"dataDirectory":output+"regions","imageSize":[width,height],"startRenderUnits":[start.x,start.y],"landPixels":land_pixels,"heightRangeMetres":[minimum,maximum],"sources":sampler.sources,"settlements":settlements,"settlementSourceSha256":FileAccess.get_sha256("res://data/settlement-presentation.json"),"scope":"Native strategic terrain, existing geographic projection and source relief, coastline/sea and identity-preserving labels. Regridded visual derivative, not certified local contacts or campaign publication. Uniform 100 m/render-unit mapping applies to all XYZ; geographic heights remain metres."})
	if regional:
		report["profile"]="regional-v2"
		report["sourceResolutionLimit"]="Native grid density is not measured source resolution. Existing source grids and blending are retained; Italy retains its regional backdrop to preserve existing 25 m city-patch edges. Sicily uses the existing Mediterranean-islands height source."
	FileAccess.open(output+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true))
	print("AREA_BUILT ",area.id," regions=",hashes.size()," land=",land_pixels," settlements=",settlements.size())
	reports.append(report);terrain.free();await process_frame
