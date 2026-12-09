extends "res://tools/terrain3d-egypt-edge-rebase.gd"
func _initialize():
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	super._initialize()
