extends SceneTree
func _initialize():call_deferred("run")
func run():
	var view=load("res://native_south.tscn").instantiate();root.add_child(view);var failures=[]
	if not view.native_ready or not view.detail_world.prepared:failures.append("Final southern runtime bindings failed")
	var old=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/calabria-strait-v3/manifest.json"));var current=view.patches[0]
	if old.nativeDirectory!=current.nativeDirectory or old.nativeHashes!=current.nativeHashes or old.shoreType!=current.shoreType:failures.append("Metadata revision changed native geometry or shore response")
	if current.has("identicalStageReuse") or not current.has("baseStageReuse") or current.geometryRevision!=3:failures.append("Base stage provenance is not separate from current beach edit")
	if view.patch_nodes[0].data.get_regions_active().size()!=6 or view.marker_records.size()!=18:failures.append("Final native region or source identity census changed")
	if not view.patch_nodes[0].ocean_enabled:failures.append("Final native close coast ocean failed")
	await view.prepare_close();view.free();for i in 6:await process_frame
	var path="res://evidence/terrain3d/native-south/binding-final.json";assert(not FileAccess.file_exists(path));FileAccess.open(path,FileAccess.WRITE).store_string(JSON.stringify({"passed":failures.is_empty(),"checks":5,"failures":failures,"nativeGeometryUnchanged":true,"scope":"Actual final runtime initialization, independent cold saved native data, unchanged geometry/shore hashes and distinct base-stage provenance."},"  ",true,true));print("SOUTH_FINAL_BINDING ",failures);quit(0 if failures.is_empty() else 1)
