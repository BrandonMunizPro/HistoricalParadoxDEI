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
	var index=Sources.read(Sources.ROOT+"index.json")
	check(index.areas.size()==Sources.catalog().size(),"Every existing terrain source work area has a generated manifest")
	var presentation=Sources.read("res://data/settlement-presentation.json").records
	var view=load("res://terrain3d_world.tscn").instantiate();root.add_child(view)
	while view.busy or view.current_area.is_empty():await process_frame
	check(view.current_area.id=="world","Whole existing map is the default entry")
	view.set_process(false);view.set_process_unhandled_input(false)
	for area in index.areas:
		check(await view.select_area(area.id),"Area switches: "+area.id)
		check(view.terrain.data.get_regions_active().size()==area.nativeRegionHashes.size(),"Cold native region count: "+area.id)
		check(not view.terrain.material.show_checkered,"Native diagnostic checker cannot overwrite geographic colors: "+area.id)
		check(view.terrain.material.get_shader_param("quality_ground")==view.surface_material.source_material.get_shader_parameter("quality_ground"),"Original campaign ground texture is bound: "+area.id)
		check(view.terrain.material.get_shader_param("strategic_relief")==view.surface_material.source_material.get_shader_parameter("strategic_relief"),"Original strategic relief texture is bound: "+area.id)
		check(is_equal_approx(view.terrain.material.get_shader_param("area_km_per_render_unit"),.1),"Original shader coordinate scale remains geographic kilometres: "+area.id)
		for file in area.nativeRegionHashes:check(FileAccess.get_sha256(area.dataDirectory+"/"+file)==area.nativeRegionHashes[file],"Native region hash: "+area.id+"/"+file)
		for source in area.sources:check(FileAccess.get_sha256(source.path)==source.sha256,"Source unchanged: "+area.id+"/"+source.path)
		var ids={}
		for record in area.settlements:
			check(not ids.has(record.id),"Unique source identity: "+area.id+"/"+record.id);ids[record.id]=true
			var original=presentation.filter(func(item):return item.id==record.id)
			check(original.size()==1 and original[0].lon==record.lon and original[0].lat==record.lat and original[0].approved==record.approved,"Settlement coordinates and status preserved: "+record.id)
		var matched=0;var max_error=0.
		for region in view.terrain.data.get_regions_active():
			var image=region.get_height_map()
			for offset in [Vector2i(64,64),Vector2i(128,128),Vector2i(192,192)]:
				var point=Vector3((region.location.x*256+offset.x)*area.vertexSpacingRenderUnits,0,(region.location.y*256+offset.y)*area.vertexSpacingRenderUnits)
				var actual=view.terrain.data.get_surface_height(point);var expected=image.get_pixelv(offset).r
				check(is_finite(actual) and absf(actual-expected)<.001,"Native height loaded at exact vertex: "+area.id)
				max_error=maxf(max_error,absf(actual-expected)*Sources.METRES_PER_UNIT);matched+=1
		for i in 12:await process_frame
		await RenderingServer.frame_post_draw
		var capture=""
		if area.id in ["world","italy","hispania","gaul","africa_maghreb_east","egypt","iran_afghanistan"]:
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
		records.append({"id":area.id,"nativeRegions":area.nativeRegionHashes.size(),"landPixels":area.landPixels,"settlements":area.settlements.size(),"heightChecks":matched,"maxVertexErrorMetres":max_error,"capture":capture})
	# Return through an already visited area, then exercise settlement focus/reset.
	check(await view.select_area("italy"),"Area revisit releases and reloads native resources")
	view.focus_settlement(1);check(view.distance<view.overview_distance,"Settlement lookup changes camera focus")
	view.reset_view();check(view.distance==view.overview_distance,"Area overview resets camera")
	var report={"schemaVersion":1,"passed":failures.is_empty(),"checks":checks,"failures":failures,"areas":records,"material":view.surface_material.snapshot(),"regionCutovers":[],"scope":"GPU cold loads, all generated native hashes and source fingerprints, identity census, exact native vertex queries, original ground/relief texture binding and coordinate scale, area switching/revisit, camera lookup/reset and seven captures. Regional decorators, cities, crops, rivers and campaign gameplay/publication parity remain pending."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("WORLD_AREAS_VALIDATION ",JSON.stringify({"passed":report.passed,"checks":checks,"areas":records.size(),"failures":failures}))
	view.free();quit(0 if failures.is_empty() else 1)
