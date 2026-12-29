extends SceneTree
func _initialize():call_deferred("run")
func run():
	# A retired Node3D can still report visible before deferred deletion. The
	# native promotion queue must reject it before reading any global transform.
	var foliage=preload("res://poc_sicily_vegetation.gd").new({"world":null,"coarse":{"instancer":{"mode":0}}})
	var parent=Node3D.new();root.add_child(parent)
	var node=MultiMeshInstance3D.new();parent.add_child(node)
	var source_ref=weakref(node)
	parent.remove_child(node)
	foliage.build({"node":source_ref})
	assert(foliage.errors.is_empty() and foliage.entries.is_empty())
	parent.add_child(node);node.queue_free()
	foliage.build({"node":source_ref})
	assert(foliage.errors.is_empty() and foliage.entries.is_empty())
	await process_frame
	await process_frame
	assert(source_ref.get_ref()==null)
	foliage.build({"node":source_ref})
	assert(foliage.errors.is_empty() and foliage.entries.is_empty())
	foliage.plugin=null;foliage=null;parent.free()
	print("POC_VEGETATION_LIFECYCLE PASS detached, queued and freed source nodes rejected before global transform access")
	quit()
