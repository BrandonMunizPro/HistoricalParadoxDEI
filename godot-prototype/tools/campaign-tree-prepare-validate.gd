extends SceneTree
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	preload("res://campaign_continuous_trees.gd").request_prepared()
	while preload("res://campaign_continuous_trees.gd").collect_prepared()>0:await process_frame
	check(preload("res://campaign_continuous_trees.gd").prepared_geometry.size()==2,"Both background results are claimed even when a family is never displayed")
	var owner_node=Node3D.new();root.add_child(owner_node)
	var original=preload("res://native_region_trees.gd").new(owner_node)
	var prepared=preload("res://campaign_continuous_trees.gd").new(owner_node)
	for species in [20,24]:
		var source=original.asset_for(species);var candidate=prepared.asset_for(species)
		var a=source.get_mesh(0);var b=candidate.get_mesh(0)
		check(a.get_surface_count()==b.get_surface_count(),"Source surface count "+str(species))
		check(a.get_aabb()==b.get_aabb(),"Source geometry bounds "+str(species))
		for surface in a.get_surface_count():
			var arrays=a.surface_get_arrays(surface);var other=b.surface_get_arrays(surface)
			check(arrays==other,"Every source vertex/normal/UV/color/index retained "+str(species)+"/"+str(surface))
			var ma=a.surface_get_material(surface);var mb=b.surface_get_material(surface)
			check(ma.get_class()==mb.get_class(),"Source material class retained")
			check(mb!=prepared.prepared_geometry[prepared.PREPARED_ROOT+str(species)+".res"].surface_get_material(surface),"Prepared material container owned independently")
			if ma is StandardMaterial3D:
				check(ma.albedo_color==mb.albedo_color and ma.roughness==mb.roughness and ma.cull_mode==mb.cull_mode and ma.transparency==mb.transparency,"Source material settings retained")
				for texture in [BaseMaterial3D.TEXTURE_ALBEDO,BaseMaterial3D.TEXTURE_NORMAL,BaseMaterial3D.TEXTURE_ROUGHNESS]:
					var ta=ma.get_texture(texture);var tb=mb.get_texture(texture)
					check((ta==null and tb==null) or (ta!=null and tb!=null and ta.get_image().get_data()==tb.get_image().get_data()),"Source material texture retained")
		check(candidate==prepared.asset_for(species),"Prepared runtime asset cached per tree owner")
		check(candidate!=source,"Runtime asset ownership remains independent")
	check(prepared.prepared_loads==2 and prepared.prepared_fallbacks==0,"Both expensive families use checked prepared geometry")
	# In-memory invalidation verifies conservative fallback without modifying inputs.
	prepared.assets.erase(20);prepared.prepared_manifest={}
	check(prepared.asset_for(20)!=null and prepared.prepared_fallbacks==1,"Missing prepared binding falls back to unchanged source model")
	var folder="res://evidence/terrain3d/continuous-prepared-trees/"+Time.get_datetime_string_from_system().replace(":","-")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Exact source geometry/materials, checked prepared loading, owner cache and missing-binding fallback; not global streaming proof."}
	FileAccess.open(folder+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("PREPARED_TREE_VALIDATION ",JSON.stringify(report));owner_node.free();quit(0 if failures.is_empty() else 1)
