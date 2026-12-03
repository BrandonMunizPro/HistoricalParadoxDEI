extends SceneTree
## Targeted repair of the new atlas's initial JSON float precision loss.
## Keep native bytes/hashes and all other runtime manifest fields intact.
func _initialize():
	var Sources=load("res://terrain_world_area_sources.gd")
	var originals={}
	for record in Sources.read("res://data/settlement-presentation.json").records:originals[record.id]=record
	var index=Sources.read(Sources.ROOT+"index.json")
	for area in index.areas:
		for record in area.settlements:
			assert(originals.has(record.id))
			var original=originals[record.id]
			record.lon=original.lon;record.lat=original.lat
		FileAccess.open(Sources.ROOT+area.id+"/manifest.json",FileAccess.WRITE).store_string(JSON.stringify(area,"  ",true,true))
	FileAccess.open(Sources.ROOT+"index.json",FileAccess.WRITE).store_string(JSON.stringify(index,"  ",true,true))
	print("WORLD_AREA_IDENTITIES_PRECISION_RESTORED ",index.areas.size());quit()
