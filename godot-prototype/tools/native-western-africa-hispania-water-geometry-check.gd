extends SceneTree
const OUT="res://evidence/terrain3d/native-hispania-south/native-water-geometry-v1.json"
func _initialize():call_deferred("run")
func run():
	assert(not FileAccess.file_exists(OUT),"Retain completed geometry proof")
	var helper=preload("res://native_hispania_south_water_render.gd");var data=helper.ledger();var mesh=helper.source_mesh();var arrays=mesh.surface_get_arrays(0);var frame=preload("res://terrain_coordinate_frame.gd").new(-4.8,38.2);var failures=[];var count=0;var original_vertices=0;var original_triangles=0;var holes=0
	for id in data.lakes.size():
		var lake=data.lakes[id];original_vertices+=lake.topology.sourceVertices;original_triangles+=lake.topology.sourceTriangles;holes+=lake.topology.holeRings
		for index in lake.render.indices:
			var source=lake.render.vertices[index];var expected=Vector3((source[0]-frame.origin_projected_km[0])*1000.,lake.waterLevelMetres,(source[2]-frame.origin_projected_km[1])*1000.)
			if arrays[Mesh.ARRAY_VERTEX][count]!=expected or arrays[Mesh.ARRAY_TEX_UV2][count]!=Vector2(source[0],source[2]) or arrays[Mesh.ARRAY_COLOR][count].r!=float(id) or arrays[Mesh.ARRAY_TEX_UV][count]!=Vector2(.5,0):failures.append("Original triangle order/physical anchor/legacy shader anchor/level/UV differs: "+str(count))
			count+=1
	var native=helper.native_code();var restored=native.replace("world_pos=vec3(UV2.x,VERTEX.y*.001,UV2.y);","world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;");var source=helper.original_shader()
	if restored!=source:failures.append("Native conversion changed original fragment mask or water shading code")
	var result={"passed":failures.is_empty() and count==546 and original_vertices==184 and original_triangles==182 and holes==1,"failures":failures,"expandedTriangleVertices":count,"rawSourceVertices":original_vertices,"rawTriangles":original_triangles,"islandHoles":holes,"nativeVertexAndLegacyShaderAnchorsExactAtFloat32":failures.is_empty(),"originalShaderBodyRestoresExactly":restored==source,"originalShaderSha256":source.sha256_text(),"nativeShaderSha256":native.sha256_text(),"scope":"All original indices expanded in original order; native metre positions, unchanged water levels, original legacy float32 XZ shader anchors and UVs checked. Original fragment policy/shading body unchanged by unit conversion. No bed grading or campaign publication."}
	FileAccess.open(OUT,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("HISPANIA_WATER_GEOMETRY ",JSON.stringify(result));quit(0 if result.passed else 1)
