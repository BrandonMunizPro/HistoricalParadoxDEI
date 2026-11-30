extends SceneTree
## Offline import of licensed authored topology. No primitive building generation.
const BASE="res://assets/settlement-buildings/"
var textures={}
func _initialize():call_deferred("run")
func texture(path):
	if textures.has(path):return textures[path]
	var image=Image.load_from_file(BASE+"source/textures/skins/"+path)
	assert(image!=null);image.generate_mipmaps()
	var output=BASE+path.replace("/","_").replace(".png",".res")
	assert(ResourceSaver.save(ImageTexture.create_from_image(image),output,ResourceSaver.FLAG_COMPRESS)==OK)
	textures[path]=load(output);return textures[path]
func run():
	var materials={};var report=[]
	for row in JSON.parse_string(FileAccess.get_file_as_string(BASE+"conversion.json")):
		var model=JSON.parse_string(FileAccess.get_file_as_string(BASE+row.name+".json"))
		var arrays=[];arrays.resize(Mesh.ARRAY_MAX)
		var vertices=PackedVector3Array();var normals=PackedVector3Array();var uv=PackedVector2Array();var uv2=PackedVector2Array()
		for i in model.positions.size()/3:
			vertices.append(Vector3(model.positions[i*3],model.positions[i*3+1],model.positions[i*3+2])*.001)
			normals.append(Vector3(model.normals[i*3],model.normals[i*3+1],model.normals[i*3+2]))
		for i in model.uv.size()/2:uv.append(Vector2(model.uv[i*2],model.uv[i*2+1]))
		for i in model.uv2.size()/2:uv2.append(Vector2(model.uv2[i*2],model.uv2[i*2+1]))
		arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_TEX_UV]=uv
		if uv2.size()==uv.size():arrays[Mesh.ARRAY_TEX_UV2]=uv2
		var material_key=model.texture.baseTex
		if not materials.has(material_key):
			var material=StandardMaterial3D.new();material.albedo_texture=texture(material_key)
			material.roughness=.85;material.normal_enabled=true;material.normal_texture=texture(model.texture.normTex);material.normal_scale=.6
			material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			var material_path=BASE+"material-"+str(materials.size())+".tres"
			assert(ResourceSaver.save(material,material_path)==OK)
			materials[material_key]=load(material_path)
		var surface=SurfaceTool.new();surface.create_from_arrays(arrays);surface.generate_tangents();surface.index()
		var mesh=surface.commit();mesh.surface_set_material(0,materials[material_key])
		assert(ResourceSaver.save(mesh,BASE+row.name+".res")==OK)
		var bounds=mesh.get_aabb()
		report.append({"name":row.name,"triangles":row.triangles,"boundsKm":{"position":[bounds.position.x,bounds.position.y,bounds.position.z],"size":[bounds.size.x,bounds.size.y,bounds.size.z]},"quality":"licensed_authored_development_art","source":row.source})
	FileAccess.open(BASE+"geometry-manifest.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("BUILDING_ART_BAKED ",JSON.stringify(report));quit()
