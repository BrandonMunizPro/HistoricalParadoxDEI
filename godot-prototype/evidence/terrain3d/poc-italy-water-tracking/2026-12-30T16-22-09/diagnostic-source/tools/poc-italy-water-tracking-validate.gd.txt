extends "res://tools/campaign-native-owner-validate.gd"
## Native code writes private ocean uniforms directly to RenderingServer.
class WaterOnly:
	extends "res://poc_italy_ostia.gd"
	func bind_detail():pass
class Fine:
	extends RefCounted
	var ocean_material=ShaderMaterial.new()
class Host:
	extends RefCounted
	var fine=Fine.new()
	var water_lod=preload("res://campaign_water_lod.gd").new()
	var far_water_shader=Shader.new()
	var far_water_stamps={}
	var runtime_manifest={"frameOriginLonLat":[15.305,37.854]}
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854)
	var datasets=[{"id":"italy-ostia"}]
	var active=0
	var closing=false
func gpu(material,key):return RenderingServer.material_get_param(material.get_rid(),key)
func move_native(material,point):RenderingServer.material_set_param(material.get_rid(),"_target_pos",point)
func run():
	out="res://evidence/terrain3d/poc-italy-water-tracking/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var host=Host.new();var material=host.fine.ocean_material;var native=Shader.new();var flat=Shader.new()
	native.code="shader_type spatial;uniform float native_only=.6;uniform vec3 _target_pos;void fragment(){ROUGHNESS=native_only;}"
	flat.code="shader_type spatial;uniform vec3 _target_pos;void fragment(){ROUGHNESS=.8;}"
	host.far_water_shader.code="shader_type spatial;uniform float sea_level=0.;uniform vec3 _target_pos;varying vec3 v_vertex;void vertex(){v_vertex=VERTEX;}void fragment(){ROUGHNESS=.8;}"
	material.shader=native;material.set_shader_parameter("native_only",.73);material.set_shader_parameter("_target_pos",Vector3.ZERO)
	host.water_lod.entries[material.get_instance_id()]={"material":weakref(material),"detail":native,"flat":flat,"far":false,"saved":{}}
	var points=[Vector3(-263508,0,-432369),Vector3(-240000,0,-450000),Vector3(40000,0,18000),Vector3(90000,0,-20000)]
	move_native(material,points[0]);check(material.get_shader_parameter("_target_pos")==Vector3.ZERO and gpu(material,"_target_pos")==points[0],"Fixture reproduces the real private renderer/resource mismatch")
	host.water_lod.update(22.);check(gpu(material,"_target_pos")==points[0],"Near-to-far preserves the current native ocean target")
	move_native(material,points[1]);host.water_lod.update(3.);check(gpu(material,"_target_pos")==points[1],"Far-to-near preserves renderer tracking updated while distant")
	check(is_equal_approx(material.get_shader_parameter("native_only"),.73),"Public native settings survive the LOD return")
	var italy=WaterOnly.new(host);italy.enabled=true;move_native(material,points[2]);italy.sync_water_mode()
	check(material.shader==italy.water_shader and gpu(material,"_target_pos")==points[2],"Italy shader entry preserves current renderer tracking")
	move_native(material,points[3]);host.water_lod.update(22.);host.water_lod.update(3.)
	check(gpu(material,"_target_pos")==points[3],"Italy near/far changes preserve the actual native ocean target")
	italy.enabled=false;italy.sync_water_mode()
	check(material.shader==native and gpu(material,"_target_pos")==points[3],"Sicily return preserves the current renderer target")
	check(is_equal_approx(material.get_shader_parameter("native_only"),.73),"Sicily return restores native public water settings")
	var hashes={}
	for file in ["res://tools/poc-italy-water-tracking-validate.gd","res://tools/campaign-native-owner-validate.gd","res://campaign_water_lod.gd","res://poc_italy_ostia.gd"]:hashes[file]=FileAccess.get_sha256(file)
	italy.host=null;finish({"entry":"resource-only-native-ocean-renderer-tracking","sourceHashes":hashes,"scope":"Resource-only direct RenderingServer private-uniform updates across near/far and Italy/Sicily shader transitions, plus native public-setting restoration. Does not certify rendered coast, performance, whole Italy or approval."})
