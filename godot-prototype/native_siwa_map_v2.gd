extends "res://native_siwa_map.gd"
var ocean_land_mask:Image
func create_original_details():return preload("res://native_siwa_details_v2.gd").new()
func _ready():
	super._ready()
	if not native_ready:return
	var path="res://data/terrain3d/native-regions/siwa-east-ocean-mask-v2/";var meta=JSON.parse_string(FileAccess.get_file_as_string(path+"manifest.json"));assert(FileAccess.get_sha256(path+"land.r8")==meta.maskSha256 and FileAccess.get_sha256(meta.parentManifest)==meta.parentManifestSha256)
	ocean_land_mask=Image.create_from_data(4096,4096,false,Image.FORMAT_R8,FileAccess.get_file_as_bytes(path+"land.r8"))
	var material=parent_terrain.ocean_material;var code=material.shader.code;assert(code.count("void fragment() {")==1)
	var declarations="""
uniform sampler2D siwa_original_parent_land:filter_nearest,repeat_disable;
bool siwa_parent_land(vec2 p){
 vec2 q=(p-vec2(-204800.))/vec2(409500.);
 if(any(lessThan(q,vec2(0.)))||any(greaterThan(q,vec2(1.))))return false;
 vec2 size=vec2(textureSize(siwa_original_parent_land,0));
 return texture(siwa_original_parent_land,(q*(size-1.)+.5)/size).r>.5;
}
"""
	var shader=Shader.new();shader.code=code.replace("void fragment() {",declarations+"\nvoid fragment() {\nif(siwa_parent_land(UV))discard;");material.shader=shader;material.set_shader_parameter("siwa_original_parent_land",ImageTexture.create_from_image(ocean_land_mask))
