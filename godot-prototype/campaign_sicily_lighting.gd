extends RefCounted
## Match the POC sun's direction and camera-scaled shadows in the native metre
## world. Retain Sicily's accepted light energy/color, environment and ocean.
var target_ref:WeakRef
var view_id=0
var active=false
var last_error=""
func shadow_range_metres(distance_km):
	return clampf(distance_km*1.6,3.,360.)*1000.
func sync(area,world,view):
	active=false
	if area!="sicily":return true
	if not is_instance_valid(world) or not is_instance_valid(world.sun) or not is_instance_valid(view):
		last_error="Sicily lighting requires the source sun and active native view";return false
	if view_id!=view.get_instance_id() or target_ref==null or target_ref.get_ref()==null:
		var lights=view.find_children("*","DirectionalLight3D",true,false)
		if lights.size()!=1:
			last_error="Expected one native Sicily sun";return false
		view_id=view.get_instance_id();target_ref=weakref(lights[0])
	var sun=target_ref.get_ref()
	sun.rotation=world.sun.rotation
	sun.directional_shadow_max_distance=shadow_range_metres(world.distance)
	sun.shadow_bias=world.sun.shadow_bias
	sun.shadow_normal_bias=world.sun.shadow_normal_bias
	active=true;last_error="";return true
func snapshot():
	var sun=target_ref.get_ref() if target_ref!=null else null
	return {"active":active,"error":last_error,"shadowMaxMetres":sun.directional_shadow_max_distance if sun!=null else null,"scope":"Sicily POC sun direction and shadow range/bias only; accepted energy, color, environment, ocean and all terrain data retained."}
