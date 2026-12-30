extends SceneTree
## Preserve the actual original Roma mesh/morph, rather than substitute a donor.
const OUT="res://data/terrain3d/poc-italy/roma-source-v1/"
func _initialize():call_deferred("run")
func run():
	if FileAccess.file_exists(OUT+"manifest.json"):push_error("Retain immutable Roma source");quit(1);return
	var descriptor_path="res://data/roma-terrain.json";var descriptor=JSON.parse_string(FileAccess.get_file_as_string(descriptor_path));var all=JSON.parse_string(FileAccess.get_file_as_string("res://data/world.json"));var parent={}
	for item in all.tiles:
		if item.id==descriptor.parentId:parent=item
	assert(not parent.is_empty() and descriptor.grid==128 and descriptor.width==129 and descriptor.height==129)
	var world=preload("res://world.gd").new();world.regional_manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/regional/manifest.json"));world.regional_heights=FileAccess.get_file_as_bytes("res://"+world.regional_manifest.heights).to_float32_array()
	world.resident[parent.id]={"descriptor":parent,"heights":FileAccess.get_file_as_bytes("res://"+parent.heights).to_float32_array(),"neighbors":Vector4.ONE,"reveal":1.}
	var entry={"descriptor":descriptor,"heights":FileAccess.get_file_as_bytes("res://"+descriptor.heights).to_float32_array(),"neighbors":Vector4.ZERO,"reveal":1.}
	var mesh=world.mesh_from_file(descriptor.mesh,"res://data/regional/roma-local.parent");var arrays=mesh.surface_get_arrays(0);var vertices=arrays[Mesh.ARRAY_VERTEX];var normals=arrays[Mesh.ARRAY_NORMAL];var colors=arrays[Mesh.ARRAY_COLOR];var uv2=arrays[Mesh.ARRAY_TEX_UV2]
	assert(vertices.size()==129*129)
	var image=Image.create(129,129,false,Image.FORMAT_RF);var normal_image=Image.create(129,129,false,Image.FORMAT_RGBAF);var maximum=0.
	for y in 129:
		for x in 129:
			var index=y*129+x;var u=float(x)/128.;var v=float(y)/128.;var blend=clampf(minf(minf(u,1.-u),minf(v,1.-v))/.055,0.,1.)
			var cpu=world.mesh_vertex_height(entry,x,y)*1000.;var gpu=lerpf(uv2[index].x,vertices[index].y,blend)*1000.;maximum=maxf(maximum,absf(cpu-gpu))
			var c=colors[index];var n=Vector3(c.r,c.g,c.b)*2.-Vector3.ONE;n=n.lerp(normals[index],blend).normalized()
			image.set_pixel(x,y,Color(cpu,0,0));normal_image.set_pixel(x,y,Color(n.x,n.y,n.z,1.))
	if maximum>.01:push_error("Roma actual CPU/mesh morph mismatch: "+str(maximum));world.free();quit(1);return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT));var height_path=OUT+"heights.res";var normal_path=OUT+"normals.res"
	assert(ResourceSaver.save(ImageTexture.create_from_image(image),height_path,ResourceSaver.FLAG_COMPRESS)==OK);assert(ResourceSaver.save(ImageTexture.create_from_image(normal_image),normal_path,ResourceSaver.FLAG_COMPRESS)==OK)
	assert(load(height_path).get_image().get_data()==image.get_data() and load(normal_path).get_image().get_data()==normal_image.get_data())
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854);var b=descriptor.bounds;var rect=Rect2();var first=true
	for lon in [b.west,b.east]:
		for lat in [b.south,b.north]:
			var p=frame.geo_to_local(lon,lat);var q=Vector2(p.x,p.z)
			if first:rect=Rect2(q,Vector2.ZERO);first=false
			else:rect=rect.expand(q)
	rect=rect.grow(32.)
	var bounds={"west":180.,"east":-180.,"south":90.,"north":-90.}
	for x in [rect.position.x,rect.end.x]:
		for z in [rect.position.y,rect.end.y]:
			var g=frame.local_to_geo(Vector3(x,0,z));bounds.west=minf(bounds.west,g.lon);bounds.east=maxf(bounds.east,g.lon);bounds.south=minf(bounds.south,g.lat);bounds.north=maxf(bounds.north,g.lat)
	var sources={}
	for file in [descriptor_path,"res://data/world.json","res://data/regional/manifest.json","res://"+world.regional_manifest.heights,"res://"+descriptor.heights,"res://"+descriptor.mesh,"res://"+parent.heights,"res://data/regional/roma-local.parent","res://data/regional/roma-local.normal","res://data/regional/roma-local.pnormal","res://world.gd","res://terrain_coordinate_frame.gd","res://tools/poc-italy-build-roma-source.gd",height_path,normal_path]:sources[file]=FileAccess.get_sha256(file)
	var manifest={"schemaVersion":1,"id":"roma-original-poc-source-v1","status":"cold_verified_original_poc_local_source","frameOriginLonLat":[15.305,37.854],"sourceTile":descriptor,"heightTexture":height_path,"normalTexture":normal_path,"ownershipRectMetres":[rect.position.x,rect.position.y,rect.size.x,rect.size.y],"bounds":bounds,"vertexCount":vertices.size(),"coldBytesEqual":true,"maximumOriginalCpuMeshMorphErrorMetres":maximum,"sources":sources,"scope":"Actual original Roma local 129x129 mesh sampler, existing 1.5x height presentation and 5.5 percent parent seam morph at full reveal/no same-size neighbors. Original effective per-vertex shading normals retained. Shared frame with 32 m outer source-parent guard. Not Terrain3D support, active original-POC rendering, migration completion or approval."}
	FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(manifest,"  ",true,true));world.free();mesh=null;print("POC_ROMA_SOURCE_BUILT vertices=",vertices.size()," cpu_mesh_error_metres=",maximum," cold_bytes_equal=true");quit()
