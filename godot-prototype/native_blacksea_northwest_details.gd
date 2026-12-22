extends "res://native_south_details.gd"
func detail_manifest_path():return "res://data/terrain3d/native-regions/blacksea_northwest-presentation-v1/manifest.json"
func build_catana():pass
func prepare(view):
	super.prepare(view)
	if not prepared:return
	# Retain original water triangles and original per-vertex/regional levels.
	# No invented bed or whole-polygon wet/dry override of original relief.
	var vertices=PackedVector3Array();var normals=PackedVector3Array();var uv=PackedVector2Array()
	for lake in detail_manifest.lakes:
		for index in lake.indices:
			var p=lake.vertices[index];vertices.append(Vector3(p[0],p[1],p[2]));normals.append(Vector3.UP);uv.append(Vector2(.5,0))
	if vertices.is_empty():return
	var arrays=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_TEX_UV]=uv
	var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays);mesh.surface_set_material(0,inland_water_material)
	inland_lake_node=MeshInstance3D.new();inland_lake_node.name="OriginalNorthwesternBlackSeaLakeTriangles";inland_lake_node.mesh=mesh;inland_lake_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(inland_lake_node)
