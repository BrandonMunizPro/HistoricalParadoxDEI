extends RefCounted
## Swap the complete shader so distant water has no screen/depth copy or waves.
const FAR_KM=10.
const NEAR_KM=8.
var distant=false
var entries={}
static func read_uniform(material,name):
	# Terrain3D writes private clipmap uniforms through RenderingServer; the
	# ShaderMaterial resource cache can still contain the previous camera target.
	if String(name).begins_with("_"):
		var current=RenderingServer.material_get_param(material.get_rid(),name)
		if current!=null:return current
	return material.get_shader_parameter(name)
static func write_uniform(material,name,value):
	if value==null:return
	# Private samplers can be RIDs rather than resource objects.
	if String(name).begins_with("_"):RenderingServer.material_set_param(material.get_rid(),name,value)
	else:material.set_shader_parameter(name,value)
func bind(material):
	if material==null or entries.has(material.get_instance_id()):return
	var code=material.shader.code
	var vertex=code.substr(code.find("void vertex() {"))
	vertex=vertex.substr(0,vertex.find("// Set height according to waves"))
	var shader=Shader.new()
	shader.code="""shader_type spatial;
render_mode cull_back, shadows_disabled, skip_vertex_transform;
#include "res://political_map.gdshaderinc"
uniform float sea_level=0.;
uniform vec3 water_color:source_color=vec3(.1058,.1568,.2117);
uniform float _mesh_size=32.;
uniform float _subdiv=1.;
uniform float _vertex_spacing=1.;
uniform float _vertex_density=1.;
uniform vec3 _target_pos=vec3(0.);
uniform vec3 _light_direction=vec3(0.);
uniform vec3 _light_color=vec3(1.);
varying vec3 v_vertex;
"""+vertex+"""
v_vertex.y=sea_level;
VERTEX=(VIEW_MATRIX*vec4(v_vertex,1.)).xyz;
}
void fragment(){
NORMAL=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
ALBEDO=mix(water_color,political_water_color(0.),political_blend);
ROUGHNESS=.85;
SPECULAR=.1;
}
"""
	entries[material.get_instance_id()]={"material":weakref(material),"detail":material.shader,"flat":shader,"far":false,"saved":{}}
func update(distance_km):
	if distance_km>=FAR_KM:distant=true
	elif distance_km<=NEAR_KM:distant=false
	for id in entries.keys():
		var entry=entries[id];var material=entry.material.get_ref()
		if material==null:entries.erase(id);continue
		if entry.far==distant:continue
		if distant:
			entry.saved.clear()
			for uniform in entry.detail.get_shader_uniform_list():
				entry.saved[uniform.name]=read_uniform(material,uniform.name)
			material.shader=entry.flat
			for uniform in entry.flat.get_shader_uniform_list():
				if entry.saved.has(uniform.name):write_uniform(material,uniform.name,entry.saved[uniform.name])
		else:
			# Native clipmap target/spacing may change while the flat shader is active.
			for uniform in entry.flat.get_shader_uniform_list():
				if uniform.name.begins_with("_"):entry.saved[uniform.name]=read_uniform(material,uniform.name)
			material.shader=entry.detail
			for key in entry.saved:
				write_uniform(material,key,entry.saved[key])
		entry.far=distant
func snapshot():return {"distant":distant,"farKm":FAR_KM,"nearKm":NEAR_KM,"materials":entries.size()}
