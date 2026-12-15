extends SceneTree
func _initialize():call_deferred("run")
func run():
	var path="res://evidence/terrain3d/native-western-maghreb/original-coast-seeds-v1.json";assert(not FileAccess.file_exists(path));var frame=preload("res://terrain_coordinate_frame.gd").new(-1.5,35.);var coast=preload("res://coast_catalog.gd").new();var helper=preload("res://tools/terrain3d-build-sicily-native.gd").new();var records=[]
	for anchor in [Vector2(-3.25,35.25),Vector2(-.9,35.7)]:
		var projected=preload("res://terrain_coordinate_frame.gd").project_precise(anchor.x,anchor.y);var target=Vector2(projected[0],projected[1]);var chosen={};var best=INF
		for z in range(-24,25):
			for x in range(-24,25):
				var nearest=helper.source_nearest(coast,target+Vector2(x,z))
				if nearest==null:continue
				var d=nearest.coast_point.distance_squared_to(target)
				if d<best:best=d;chosen=nearest
		assert(not chosen.is_empty(),"Original coast must exist near the physical bookmark")
		var inward=chosen.coast_point+chosen.normal*.04;var geo=preload("res://terrain_coordinate_frame.gd").unproject_precise(inward.x,inward.y);var local=frame.geo_to_local(geo.lon,geo.lat)
		records.append({"anchorLonLat":[anchor.x,anchor.y],"originalCoastLandSeedLonLat":[geo.lon,geo.lat],"nativeMetres":[local.x,local.z],"normal":[chosen.normal.x,chosen.normal.y],"originalBeach":chosen.beach,"originalRock":chosen.rock,"distanceToPhysicalBookmarkMetres":sqrt(best)*1000.})
	FileAccess.open(path,FileAccess.WRITE).store_string(JSON.stringify({"frameOriginLonLat":[-1.5,35.],"records":records,"scope":"Original packed source coast nearest a physical bookmark; 40 m inland seed. No settlement, harbor or political identity is introduced."},"  ",true,true));print("WESTERN_MAGHREB_ORIGINAL_COAST_SEEDS ",JSON.stringify(records));helper.free();quit()
