extends SceneTree
const ROOT="res://data/terrain3d/continuous-base/v1/"
func _initialize():call_deferred("run")
func run():
	if FileAccess.file_exists(ROOT+"manifest.json"):push_error("Retain completed continuous base");quit(1);return
	var stage=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"stage.json"))
	var size=Vector2i(stage.overviewImageSize[0],stage.overviewImageSize[1]);var spacing=stage.overviewSpacingMetres
	var values=FileAccess.get_file_as_bytes(ROOT+"overview-height.bin").to_float32_array()
	assert(values.size()==size.x*size.y)
	var vertices=PackedVector3Array();var normals=PackedVector3Array();var indices=PackedInt32Array()
	vertices.resize(values.size());normals.resize(values.size());indices.resize((size.x-1)*(size.y-1)*6)
	var index=0
	for y in size.y:
		for x in size.x:
			var i=y*size.x+x
			vertices[i]=Vector3(stage.overviewStartMetres[0]+x*spacing,values[i],stage.overviewStartMetres[1]+y*spacing)
			normals[i]=Vector3(values[y*size.x+maxi(0,x-1)]-values[y*size.x+mini(size.x-1,x+1)],spacing*2.,values[maxi(0,y-1)*size.x+x]-values[mini(size.y-1,y+1)*size.x+x]).normalized()
			if x<size.x-1 and y<size.y-1:
				for v in [i,i+size.x,i+1,i+1,i+size.x,i+size.x+1]:indices[index]=v;index+=1
		if y%64==0:await process_frame
	var arrays=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_INDEX]=indices
	var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	assert(ResourceSaver.save(mesh,ROOT+"overview.res",ResourceSaver.FLAG_COMPRESS)==OK)
	stage.sources[ROOT+"overview.res"]=FileAccess.get_sha256(ROOT+"overview.res")
	stage.status="built_visual_substrate_not_campaign_live";stage.overviewVertices=vertices.size();stage.overviewTriangles=indices.size()/3
	FileAccess.open(ROOT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true))
	print("CONTINUOUS_BASE_BUILT vertices=",vertices.size()," triangles=",indices.size()/3);quit()
