extends SceneTree
## Freeze visible source scenery and river ribbons; never overwrite accepted data.
const Frame=preload("res://terrain_coordinate_frame.gd")
var city="ostia"
var world
var adapter
var frame=Frame.new(13.,42.)
var rect:Rect2
var parts=[]
var count=0
var river_vertices=0
func _initialize():call_deferred("run")
func sha(bytes):
	var h=HashingContext.new();h.start(HashingContext.HASH_SHA256);h.update(bytes);return h.finish().hex_encode()
func material(source):
	if source==null:return null
	var result=adapter.adapt(source)
	assert(result!=null,adapter.last_error)
	# Live RenderingDevice FFT textures cannot be serialized. Preserve authored
	# ripple shading, with FFT explicitly unavailable until the ocean migration.
	if result is ShaderMaterial:
		for uniform in result.shader.get_shader_uniform_list():
			var value=result.get_shader_parameter(uniform.name)
			if value is Texture2DRD or value is TextureLayeredRD:result.set_shader_parameter(uniform.name,null)
		if "fft_ready" in result.shader.code:result.set_shader_parameter("fft_ready",false)
	return result
func inside(point):
	var p=frame.legacy_to_local(point)/100.
	return rect.has_point(Vector2(p.x,p.z))
func scenery(source,target):
	if source is MultiMeshInstance3D and source.is_visible_in_tree() and source.multimesh!=null:
		var mm=source.multimesh;var poses=[];var ids=[];var offsets=PackedFloat32Array()
		var limit=mm.instance_count if mm.visible_instance_count<0 else mm.visible_instance_count
		for i in limit:
			var pose=mm.get_instance_transform(i);var point=source.global_transform*pose.origin
			if not inside(point):continue
			poses.append(pose);ids.append(i)
			var geo=world.unproject(point);offsets.append(point.y-world.elevation(geo.x,geo.y))
		if not poses.is_empty():
			var copy=MultiMesh.new();copy.transform_format=mm.transform_format;copy.use_colors=mm.use_colors;copy.use_custom_data=mm.use_custom_data
			copy.mesh=mm.mesh.duplicate(false)
			for i in copy.mesh.get_surface_count():copy.mesh.surface_set_material(i,material(mm.mesh.surface_get_material(i)))
			copy.instance_count=poses.size()
			for i in poses.size():
				copy.set_instance_transform(i,poses[i])
				if mm.use_colors:copy.set_instance_color(i,mm.get_instance_color(ids[i]))
				if mm.use_custom_data:copy.set_instance_custom_data(i,mm.get_instance_custom_data(ids[i]))
			var node=MultiMeshInstance3D.new();node.name="SourceScenery"+str(parts.size());node.multimesh=copy;node.transform=source.global_transform;node.cast_shadow=source.cast_shadow
			if source.material_override!=null:node.material_override=material(source.material_override)
			node.set_meta("source_ground_offsets_km",offsets);target.add_child(node);node.owner=target
			parts.append({"kind":"scenery","sourcePath":str(source.get_path()),"sourceInstanceIds":ids,"instances":poses.size(),"bufferSha256":sha(copy.buffer.to_byte_array())});count+=poses.size()
	for child in source.get_children():scenery(child,target)
func rivers(source,target):
	if not is_instance_valid(source) or source.mesh==null or not source.is_visible_in_tree():return
	var mesh=ArrayMesh.new();var source_hashes=[]
	for surface in source.mesh.get_surface_count():
		var arrays=source.mesh.surface_get_arrays(surface);var vertices=arrays[Mesh.ARRAY_VERTEX];var indices=arrays[Mesh.ARRAY_INDEX]
		var selected=[];var n=vertices.size() if indices==null or indices.is_empty() else indices.size()
		assert(n%6==0,"Original river quad layout changed")
		for i in range(0,n,6):
			var tri=[]
			for j in 6:tri.append(i+j if indices==null or indices.is_empty() else indices[i+j])
			if tri.all(func(id):return inside(source.global_transform*vertices[id])):selected.append_array(tri)
		if selected.is_empty():continue
		var result=[];result.resize(Mesh.ARRAY_MAX)
		for slot in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_TEX_UV2]:
			if arrays[slot]==null or arrays[slot].is_empty():continue
			var values=arrays[slot].duplicate();values.resize(0)
			for id in selected:values.append(arrays[slot][id])
			result[slot]=values
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,result);mesh.surface_set_material(mesh.get_surface_count()-1,material(source.mesh.surface_get_material(surface)))
		source_hashes.append(sha(result[Mesh.ARRAY_VERTEX].to_byte_array()));river_vertices+=selected.size()
	if mesh.get_surface_count()==0:return
	var node=MeshInstance3D.new();node.name="SourceRiverRibbons";node.mesh=mesh;node.transform=source.global_transform;node.cast_shadow=source.cast_shadow;target.add_child(node);node.owner=target
	parts.append({"kind":"river","sourcePath":str(source.get_path()),"vertices":river_vertices,"surfaceVertexSha256":source_hashes})
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--city="):city=arg.trim_prefix("--city=")
	assert(city in ["ostia","aricia"])
	var out="res://data/terrain3d/italy-environment/"+city+"-v1/"
	if FileAccess.file_exists(out+"manifest.json"):printerr("Retain accepted environment; use a new version");quit(2);return
	var detail=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/italy-details/"+city+"-v1/manifest.json"))
	var start=detail.startRenderUnits;var size=detail.imageSize;var spacing=detail.spacingRenderUnits
	rect=Rect2(start[0]+spacing,start[1]+spacing,(size[0]-3)*spacing,(size[1]-3)*spacing)
	world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world);world.capture_done=true
	world.select_site(city);world.focus=world.goal_focus;world.distance=1.5;world.goal_distance=1.5;world.queue_tiles()
	var stable=0;var deadline=Time.get_ticks_msec()+240000
	while Time.get_ticks_msec()<deadline:
		await process_frame;RenderingServer.force_draw();stable=stable+1 if world.is_settled() else 0
		if stable>=6:break
	if stable<6:push_error("Source environment did not settle");world.free();quit(1);return
	world.set_process(false);adapter=preload("res://terrain_campaign_materials.gd").new(frame)
	var actors=Node3D.new();actors.name=city.capitalize()+"OriginalEnvironment"
	scenery(world.vegetation_root,actors);rivers(world.regional_river,actors)
	assert(count>0,"No original scenery captured")
	for shader in adapter.shaders.values():
		shader.code=shader.code.replace("MODEL_MATRIX[3].xz*.001+native_frame_origin_km","MODEL_MATRIX[3].xz*.1+native_frame_origin_km").replace("(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz*.001+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y)","(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz*.1+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y)").replace("(MODEL_MATRIX*vec4(VERTEX,1.)).xyz*.001+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y)","(MODEL_MATRIX*vec4(VERTEX,1.)).xyz*.1+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y)")
		shader.code=shader.code.replace("world_center.x*.001+native_frame_origin_km.x","world_center.x*.1+native_frame_origin_km.x").replace("world_center.z*.001+native_frame_origin_km.y","world_center.z*.1+native_frame_origin_km.y").replace("native_frame_origin_km.y)*13.)*.12","native_frame_origin_km.y)*13.)*.0012")
	assert(adapter.last_error.is_empty(),adapter.last_error)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));var packed=PackedScene.new();assert(packed.pack(actors)==OK);assert(ResourceSaver.save(packed,out+"actors.scn",ResourceSaver.FLAG_COMPRESS)==OK)
	var sources={}
	for path in ["res://regional_scenery.gd","res://world.gd","res://northern_italy_world.gd","res://data/sites.json","res://data/settlement-presentation.json","res://terrain_campaign_materials.gd",detail.actorScene]:sources[path]=FileAccess.get_sha256(path)
	var report={"schemaVersion":1,"key":city,"settlementId":detail.settlementId,"frameOriginLonLat":[13.,42.],"metresPerRenderUnit":100.,"actorScene":out+"actors.scn","actorSha256":FileAccess.get_sha256(out+"actors.scn"),"detailManifest":"res://data/terrain3d/italy-details/"+city+"-v1/manifest.json","detailManifestSha256":FileAccess.get_sha256("res://data/terrain3d/italy-details/"+city+"-v1/manifest.json"),"sourceDistanceKm":1.5,"parts":parts,"instances":count,"riverVertices":river_vertices,"sources":sources,"regionCutover":false,"scope":"Frozen original visible regional scenery subset and original river ribbons inside the existing native city patch. Original XZ/bases/colors/UVs retained, Y adapted by shared view authority. Authored water ripple shader retained, live FFT unavailable. No coast, harbor, streaming or raster-contact acceptance."}
	var system=world.settlements.building_system
	if system!=null and system.ready and system.plot_allocations.has(detail.settlementId):
		var plans={}
		for stage in ["agriculture_1","grain_2","grain_3","grain_4"]:
			var plan=system.plan(detail.settlementId,1,stage);plans[stage]={"valid":plan.valid,"reason":plan.reason}
		report.sourceGrain={"allocation":system.plot_allocations[detail.settlementId],"plans":plans}
	FileAccess.open(out+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("CITY_ENVIRONMENT_BUILT ",city," instances=",count," riverVertices=",river_vertices," parts=",parts.size());actors.free();world.free();quit()
