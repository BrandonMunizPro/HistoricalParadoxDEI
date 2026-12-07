extends SceneTree
var checks=0
var failures=[]
func _initialize():call_deferred("run")
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func sha(bytes):
	var h=HashingContext.new();h.start(HashingContext.HASH_SHA256);h.update(bytes);return h.finish().hex_encode()
func render():
	for i in 12:await process_frame
	RenderingServer.force_draw();return root.get_texture().get_image()
func run():
	var out="res://evidence/terrain3d/ostia-coast/"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--coast-evidence="):out=arg.trim_prefix("--coast-evidence=").trim_suffix("/")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var view=load("res://terrain3d_world.tscn").instantiate();root.add_child(view)
	while view.busy or view.current_area.is_empty():await process_frame
	check(view.current_area.id=="world","Whole-map entry preserved")
	await view.inspect_ostia_coast();view.set_process(false)
	var layer=view.ostia_detail;var coast=layer.coast;var m=coast.manifest
	check(is_instance_valid(coast.actors) and coast.probe!=null,"Original coastline cold-loads inside actual Italy view")
	for path in m.sources:check(FileAccess.get_sha256(path)==m.sources[path],"Original coast source preserved: "+path)
	for name in m.nativeHashes:check(FileAccess.get_sha256(m.nativeDirectory+"/"+name)==m.nativeHashes[name],"Native bed tile bytes: "+name)
	check(layer.terrain.data_directory==m.nativeDirectory and layer.terrain.data.get_regions_active().size()==6,"Ostia uses six native coast bed tiles including the western extension")
	check(layer.terrain.material.get_shader_param("focus_coast_enabled") and layer.terrain.material.get_shader_param("focus_coast_streamed"),"Native land/water material uses the same original coast field")
	for i in 2:
		var node=coast.actors.get_child(i);var a=node.mesh.surface_get_arrays(0);var row=m.geometry[i]
		check(sha(a[Mesh.ARRAY_VERTEX].to_byte_array())==row.vertexSha256,"Original coast vertices retained: "+row.name)
		check(sha(a[Mesh.ARRAY_INDEX].to_byte_array())==row.indexSha256 and a[Mesh.ARRAY_INDEX].size()%6==0,"Original complete coast quad subset retained: "+row.name)
		check(not node.material_override.get_shader_parameter("coast_baseline_enabled") and node.material_override.get_shader_parameter("focus_coast_enabled"),"Portable captured field owns frozen source coast material: "+row.name)
		check(sha(node.material_override.get_shader_parameter("focus_coast_distance").get_image().get_data())==sha(load(m.field).get_image().get_data()),"Source coast field survives scene serialization: "+row.name)
	var a=coast.actors.get_child(0).mesh.surface_get_arrays(0);var ids=a[Mesh.ARRAY_INDEX];var vertices=a[Mesh.ARRAY_VERTEX];var owned_land=0;var owned_water=0;var max_error=0.;var buried=0;var chosen=Vector3.ZERO
	for i in range(0,ids.size(),111):
		var legacy=(vertices[ids[i]]+vertices[ids[i+1]]+vertices[ids[i+2]])/3.;var point=view.frame.legacy_to_local(legacy)/100.
		var native=layer.terrain.data.get_surface_height(point)*100.;var surface=coast.surface(point,native)
		if not surface.ready:buried+=1;continue
		var geo=view.frame.local_to_geo(point*100.);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat,true)
		check(sample.status=="ready" and sample.land_or_water==("land" if surface.land else "water"),"Coast land/water authority agrees with displayed source geometry")
		max_error=maxf(max_error,absf(sample.elevation_metres-surface.height))
		check(absf(layer.height(point)*100.-surface.height)<.001,"Detail and geographic services select the same visible coast surface")
		if surface.land:
			owned_land+=1
			var style=(a[Mesh.ARRAY_COLOR][ids[i]].r+a[Mesh.ARRAY_COLOR][ids[i+1]].r+a[Mesh.ARRAY_COLOR][ids[i+2]].r)/3.
			if style>.5 and surface.shoreKm>.02 and surface.shoreKm<.05 and (chosen==Vector3.ZERO or point.distance_to(view.focus)<chosen.distance_to(view.focus)):chosen=point
		else:owned_water+=1
	check(owned_land>100 and owned_water>100,"Both source land and water coast surfaces are queryable")
	check(max_error<.02,"Geographic coast query agrees with displayed triangle/sea height within 2 cm")
	var image=await render();check(image.save_png(out+"ostia-coast.png")==OK,"Rendered coast overview")
	coast.actors.visible=false;var hidden=await render();coast.actors.visible=true;var changed=0
	for y in range(30,image.get_height()-30,2):
		for x in range(350,image.get_width()-30,2):
			var p=image.get_pixel(x,y);var q=hidden.get_pixel(x,y)
			if absf(p.r-q.r)+absf(p.g-q.g)+absf(p.b-q.b)>.06:changed+=1
	check(changed>100,"Transferred shoreline contributes visible rendered pixels")
	view.focus=chosen;view.focus.y=view.native_height(chosen);view.distance=8.;view.pitch=52.;view.update_camera()
	image=await render();check(image.save_png(out+"ostia-beach-close.png")==OK,"Rendered original beach/surf close view")
	var time=coast.water_time;coast.tick(5.);var animated=await render();var animation_pixels=0
	for y in range(30,image.get_height()-30,2):
		for x in range(350,image.get_width()-30,2):
			var p=image.get_pixel(x,y);var q=animated.get_pixel(x,y)
			if absf(p.r-q.r)+absf(p.g-q.g)+absf(p.b-q.b)>.06:animation_pixels+=1
	check(coast.water_time==time+5. and coast.actors.get_child(1).material_override.get_shader_parameter("water_time")==coast.water_time,"Original surf/wash shader follows private view clock")
	check(animation_pixels>10,"Original beach/surf animation changes visible pixels")
	check(view.building_context.system.sampler.coast_candidates(view.building_context.sites[0],5000).is_empty(),"Harbor remains gated until approach acceptance")
	await view.select_area("hispania");check(not is_instance_valid(coast.actors) and coast.probe==null,"Area exit releases coast/query geometry")
	await view.inspect_ostia_coast();view.set_process(false);check(is_instance_valid(view.ostia_detail.coast.actors),"Coast reopens after area revisit")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"ownedLandSamples":owned_land,"ownedWaterSamples":owned_water,"nativeWinsSamples":buried,"maximumGeographicHeightErrorMetres":max_error,"changedSamplePixels":changed,"animationChangedSamplePixels":animation_pixels,"changedBedVertices":m.changedBedVertices,"regionCutovers":[],"scope":"Frozen original Ostia beach/surf source mesh subset and portable field, native presentation bed, shared highest-visible native/beach/sea authority, rendered contribution and surf animation, area release/revisit. No harbor, full ocean FFT, source streaming, raster-contact/normal or regional-live certification."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("OSTIA_COAST_VALIDATION ",JSON.stringify(report));view.free();quit(0 if failures.is_empty() else 1)
