extends RefCounted
## Existing scenery reads the same native ground that is actually resident.
var source_ref:WeakRef
var stream_ref:WeakRef
func _init(source,stream):source_ref=weakref(source);stream_ref=weakref(stream)
func _get(property):
	if property=="stream_revision":
		var stream=stream_ref.get_ref();return stream.revision if stream!=null else -1
	var source=source_ref.get_ref();return source.get(property) if source!=null else null
func native_terrain_at(point):
	var stream=stream_ref.get_ref();var source=source_ref.get_ref()
	if stream!=null and stream.owns(point):return stream.terrain
	return source.parent_terrain
