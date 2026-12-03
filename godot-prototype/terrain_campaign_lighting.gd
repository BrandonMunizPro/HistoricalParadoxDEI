extends RefCounted
## Private kilometre/metre presentation bridge. Never edits source resources.
const ENV_SCALE={"fog_depth_begin":1000.,"fog_depth_end":1000.,"fog_height":1000.,"fog_height_density":.001,"ssao_radius":1000.,"ssil_radius":1000.,"volumetric_fog_length":1000.,"sdfgi_min_cell_size":1000.}
const SUN_SCALE={"directional_shadow_max_distance":1000.,"directional_shadow_pancake_size":1000.}
var frame
var frame_id=""
var source_environment:Environment
var source_sun:DirectionalLight3D
var target_environment:WorldEnvironment
var private_environment:Environment
var target_sun:DirectionalLight3D
var environment_names=[]
var sun_names=[]
var last_error=""
func reject(message):last_error=message;return false
func configure(coordinates,environment:Environment,sun:DirectionalLight3D,parent:Node3D):
	if frame!=null or coordinates==null or environment==null or not is_instance_valid(sun) or not is_instance_valid(parent):return reject("Fresh lighting bridge, frame, environment, sun and native parent required")
	if sun.get_script()!=null:return reject("Scripted source light requires explicit review")
	frame=coordinates;frame_id=frame.frame_id();source_environment=environment;source_sun=sun
	private_environment=environment.duplicate()
	target_environment=WorldEnvironment.new();target_environment.environment=private_environment;parent.add_child(target_environment)
	target_sun=DirectionalLight3D.new();parent.add_child(target_sun)
	for property in environment.get_property_list():
		var name=String(property.name)
		if property.usage&PROPERTY_USAGE_STORAGE and not name.begins_with("resource_") and name!="script":environment_names.append(name)
	for property in sun.get_property_list():
		var name=String(property.name)
		if property.usage&PROPERTY_USAGE_STORAGE and (name.begins_with("light_") or name.begins_with("shadow_") or name.begins_with("directional_")):sun_names.append(name)
	return sync()
func current():
	return frame!=null and frame.frame_id()==frame_id and source_environment!=null and is_instance_valid(source_sun) and is_instance_valid(target_environment) and target_environment.environment==private_environment and private_environment!=source_environment and is_instance_valid(target_sun)
func sync():
	if not current():return reject("Campaign lighting frame or resources unavailable")
	for name in environment_names:
		var value=source_environment.get(name)
		if ENV_SCALE.has(name):value*=ENV_SCALE[name]
		# Depth density is maximum opacity; exponential density is per length.
		if name=="fog_density" and source_environment.fog_mode==Environment.FOG_MODE_EXPONENTIAL:value*=.001
		if target_environment.environment.get(name)!=value:target_environment.environment.set(name,value)
	for name in sun_names:
		var value=source_sun.get(name)
		if SUN_SCALE.has(name):value*=SUN_SCALE[name]
		if target_sun.get(name)!=value:target_sun.set(name,value)
	var pose=source_sun.global_transform;pose.origin=frame.legacy_to_local(pose.origin)
	target_sun.global_transform=pose;target_sun.visible=source_sun.is_visible_in_tree()
	return true
