extends RefCounted
## Explicit producer revision, invalid while asynchronous mutations are open.
## This proves only the mutation paths that actually call it, not global coverage.
var generation=0
var pending=0
func changed():generation+=1
func begin():pending+=1;changed()
func end():
	assert(pending>0)
	pending-=1;changed()
func revision():return generation if pending==0 else -1
func set_property(node,property,value):
	var current=node.get(property)
	# Render properties such as Label3D.pixel_size are stored as float32 even
	# though GDScript computes floats as doubles. Compare their actual stored
	# representation so identical idle assignments do not advance every frame.
	if current is float and value is float and property in ["pixel_size","transparency"]:
		value=float(PackedFloat32Array([value])[0])
	if current==value:return false
	changed();node.set(property,value);return true
func retire(node):
	# Detach immediately: deferred queue_free must not change source hierarchy
	# after this revision has already been exposed as stable.
	changed()
	if node.get_parent()!=null:node.get_parent().remove_child(node)
	node.queue_free()
