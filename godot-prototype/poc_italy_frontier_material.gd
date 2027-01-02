extends RefCounted
## Evaluate the actual original ground response at the fixed geometry join.
const PATH="res://data/terrain3d/poc-italy/ostia-frontier-shading-v1/manifest.json"
var host
var texture:Texture2D
var source_uniforms=[]
func _init(owner):
	host=owner;var m=JSON.parse_string(FileAccess.get_file_as_string(PATH));assert(m.coldBytesEqual and m.vertexCount==16641);texture=load(m.normalTexture)
	if host.get("world")!=null:
		var target_names=[]
		for uniform in host.fine.material.shader_override.get_shader_uniform_list():target_names.append(String(uniform.name))
		for uniform in host.world.base_material.shader.get_shader_uniform_list():
			if String(uniform.name) in target_names:source_uniforms.append(String(uniform.name))
func bind(active):
	var original=host.get("world")
	if original==null:return
	var material=host.fine.material
	for name in source_uniforms:
		var value=original.base_material.get_shader_parameter(name)
		if value!=null:material.set_shader_param(name,value)
	material.set_shader_param("poc_italy_original_normals",texture);material.set_shader_param("poc_italy_material_active",active)
	material.set_shader_param("poc_italy_material_camera_km",original.distance);material.set_shader_param("camera_distance",original.distance)
static func decorate(code):
	var marker="void fragment() {";assert(code.count(marker)==1,"Native frontier fragment contract changed")
	# Reuse political/habitat helpers already in the native shader. Keep all
	# original ecological/relief/paint response and close/far transitions.
	var original=FileAccess.get_file_as_string("res://terrain.gdshader").replace('#include "res://political_map.gdshaderinc"',"").replace('#include "res://habitat.gdshaderinc"',"")
	original=preload("res://terrain_campaign_ground_shader.gd").decorate(original,preload("res://cartography_rollout.gd").new(),false)
	var start=original.find('#include "res://shoreline.gdshaderinc"');var vertex=original.find("void vertex(){");var body=original.find(" if(northern_political_blend<1.){")
	assert(start>=0 and vertex>start and body>vertex,"Original ground response contract changed")
	var declarations=original.substr(start,vertex-start).replace("varying vec3 world_pos;","").replace("varying vec3 ground_normal;","")
	var response=original.substr(body,original.rfind("}")-body)
	var uv=RegEx.new();uv.compile("\\bUV\\b");response=uv.sub(response,"poc_reference_uv",true)
	var final="""
if(poc_italy_detail_active&&poc_italy_material_active){
 vec2 feature_position=v_vertex.xz*.001+poc_italy_frontier_origin;
 if(roma_showcase_ground.z>0.&&camera_distance<15.&&distance(feature_position,roma_showcase_ground.xy)<roma_showcase_ground.z)discard;
 if(minor_identity_ground.z>0.&&camera_distance<15.&&distance(feature_position,minor_identity_ground.xy)<minor_identity_ground.z)discard;
 vec2 edge=min(v_vertex.xz-poc_italy_frontier_rect.xy,poc_italy_frontier_rect.xy+poc_italy_frontier_rect.zw-v_vertex.xz);
 float native_weight=smoothstep(0.,poc_italy_frontier_band,min(edge.x,edge.y));
 bool roma=poc_roma_contains(v_vertex.xz);if(roma)native_weight=0.;
 if(native_weight<1.){
  vec3 saved_albedo=ALBEDO,saved_normal=NORMAL,saved_map=NORMAL_MAP;
  float saved_roughness=ROUGHNESS,saved_specular=SPECULAR,saved_depth=NORMAL_MAP_DEPTH,saved_ao=AO,saved_ao_light=AO_LIGHT_AFFECT;
  vec2 legacy=v_vertex.xz*.001+poc_italy_frontier_origin;
  vec3 world_pos=vec3(legacy.x,v_vertex.y*.001,legacy.y);
  vec2 geo=poc_italy_frontier_geographic(v_vertex.xz),coast_geo=coast_geographic(world_pos.xz);
  vec2 poc_reference_uv=vec2((geo.x+12.)/87.,(62.-geo.y)/50.);
  vec3 original_normal=poc_italy_original_normal(geo);if(roma)original_normal=poc_roma_original_normal(poc_italy_frontier_offset(v_vertex.xz),original_normal);
  vec3 ground_normal=normalize(mix(original_normal,w_normal,native_weight));
  vec2 coast_region=vec2((geo.x-6.)/14.,(49.-geo.y)/14.);
  bool coast_local=all(greaterThanEqual(coast_region,vec2(0.)))&&all(lessThanEqual(coast_region,vec2(1.)));
  vec2 rq=(coast_region*7168.+.5)/7169.,global_q=(poc_reference_uv*vec2(11136.,6400.)+.5)/vec2(11137.,6401.);
  float land=coast_local?coast_coverage(regional_land,rq):coast_coverage(global_land,global_q);
  land=focus_coast_terrain_surface(world_pos.xz,land).x;
  float northern_weight=1.;float northern_political_blend=political_blend*.24;
  AO=1.;AO_LIGHT_AFFECT=0.;
"""+response+"""
  ALBEDO=mix(ALBEDO,saved_albedo,native_weight);
  NORMAL=normalize(mix(NORMAL,saved_normal,native_weight));
  NORMAL_MAP=normalize(mix(NORMAL_MAP*2.-1.,saved_map*2.-1.,native_weight))*.5+.5;
  ROUGHNESS=mix(ROUGHNESS,saved_roughness,native_weight);SPECULAR=mix(SPECULAR,saved_specular,native_weight);
  NORMAL_MAP_DEPTH=mix(NORMAL_MAP_DEPTH,saved_depth,native_weight);
  AO=mix(AO,saved_ao,native_weight);AO_LIGHT_AFFECT=mix(AO_LIGHT_AFFECT,saved_ao_light,native_weight);
 }
}
"""
	var end=code.rfind("}");assert(end>code.find(marker) and code.substr(end+1).strip_edges().is_empty(),"Native fragment must be final")
	code=code.insert(end,final)
	return preload("res://poc_italy_roma_material.gd").decorate(code.replace(marker,declarations+FileAccess.get_file_as_string("res://poc_italy_frontier_material.gdshaderinc")+"\n"+marker))
