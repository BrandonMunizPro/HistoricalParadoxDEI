extends "res://tools/campaign-native-owner-validate.gd"
class SourceCampaign:
	extends Node3D
	var sun:DirectionalLight3D
	var distance=8.
func run():
	out="res://evidence/terrain3d/sicily-lighting/"+Time.get_datetime_string_from_system().replace(":","-")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var adapter=preload("res://campaign_sicily_lighting.gd").new()
	var world=SourceCampaign.new();root.add_child(world)
	world.sun=DirectionalLight3D.new();world.add_child(world.sun)
	world.sun.rotation_degrees=Vector3(-28,-48,0);world.sun.shadow_bias=.035;world.sun.shadow_normal_bias=.8
	var view=Node3D.new();root.add_child(view)
	var sun=DirectionalLight3D.new();view.add_child(sun)
	sun.light_energy=1.15;sun.light_color=Color("fff0dc");sun.shadow_enabled=true
	var source_pose=world.sun.transform;var source_range=world.sun.directional_shadow_max_distance
	var before_color=sun.light_color;var before_energy=sun.light_energy
	for item in [[.55,3000.],[1.4,3000.],[2.2,3520.],[8.,12800.],[22.,35200.],[600.,360000.]]:
		world.distance=item[0]
		check(adapter.sync("sicily",world,view),"Sicily sun synchronized: "+str(item[0]))
		check(absf(sun.directional_shadow_max_distance-item[1])<.01,"POC range converted once to metres: "+str(item[0]))
		check(sun.rotation.is_equal_approx(world.sun.rotation),"POC sun direction retained")
		check(sun.shadow_bias==world.sun.shadow_bias and sun.shadow_normal_bias==world.sun.shadow_normal_bias,"POC shadow biases retained")
		check(sun.light_color==before_color and sun.light_energy==before_energy and sun.shadow_enabled,"Accepted Sicily light response retained")
	check(world.sun.transform==source_pose and world.sun.directional_shadow_max_distance==source_range,"Source light unmodified")
	var last_pose=sun.transform;var last_range=sun.directional_shadow_max_distance
	world.sun.rotation_degrees=Vector3(-50,20,0)
	check(adapter.sync("south",world,view) and not adapter.active,"Other region bypasses Sicily adapter")
	check(sun.transform==last_pose and sun.directional_shadow_max_distance==last_range,"Other region does not mutate retained Sicily light")
	sun.free()
	check(not adapter.sync("sicily",world,view),"Unavailable target light rejected")
	var replacement=DirectionalLight3D.new();view.add_child(replacement)
	check(adapter.sync("sicily",world,view),"Replacement target light rediscovered")
	check(replacement.rotation.is_equal_approx(world.sun.rotation),"Replacement uses current source direction")
	check(view.get_child_count()==1,"Adapter adds no lights or geometry")
	var extra=DirectionalLight3D.new();view.add_child(extra)
	var fresh=preload("res://campaign_sicily_lighting.gd").new()
	check(not fresh.sync("sicily",world,view),"Ambiguous native light ownership rejected")
	view.free();world.free()
	finish({"scope":"Real source/native DirectionalLight3D isolation, metre conversion, camera range, regional bypass and target retirement/recovery. Visual quality requires separate GPU captures."})
