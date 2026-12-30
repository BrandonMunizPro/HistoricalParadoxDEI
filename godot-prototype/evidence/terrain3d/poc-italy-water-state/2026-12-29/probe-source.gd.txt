extends SceneTree
## Regression for native material parameters when returning from Italy at a
## different water LOD. Resource-only; actual rendering has separate evidence.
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
func _initialize():
	var host=Host.new();var material=host.fine.ocean_material;var native=Shader.new();var flat=Shader.new()
	native.code="shader_type spatial;uniform float roughness=.7;uniform float native_only=.6;uniform vec3 _target_pos;void fragment(){ROUGHNESS=roughness;}"
	flat.code="shader_type spatial;uniform float roughness=.2;uniform vec3 _target_pos;void fragment(){ROUGHNESS=roughness;}"
	host.far_water_shader.code="shader_type spatial;uniform float roughness=.2;uniform float sea_level=0.;uniform vec3 _target_pos;varying vec3 v_vertex;void vertex(){v_vertex=VERTEX;}void fragment(){ROUGHNESS=roughness;}"
	material.shader=flat;material.set_shader_parameter("roughness",.2)
	host.water_lod.distant=true
	host.water_lod.entries[material.get_instance_id()]={"material":weakref(material),"detail":native,"flat":flat,"far":true,"saved":{"roughness":.7,"native_only":.6,"_target_pos":Vector3(-7.,0.,-7.)}}
	var italy=WaterOnly.new(host);italy.enabled=true;italy.sync_water_mode()
	# Italy changes from overview to near before returning to Sicily.
	host.water_lod.update(3.);material.set_shader_parameter("roughness",.2);material.set_shader_parameter("_target_pos",Vector3(1.,2.,3.))
	italy.enabled=false;italy.sync_water_mode()
	var entry=host.water_lod.entries[material.get_instance_id()]
	var ok=material.shader==native and is_equal_approx(material.get_shader_parameter("roughness"),.7) and is_equal_approx(material.get_shader_parameter("native_only"),.6) and entry.detail==native and entry.flat==flat and material.get_shader_parameter("_target_pos")==Vector3(1.,2.,3.)
	print("POC_ITALY_WATER_STATE ","PASS" if ok else "FAIL"," native_roughness=",material.get_shader_parameter("roughness")," expected=0.7 native_only=",material.get_shader_parameter("native_only"))
	italy.host=null;quit(0 if ok else 1)
