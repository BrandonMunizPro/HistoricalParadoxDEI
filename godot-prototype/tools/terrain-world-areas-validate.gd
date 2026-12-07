extends SceneTree
const Sources=preload("res://terrain_world_area_sources.gd")
var checks=0
var failures=[]
var records=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/world-areas/"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--world-area-output="):out=arg.trim_prefix("--world-area-output=").trim_suffix("/")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var index_path=Sources.active_index_path()
	var index=Sources.read(index_path)
	var regional=index.get("profile","")=="regional-v2"
	var catalog=Sources.regional_catalog() if regional else Sources.catalog()
	check(index.areas.size()==catalog.size(),"Every existing terrain source work area has a generated manifest")
	var presentation=Sources.read("res://data/settlement-presentation.json").records
	var view=load("res://terrain3d_world.tscn").instantiate();root.add_child(view)
	while view.busy or view.current_area.is_empty():await process_frame
	check(view.current_area.id=="world","Whole existing map is the default entry")
	view.set_process(false);view.set_process_unhandled_input(false)
	for area in index.areas:
		var definition=catalog.filter(func(item):return item.id==area.id)
		check(definition.size()==1 and definition[0].bounds==area.bounds,"Area bounds match the existing geographic source census: "+area.id)
		if regional and area.id!="world":
			var expected_spacing=1600. if area.id=="italy" else (2400. if area.id in ["africa","east"] else (400. if area.id=="sicily" else 800.))
			check(area.effectiveVertexSpacingMetres==expected_spacing,"Regional native terrain density: "+area.id)
			if area.id=="italy":check(area.dataDirectory==Sources.ROOT+"italy/regions","Accepted Italy parent is retained until city-edge reblending passes")
		var expected_records=presentation.filter(func(item):return Sources.contains(area.bounds,item.lon,item.lat))
		check(expected_records.size()==area.settlements.size(),"Complete regional settlement census: "+area.id)
		check(FileAccess.get_sha256("res://data/settlement-presentation.json")==area.settlementSourceSha256,"Settlement source fingerprint: "+area.id)
		check(await view.select_area(area.id),"Area switches: "+area.id)
		check(view.terrain.transform==Transform3D.IDENTITY,"Terrain3D retains its supported identity transform: "+area.id)
		check(area.metresPerRenderUnit==100. and area.heightPresentationScale==1.5,"Original uniform coordinate conversion and height presentation are explicit: "+area.id)
		check(view.terrain.data.get_regions_active().size()==area.nativeRegionHashes.size(),"Cold native region count: "+area.id)
		check(not view.terrain.material.show_checkered,"Native diagnostic checker cannot overwrite geographic colors: "+area.id)
		if view.surface_material.reference_enabled:
			check(view.terrain.assets.get_texture_count()==3 and view.terrain.assets.get_texture_asset(0).normal_texture!=null and view.terrain.assets.get_texture_asset(2).normal_texture!=null,"Native reference packed ground/cliff materials are bound: "+area.id)
		else:check(view.terrain.material.get_shader_param("quality_ground")==view.surface_material.source_material.get_shader_parameter("quality_ground"),"Original campaign ground texture is bound: "+area.id)
		check(view.terrain.material.get_shader_param("strategic_relief")==view.surface_material.source_material.get_shader_parameter("strategic_relief"),"Original strategic relief texture is bound: "+area.id)
		check(is_equal_approx(view.terrain.material.get_shader_param("area_km_per_render_unit"),.1),"Original shader coordinate scale remains geographic kilometres: "+area.id)
		for file in area.nativeRegionHashes:check(FileAccess.get_sha256(area.dataDirectory+"/"+file)==area.nativeRegionHashes[file],"Native region hash: "+area.id+"/"+file)
		for source in area.sources:check(FileAccess.get_sha256(source.path)==source.sha256,"Source unchanged: "+area.id+"/"+source.path)
		var ids={}
		for record in area.settlements:
			check(not ids.has(record.id),"Unique source identity: "+area.id+"/"+record.id);ids[record.id]=true
			var original=presentation.filter(func(item):return item.id==record.id)
			check(original.size()==1 and original[0].lon==record.lon and original[0].lat==record.lat and original[0].approved==record.approved,"Settlement coordinates and status preserved: "+record.id)
			check(is_finite(view.native_height(view.to_render(record.lon,record.lat))),"Shared displayed surface is available at reference point: "+area.id+"/"+record.id)
		var sampler=Sources.new();sampler.configure(area)
		var matched=0;var max_error=0.;var max_source_error=0.
		for region in view.terrain.data.get_regions_active():
			var image=region.get_height_map()
			for offset in [Vector2i(64,64),Vector2i(128,128),Vector2i(192,192)]:
				var point=Vector3((region.location.x*256+offset.x)*area.vertexSpacingRenderUnits,0,(region.location.y*256+offset.y)*area.vertexSpacingRenderUnits)
				var actual=view.terrain.data.get_surface_height(point);var expected=image.get_pixelv(offset).r
				check(is_finite(actual) and absf(actual-expected)<.001,"Native height loaded at exact vertex: "+area.id)
				var geo=view.frame.local_to_geo(point*Sources.METRES_PER_UNIT)
				var source_height=sampler.height_metres(geo.lon,geo.lat) if sampler.is_land(geo.lon,geo.lat) else -2.
				var source_error=absf(actual*Sources.METRES_PER_UNIT-source_height)
				check(is_finite(actual) and source_error<.05,"Native vertex preserves source height and coast classification: "+area.id)
				max_source_error=maxf(max_source_error,source_error)
				max_error=maxf(max_error,absf(actual-expected)*Sources.METRES_PER_UNIT);matched+=1
		for i in 12:await process_frame
		await RenderingServer.frame_post_draw
		var capture=""
		if area.id in ["world","italy","sicily","anatolia","hispania","gaul","africa","east","africa_maghreb_east","africa_cyrenaica","egypt","levant","iran_afghanistan"]:
			capture=out+area.id+".png"
			var image=root.get_texture().get_image();check(image.save_png(capture)==OK,"GPU screenshot: "+area.id)
			var colors={}
			var terrain_colors=0
			for y in range(100,image.get_height()-50,16):
				for x in range(360,image.get_width()-30,16):
					var color=image.get_pixel(x,y);colors[color.to_rgba32()]=true
					if color.r>.2 and color.g>.2 and color.b<minf(color.r,color.g)*.9:terrain_colors+=1
			check(colors.size()>30,"Rendered map has visible terrain/color variation: "+area.id)
			check(terrain_colors>40,"Rendered land uses geographic color rather than gray checker: "+area.id)
		var close_capture=""
		var landmarks={"sicily":"Catana","anatolia":"Tarsus","africa_maghreb_east":"Carthago","egypt":"Alexandria","levant":"Antioch on the Orontes"}
		if landmarks.has(area.id):
			var matches=area.settlements.filter(func(item):return item.name==landmarks[area.id])
			check(matches.size()==1,"Original reference point exists for regional close view: "+area.id)
			if matches.size()==1:
				var site=matches[0];view.focus=view.to_render(site.lon,site.lat);view.focus.y=view.native_height(view.focus)
				view.distance=500.;view.pitch=52.;view.yaw=0.;view.update_camera()
				for i in 12:await process_frame
				await RenderingServer.frame_post_draw
				close_capture=out+area.id+"-reference-close.png"
				check(root.get_texture().get_image().save_png(close_capture)==OK,"GPU close view at original reference point: "+area.id)
		records.append({"id":area.id,"nativeRegions":area.nativeRegionHashes.size(),"effectiveVertexSpacingMetres":area.effectiveVertexSpacingMetres,"landPixels":area.landPixels,"settlements":area.settlements.size(),"heightChecks":matched,"maxVertexErrorMetres":max_error,"maxSourceHeightErrorMetres":max_source_error,"capture":capture,"referenceCloseCapture":close_capture})
	# Return through an already visited area, then exercise settlement focus/reset.
	if regional:
		for id in ["italy","sicily","anatolia","africa","east"]:
			var button=view.region_shortcuts.get(id)
			check(is_instance_valid(button) and not button.disabled,"Regional navigation button is available: "+id)
			if is_instance_valid(button) and not button.disabled:
				button.pressed.emit()
				while view.busy:await process_frame
				check(view.current_area.id==id and view.error.is_empty(),"Regional navigation button loads the correct dataset: "+id)
	check(await view.select_area("italy"),"Area revisit releases and reloads native resources")
	view.focus_settlement(1);check(view.distance<view.overview_distance,"Settlement lookup changes camera focus")
	view.reset_view();check(view.distance==view.overview_distance,"Area overview resets camera")
	var report={"schemaVersion":1,"passed":failures.is_empty(),"checks":checks,"failures":failures,"areas":records,"material":view.surface_material.snapshot(),"regionCutovers":[],"scope":"GPU cold loads, all generated native hashes and source fingerprints, identity census, exact native vertex queries, original ground/relief texture binding and coordinate scale, area switching/revisit, camera lookup/reset and seven captures. Regional decorators, cities, crops, rivers and campaign gameplay/publication parity remain pending."}
	report["indexPath"]=index_path;report["profile"]=index.get("profile","strategic-v1")
	report.scope="GPU cold loads, all generated native hashes and source fingerprints, complete geographic identity census, native vertex queries compared with stored vertices and original source height/coast sampling, original ground/relief binding, regional density, area switching/revisit, camera lookup/reset and regional captures. Full regional decorators, source-resolution limits, dynamic streaming and campaign gameplay/publication parity remain pending."
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("WORLD_AREAS_VALIDATION ",JSON.stringify({"passed":report.passed,"checks":checks,"areas":records.size(),"failures":failures}))
	view.free();quit(0 if failures.is_empty() else 1)
