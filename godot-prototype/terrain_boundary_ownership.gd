extends RefCounted
## Three complementary domains in the boundary provider's local metre frame.
var surface
var inner=Rect2()
var outer=Rect2()
var last_error=""
func configure(candidate):
	if surface!=null or candidate==null or not candidate.is_ready():return false
	surface=candidate;inner=surface.inner;outer=surface.outer;return true
func current():return surface!=null and surface.is_ready() and surface.inner==inner and surface.outer==outer
func declarations():return """
uniform vec4 migration_boundary_inner_m;
uniform vec4 migration_boundary_outer_m;
uniform vec2 migration_boundary_origin_km;
bool migration_boundary_contains(vec2 p,vec4 rect){return all(greaterThanEqual(p,rect.xy))&&all(lessThan(p,rect.xy+rect.zw));}
int migration_boundary_owner(vec2 p){
 if(!migration_boundary_contains(p,migration_boundary_outer_m))return 0;
 return migration_boundary_contains(p,migration_boundary_inner_m)?2:1;
}
"""
func patch(code:String,domain:String):
	var id={"legacy":0,"boundary":1,"native":2}.get(domain,-1)
	var marker="void fragment() {" if code.count("void fragment() {")==1 else "void fragment(){"
	if not current() or id<0 or code.count(marker)!=1 or "migration_boundary_owner" in code or "migration_native_owns" in code:last_error="Fresh unowned shader and current boundary required";return ""
	var point="v_vertex.xz" if domain=="native" else "migration_boundary_position.xz"
	if (domain=="native" and "varying vec3 v_vertex;" not in code) or (domain!="native" and "varying vec3 world_pos;" not in code):last_error="Explicit shader coordinate contract required";return ""
	if domain!="native":
		var start=code.find("void vertex()");var opening=code.find("{",start);var end=preload("res://terrain_rendered_boundary_probe.gd").closing_brace(code,opening)
		if start<0 or opening<0 or end<0:return ""
		# Clip in the same metre coordinates actually sent to projection. Legacy
		# kilometre varyings lose precision when subtracting a distant origin.
		code=code.substr(0,end)+"\n migration_boundary_position=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;\n"+code.substr(end)
		code=code.replace("shader_type spatial;","shader_type spatial;\nvarying vec3 migration_boundary_position;")
	return code.replace(marker,declarations()+"\n"+marker+"\n if(migration_boundary_owner("+point+")!="+str(id)+")discard;\n")
func bind(material):
	if not current() or material==null:return false
	var values={"migration_boundary_inner_m":Vector4(inner.position.x,inner.position.y,inner.size.x,inner.size.y),"migration_boundary_outer_m":Vector4(outer.position.x,outer.position.y,outer.size.x,outer.size.y),"migration_boundary_origin_km":Vector2(surface.frame.origin_projected_km[0],surface.frame.origin_projected_km[1])}
	for name in values:
		if material.has_method("set_shader_parameter"):material.set_shader_parameter(name,values[name])
		elif material.has_method("set_shader_param"):material.set_shader_param(name,values[name])
		else:return false
	return true
