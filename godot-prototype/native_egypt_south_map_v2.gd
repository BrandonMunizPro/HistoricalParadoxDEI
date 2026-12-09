extends "res://native_egypt_south_map.gd"
func create_original_details():
	var unused=super.create_original_details();unused.free()
	return preload("res://native_egypt_south_details_v2.gd").new()
func update_camera():
	super.update_camera()
	if not native_ready:return
	# At regional range, render the complete parent rather than leaving cutouts
	# for fine clipmaps whose draw rings no longer reach the camera's focus.
	var detailed=distance<40000.;var rectangles=PackedVector4Array()
	if detailed:
		for patch in patches:
			var r=patch.ownershipRectMetres;rectangles.append(Vector4(r[0],r[1],r[2],r[3]))
	while rectangles.size()<4:rectangles.append(Vector4.ZERO)
	parent_terrain.material.set_shader_param("native_patch_rects",rectangles)
	for patch in patch_nodes:patch.visible=detailed
