extends "res://native_region_lakes.gd"
## Original triangle-derived loops support multiple lakes and island holes.
func _init(path):super(path)
static func contains_scalar(point,ring):
	var inside=false;var j=ring.size()-1
	for i in ring.size():
		var a=ring[j];var b=ring[i]
		if (a[1]>point.y)!=(b[1]>point.y) and point.x<(b[0]-a[0])*(point.y-a[1])/(b[1]-a[1])+a[0]:inside=not inside
		j=i
	return inside
func at(point):
	for record in records:
		var b=record.boundsMetres
		if point.x<b[0] or point.x>b[2] or point.y<b[1] or point.y>b[3]:continue
		var wet=false
		for ring in record.ringsMetres:
			if contains_scalar(point,ring):wet=not wet
		if wet:return record
	return {}
func exclude_ocean(material):
	var points=PackedVector2Array();var ranges=PackedVector4Array();var bounds=PackedVector4Array()
	for id in records.size():
		var record=records[id];var b=record.boundsMetres
		for ring in record.ringsMetres:
			ranges.append(Vector4(points.size(),ring.size(),id,0));bounds.append(Vector4(b[0],b[1],b[2],b[3]))
			for p in ring:points.append(Vector2(p[0],p[1]))
	assert(points.size()<=512 and ranges.size()<=16,"Bounded original lake uniform budget")
	var count=ranges.size()
	while points.size()<512:points.append(Vector2.ZERO)
	while ranges.size()<16:ranges.append(Vector4.ZERO);bounds.append(Vector4.ZERO)
	var declarations="""
uniform vec2 original_lake_points[512];
uniform vec4 original_lake_ranges[16];
uniform vec4 original_lake_bounds[16];
uniform int original_lake_ring_count=0;
bool original_inland_water(vec2 p){
 bool inside=false;int record=-1;
 for(int r=0;r<16;r++){
  if(r>=original_lake_ring_count)break;
  int id=int(original_lake_ranges[r].z);
  if(id!=record){if(inside)return true;inside=false;record=id;}
  vec4 b=original_lake_bounds[r];
  if(p.x<b.x||p.y<b.y||p.x>b.z||p.y>b.w)continue;
  int start=int(original_lake_ranges[r].x);int count=int(original_lake_ranges[r].y);
  vec2 a=original_lake_points[start+count-1];
  for(int i=0;i<512;i++){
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
