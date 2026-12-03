extends SceneTree
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func hash_buffer(data):
	var hash=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(data);return hash.finish().hex_encode()
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/roma-world-detail/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var view=load("res://terrain3d_world.tscn").instantiate();root.add_child(view)
	while view.busy or view.current_area.is_empty():await process_frame
	check(view.current_area.id=="world","Default entry remains the complete map")
	await view.inspect_roma();view.set_process(false)
	var layer=view.roma_detail;var m=layer.manifest
	check(view.current_area.id=="italy" and is_instance_valid(layer.actors) and is_instance_valid(layer.terrain),"Inspect Roma loads the original city and native terrain inside the map")
	if not is_instance_valid(layer.actors):printerr(layer.last_error);view.free();quit(1);return
	check(m.effectiveSpacingMetres==25. and layer.terrain.data.get_regions_active().size()==m.nativeHashes.size(),"25 m native terrain replaces the coarse city footprint")
	check(layer.grounded_instances==121,"All 121 original building poses use the native shared view surface")
	check(layer.grounded_scenery==479,"All 479 nearby original scenery instances use the same native surface")
	check(layer.support_vertices==5442,"Original 4356 foundation and 1086 wall vertices follow the same surface")
	var original=load(m.actorScene).instantiate()
	check(original.get_child_count()==m.geometry.size() and m.geometry.size()==21,"Complete original geometry census cold-loads")
	var instances=0;var max_floor_error=0.;var kept_horizontal=true
	for i in m.geometry.size():
		var source=original.get_child(i);var target=layer.actors.get_child(i);var row=m.geometry[i]
		if source is MultiMeshInstance3D:
			check(hash_buffer(source.multimesh.buffer.to_byte_array())==row.bufferSha256,"Original serialized instance poses/colors/custom data retained: "+str(i))
			instances+=source.multimesh.instance_count
			for j in source.multimesh.instance_count:
				var a=source.multimesh.get_instance_transform(j);var b=target.multimesh.get_instance_transform(j)
				kept_horizontal=kept_horizontal and a.origin.x==b.origin.x and a.origin.z==b.origin.z and a.basis==b.basis
				var point=target.transform*b.origin
				for floor in layer.floors:
					if Vector2(point.x-floor.source.x,point.z-floor.source.z).length()<.0001:max_floor_error=maxf(max_floor_error,absf(point.y-floor.height)*1000.);break
		else:
			var a=source.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX];var b=target.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			check(a.size()==b.size(),"Support topology retained: "+str(i))
			for j in a.size():kept_horizontal=kept_horizontal and a[j].x==b[j].x and a[j].z==b[j].z
	check(kept_horizontal and instances==600,"All 600 source instances retain exact horizontal poses/bases; support XZ unchanged")
	check(max_floor_error<.005,"All transferred floors match their shared native height targets within 5 mm")
	var max_seam=0.
	for x in range(1,int(m.imageSize[0])-1,16):
		for z in [1,int(m.imageSize[1])-2]:
			var p=Vector3(m.startRenderUnits[0]+x*.25,0,m.startRenderUnits[1]+z*.25)
			max_seam=maxf(max_seam,absf(layer.height(p)-view.terrain.data.get_surface_height(p))*100.)
	check(max_seam<.002,"Native detail boundary samples match the coarse surface within 2 mm")
	check(view.terrain.material.get_shader_param("area_detail_hole")==true and layer.terrain.material.get_shader_param("area_detail_clip")==true,"Parent/detail material ownership is complementary")
	for file in m.nativeHashes:check(FileAccess.get_sha256(m.nativeDirectory+"/"+file)==m.nativeHashes[file],"Fine native tile unchanged: "+file)
	for path in m.sources:check(FileAccess.get_sha256(path)==m.sources[path],"Original source unchanged: "+path)
	for stage in ["roma-city","roma-close"]:
		if stage=="roma-close":view.distance=6.;view.pitch=42.;view.yaw=28.;view.update_camera()
		for i in 30:await process_frame
		await RenderingServer.frame_post_draw
		var image=root.get_texture().get_image();check(image.save_png(out+stage+".png")==OK,"Actual native city capture: "+stage)
		var colors={}
		for y in range(60,image.get_height()-30,12):
			for x in range(350,image.get_width()-30,12):colors[image.get_pixel(x,y).to_rgba32()]=true
		check(colors.size()>100,"City capture contains visible terrain and geometry, not an empty background: "+stage)
	original.free();await view.select_area("hispania")
	check(not is_instance_valid(layer.terrain) and not is_instance_valid(layer.actors) and view.terrain.material.get_shader_param("area_detail_hole")==false,"Leaving Italy releases the city and restores full parent rendering")
	await view.inspect_roma();check(layer.grounded_instances==121,"Revisit restores original city and fresh native grounding")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"settlementId":m.settlementId,"geometryParts":m.geometry.size(),"sourceInstances":instances,"groundedBuildings":layer.grounded_instances,"supportVertices":layer.support_vertices,"maxFloorTargetErrorMetres":max_floor_error,"maxNativeBoundaryErrorMetres":max_seam,"nativeSpacingMetres":25.,"regionCutovers":[],"scope":"Read-only original Roma visual derivative in Italy view: exact source instance buffer hashes, unchanged horizontal layouts/bases/support topology, fresh view-authority height targets, two native tiles, ownership and switch/revisit. Height API targets and screenshots are not GPU raster contact certification or full gameplay/streaming acceptance."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("ROMA_WORLD_DETAIL_VALIDATION ",JSON.stringify(report));view.free();quit(0 if failures.is_empty() else 1)
