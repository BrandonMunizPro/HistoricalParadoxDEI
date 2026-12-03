extends RefCounted
## Source material evaluation on native geometry; no height or ownership edits.
static func patch(code:String,skin_declarations:String):
	var shared=preload("res://terrain_campaign_ground_shader.gd").decorate(FileAccess.get_file_as_string("res://terrain.gdshader"),preload("res://cartography_rollout.gd").new(),false)
	var start=shared.find('#include "res://shoreline.gdshaderinc"');var vertex=shared.find("void vertex(){")
	var body_start=shared.find(" if(northern_political_blend<1.){")
	var end=shared.rfind("}");var native_end=code.rfind("}")
	if start<0 or vertex<start or body_start<vertex or end<body_start or native_end<0 or code.count(skin_declarations)!=1 or "vec3 w_normal =" not in code:return ""
	var declarations=shared.substr(start,vertex-start).replace("varying vec3 world_pos;","").replace("varying vec3 ground_normal;","")
	declarations+="\nuniform vec2 migration_surface_origin_km;\nuniform vec4 migration_material_rect_m;\nuniform float migration_material_width_m=0.;\n"
	var body=shared.substr(body_start,end-body_start)
	# Geographic UVs are evaluated before native origin subtraction. Native UVs
	# are Terrain3D grid coordinates and must never feed the source cartography.
	var uv=RegEx.new();uv.compile("\\bUV\\b");body=uv.sub(body,"migration_material_uv",true)
	var replacement=float(preload("res://cartography_rollout.gd").new().settings.politicalReplacement)
	var response="""
 if(migration_material_width_m>0.){
  vec2 edge=min(v_vertex.xz-migration_material_rect_m.xy,migration_material_rect_m.xy+migration_material_rect_m.zw-v_vertex.xz);
  float native_weight=smoothstep(0.,migration_material_width_m,min(edge.x,edge.y));
  if(native_weight<1.){
   vec3 saved_albedo=ALBEDO,saved_normal=NORMAL,saved_map=NORMAL_MAP;
   float saved_roughness=ROUGHNESS,saved_specular=SPECULAR,saved_depth=NORMAL_MAP_DEPTH,saved_ao=AO,saved_ao_light=AO_LIGHT_AFFECT;
   vec3 ground_normal=normalize(w_normal);
   vec2 geo=coast_geo,migration_material_uv=vec2((coast_geo.x+12.)/87.,(62.-coast_geo.y)/50.);
   float northern_weight=1.;
"""
	response+="float northern_political_blend=political_blend*%.6f;\n"%replacement+body
	response+="""
   ALBEDO=mix(ALBEDO,saved_albedo,native_weight);
   ROUGHNESS=mix(ROUGHNESS,saved_roughness,native_weight);
   SPECULAR=mix(SPECULAR,saved_specular,native_weight);
   NORMAL=normalize(mix(NORMAL,saved_normal,native_weight));
   NORMAL_MAP=normalize(mix(NORMAL_MAP*2.-1.,saved_map*2.-1.,native_weight))*.5+.5;
   NORMAL_MAP_DEPTH=mix(NORMAL_MAP_DEPTH,saved_depth,native_weight);
   AO=mix(1.,saved_ao,native_weight);AO_LIGHT_AFFECT=mix(0.,saved_ao_light,native_weight);
  }
 }
"""
	return (code.substr(0,native_end)+response+code.substr(native_end)).replace(skin_declarations,declarations)
