extends "res://tools/campaign-native-owner-validate.gd"
class RectProvider:
	extends RefCounted
	var rect=Vector4(-20000,-30000,16000,16000)
	func shader_rect():return rect
func run():
	out="res://evidence/terrain3d/poc-ocean-ownership-cache/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var plugin=preload("res://poc_sicily_plugin.gd").new();plugin.frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854);plugin.italy=RectProvider.new();plugin.roma=RectProvider.new();plugin.roma.rect=Vector4(-1000,-1000,500,500)
	var material=ShaderMaterial.new();var shader=Shader.new();shader.code="shader_type spatial;\n"+FileAccess.get_file_as_string("res://poc_sicily_ownership.gdshaderinc")+"\nvoid fragment(){ALBEDO=vec3(1.);}"
	material.shader=shader;plugin.bind_ownership(material)
	check(material.get_shader_parameter("poc_italy_rect")==plugin.italy.shader_rect(),"Initial ocean receives the Italy footprint")
	check(material.get_shader_parameter("poc_roma_rect")==plugin.roma.shader_rect(),"Initial ocean receives the Roma footprint")
	var publication=plugin.publications
	# Shader-parameter restoration can invalidate values while shader identity
	# and native-map publication remain unchanged (the shared Tiber atlas).
	material.set_shader_parameter("poc_italy_rect",Vector4.ZERO);material.set_shader_parameter("poc_roma_rect",Vector4.ZERO);plugin.bind_ownership(material)
	check(material.get_shader_parameter("poc_italy_rect")==plugin.italy.shader_rect(),"Cached ocean repairs a cleared Italy footprint without map republication")
	check(material.get_shader_parameter("poc_roma_rect")==plugin.roma.shader_rect(),"Cached ocean repairs a cleared Roma footprint without map republication")
	check(plugin.publications==publication and material.shader==shader,"Repair keeps the same shader and native publication")
	plugin.italy.rect=Vector4.ZERO;plugin.roma.rect=Vector4.ZERO;plugin.bind_ownership(material)
	check(material.get_shader_parameter("poc_italy_rect")==Vector4.ZERO and material.get_shader_parameter("poc_roma_rect")==Vector4.ZERO,"Cache also follows provider deactivation without keeping old footprints")
	var hashes={}
	for file in ["res://tools/poc-ocean-ownership-cache-validate.gd","res://tools/campaign-native-owner-validate.gd","res://poc_sicily_plugin.gd","res://poc_sicily_ownership.gdshaderinc"]:hashes[file]=FileAccess.get_sha256(file)
	plugin.free();finish({"entry":"resource-only-ocean-ownership-cache-restoration","sourceHashes":hashes,"scope":"Resource-only original plugin cache repair after restored public ownership values, provider deactivation and unchanged shader/map identities. Actual rendered water requires separate original-scene proof; not whole Italy or approval."})
