extends SceneTree
## Prepare unchanged source geometry outside camera movement. Never edits source art.
func _initialize():call_deferred("run")
func run():
	if not "--tree-bake-source" in OS.get_cmdline_user_args():push_error("Requires --tree-bake-source to bypass prepared inputs");quit(1);return
	var folder="res://assets/terrain3d/campaign-trees-v1/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var owner_node=Node3D.new();root.add_child(owner_node)
	# GLB families need a live scene tree but no campaign/save or terrain instance.
	var trees=preload("res://campaign_continuous_trees.gd").new(owner_node)
	var manifest={"revision":"campaign-tree-geometry-1","sources":{},"meshes":{}}
	for path in ["res://native_region_trees.gd","res://campaign_continuous_trees.gd","res://vegetation_quality.gdshader","res://assets/regional-vegetation/olive.glb","res://assets/regional-vegetation/scots-pine.glb"]:
		manifest.sources[path]=FileAccess.get_sha256(path)
	for index in [20,24]:
		var asset=trees.asset_for(index);var mesh=asset.get_mesh(0);var file=str(index)+".res"
		if ResourceSaver.save(mesh,folder+file,ResourceSaver.FLAG_COMPRESS)!=OK:push_error("Cannot save prepared tree");quit(1);return
		var record={"file":file,"sha256":FileAccess.get_sha256(folder+file),"surfaces":mesh.get_surface_count(),"vertices":0,"indices":0}
		for surface in mesh.get_surface_count():record.vertices+=mesh.surface_get_array_len(surface);record.indices+=mesh.surface_get_array_index_len(surface)
		for variant in 4:manifest.meshes[str(index+variant)]=record.duplicate(true)
	FileAccess.open(folder+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(manifest,"  ",true,true))
	print("CAMPAIGN_TREES_PREPARED ",JSON.stringify(manifest.meshes));owner_node.free();quit()
