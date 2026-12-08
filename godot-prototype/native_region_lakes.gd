extends RefCounted
var records=[]
var polygons={}
var node:MeshInstance3D
func exclude_ocean(material):
	# Ocean UVs are native world XZ metres. Keep original inland waters calm;
	# this derived private material never changes the bookmarked water assets.
	var points=PackedVector2Array();var ranges=PackedVector2Array();var bounds=PackedVector4Array()
	for record in records:
		for ring in polygons[record.id]:
			ranges.append(Vector2(points.size(),ring.size()));bounds.append(Vector4(record.boundsMetres[0],record.boundsMetres[1],record.boundsMetres[2],record.boundsMetres[3]))
			points.append_array(ring)
	assert(points.size()<=128 and ranges.size()<=8)
	var count=ranges.size()
	while points.size()<128:points.append(Vector2.ZERO)
	while ranges.size()<8:ranges.append(Vector2.ZERO);bounds.append(Vector4.ZERO)
	var declarations="""
uniform vec2 original_lake_points[128];
uniform vec2 original_lake_ranges[8];
uniform vec4 original_lake_bounds[8];
uniform int original_lake_ring_count=0;
bool original_inland_water(vec2 p){
 bool inside=false;
 for(int r=0;r<8;r++){
  if(r>=original_lake_ring_count)break;
  vec4 b=original_lake_bounds[r];
  if(p.x<b.x||p.y<b.y||p.x>b.z||p.y>b.w)continue;
  int start=int(original_lake_ranges[r].x);int count=int(original_lake_ranges[r].y);
  vec2 a=original_lake_points[start+count-1];
  for(int i=0;i<128;i++){
   if(i>=count)break;
   vec2 c=original_lake_points[start+i];
   if((a.y>p.y)!=(c.y>p.y)){
    if(p.x<(c.x-a.x)*(p.y-a.y)/(c.y-a.y)+a.x)inside=!inside;
   }
   a=c;
  }
 }
 return inside;
}
"""
	assert(material.shader.code.contains("void fragment() {"))
	var shader=Shader.new();shader.code=material.shader.code.replace("void fragment() {",declarations+"\nvoid fragment() {\nif(original_inland_water(UV))discard;")
	material.shader=shader;material.set_shader_parameter("original_lake_points",points);material.set_shader_parameter("original_lake_ranges",ranges);material.set_shader_parameter("original_lake_bounds",bounds);material.set_shader_parameter("original_lake_ring_count",count)
func _init(path):
	records=JSON.parse_string(FileAccess.get_file_as_string(path)).lakes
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
	node=MeshInstance3D.new();node.name="OriginalRegionalLakeSurfaces";node.mesh=mesh;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;world.add_child(node)
