extends RefCounted
## Private Tiber rendering compatibility. Does not change contact/height authority.
const Ground=preload("res://terrain_campaign_ground_shader.gd")
var frame
var frame_id=""
var source_ref:WeakRef
var target_ref:WeakRef
var source_shader:Shader
var source_code=""
var native_shader:Shader
var native_code=""
var dependencies={}
var names=[]
var last_error=""
var transition_rect=Rect2()
var transition_width=0.
func enable_material_transition(ownership,width_metres:float):
	if not current() or transition_width>0. or ownership==null or not ownership.current() or ownership.frame!=frame:return reject("Fresh current native skin and matching ownership required")
	if not is_finite(width_metres) or width_metres<=0. or width_metres>min(ownership.rect.size.x,ownership.rect.size.y)*.5:return reject("Material transition width must fit inside native ownership")
	# The first private pilot is a solid rectangle. Do not silently skip hole
	# edges; irregular ownership needs its own reviewed geographic distance field.
	for y in ownership.mask.get_height():
		for x in ownership.mask.get_width():
			if ownership.mask.get_pixel(x,y).r!=1.:return reject("Material transition currently requires solid rectangular ownership")
	var fields=parts(source_code)
	var code=preload("res://terrain_native_material_transition.gd").patch(native_code,fields.declarations)
	if code.is_empty():return reject("Source/native material response contract unavailable")
	native_code=code;native_shader.code=code;transition_rect=ownership.rect;transition_width=width_metres
	names.clear()
	var source=source_ref.get_ref()
	for uniform in native_shader.get_shader_uniform_list():
		var name=String(uniform.name)
		if source.shader.get_shader_uniform_list().any(func(item):return item.name==name):names.append(name)
	return sync_uniforms()
func reject(message):last_error=message;return false
static func section(code:String,start:String,finish:String):
	if code.count(start)!=1 or code.count(finish)!=1:return ""
	var a=code.find(start);var b=code.find(finish,a)
	return code.substr(a,b-a) if b>a else ""
static func parts(code:String):
	# Take the actual reviewed legacy helpers/mask, including lake and fixed-coast
	# decorators. Do not carry resident LOD/child clips into the native renderer.
	var shared=Ground.decorate(FileAccess.get_file_as_string("res://terrain.gdshader"),preload("res://cartography_rollout.gd").new(),false)
	# Political construction is identical; the mask intentionally omits the
	# separate regional mesh ownership rules of the original composite renderer.
	var political=section(code,"uniform sampler2D reference_balkans_ids",'#include "res://habitat.gdshaderinc"')
	var mask=section(shared," vec2 coast_geo=coast_geographic(world_pos.xz);"," vec2 cover_inset=")
	var paint=section(code," // Local art mask changes only surface response; geometry uses existing DEM inputs."," ROUGHNESS=.94;SPECULAR=.12;")
	var paint_uniforms=section(code,"uniform sampler2D foundation_ground:","uniform sampler2D foundation_normal:")+section(code,"uniform sampler2D roma_landscape_mask:","// Explicit opt-in Roma showcase")
	if political.is_empty() or mask.is_empty() or paint.is_empty() or paint_uniforms.is_empty():return {}
	var declarations="""
#include "res://shoreline.gdshaderinc"
uniform sampler2D regional_land:filter_linear,repeat_disable;
uniform sampler2D global_land:filter_linear,repeat_disable;
uniform sampler2D strategic_land:filter_linear,repeat_disable;
uniform sampler2D reference_lake_bed:filter_nearest,repeat_disable;
uniform float camera_distance=1000.;
uniform vec3 roma_showcase_ground=vec3(0.);
uniform vec3 minor_identity_ground=vec3(0.);
uniform vec2 migration_surface_origin_km;
vec2 reference_uv(vec2 geo){return vec2((geo.x-6.)/8.,(47.-geo.y)/4.);}
"""
	var exclusions="""
 if(roma_showcase_ground.z>0.&&camera_distance<15.&&distance(world_pos.xz,roma_showcase_ground.xy)<roma_showcase_ground.z)discard;
 if(minor_identity_ground.z>0.&&camera_distance<15.&&distance(world_pos.xz,minor_identity_ground.xy)<minor_identity_ground.z)discard;
"""
	return {"declarations":declarations+political+paint_uniforms,"mask":exclusions+mask,"paint":paint}
static func patch(native_code:String,legacy_code:String):
	var fields=parts(legacy_code)
	var marker="void fragment() {" if native_code.count("void fragment() {")==1 else "void fragment(){"
	# The pinned Terrain3D generator puts fragment last. Fail closed if that
	# contract changes; never guess a closing brace in an arbitrary shader.
	if fields.is_empty() or native_code.count(marker)!=1 or "varying vec3 v_vertex;" not in native_code or "migration_surface_origin_km" in native_code:return ""
	var end=native_code.rfind("}")
	if end<native_code.find(marker) or not native_code.substr(end+1).strip_edges().is_empty() or "void light(" in native_code:return ""
	var replacement=float(preload("res://cartography_rollout.gd").new().settings.politicalReplacement)
	var paint="\n if(political_blend*%.6f<1.){\n"%replacement+fields.paint+"\n }\n"
	var tint="\n if(political_blend>0.){ALBEDO=mix(ALBEDO,political_land_color(coast_geo,world_pos.xz),political_blend*%.6f);}\n"%replacement
	var result=native_code.substr(0,end)+paint+tint+native_code.substr(end)
	return result.replace(marker,fields.declarations+"\n"+marker+"\n vec3 world_pos=vec3(v_vertex.x*.001+migration_surface_origin_km.x,v_vertex.y*.001,v_vertex.z*.001+migration_surface_origin_km.y);\n"+fields.mask)
func configure(coordinates,source:ShaderMaterial,target,policy):
	if frame!=null:return reject("Native surface skin is single use")
	if coordinates==null or source==null or source.shader==null or target==null:return reject("Frame and original ground/native materials required")
	var reviewed=Ground.resolve(source.shader.code,policy)
	if reviewed.is_empty():return reject("Native skin requires fingerprinted campaign ground")
	var expected=Ground.decorate(FileAccess.get_file_as_string("res://terrain.gdshader"),preload("res://cartography_rollout.gd").new())
	if source.shader.code.replace("\r\n","\n")!=expected.replace("\r\n","\n"):return reject("Native skin requires fully decorated campaign ground")
	var code=patch(RenderingServer.shader_get_code(target.get_shader_rid()),source.shader.code)
	if code.is_empty():return reject("Native surface shader contract unavailable")
	frame=coordinates;frame_id=frame.frame_id();source_ref=weakref(source);target_ref=weakref(target);source_shader=source.shader;source_code=source.shader.code
	native_code=code;dependencies=policy.dependencies.duplicate()
	native_shader=Shader.new();native_shader.code=code
	for uniform in native_shader.get_shader_uniform_list():
		var name=String(uniform.name)
		if source.shader.get_shader_uniform_list().any(func(item):return item.name==name):names.append(name)
	target.shader_override=native_shader;target.shader_override_enabled=true
	return sync_uniforms()
func current():
	var source=source_ref.get_ref() if source_ref!=null else null
	var target=target_ref.get_ref() if target_ref!=null else null
	return frame!=null and frame.frame_id()==frame_id and source!=null and source.shader==source_shader and source.shader.code==source_code and target!=null and target.shader_override==native_shader and target.shader_override_enabled and native_shader.code==native_code
func source_files_current():
	if not current():return false
	for path in dependencies:
		if FileAccess.get_sha256(path)!=dependencies[path]:return false
	return true
func sync_uniforms():
	if not current():return reject("Native surface frame or material changed")
	var source=source_ref.get_ref();var target=target_ref.get_ref()
	for name in names:target.set_shader_param(name,source.get_shader_parameter(name))
	target.set_shader_param("migration_surface_origin_km",Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1]))
	if transition_width>0.:
		target.set_shader_param("migration_material_rect_m",Vector4(transition_rect.position.x,transition_rect.position.y,transition_rect.size.x,transition_rect.size.y))
		target.set_shader_param("migration_material_width_m",transition_width)
	return true
