extends "res://campaign_continuous_trees.gd"
var stream_revision=-1
func tick():
	# Retain the original proxies while complete existing batches are regrounded.
	if world.scenery.has_method("has_realignments") and world.scenery.has_realignments():
		if active_count>0:restore()
		return
	var revision=int(world.native_view().get("stream_revision"))
	if revision!=stream_revision:stream_revision=revision;last_domain=""
	super.tick()
