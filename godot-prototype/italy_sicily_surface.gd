extends RefCounted
## Reference texture response on the existing campaign mesh, not native cutover.
const SCOPE="res://data/cartographic-rollout.json"
const SETS={
	"cliff":["reference-0-albedo-height.res","reference-0-normal-roughness.res"],
	"soil":["soil-albedo-height.res","soil-normal-roughness.res"],
	"grass":["reference-1-albedo-height.res","reference-1-normal-roughness.res"]}
var textures={}
var enabled=true
var rects=[]
var corridors=[]
func _init(world):
	enabled=not "--italy-surface-baseline" in OS.get_cmdline_user_args()
	var source=world.read_json("data/cartographic-rollout.json")
	# Reuse only the existing first rollout's work areas. These are visual
	# envelopes, not political borders, land masks or settlement membership.
	for r in source.referenceRects.slice(0,2):rects.append(Vector4(r[0],r[1],r[2],r[3]))
	for c in source.referenceCorridors.slice(0,4):corridors.append(Vector4(c[0],c[1],c[2],c[3]))
	for kind in SETS:
		for i in 2:textures["italy_"+kind+("_color" if i==0 else "_normal_roughness")]=load("res://assets/terrain3d/"+SETS[kind][i])
	textures["italy_meso"]=load("res://assets/landscape-quality/meso.res")
	for mat in [world.base_material,world.context_node.material_override,world.regional_node.material_override]:bind(mat)
	for entry in world.resident.values():bind(entry.node.material_override)
	print("ITALY_SICILY_SURFACE_READY enabled=",enabled," original_work_areas=6 reference_texture_sets=3")
func bind(mat):
	mat.set_shader_parameter("italy_surface_enabled",enabled)
	mat.set_shader_parameter("italy_surface_rects",rects)
	mat.set_shader_parameter("italy_surface_corridors",corridors)
	mat.set_shader_parameter("italy_surface_widths",PackedFloat32Array([1.3,1.2,1.1,.95]))
	for key in textures:mat.set_shader_parameter(key,textures[key])
func bind_coast(mat,ecology):
	# Keep the original source shader and encoded vertex protocol intact. Only
	# its inland ground colour joins the same geographic material as the parent.
	var code=mat.shader.code.replace("res://coastal_focus.gdshaderinc","res://shoreline.gdshaderinc")
	code=code.replace("uniform float water_time=", "#include \"res://italy_sicily_surface.gdshaderinc\"\nuniform sampler2D italy_global_ecology:filter_linear,repeat_disable;\nuniform float italy_coast_camera_km=1000.;\nuniform float water_time=")
	code=code.replace("float transition=", "vec2 italy_geo=coast_geographic(point.xz);float italy_weight=italy_surface_weight(italy_geo,italy_coast_camera_km);\n if(italy_weight>0.){vec4 eco=texture(italy_global_ecology,vec2((italy_geo.x+12.)/87.,(62.-italy_geo.y)/50.));vec3 c,n;float r;italy_reference_surface(point,vec3(0.,1.,0.),eco,0.,0.,0.,0.,c,n,r);ground=mix(ground,c,italy_weight);}\n float transition=")
	var shader=Shader.new();shader.code=code;mat.shader=shader
	bind(mat);mat.set_shader_parameter("italy_global_ecology",ecology)
func update_coast(coast,distance_km):
	if coast==null:return
	coast.beach.material_override.set_shader_parameter("italy_coast_camera_km",distance_km)
	var baseline=coast.get("baseline")
	if baseline!=null and baseline.material!=null:baseline.material.set_shader_parameter("italy_coast_camera_km",distance_km)
