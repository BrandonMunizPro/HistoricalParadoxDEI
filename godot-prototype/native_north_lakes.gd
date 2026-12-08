extends RefCounted
const PATH="res://data/terrain3d/native-regions/italy-north-parent-v4/lakes.json"
var records=[]
var polygons={}
var node:MeshInstance3D
func _init():
	records=JSON.parse_string(FileAccess.get_file_as_string(PATH)).lakes
	for record in records:
		var rings=[]
		for ring in record.ringsMetres:
			var p=PackedVector2Array()
			for point in ring:p.append(Vector2(point[0],point[1]))
			rings.append(p)
		polygons[record.id]=rings
func at(point):
	for record in records:
		var b=record.boundsMetres
		if point.x<b[0] or point.x>b[2] or point.y<b[1] or point.y>b[3]:continue
		var rings=polygons[record.id]
		if not Geometry2D.is_point_in_polygon(point,rings[0]):continue
		var hole=false
		for i in range(1,rings.size()):
			if Geometry2D.is_point_in_polygon(point,rings[i]):hole=true;break
		if not hole:return record
	return {}
func open(world):
	var vertices=PackedVector3Array();var uv=PackedVector2Array();var normals=PackedVector3Array()
	for record in records:
		var shape=record.render;var indices=shape.indices
		if indices==null:
			var p=PackedVector2Array()
			for v in shape.vertices:p.append(Vector2(v[0],v[2]))
			indices=Array(Geometry2D.triangulate_polygon(p));assert(not indices.is_empty(),"Original corrected lake ring must triangulate")
		for i in indices:
			var p=shape.vertices[i];vertices.append(Vector3(p[0],record.waterLevelMetres*.001,p[2]));normals.append(Vector3.UP);uv.append(Vector2(.5,0))
	var arrays=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_TEX_UV]=uv
	var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays);mesh.surface_set_material(0,world.inland_water_material)
	node=MeshInstance3D.new();node.name="OriginalNorthernLakeSurfaces";node.mesh=mesh;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;world.add_child(node)
