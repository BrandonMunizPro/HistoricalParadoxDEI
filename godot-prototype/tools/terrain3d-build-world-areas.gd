extends SceneTree
## Builds new strategic Terrain3D derivatives for every existing source work area.
const Sources=preload("res://terrain_world_area_sources.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var reports=[]
func _initialize():call_deferred("run")
func run():
	var only=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--area="):only=arg.trim_prefix("--area=")
	for area in Sources.catalog():
		if only!="" and only!=area.id:continue
		var output=Sources.ROOT+area.id+"/"
		# Existing valid generated areas are retained on resume. Rebuild under a new
		# derivative revision when the source or algorithm changes.
		if FileAccess.file_exists(output+"manifest.json"):
			reports.append(Sources.read(output+"manifest.json"));print("AREA_RETAINED ",area.id);continue
		await build(area,output)
		if not FileAccess.file_exists(output+"manifest.json"):
			push_error("Area build did not finish: "+area.id);quit(1);return
	var index={"schemaVersion":1,"status":"strategic_visual_base","metresPerRenderUnit":Sources.METRES_PER_UNIT,"areas":[]}
	for area in Sources.catalog():
		var path=Sources.ROOT+area.id+"/manifest.json"
		if FileAccess.file_exists(path):index.areas.append(Sources.read(path))
	FileAccess.open(Sources.ROOT+"index.json",FileAccess.WRITE).store_string(JSON.stringify(index,"  ",true,true))
	print("WORLD_AREAS_BUILT ",index.areas.size());quit()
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
	FileAccess.open(output+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true))
	print("AREA_BUILT ",area.id," regions=",hashes.size()," land=",land_pixels," settlements=",settlements.size())
	reports.append(report);terrain.free();await process_frame
