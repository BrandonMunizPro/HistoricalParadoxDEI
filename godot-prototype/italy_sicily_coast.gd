extends RefCounted
## Demo ocean fragment response over the original FFT sea and source coast.
## All existing vertex displacement, geographic masks and queries are retained.
const DEMO="res://addons/terrain_3d/extras/shaders/ocean_shader.gdshader"
var original_shader
var reference_shader
var active=false
var enabled=true
var reflection_sky:Sky
var previous_sky
var previous_reflection_source
func _init(world):
	# Visual candidate only: original extruded shore geometry still fails the
	# demo target. Keep the established campaign until geometry is replaced.
	enabled=("--italy-reference-coast" in OS.get_cmdline_user_args() or "--coast-review" in OS.get_cmdline_user_args()) and not "--italy-coast-baseline" in OS.get_cmdline_user_args()
	if not enabled:return
	if world.ocean_renderer==null:return
	original_shader=world.ocean_renderer.materials[0].shader
	var code=original_shader.code
	var demo=FileAccess.get_file_as_string(DEMO)
	var begin=demo.find("float hash(vec2 p)");var end=demo.find("void vertex()")
	assert(begin>=0 and end>begin)
	var waves=demo.substr(begin,end-begin)
	for name in ["ocean_height","octave","noise","hash"]:waves=waves.replace(name+"(","reference_wave_"+name+"(")
	waves=waves.replace("TIME * time_scale","water_time * 8.0").replace("ocean_scale","2.0").replace("height_scale","3.0")
	var declarations="\nuniform sampler2D reference_depth:hint_depth_texture,repeat_disable,filter_nearest;\nuniform sampler2D reference_screen:hint_screen_texture,repeat_disable,filter_linear_mipmap;\nuniform vec3 reference_water_color:source_color=vec3(.1058,.1568,.2117);\nuniform float reference_mix=1.;\n"
	code=code.replace("varying vec3 world_pos;",declarations+"\nvarying vec3 world_pos;")
	code=code.replace("void vertex(){",waves+"\nvoid vertex(){")
	code=code.replace("void fragment(){","void fragment(){\n ALPHA=1.;")
	var marker=" if(political_blend>0.){"
	assert(code.count(marker)==1)
	code=code.replace(marker,FileAccess.get_file_as_string("res://italy_sicily_coast.gdshaderinc")+"\n"+marker)
	code=code.replace("world_vertex_coords, cull_disabled, shadows_disabled;","world_vertex_coords, cull_disabled, shadows_disabled, depth_draw_always;")
	reference_shader=Shader.new();reference_shader.code=code
	if world.coastal_focus!=null:
		var mat=world.coastal_focus.surf.material_override;var shader=Shader.new()
		shader.code=mat.shader.code.replace("uniform float water_time=","uniform bool reference_water_active=false;\nuniform float water_time=").replace("float coverage=","if(reference_water_active&&-shore_uv.y*1000.>2.)discard;\n float coverage=")
		mat.shader=shader
		var beach=world.coastal_focus.beach.material_override;var beach_shader=Shader.new()
		beach_shader.code=beach.shader.code.replace("uniform float water_time=","uniform bool reference_water_active=false;\nuniform float water_time=").replace("NORMAL=normalize(mat3(VIEW_MATRIX)*beach_normal);","NORMAL=normalize(mat3(VIEW_MATRIX)*beach_normal);\n"+FileAccess.get_file_as_string("res://italy_sicily_cliff.gdshaderinc"))
		beach.shader=beach_shader
	reflection_sky=Sky.new();reflection_sky.sky_material=ProceduralSkyMaterial.new()
func inside(surface,geo):
	for r in surface.rects:
		if geo.x>=r.x and geo.x<=r.z and geo.y>=r.y and geo.y<=r.w:return true
	for i in surface.corridors.size():
		var c=surface.corridors[i];var a=Vector2(c.x*.75,c.y);var b=Vector2(c.z*.75,c.w);var p=geo*Vector2(.75,1.);var d=b-a
		if p.distance_to(a+d*clampf((p-a).dot(d)/d.length_squared(),0.,1.))<[1.3,1.2,1.1,.95][i]:return true
	return false
func update(world):
	if reference_shader==null or world.ocean_renderer==null:return
	var wanted=enabled and world.distance<12. and inside(world.italy_sicily_surface,world.focus) and world.political_map.blend<.01
	if wanted!=active:
		for mat in world.ocean_renderer.materials:
			var values={}
			for u in mat.shader.get_shader_uniform_list():
				var value=mat.get_shader_parameter(u.name)
				if value!=null:values[u.name]=value
			mat.shader=reference_shader if wanted else original_shader
			for key in values:mat.set_shader_parameter(key,values[key])
		var env=world.scene_environment
		if wanted:
			previous_sky=env.sky;previous_reflection_source=env.reflected_light_source
			env.sky=reflection_sky;env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
		else:env.sky=previous_sky;env.reflected_light_source=previous_reflection_source
		active=wanted
	if active:
		for mat in world.ocean_renderer.materials:mat.set_shader_parameter("reference_mix",1.-smoothstep(8.,12.,world.distance))
	if world.coastal_focus!=null:
		world.coastal_focus.surf.material_override.set_shader_parameter("reference_water_active",active)
		world.coastal_focus.beach.material_override.set_shader_parameter("reference_water_active",active)
		var baseline=world.coastal_focus.get("baseline")
		if baseline!=null and baseline.material!=null:baseline.material.set_shader_parameter("reference_water_active",active)
