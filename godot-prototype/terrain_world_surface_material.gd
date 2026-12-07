extends RefCounted
## Native reference PBR rendering with original geographic masks and declarations.
## Only fragment coordinates cross the strategic render-unit boundary; native
## clipmap vertices, height maps and normals remain owned by Terrain3D.
const Sources=preload("res://terrain_world_area_sources.gd")
var source_material:ShaderMaterial
var source_code=""
var last_error=""
var bound_uniforms=[]
var fingerprints={}
var land_image:Image
var regional_land_image:Image
var reference_enabled=true
var reference=preload("res://terrain_world_reference_surface.gd").new()
var water_time=0.
func prepare(sun):
	if source_material!=null:return true
	var owner=preload("res://world.gd").new()
	owner.sun=sun;owner.sites=owner.read_json("data/sites.json")
	owner.visual_settings=owner.read_json("data/visual-settings.json")
	# Reuse the production binding method, rather than approximating the textures,
	# climate settings, river-corridor mask, rock response and relief parameters.
	owner.make_material()
	land_image=owner.global_land;regional_land_image=owner.regional_land
	source_material=owner.base_material;source_code=source_material.shader.code
	owner.presentation=null;owner.free()
	fingerprints["res://terrain.gdshader"]=FileAccess.get_sha256("res://terrain.gdshader")
	for path in ["res://world.gd","res://data/visual-settings.json","res://data/foundation-settings.json","res://data/environment-presentation.json"]:fingerprints[path]=FileAccess.get_sha256(path)
	reference_enabled=not "--terrain-legacy-surface" in OS.get_cmdline_user_args()
	if reference_enabled and not reference.prepare():last_error=reference.last_error;return false
	return true
func configure_native(terrain):
	if reference_enabled:reference.configure(terrain)
	else:terrain.material=Terrain3DMaterial.new();terrain.material.world_background=0
func patch(native_code):
	if reference_enabled:
		var code=reference.patch(source_code)
		if code.is_empty():last_error=reference.last_error
		return code
	var vertex=source_code.find("void vertex(){");var fragment=source_code.find("void fragment(){")
	var marker="void fragment() {"
	if vertex<0 or fragment<vertex or native_code.count(marker)!=1 or source_code.count("if(land<.5)discard;")!=1:
		last_error="Original/native terrain shader structure changed";return ""
	var declarations=source_code.substr(0,vertex).replace("shader_type spatial;","").replace("render_mode cull_disabled;","")
	declarations=declarations.replace("varying vec3 world_pos;","").replace("varying vec3 ground_normal;","")
	declarations+="\nuniform vec2 area_surface_origin_km;\nuniform float area_km_per_render_unit=.1;\nuniform bool area_detail_hole=false;\nuniform bool area_detail_clip=false;\nuniform vec4 area_detail_rect;\nuniform int area_detail_count=0;\nuniform vec4 area_detail_rects[3];\n"
	var body=source_code.substr(fragment+"void fragment(){".length(),source_code.rfind("}")-fragment-"void fragment(){".length())
	var uv=RegEx.new();uv.compile("\\bUV\\b");body=uv.sub(body,"area_geographic_uv",true)
	# The original source's full-resolution coast masks select land response.
	# Keep its water fragments visible as sea on the native surface.
	# Its very-far parent mesh swaps to a coarse mask above 2800 km. Whole-map
	# native coverage needs the original full-resolution geographic coast instead.
	body=body.replace("if(camera_distance>2800.0)land=mix(land,texture(strategic_land,coast_uv).r,smoothstep(2800.0,4000.0,camera_distance));","")
	body=body.replace("if(land<.5)discard;","if(land>=.5&&all(greaterThanEqual(area_geo,vec2(-12.,12.)))&&all(lessThanEqual(area_geo,vec2(75.,62.)))){")
	body=body.replace("if(land>=.5&&all(","land=focus_coast_terrain_land(world_pos.xz,land);if(land>=.5&&all(")
	body+="\n}else{ALBEDO=vec3(.012,.075,.125);ROUGHNESS=.35;SPECULAR=.4;NORMAL_MAP=vec3(.5,.5,1.);NORMAL_MAP_DEPTH=0.;}\n"
	var end=native_code.rfind("}")
	var prefix="\nvec3 world_pos=vec3(v_vertex.x*area_km_per_render_unit+area_surface_origin_km.x,v_vertex.y*area_km_per_render_unit,v_vertex.z*area_km_per_render_unit+area_surface_origin_km.y);\nvec3 ground_normal=normalize(w_normal);\nvec2 area_geo=coast_geographic(world_pos.xz);\nvec2 area_geographic_uv=vec2((area_geo.x+12.)/87.,(62.-area_geo.y)/50.);\n"
	var ownership="\n bool area_inside_detail=all(greaterThanEqual(v_vertex.xz,area_detail_rect.xy))&&all(lessThan(v_vertex.xz,area_detail_rect.xy+area_detail_rect.zw));\n bool area_parent_hole=area_inside_detail;\n for(int i=0;i<3;i++){if(i>=area_detail_count)break;vec4 r=area_detail_rects[i];area_parent_hole=area_parent_hole||(all(greaterThanEqual(v_vertex.xz,r.xy))&&all(lessThan(v_vertex.xz,r.xy+r.zw)));}\n if((area_detail_hole&&area_parent_hole)||(area_detail_clip&&!area_inside_detail))discard;\n"
	return (native_code.substr(0,end)+prefix+body+native_code.substr(end)).replace(marker,declarations+"\n"+marker+ownership)
func bind(target,shader,frame):
	var available={}
	for uniform in shader.get_shader_uniform_list():available[uniform.name]=true
	bound_uniforms.clear()
	for uniform in source_material.shader.get_shader_uniform_list():
		var name=uniform.name
		if not available.has(name):continue
		var value=source_material.get_shader_parameter(name)
		if value!=null:target.set_shader_param(name,value);bound_uniforms.append(name)
	target.set_shader_param("area_surface_origin_km",Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1]))
	target.set_shader_param("area_km_per_render_unit",Sources.METRES_PER_UNIT*.001)
	target.set_shader_param("clip_region",false);target.set_shader_param("child_count",0)
	if reference_enabled:reference.bind(target)
	return true
func tick(delta):water_time+=maxf(0.,delta)
func update_camera(target,distance):
	target.set_shader_param("camera_distance",distance*Sources.METRES_PER_UNIT*.001)
	if reference_enabled:target.set_shader_param("area_water_time",water_time)
func land_at(lon,lat):
	if lon< -12. or lon>75. or lat<12. or lat>62.:return false
	var image=land_image;var b=Vector4(-12,12,75,62)
	if lon>=6. and lon<=20. and lat>=35. and lat<=49.:image=regional_land_image;b=Vector4(6,35,20,49)
	var x=clampi(roundi((lon-b.x)/(b.z-b.x)*(image.get_width()-1)),0,image.get_width()-1)
	var y=clampi(roundi((b.w-lat)/(b.w-b.y)*(image.get_height()-1)),0,image.get_height()-1)
	return image.get_pixel(x,y).r>.5
func snapshot():
	var report={"source":"res://terrain.gdshader","sourceSha256":fingerprints.get("res://terrain.gdshader",""),"fingerprints":fingerprints.duplicate(),"boundUniforms":bound_uniforms.duplicate(),"kilometresPerRenderUnit":Sources.METRES_PER_UNIT*.001}
	report["pipeline"]="reference-native-pbr" if reference_enabled else "legacy-common"
	report["scope"]="Reference native PBR vertex/material pipeline, actual packed demo ground/cliff assets, geographic masks/climate/geology and filtered normal-only sea waves. Source terrain declarations supply geography; legacy grain/mosaic fragment body is excluded. Fine regional geometry, full original ocean/FFT, scenery and campaign publication are separate work." if reference_enabled else "Original common terrain surface and geographic material bindings"
	if reference_enabled:
		report["referenceMaterial"]=reference.MATERIAL;report["referenceAssets"]=reference.ASSETS
		report["referenceMaterialSha256"]=FileAccess.get_sha256(reference.MATERIAL);report["referenceAssetsSha256"]=FileAccess.get_sha256(reference.ASSETS)
	return report
