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
	for i in 8:await process_frame
	RenderingServer.force_draw();return root.get_texture().get_image()
func run():
	var out="res://evidence/terrain3d/italy-environment/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--environment-evidence="):out=arg.trim_prefix("--environment-evidence=").trim_suffix("/")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var view=load("res://terrain3d_world.tscn").instantiate();root.add_child(view)
	while view.busy or view.current_area.is_empty():await process_frame
	check(view.current_area.id=="world","Whole-map entry preserved")
	var reports=[]
	for key in ["ostia","aricia"]:
		await view.inspect_city(key);view.set_process(false)
		var layer=view.ostia_detail if key=="ostia" else view.aricia_detail
		var env=layer.environment;var m=env.manifest
		check(is_instance_valid(env.actors) and env.last_error.is_empty(),"Environment cold-loads: "+key)
		if not is_instance_valid(env.actors):continue
		var raw=load(m.actorScene).instantiate();var preserved=true;var attributes=true;var max_error=0.;var water_clearance=INF;var quad_layout=true;var count=0;var water_count=0
		for i in raw.get_child_count():
			var source=raw.get_child(i);var target=env.actors.get_child(i);var description=m.parts[i]
			check(source.transform==target.transform,"Source node transform retained: "+key+"/"+str(i))
			if source is MultiMeshInstance3D:
				check(sha(source.multimesh.buffer.to_byte_array())==description.bufferSha256,"Captured source instance bytes retained: "+key+"/"+str(i))
				var offsets=source.get_meta("source_ground_offsets_km")
				for j in source.multimesh.instance_count:
					var a=source.multimesh.get_instance_transform(j);var b=target.multimesh.get_instance_transform(j)
					preserved=preserved and a.origin.x==b.origin.x and a.origin.z==b.origin.z and a.basis==b.basis
					if source.multimesh.use_colors:attributes=attributes and source.multimesh.get_instance_color(j)==target.multimesh.get_instance_color(j)
					if source.multimesh.use_custom_data:attributes=attributes and source.multimesh.get_instance_custom_data(j)==target.multimesh.get_instance_custom_data(j)
					var point=target.transform*b.origin;var expected=view.native_height(view.frame.legacy_to_local(point)/100.)*.1+offsets[j]
					max_error=maxf(max_error,absf(point.y-expected)*1000.);count+=1
			else:
				for surface in source.mesh.get_surface_count():
					var a=source.mesh.surface_get_arrays(surface);var b=target.mesh.surface_get_arrays(surface)
					check(sha(a[Mesh.ARRAY_VERTEX].to_byte_array())==description.surfaceVertexSha256[surface],"Captured source ribbon vertices retained: "+key)
					for slot in [Mesh.ARRAY_NORMAL,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_COLOR]:attributes=attributes and a[slot]==b[slot]
					for j in a[Mesh.ARRAY_VERTEX].size():
						var p=a[Mesh.ARRAY_VERTEX][j];var q=b[Mesh.ARRAY_VERTEX][j];preserved=preserved and p.x==q.x and p.z==q.z
						var point=target.transform*q;water_clearance=minf(water_clearance,(point.y-view.native_height(view.frame.legacy_to_local(point)/100.)*.1)*1000.);water_count+=1
					for j in range(0,a[Mesh.ARRAY_VERTEX].size(),6):
						var v=a[Mesh.ARRAY_VERTEX];quad_layout=quad_layout and v[j+1]==v[j+3] and v[j+2]==v[j+5]
		check(preserved,"All original horizontal poses, bases and river vertices preserved: "+key)
		check(attributes,"All original instance colors/custom data and river UVs/colors/normals retained: "+key)
		check(max_error<.01,"Scenery uses the shared native surface with original ground offsets: "+key)
		check(count==m.instances and count==env.instances and count>0,"Complete scenery census: "+key)
		check(water_count==m.riverVertices and water_count==env.river_vertices and quad_layout,"Complete original river quads/census: "+key)
		if water_count>0:check(water_clearance>=2.99,"River banks retain source 3 m clearance over native ground: "+key)
		for path in m.sources:check(FileAccess.get_sha256(path)==m.sources[path],"Original environment dependency unchanged: "+key+"/"+path)
		var visible=await render();check(visible.save_png(out+key+".png")==OK,"Native environment capture: "+key)
		env.actors.visible=false;var hidden=await render();env.actors.visible=true
		var changed=0
		for y in range(30,visible.get_height()-30,2):
			for x in range(350,visible.get_width()-30,2):
				var a=visible.get_pixel(x,y);var b=hidden.get_pixel(x,y)
				if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)>.025:changed+=1
		check(changed>30,"Transferred environment contributes visible rendered pixels: "+key)
		var report={"key":key,"instances":count,"riverVertices":water_count,"maximumGroundErrorMetres":max_error,"minimumRiverBankClearanceMetres":water_clearance if water_count>0 else null,"changedSamplePixels":changed}
		if m.has("sourceGrain"):
			var system=view.building_context.system;report.sourceGrain=m.sourceGrain;report.nativeGrain={"allocation":system.plot_allocations[m.settlementId],"plans":{}}
			var a=report.nativeGrain.allocation;var b=m.sourceGrain.allocation
			check(a.grainCompatible==b.grainCompatible and absf(a.anchorM[0]-b.anchorM[0])<.001 and absf(a.anchorM[1]-b.anchorM[1])<.001 and int(a.plotSizeM[0])==int(b.plotSizeM[0]) and int(a.plotSizeM[1])==int(b.plotSizeM[1]),"Original full-chain allocation and plot anchor parity: "+key)
			for stage in ["agriculture_1","grain_2","grain_3","grain_4"]:
				var plan=system.plan(m.settlementId,1,stage);report.nativeGrain.plans[stage]={"valid":plan.valid,"reason":plan.reason}
				check(report.nativeGrain.plans[stage]==m.sourceGrain.plans[stage],"Original grain placement result/reason parity: "+key+"/"+stage)
		if water_count>0:
			for node in env.actors.get_children():
				if not node is MeshInstance3D:continue
				var v=node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX];var midpoint=node.transform*v[v.size()/2];view.focus=view.frame.legacy_to_local(midpoint)/100.;view.distance=20.;view.update_camera()
				var image=await render();check(image.save_png(out+key+"-river.png")==OK,"Native original river capture: "+key)
				node.visible=false;var dry=await render();node.visible=true;var water_pixels=0
				for y in range(30,image.get_height()-30,2):
					for x in range(350,image.get_width()-30,2):
						var a=image.get_pixel(x,y);var b=dry.get_pixel(x,y)
						if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)>.06:water_pixels+=1
				report.riverChangedSamplePixels=water_pixels;check(water_pixels>30,"Transferred river geometry contributes visible pixels: "+key);break
		reports.append(report);raw.free()
	var layers=view.city_details();await view.select_area("hispania");view.set_process(false)
	check(layers.all(func(layer):return not is_instance_valid(layer.environment.actors)),"Area exit releases environment layers")
	await view.inspect_city("ostia");view.set_process(false)
	check(view.ostia_detail.environment.instances>0 and is_instance_valid(view.ostia_detail.environment.actors),"Environment reopens after area revisit")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"cities":reports,"regionCutovers":[],"scope":"Original visible Ostia/Aricia scenery and river subset, exact source XZ/bases/attributes, shared-native API grounding, rendered pixel contribution, area release/revisit. No coastline/harbor, FFT ocean, streaming, raster-contact or regional-live acceptance."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("CITY_ENVIRONMENT_VALIDATION ",JSON.stringify(result));view.free();quit(0 if failures.is_empty() else 1)
