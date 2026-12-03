extends SceneTree
var checks=0
var failures=[]
var cities=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func buffer_sha(data):
	var hash=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(data);return hash.finish().hex_encode()
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/italy-corridor/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var canonical=JSON.parse_string(FileAccess.get_file_as_string("res://data/sites.json"))
	var view=load("res://terrain3d_world.tscn").instantiate();root.add_child(view)
	while view.busy or view.current_area.is_empty():await process_frame
	check(view.current_area.id=="world","Whole-map entry preserved")
	for key in ["roma","ostia","aricia"]:
		await view.inspect_city(key);view.set_process(false)
		var row=canonical.filter(func(site):return site.key==key)[0];var p=view.to_render(row.lon,row.lat);var layer=view.detail_for_point(p)
		check(layer!=null and layer.manifest.key==key,"City inspection selects its native patch: "+key)
		if layer==null:continue
		var m=layer.manifest
		check(row.id==m.settlementId and row.lon==m.lon and row.lat==m.lat,"Canonical settlement identity/coordinates preserved: "+key)
		check(view.building_context.sites[0].id==row.id,"Original building model is scoped to the selected canonical city: "+key)
		check(view.building_context.system.model.settlements[row.id].slots.size()==(8 if key=="roma" else 4),"Original major/minor slot capacity preserved: "+key)
		check(m.effectiveSpacingMetres==25. and layer.terrain.data.get_regions_active().size()==m.nativeHashes.size(),"Native city detail cold-loads at 25 m: "+key)
		var sample=view.surface_authority.sample_surface(row.lon,row.lat)
		check(sample.status=="ready" and absf(sample.elevation_metres-layer.height(p)*100.)<.002,"Shared geographic authority resolves the visible detail patch: "+key)
		var raw=load(m.actorScene).instantiate();var preserved=true;var instances=0
		for i in m.geometry.size():
			var source=raw.get_child(i);var target=layer.actors.get_child(i)
			if source is MultiMeshInstance3D:
				check(buffer_sha(source.multimesh.buffer.to_byte_array())==m.geometry[i].bufferSha256,"Original instance buffer retained: "+key+"/"+str(i))
				instances+=source.multimesh.instance_count
				for j in source.multimesh.instance_count:
					var a=source.multimesh.get_instance_transform(j);var b=target.multimesh.get_instance_transform(j)
					preserved=preserved and a.origin.x==b.origin.x and a.origin.z==b.origin.z and a.basis==b.basis
		check(preserved and instances==m.instances,"Original city layout and bases unchanged: "+key)
		for file in m.nativeHashes:check(FileAccess.get_sha256(m.nativeDirectory+"/"+file)==m.nativeHashes[file],"Native derivative bytes unchanged: "+key+"/"+file)
		for path in m.sources:check(FileAccess.get_sha256(path)==m.sources[path],"Original source bytes unchanged: "+key+"/"+path)
		for i in 24:await process_frame
		await RenderingServer.frame_post_draw
		var image=root.get_texture().get_image();var capture=out+key+".png";check(image.save_png(capture)==OK,"Rendered city capture: "+key)
		var colors={}
		for y in range(40,image.get_height()-30,16):
			for x in range(360,image.get_width()-30,16):colors[image.get_pixel(x,y).to_rgba32()]=true
		check(colors.size()>100,"City is visibly rendered: "+key)
		cities.append({"key":key,"id":row.id,"instances":instances,"parts":m.geometry.size(),"nativeTiles":m.nativeHashes.size(),"capture":capture});raw.free()
	check(view.terrain.material.get_shader_param("area_detail_count")==3,"Parent clips all three native city footprints")
	var layers=view.city_details()
	for i in layers.size():
		for j in range(i+1,layers.size()):check(not layers[i].rect.intersects(layers[j].rect),"Native city patch ownership does not overlap")
	await view.select_area("hispania")
	check(view.city_details().all(func(layer):return not is_instance_valid(layer.actors) and not is_instance_valid(layer.terrain)),"Area exit releases all city layers")
	check(view.terrain.material.get_shader_param("area_detail_count")==0 and view.terrain.material.get_shader_param("area_detail_hole")==false,"Full parent rendering restores outside Italy")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"cities":cities,"regionCutovers":[],"scope":"Original Roma/Ostia/Aricia 1.5 km-view layouts, source/native hashes, canonical IDs/coordinates, shared private height authority, original slot capacities, three nonoverlapping ownership patches and area exit. No harbors, live contacts or full regional/feature cutover."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("ITALY_CORRIDOR_VALIDATION ",JSON.stringify(report));view.free();quit(0 if failures.is_empty() else 1)
