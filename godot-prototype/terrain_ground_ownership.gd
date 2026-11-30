extends RefCounted
## Private complementary ground clipping. Does not grant regional eligibility.
const Mask=preload("res://terrain_candidate_land_mask.gd")
var frame
var frame_id=""
var rect=Rect2()
var mask:Image
var texture:ImageTexture
var last_error=""
var _digest=""
var _rect=Rect2()
var _size=Vector2i.ZERO
func reject(message):last_error=message;return false
func configure(coordinates,local_rect:Rect2,coverage:Image):
	if frame!=null:return reject("Ground ownership is single use")
	if coordinates==null or coverage==null or coverage.is_empty():return reject("Frame and explicit ownership image required")
	if coverage.get_width()>1024 or coverage.get_height()>1024:return reject("Ownership image exceeds diagnostic bound")
	for value in [local_rect.position.x,local_rect.position.y,local_rect.size.x,local_rect.size.y]:
		if not is_finite(value):return reject("Finite metre bounds required")
	if local_rect.size.x<=0. or local_rect.size.y<=0.:return reject("Positive metre bounds required")
	var copied=coverage.duplicate();copied.convert(Image.FORMAT_R8)
	for y in copied.get_height():
		for x in copied.get_width():
			var red=copied.get_pixel(x,y).r
			if red!=0. and red!=1.:return reject("Ownership pixels must be exactly zero or one")
	frame=coordinates;frame_id=frame.frame_id();rect=local_rect;_rect=local_rect
	mask=copied;_size=mask.get_size();_digest=Mask.digest(mask.get_data());texture=ImageTexture.create_from_image(mask)
	return true
func current():
	return frame!=null and frame.frame_id()==frame_id and rect==_rect and mask.get_size()==_size and Mask.digest(mask.get_data())==_digest and texture!=null and Vector2i(texture.get_width(),texture.get_height())==_size and Mask.digest(texture.get_image().get_data())==_digest
func owns_local(point:Vector2):
	if frame==null or frame.frame_id()!=frame_id or rect!=_rect or mask.get_size()!=_size or not is_finite(point.x) or not is_finite(point.y) or not rect.has_point(point):return false
	var uv=(point-rect.position)/rect.size
	if uv.x<0. or uv.y<0. or uv.x>=1. or uv.y>=1.:return false
	return mask.get_pixel(floori(uv.x*mask.get_width()),floori(uv.y*mask.get_height())).r==1.
func declarations():
	return """
uniform sampler2D migration_ground_ownership:filter_nearest,repeat_disable;
uniform vec4 migration_ground_rect_m;
uniform vec2 migration_ground_origin_km;
bool migration_native_owns(vec2 p){
 vec2 uv=(p-migration_ground_rect_m.xy)/migration_ground_rect_m.zw;
 if(any(lessThan(uv,vec2(0.)))||any(greaterThanEqual(uv,vec2(1.))))return false;
 ivec2 pixel=ivec2(floor(uv*vec2(textureSize(migration_ground_ownership,0))));
 return texelFetch(migration_ground_ownership,pixel,0).r>.5;
}
"""
func patch_shader(code:String,native:bool):
	var marker="void fragment() {" if code.count("void fragment() {")==1 else "void fragment(){"
	if frame==null or code.count(marker)!=1 or "migration_native_owns" in code:last_error="Expected one unmodified ground fragment function";return ""
	if native:
		if "varying vec3 v_vertex;" not in code:last_error="Native ground world-coordinate contract missing";return ""
	else:
		if "varying vec3 world_pos;" not in code:last_error="Legacy ground kilometre-coordinate contract missing";return ""
	var point="v_vertex.xz" if native else "(world_pos.xz-migration_ground_origin_km)*1000."
	var condition="!migration_native_owns("+point+")" if native else "migration_native_owns("+point+")"
	return code.replace(marker,declarations()+"\n"+marker+"\n if("+condition+")discard;\n")
func bind(material):
	if frame==null or frame.frame_id()!=frame_id:return reject("Ground ownership frame is stale")
	var values={"migration_ground_ownership":texture,"migration_ground_rect_m":Vector4(rect.position.x,rect.position.y,rect.size.x,rect.size.y),"migration_ground_origin_km":Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1])}
	if not is_instance_valid(material):return reject("Ground material unavailable")
	for name in values:
		if material.has_method("set_shader_parameter"):material.set_shader_parameter(name,values[name])
		elif material.has_method("set_shader_param"):material.set_shader_param(name,values[name])
		else:return reject("Ground material does not expose shader parameters")
	return true
