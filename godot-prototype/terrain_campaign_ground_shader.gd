extends RefCounted
## Pure existing campaign terrain decoration, shared with private shader review.
static func decorate(code:String,rollout,regional_overlays=true)->String:
	# Terrain coverage no longer controls material opacity: all delivered sections
	# share the same response, including the older Italian parent at their joins.
	code=code.replace("political_blend","northern_political_blend")
	var scope="float northern_weight=1.0;\n float northern_political_blend=political_blend*mix(1.,%.6f,northern_weight);\n bool in_region="%rollout.settings.politicalReplacement
	code=code.replace("bool in_region=",scope)
	var political_code=FileAccess.get_file_as_string("res://political_map.gdshaderinc")
	political_code=rollout.shader_scope()+rollout.shader_scope("reference_balkans_scope",true)+political_code
	political_code="uniform sampler2D reference_local_ids : filter_nearest,repeat_disable;\nuniform sampler2D reference_sicily_ids : filter_nearest,repeat_disable;\n"+political_code
	political_code=political_code.replace("vec3 political_land_color",FileAccess.get_file_as_string("res://reference_borders.gdshaderinc")+"\nvec3 political_land_color")
	political_code=political_code.replace("vec3 political_land_color", "vec4 reference_owner(vec2 q,bool local,bool sicily){vec2 encoded=sicily?texture(reference_sicily_ids,q).rg:(local?texture(reference_local_ids,q).rg:texture(political_boundary_layer,q).rg);float id=round(encoded.r*255.)+256.*round(encoded.g*255.);return texture(political_palette,vec2((id+.5)/float(textureSize(political_palette,0).x),.5));}\nvec3 political_land_color")
	political_code=political_code.replace("q.y=1.-q.y;", "q.y=1.-q.y;\n bool local=geo.x>=6.&&geo.x<=14.&&geo.y>=43.&&geo.y<=47.&&reference_balkans_scope(geo)<=.001;\n bool sicily=!local&&(reference_balkans_scope(geo)>.001||(reference_rollout_scope(geo)>.001&&(geo.x>=14.||geo.y<43.)));\n if(sicily)q=vec2((geo.x-6.)/14.,(49.-geo.y)/14.);\n if(local)q=vec2((geo.x-6.)/8.,(47.-geo.y)/4.);")
	political_code=political_code.replace("vec3 encoded=texture(political_boundary_layer,q).rgb;","vec3 encoded=sicily?texture(reference_sicily_ids,q).rgb:(local?texture(reference_local_ids,q).rgb:texture(political_boundary_layer,q).rgb);")
	for expression in ["q","q+dx","q-dx","q+dy","q-dy","q+hx","q-hx","q+hy","q-hy"]:
		political_code=political_code.replace("political_owner_color("+expression+")","reference_owner("+expression+",local,sicily)")
	# Reference regions use one edge path; do not also evaluate the legacy rim.
	political_code=political_code.replace("if(political_ids_mode){\n    // Continuous","if(political_ids_mode){\n    if(reference_rollout_scope(geo)>.5){boundary=reference_antialiased_edge(q,local,sicily);strength=.62;}else{\n    // Continuous")
	political_code=political_code.replace("strength=.80;","strength=.80;\n    }")
	# A separate bounded raster prevents the Italian detail UVs clamping in Greece.
	political_code=political_code.replace("bool sicily)","bool sicily,bool eastern)").replace("local,sicily)","local,sicily,eastern)")
	political_code=political_code.replace("texture(reference_sicily_ids,q)","reference_detail(q,eastern)")
	political_code=political_code.replace("bool local=geo.x", "bool eastern=reference_balkans_scope(geo)>.001;\n bool local=geo.x")
	political_code=political_code.replace("if(local)q=vec2((geo.x-6.)/8.,(47.-geo.y)/4.);", "if(local)q=vec2((geo.x-6.)/8.,(47.-geo.y)/4.);\n if(eastern)q=vec2((geo.x-14.)/11.,(46.-geo.y)/10.);")
	political_code="uniform sampler2D reference_balkans_ids : filter_nearest,repeat_disable;\nvec4 reference_detail(vec2 q,bool eastern){return eastern?texture(reference_balkans_ids,q):texture(reference_sicily_ids,q);}\n"+political_code
	# Declare the Italy sampler before the shared selector function.
	political_code=political_code.replace("vec4 reference_detail", "uniform sampler2D reference_sicily_ids : filter_nearest,repeat_disable;\nvec4 reference_detail").replace("uniform sampler2D reference_local_ids : filter_nearest,repeat_disable;\nuniform sampler2D reference_sicily_ids : filter_nearest,repeat_disable;", "uniform sampler2D reference_local_ids : filter_nearest,repeat_disable;")
	code=code.replace('#include "res://political_map.gdshaderinc"',political_code)
	code=code.replace("uniform float detail_strength=1.0;","uniform float detail_strength=1.0;\nuniform sampler2D reference_lake_bed : filter_nearest,repeat_disable;\nvec2 reference_uv(vec2 geo){return vec2((geo.x-6.)/8.,(47.-geo.y)/4.);}")
	code=code.replace("world_pos=VERTEX;ground_normal=NORMAL;","vec2 lakeq=reference_uv(geo);\n if(all(greaterThanEqual(lakeq,vec2(0.)))&&all(lessThanEqual(lakeq,vec2(1.)))){vec4 bed=texture(reference_lake_bed,lakeq);if(bed.r>.5)VERTEX.y=min(VERTEX.y,bed.g*4.-.025);}\n world_pos=VERTEX;ground_normal=NORMAL;")
	code=code.replace("if(land<.5)discard;","vec2 lakeq=reference_uv(coast_geo);\n if(all(greaterThanEqual(lakeq,vec2(0.)))&&all(lessThanEqual(lakeq,vec2(1.)))){if(texture(reference_lake_bed,lakeq).r>.5)discard;}\n if(land<.5)discard;")
	# Preserve source-derived normals; damp only high-frequency surface variation.
	code=code.replace("float wide=noise(p*.035),middle=noise(p*.24);","float wide=.5+(noise(p*.035)-.5)*mix(1.,.25,northern_weight),middle=.5+(noise(p*.24)-.5)*mix(1.,.2,northern_weight);")
	code=code.replace("landscape*=.65+habitat_noise(p*.8)*.50+middle*.15;","landscape*=mix(.65+habitat_noise(p*.8)*.50+middle*.15,.94+habitat_noise(p*.8)*.07+middle*.04,northern_weight);")
	code=code.replace("ALBEDO=mix(macro*.57,regional,region_weight);","ALBEDO=regional;")
	if regional_overlays:
		code=preload("res://balkans_surface.gd").decorate_shader(code)
		code=preload("res://alpine_surface.gd").decorate_shader(code)
	if regional_overlays and not OS.get_cmdline_user_args().has("--northern-baseline") and FileAccess.file_exists("res://data/gaul/manifest.json"):
		# Retiring the Alpine mesh also retires its clip in every inherited
		# material, including the Balkan overlay. Otherwise both can discard
		# the same Adriatic fragments and expose the background through land.
		code=code.replace("if(alpine_detail_enabled&&camera_distance<3300.){float aw=alpine_scope(coast_geo);if(alpine_overlay_mesh){if(aw<.0005)discard;}else{if(aw>.001)discard;}}else if(alpine_overlay_mesh){discard;}","")
	if regional_overlays:
		code=preload("res://anatolia_surface.gd").decorate_shader(code)
		code=preload("res://eastern_surface.gd").decorate_shader(code)
	code=code.replace("if(land<.5)discard;","vec2 shore_surface=focus_coast_terrain_surface(world_pos.xz,land);land=shore_surface.x;if(shore_surface.y>.5)discard;\n if(land<.5)discard;")
	return code

static func resolve(source_code,policy):
	if not policy is Dictionary or not policy.get("dependencies") is Dictionary or policy.dependencies.is_empty():return {}
	for path in policy.dependencies:
		if FileAccess.get_sha256(path)!=policy.dependencies[path]:return {}
	var base=FileAccess.get_file_as_string("res://terrain.gdshader")
	var expected=decorate(base,preload("res://cartography_rollout.gd").new())
	var normalized=source_code.replace("\r\n","\n")
	if normalized!=base.replace("\r\n","\n") and normalized!=expected.replace("\r\n","\n"):return {}
	return {"path":"reviewed-campaign-ground/"+normalized.sha256_text(),"mode":"mesh_local","code":source_code,"dependencies":policy.dependencies}
