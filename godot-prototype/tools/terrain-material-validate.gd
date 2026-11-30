extends SceneTree
const Materials=preload("res://terrain_campaign_materials.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func names_for(source):
	var result=PackedStringArray()
	for property in source.get_property_list():
		if (int(property.usage)&PROPERTY_USAGE_STORAGE)!=0 and property.name not in ["script","next_pass"] and not property.name.begins_with("metadata/"):result.append(property.name)
	return result
func _initialize():call_deferred("run")
func run():
	var adapter=Materials.new(Frame.new(12.491258174555,41.889976986485));adapter.profiling=true
	var plain=StandardMaterial3D.new()
	check(Materials.stored_properties(plain)==names_for(plain),"Plain standard layout matches current stored properties")
	var textured=StandardMaterial3D.new();textured.normal_enabled=true;textured.emission_enabled=true;textured.roughness=.37
	textured.proximity_fade_enabled=true;textured.proximity_fade_distance=.005
	textured.distance_fade_mode=BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA;textured.distance_fade_min_distance=.02;textured.distance_fade_max_distance=.05
	textured.normal_scale=.45;textured.emission=Color(.2,.3,.4);textured.resource_name="Feature-rich material"
	for feature in ["clearcoat_enabled","detail_enabled","rim_enabled","anisotropy_enabled","ao_enabled","heightmap_enabled","refraction_enabled","subsurf_scatter_enabled","backlight_enabled"]:textured.set(feature,true)
	var atlas=GradientTexture1D.new();atlas.gradient=Gradient.new();textured.normal_texture=atlas
	check(Materials.stored_properties(textured)==names_for(textured),"Feature-rich standard layout is independent of cached plain layout")
	var old_stamp=Materials.state_stamp(textured);textured.normal_scale=.7
	check(Materials.state_stamp(textured)!=old_stamp,"Feature-specific edits change the material stamp")
	var copy=adapter.adapt(textured)
	check(copy!=null and copy!=textured,"Standard material is independently adapted")
	if copy!=null:
		for property in names_for(textured):
			var expected=textured.get(property)
			if property in ["proximity_fade_distance","distance_fade_min_distance","distance_fade_max_distance"]:expected*=1000.
			check(is_equal_approx(copy.get(property),expected) if expected is float else copy.get(property)==expected,"Adapted standard property survives: "+property)
	textured.normal_enabled=false;textured.emission_enabled=false
	check(Materials.stored_properties(textured)==names_for(textured),"Disabled features refresh the current standard layout")
	var updates=adapter.plan_updates()
	check(updates!=null and updates.size()==1,"Feature changes produce a current material update")
	if updates!=null:adapter.apply_updates(updates)
	check(not copy.normal_enabled and not copy.emission_enabled,"Feature changes reach the retained adapted material")
	var shader=ShaderMaterial.new();shader.shader=load("res://vegetation_impostor.gdshader");shader.set_shader_parameter("foliage_time",.4)
	var converted=adapter.adapt(shader)
	check(converted!=null,"Reviewed shader adapts with material profiling")
	check(adapter.operation_profile.has("standard_duplicate") and adapter.operation_profile.has("state_capture") and adapter.operation_profile.has("shader_layout"),"Material profile records reflection, duplication and state stages")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"plainPropertyCount":names_for(plain).size(),"disabledPropertyCount":names_for(textured).size(),"materialProfile":adapter.operation_profile,"scope":"Material feature-layout freshness, exact stored standard-property preservation, unit conversion and optional material operation profiling. No campaign performance acceptance."}
	if DisplayServer.get_name()=="headless":
		print("MATERIAL_CPU_DIAGNOSTIC ",JSON.stringify(report));quit(0 if failures.is_empty() else 1);return
	FileAccess.open("res://evidence/terrain3d/m0c-materials.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("MATERIAL_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
