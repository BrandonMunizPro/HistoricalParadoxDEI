extends SceneTree
const BASE="res://data/terrain3d/sicily-native/"
const Frame=preload("res://terrain_coordinate_frame.gd")
var frame=Frame.new(15.305,37.854)
var camera:Camera3D
var near_cache={}
var segment_cache={}
func source_nearest(coast,point):
	var key=Vector2i(floori(point.x),floori(point.y))
	if not near_cache.has(key):
		var ids={}
		for dy in range(-2,3):
			for dx in range(-2,3):
				for id in coast.ids_at(Vector2(key+Vector2i(dx,dy))):ids[id]=true
		near_cache[key]=ids.keys()
	var best=4.;var result=null
	for id in near_cache[key]:
		if not segment_cache.has(id):segment_cache[id]=coast.segment(id)
		var a=segment_cache[id];var first=Vector2(a[0],a[1]);var tangent=Vector2(a[2],a[3])-first
		var delta=point-first-tangent*clampf((point-first).dot(tangent)/tangent.length_squared(),0.,1.)
		var ds=delta.length_squared()
		if ds<best:
			best=ds;result={"distance":sqrt(ds)*signf(delta.dot(Vector2(a[4],a[5]))),"beach":a[8],"rock":a[9],"normal":Vector2(a[4],a[5]),"coast_point":point-delta}
	return result
func dem_height(geo,source,values):
	var px=clampf((geo.lon-source.firstSampleLonLat[0])/source.pixelStepLonLat[0],0.,source.width-1.00001)
	var py=clampf((geo.lat-source.firstSampleLonLat[1])/source.pixelStepLonLat[1],0.,source.height-1.00001)
	var ix=int(px);var iy=int(py);var w=int(source.width)
	return lerpf(lerpf(values[iy*w+ix],values[iy*w+ix+1],px-ix),lerpf(values[(iy+1)*w+ix],values[(iy+1)*w+ix+1],px-ix),py-iy)*1.5
func _initialize():call_deferred("run")
func read(path):return JSON.parse_string(FileAccess.get_file_as_string(path))
func make_terrain(directory,spacing,size):
	var t=Terrain3D.new();t.vertex_spacing=spacing;t.collision_mode=0;t.free_editor_textures=false
	t.material=Terrain3DMaterial.new();t.material.world_background=0;t.data_directory=directory
	root.add_child(t)
	if t.data.get_regions_active().is_empty():t.region_size=size
	t.set_camera(camera);t.visible=false;return t
func pixel(lon,lat):return Vector2i(roundi((lon-6.)*512.),roundi((49.-lat)*512.))
func make_island_mask():
	if FileAccess.file_exists(BASE+"sicily-original-land.png"):
		return {"image":Image.load_from_file(BASE+"sicily-original-land.png"),"origin":pixel(11.8,38.6)}
	var full=Image.load_from_file("res://data/regional/land.png")
	var corner=pixel(11.8,38.6);var size=pixel(15.8,36.4)-corner+Vector2i.ONE
	var crop=full.get_region(Rect2i(corner,size));crop.convert(Image.FORMAT_R8)
	var data=crop.get_data();var seen=PackedByteArray();seen.resize(data.size())
	var seed=pixel(14.,37.6)-corner;var first=seed.y*size.x+seed.x
	assert(data[first]>127,"Sicily seed must be original land")
	var queue=PackedInt32Array([first]);seen[first]=255;var cursor=0
	while cursor<queue.size():
		var id=queue[cursor];cursor+=1;var x=id%size.x;var y=id/size.x
		for q in [Vector2i(x-1,y),Vector2i(x+1,y),Vector2i(x,y-1),Vector2i(x,y+1)]:
			if q.x<0 or q.y<0 or q.x>=size.x or q.y>=size.y:continue
			var index=q.y*size.x+q.x
			if seen[index]==0 and data[index]>127:seen[index]=255;queue.append(index)
		if cursor%50000==0:await process_frame
	var mask=Image.create_from_data(size.x,size.y,false,Image.FORMAT_R8,seen)
	assert(mask.save_png(BASE+"sicily-original-land.png")==OK)
	print("SICILY_ORIGINAL_COMPONENT pixels=",queue.size());return {"image":mask,"origin":corner,"pixels":queue.size()}
func on_island(mask,lon,lat):
	var q=pixel(lon,lat)-mask.origin
	return q.x>=0 and q.y>=0 and q.x<mask.image.get_width() and q.y<mask.image.get_height() and mask.image.get_pixelv(q).r>.5
func run():
	var fine="--fine" in OS.get_cmdline_user_args();var verify="--verify-staged" in OS.get_cmdline_user_args()
	var revision="v1"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="):revision=arg.trim_prefix("--revision=")
	assert(revision in ["v1","v2","v3","v4","v5","v6","v7"])
	var parent_revision="v2" if revision in ["v5","v6","v7"] else revision
	var output=BASE+(("taormina-" if fine else "sicily-")+revision+"/")
	if FileAccess.file_exists(output+"manifest.json"):push_error("Completed native Sicily derivative retained; use a new revision");quit(1);return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output+"regions"))
	camera=Camera3D.new();camera.position=Vector3(0,2000,2000);root.add_child(camera);camera.current=true
	if verify:
		var stage=read(output+"stage.json");var t=make_terrain(output+"regions",stage.spacingMetres,stage.nativeRegionSize)
		for i in 3:await process_frame
		var maximum=0.
		for p in stage.verificationSamples:
			var actual=t.data.get_surface_height(Vector3(p[0],0,p[1]))
			assert(is_finite(actual),"Native Sicily sample is a hole")
			maximum=maxf(maximum,absf(actual-p[2]))
		assert(maximum<.002,"Native Sicily cold import changed height positions")
		var hashes={}
		for name in DirAccess.get_files_at(output+"regions"):
			if name.ends_with(".res"):hashes[name]=FileAccess.get_sha256(output+"regions/"+name)
		assert(hashes.size()==int(stage.expectedRegions),"Native region census changed")
		stage.erase("verificationSamples");stage["nativeHashes"]=hashes;stage["importChecks"]=read(output+"stage.json").verificationSamples.size();stage["maximumImportErrorMetres"]=maximum
		stage["regionCutover"]=false;stage["status"]="native_geometry_review_candidate"
		FileAccess.open(output+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true))
		print("SICILY_NATIVE_COLD_VERIFIED ",JSON.stringify({"fine":fine,"regions":hashes.size(),"checks":stage.importChecks,"maximumErrorMetres":maximum}));t.free();quit();return
	if FileAccess.file_exists(output+"stage.json"):push_error("Staged native data already exist; cold verify them");quit(1);return
	var spacing=8. if fine else 100.;var size=(1024 if revision in ["v2","v5","v6","v7"] else 512) if fine else 1024
	var width=(2048 if revision in ["v2","v5","v6","v7"] else 1024) if fine else 4096;var height=width if fine else 3072
	var start=Vector2(-width*spacing*.5,-height*spacing*.5) if fine else Vector2(-307200,-102400)
	var heights=Image.create(width,height,false,Image.FORMAT_RF)
	var control=Image.create(width,height,false,Image.FORMAT_RF)
	var shore_type=Image.create(width,height,false,Image.FORMAT_RF) if fine else null
	control.fill(Color(Terrain3DUtil.as_float(Terrain3DUtil.enc_auto(true)),0,0))
	var exact_land=FileAccess.get_file_as_bytes(BASE+"source-coast-v1/land.r8") if revision=="v7" else PackedByteArray()
	var samples=[];var coast_samples=[];var land_pixels=0;var min_h=INF;var max_h=-INF
	var sampler=preload("res://terrain_world_area_sources.gd").new();sampler.configure({"id":"sicily","sourceSection":"mediterranean_islands"})
	var mask;var coast;var source;var values:PackedFloat32Array;var parent
	if fine:
		assert(FileAccess.file_exists(BASE+"sicily-"+parent_revision+"/manifest.json"),"Cold-verified Sicily parent required")
		mask=await make_island_mask()
		parent=make_terrain(BASE+"sicily-"+parent_revision+"/regions",100.,1024)
		coast=preload("res://coast_catalog.gd").new();source=read(BASE+"taormina-v1/source/manifest.json").layers[0]
		assert(FileAccess.get_sha256(source.path)==source.sha256)
		values=FileAccess.get_file_as_bytes(source.path).to_float32_array()
	else:mask=await make_island_mask()
	for z in height:
		for x in width:
			var point=Vector3(start.x+x*spacing,0,start.y+z*spacing);var geo=frame.local_to_geo(point)
			var h=-80.;var land=false
			if fine:
				var px=clampf((geo.lon-source.firstSampleLonLat[0])/source.pixelStepLonLat[0],0.,source.width-1.00001)
				var py=clampf((geo.lat-source.firstSampleLonLat[1])/source.pixelStepLonLat[1],0.,source.height-1.00001)
				var ix=int(px);var iy=int(py);var w=int(source.width)
				var raw=lerpf(lerpf(values[iy*w+ix],values[iy*w+ix+1],px-ix),lerpf(values[(iy+1)*w+ix],values[(iy+1)*w+ix+1],px-ix),py-iy)*1.5
				var projected=Frame.project_precise(geo.lon,geo.lat);var nearest=source_nearest(coast,Vector2(projected[0],projected[1])) if revision in ["v5","v6","v7"] else coast.nearest(Vector2(projected[0],projected[1]))
				land=raw>.2
				if nearest!=null:
					var d=nearest.distance*1000.;land=d>=0.
					var beach=minf(nearest.beach,1.-smoothstep(8.,35.,raw))
					var shore_relief=raw
					if revision in ["v6","v7"]:
						if absf(d)>220.:land=on_island(mask,geo.lon,geo.lat)
						if revision=="v7":land=exact_land[z*width+x]>127
						d=absf(d)*(1. if land else -1.)
						var inland=nearest.coast_point+nearest.normal*.3
						shore_relief=dem_height(Frame.unproject_precise(inland.x,inland.y),source,values)
						beach=minf(beach,1.-smoothstep(25.,85.,shore_relief))
					shore_type.set_pixel(x,z,Color(beach*(1.-smoothstep(120.,300.,absf(d))),0,0))
					h=maxf(.1,raw)*smoothstep(0.,lerpf(24.,90.,beach),d) if land else -80.*(1.-exp(d/60.))
					if revision in ["v5","v6","v7"]:
						if land:
							var sand_h=maxf(minf(5.5,d*.03),raw*smoothstep(0.,600.,d))
							var cliff_h=maxf(raw,clampf(shore_relief*.35,8.,55.)*(1.-smoothstep(80.,350.,d)))*smoothstep(0.,24.,d)
							h=lerpf(cliff_h,sand_h,beach) if revision in ["v6","v7"] else maxf(minf(5.5,d*.03),raw*smoothstep(0.,lerpf(80.,600.,beach),d))
						else:h=-80.*(1.-exp(d/lerpf(60.,200.,beach)))
					if d>0. and d<(120. if revision in ["v5","v6","v7"] else 35.) and beach>.5 and h<12.:
						var bits=Terrain3DUtil.enc_base(1)
						if revision in ["v6","v7"]:bits|=Terrain3DUtil.enc_overlay(2)|Terrain3DUtil.enc_blend(roundi(smoothstep(25.,100.,d)*255.))
						control.set_pixel(x,z,Color(Terrain3DUtil.as_float(bits),0,0))
					if x%31==0 and z%31==0:coast_samples.append([point.x,point.z,d,beach])
				else:
					if revision in ["v5","v6","v7"]:land=exact_land[z*width+x]>127 if revision=="v7" else on_island(mask,geo.lon,geo.lat)
					h=maxf(5.5 if revision in ["v5","v6","v7"] else .1,raw) if land else -80.
				var edge=minf(minf(x,width-1-x),minf(z,height-1-z))*spacing
				h=lerpf(parent.data.get_surface_height(point),h,smoothstep(0.,500.,edge))
			else:
				land=on_island(mask,geo.lon,geo.lat)
				if land:h=sampler.height_metres(geo.lon,geo.lat)
			if revision in ["v2","v5","v6","v7"] and h<0.:control.set_pixel(x,z,Color(Terrain3DUtil.as_float(Terrain3DUtil.enc_base(1 if revision=="v7" and shore_type!=null and shore_type.get_pixel(x,z).r>.5 else 0)),0,0))
			heights.set_pixel(x,z,Color(h,0,0));min_h=minf(min_h,h);max_h=maxf(max_h,h)
			if land:land_pixels+=1
			if x%31==0 and z%31==0:samples.append([point.x,point.z,h])
		if z%32==0:print("SICILY_NATIVE_BUILD row=",z,"/",height," fine=",fine);await process_frame
	var t=make_terrain(output+"regions",spacing,size)
	if fine:
		assert(ResourceSaver.save(ImageTexture.create_from_image(shore_type),output+"shore-type.res")==OK)
		if revision=="v7":
			var smooth_field=shore_type.duplicate();smooth_field.resize(256,256,Image.INTERPOLATE_LANCZOS);smooth_field.resize(width,height,Image.INTERPOLATE_CUBIC)
			assert(ResourceSaver.save(ImageTexture.create_from_image(smooth_field),output+"water-shore-type.res")==OK)
	var maps:Array[Image]=[heights,control,null];t.data.import_images(maps,Vector3(start.x,0,start.y));t.data.save_directory(output+"regions")
	var sources={"res://data/regional/land.png":FileAccess.get_sha256("res://data/regional/land.png"),"res://data/world-coasts/manifest.json":FileAccess.get_sha256("res://data/world-coasts/manifest.json")}
	for input in sampler.sources:sources[input.path]=input.sha256
	if fine:
		sources[BASE+"taormina-v1/source/manifest.json"]=FileAccess.get_sha256(BASE+"taormina-v1/source/manifest.json")
		sources[source.path]=source.sha256
		sources[BASE+"sicily-"+parent_revision+"/manifest.json"]=FileAccess.get_sha256(BASE+"sicily-"+parent_revision+"/manifest.json")
		sources[output+"shore-type.res"]=FileAccess.get_sha256(output+"shore-type.res")
	if revision=="v7":
		for name in ["land.r8","manifest.json","rings.json"]:sources[BASE+"source-coast-v1/"+name]=FileAccess.get_sha256(BASE+"source-coast-v1/"+name)
		sources[output+"water-shore-type.res"]=FileAccess.get_sha256(output+"water-shore-type.res")
	var stage={"schemaVersion":1,"id":"taormina" if fine else "sicily","frameOriginLonLat":[15.305,37.854],"metresPerRenderUnit":1.,"spacingMetres":spacing,"nativeRegionSize":size,"imageSize":[width,height],"startMetres":[start.x,start.y],"nativeDirectory":output+"regions","expectedRegions":int(width/size)*int(height/size),"sources":sources,"verificationSamples":samples,"landPixels":land_pixels,"heightRangeMetres":[min_h,max_h],"heightPresentationScale":1.5,"parentBlendMetres":500 if fine else 0,"coastSamples":coast_samples,"scope":"Actual metre-scale native Terrain3D grid. Original source coastline constrained within 220 m; modern Copernicus land relief at existing 1.5 presentation. Submerged -80 m shelf/60 m shore grade is continuous authored presentation, NOT measured bathymetry. Fine 8 m grid interpolates roughly 30 m source samples; no claim of measured 8 m detail or campaign cutover."}
	if revision in ["v5","v6","v7"]:stage["authoredCoastGrading"]="Original coast signed distance to 2 km, island mask resolves normals beyond 220 m. V6 uses 300 m inland relief to classify high shore; authored cliff toe max 55 m grades back to relief over 350 m; sand grades inland over 600 m, minimum land slope rises to 5.5 m. Sand/grass controls blend over 25-100 m. Authored submerged grade 60-200 m, not measured bathymetry. V7 uses closed rings from the identical original coast archive / simplification / float32 points for land containment, removing endpoint-normal wedges. Water shore response field is smoothed independently; shallow sandy bed uses native sand controls. Original coastline positions retained."
	FileAccess.open(output+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true))
	print("SICILY_NATIVE_STAGED fine=",fine," regions=",stage.expectedRegions);t.free()
	if parent!=null:parent.free()
	quit()
