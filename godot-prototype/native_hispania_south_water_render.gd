extends Node3D
## Metre-native original raw water; no terrain modification or provider publication.
var records=[]
var node:MeshInstance3D
var material:ShaderMaterial
static func ledger():return JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/hispania-south-parent-v1/lakes.json"))
static func original_shader():
	var base=FileAccess.get_file_as_string("res://inland_water.gdshader");var helper=preload("res://terrain_inland_water_shader.gd");var b=JSON.parse_string(FileAccess.get_file_as_string("res://data/hispania/manifest.json")).bounds
	return helper.hispania(helper.africa(base),b)
static func native_code():
	var code=original_shader();assert(code.count("world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;")==1)
	# Keep original float32 legacy XZ as independent vertex attributes. The
	# historical fragment mask interpolates exactly those original source anchors.
	return code.replace("world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;","world_pos=vec3(UV2.x,VERTEX.y*.001,UV2.y);")
static func source_mesh():
	var frame=preload("res://terrain_coordinate_frame.gd").new(-4.8,38.2);var vertices=PackedVector3Array();var normals=PackedVector3Array();var uv=PackedVector2Array();var legacy=PackedVector2Array();var ids=PackedColorArray();var data=ledger()
	for id in data.lakes.size():
		var lake=data.lakes[id]
		for index in lake.render.indices:
			var p=lake.render.vertices[index];vertices.append(Vector3((p[0]-frame.origin_projected_km[0])*1000.,lake.waterLevelMetres,(p[2]-frame.origin_projected_km[1])*1000.));normals.append(Vector3.UP);uv.append(Vector2(.5,0));legacy.append(Vector2(p[0],p[2]));ids.append(Color(float(id),0,0,1))
	var arrays=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_TEX_UV]=uv;arrays[Mesh.ARRAY_TEX_UV2]=legacy;arrays[Mesh.ARRAY_COLOR]=ids
	var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays);return mesh
static func bind_masks(target):
	target.set_shader_parameter("hispania_reservoir_mask",ImageTexture.create_from_image(Image.load_from_file("res://data/hispania/reservoir-mask.png")))
	var history=JSON.parse_string(FileAccess.get_file_as_string("res://data/africa_nubia/historical-water.json"));var b=history.bounds
	target.set_shader_parameter("africa_reservoir_mask",ImageTexture.create_from_image(Image.load_from_file("res://data/africa_nubia/reservoir-mask.png")));target.set_shader_parameter("africa_reservoir_rect",Vector4(b.west,b.south,b.east-b.west,b.north-b.south))
	target.set_shader_parameter("ripple_normals",load("res://data/visual/water-ripples.png"))
static func tagged_code(code):
	code=code.replace("render_mode cull_disabled, shadows_disabled;","render_mode cull_disabled, shadows_disabled, unshaded, fog_disabled;")
	var end=code.rfind("}");return code.substr(0,end)+"ALBEDO=hs_lake<.5?vec3(1.,0.,1.):vec3(0.,1.,1.);EMISSION=vec3(0.);BACKLIGHT=vec3(0.);\n"+code.substr(end)
func _ready():
	assert(transform==Transform3D.IDENTITY);records=ledger().lakes;node=MeshInstance3D.new();node.name="OriginalHispaniaRawWaterMetres";node.mesh=source_mesh();node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(node)
	material=ShaderMaterial.new();var shader=Shader.new();shader.code=native_code();material.shader=shader;bind_masks(material);node.material_override=material
func diagnostic(value=true):
	var code=native_code()
	if value:
		code=code.replace("shader_type spatial;","shader_type spatial;\nvarying flat float hs_lake;").replace("void vertex(){","void vertex(){hs_lake=COLOR.r;")
		code=tagged_code(code)
	var shader=Shader.new();shader.code=code;material.shader=shader
func set_clock(seconds,distance_km):material.set_shader_parameter("water_time",seconds);material.set_shader_parameter("camera_distance",distance_km)
