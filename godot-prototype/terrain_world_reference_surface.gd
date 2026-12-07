extends RefCounted
## Reference demo's complete native PBR shader; geographic composition only.
## Native vertex code is retained verbatim. No tessellation/displacement/noise land.
const MATERIAL="res://demo/data/M_terrain.tres"
const ASSETS="res://assets/terrain3d/terrain-assets.tres"
var native_code=""
var material
var assets
var last_error=""
func configure(terrain):
	terrain.material=material.duplicate(true);terrain.material.world_background=0
	terrain.material.displacement_scale=0.;terrain.tessellation_level=0
	terrain.assets=assets.duplicate(true)
func prepare():
	material=load(MATERIAL).duplicate(true);assets=load(ASSETS)
	material.world_background=0;material.displacement_scale=0.
	var probe=Terrain3D.new();probe.region_size=256;probe.collision_mode=0;probe.free_editor_textures=false
	configure(probe);Engine.get_main_loop().root.add_child(probe)
	native_code=RenderingServer.shader_get_code(probe.material.get_shader_rid());probe.free()
	if native_code.count("void fragment() {")!=1 or not native_code.contains("vec3 displacement = vec3(0.)"):
		last_error="Reference native shader structure changed or displacement enabled";return false
	return true
func patch(source_code):
	var vertex=source_code.find("void vertex(){")
	if vertex<0:last_error="Original geographic shader declarations unavailable";return ""
	var declarations=source_code.substr(0,vertex).replace("shader_type spatial;","").replace("render_mode cull_disabled;","")
	declarations=declarations.replace("varying vec3 world_pos;","").replace("varying vec3 ground_normal;","")
	declarations+="\nuniform vec2 area_surface_origin_km;\nuniform float area_km_per_render_unit=.1;\nuniform bool area_detail_hole=false;\nuniform bool area_detail_clip=false;\nuniform vec4 area_detail_rect;\nuniform int area_detail_count=0;\nuniform vec4 area_detail_rects[3];\nuniform float area_water_time=0.;\n"
	# Keep the upstream ocean's actual wave functions, used for cosmetic normals
	# only. Its vertex displacement/refraction/foam are not claimed as migrated.
	var ocean=FileAccess.get_file_as_string("res://addons/terrain_3d/extras/shaders/ocean_shader.gdshader")
	var begin=ocean.find("float hash(vec2 p)");var end=ocean.find("void vertex()")
	if begin<0 or end<begin:last_error="Reference ocean function structure changed";return ""
	ocean=ocean.substr(begin,end-begin)
	for name in ["ocean_height","octave","noise","hash"]:ocean=ocean.replace(name+"(","area_wave_"+name+"(")
	ocean=ocean.replace("TIME * time_scale","area_water_time * 8.0").replace("ocean_scale","2.0").replace("height_scale","3.0")
	declarations+=ocean
	var code=native_code
	# One render unit is 100 metres. Convert texture frequency, not node scale.
	if code.count("= _texture_uv_scale_array[")!=3:last_error="Native texture-frequency contract changed";return ""
	code=code.replace("= _texture_uv_scale_array[","= 100.0 * _texture_uv_scale_array[")
	# Old baked colors/alpha are not PBR tint or wetness. Use canonical climate
	# fields below, leaving these immutable terrain files untouched.
	code=code.replace("ALBEDO = mat.albedo_height.rgb * color_map.rgb;","ALBEDO = mat.albedo_height.rgb;")
	code=code.replace("float wetness = fma(color_map.a, -2., 1.);","float wetness = 0.0;")
	# The regional mesh is coarser than the original relief-normal source.
	# Blend that measured/geographic shading field at regional distances; close
	# views continue to use their actual native normals. No height is changed.
	var relief="vec2 area_native_geo=coast_geographic(v_vertex.xz*.1+area_surface_origin_km);\n vec2 area_native_uv=vec2((area_native_geo.x+12.)/87.,(62.-area_native_geo.y)/50.);\n vec3 area_relief_normal=normalize(texture(strategic_relief,area_native_uv).rgb*2.-1.);\n if(_vertex_spacing>=1.)w_normal=normalize(mix(w_normal,area_relief_normal,.72*smoothstep(2.,35.,camera_distance)));\n "
	code=code.replace("vec3 w_tangent =",relief+"vec3 w_tangent =")
	# Globally anchored broad variation agrees between coarse and city grids.
	code=code.replace("fma(uv, vec2(noise1_scale * .1)","fma(v_vertex.xz + area_surface_origin_km / area_km_per_render_unit, vec2(noise1_scale * .1)")
	code=code.replace("uv * noise2_scale * .1","(v_vertex.xz + area_surface_origin_km / area_km_per_render_unit) * noise2_scale * .1")
	var ownership="\n bool area_inside_detail=all(greaterThanEqual(v_vertex.xz,area_detail_rect.xy))&&all(lessThan(v_vertex.xz,area_detail_rect.xy+area_detail_rect.zw));\n bool area_parent_hole=area_inside_detail;\n for(int i=0;i<3;i++){if(i>=area_detail_count)break;vec4 r=area_detail_rects[i];area_parent_hole=area_parent_hole||(all(greaterThanEqual(v_vertex.xz,r.xy))&&all(lessThan(v_vertex.xz,r.xy+r.zw)));}\n if((area_detail_hole&&area_parent_hole)||(area_detail_clip&&!area_inside_detail))discard;\n"
	code=code.replace("void fragment() {",declarations+"\nvoid fragment() {"+ownership)
	var suffix=FileAccess.get_file_as_string("res://terrain_world_reference_surface.gdshaderinc")
	var closing=code.rfind("}")
	return code.substr(0,closing)+suffix+code.substr(closing)
func bind(target):
	var params={"auto_base_texture":0,"auto_overlay_texture":2,"auto_slope":1.4,"auto_height_reduction":0.,"dual_scale_texture":2,"dual_scale_near":1.,"dual_scale_far":1.7,"dual_scale_reduction":.3,"bias_distance":5.12,"mipmap_bias":1.15,"distant_normal_scale":1.,"noise1_scale":.002,"noise2_scale":.006,"macro_variation1":Color(.87,.90,.84),"macro_variation2":Color(.92,.90,.85)}
	for key in params:target.set_shader_param(key,params[key])
