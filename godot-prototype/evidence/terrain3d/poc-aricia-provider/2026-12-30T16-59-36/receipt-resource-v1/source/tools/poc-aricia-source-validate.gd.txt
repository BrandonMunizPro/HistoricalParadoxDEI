extends "res://tools/campaign-native-owner-validate.gd"
## Qualify the ordinary POC source; do not adopt optional Aricia experiment.
func run():
	out="res://evidence/terrain3d/poc-aricia-source/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var history="res://evidence/terrain3d/poc-latium-baseline/2026-12-29T17-38-45/validation.json";var baseline=JSON.parse_string(FileAccess.get_file_as_string(history));var record={}
	for item in baseline.details.records:
		if item.id=="aricia":record=item
	check(baseline.passed and not record.is_empty() and record.surface.provider=="campaign-legacy-v1","Retained actual original-boot Aricia source baseline is available")
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854);var center=frame.geo_to_local(record.pose[0],record.pose[1]);var side=8192.
	var start=Vector2(floorf((center.x-side*.5)/16.)*16.,floorf(center.z/32768.)*32768.+32768.-side-32.)
	var rect=Rect2(start,Vector2.ONE*side);var source=preload("res://poc_italy_frontier.gd").new(frame,rect);var descriptor=source.manifest.sourceTile
	check(descriptor.id=="N41E12" and descriptor.grid==128 and descriptor.width==129 and descriptor.height==129,"Aricia qualification uses the ordinary original N41E12 mesh field")
	var world=preload("res://world.gd").new();world.regional_manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/regional/manifest.json"));world.regional_land=source.land
	var entry={"descriptor":descriptor,"heights":FileAccess.get_file_as_bytes("res://"+descriptor.heights).to_float32_array(),"reveal":1.,"neighbors":Vector4.ONE}
	# The live baseline queries world.focus (Vector2), not the double-valued
	# literal pose. Reproduce that same geographic quantization before comparison.
	var focus=Vector2(record.pose[0],record.pose[1]);var actual=world.sample_entry(entry,focus.x,focus.y)*1000.;var prepared=source.source_height(focus.x,focus.y)
	check(absf(actual-record.surface.elevation_metres)<.001,"Ordinary N41E12 sampler matches retained actual original-boot Aricia elevation")
	check(absf(actual-prepared)<.001,"Prepared source matches original Aricia anchor")
	var maximum=0.;var cells={};var sea=0
	for y in 64:
		for x in 64:
			var p=Vector3(start.x+(x+.37)/64.*side,0.,start.y+(y+.61)/64.*side);var geo=frame.local_to_geo(p);var h=world.sample_entry(entry,geo.lon,geo.lat)*1000.;var candidate=source.source_height(geo.lon,geo.lat)
			maximum=maxf(maximum,absf(h-candidate));check(absf(h-candidate)<.001,"Aricia footprint retains original triangle interpolation")
			check(world.is_land(geo.lon,geo.lat)==source.source_land(geo.lon,geo.lat),"Aricia footprint retains original source land mask")
			if not source.source_land(geo.lon,geo.lat):sea+=1
			cells[Vector2i(floori(p.x/32768.),floori(p.z/32768.))]=true
	check(rect.has_point(Vector2(center.x,center.z)),"Prepared footprint includes the original Aricia identity")
	check(cells.size()<=2 and cells.has(Vector2i(-7,-14)),"Aricia footprint can compose with existing atlas in three cells within the four-cell budget")
	var hashes={history:FileAccess.get_sha256(history)}
	for file in source.manifest.sources:check(FileAccess.get_sha256(file)==source.manifest.sources[file],"Original source retained: "+file);hashes[file]=FileAccess.get_sha256(file)
	for file in [preload("res://poc_italy_frontier.gd").PATH,"res://poc_italy_frontier.gd","res://tools/poc-aricia-source-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	world.free();finish({"entry":"resource-only-original-aricia-source-qualification","sourceHashes":hashes,"sourceTile":descriptor,"ownershipRectMetres":[rect.position.x,rect.position.y,rect.size.x,rect.size.y],"anchorElevationMetres":actual,"retainedOriginalBootElevationMetres":record.surface.elevation_metres,"maximumOriginalSamplerErrorMetres":maximum,"nativeCells":cells.keys(),"waterMaskSamples":sea,"scope":"Ordinary original N41E12 source at Aricia compared with retained actual-original-boot anchor and 4096 resource samples over a prepared 8.192 km footprint. Optional landscape-quality experiment not adopted. No native support build, runtime activation, feature/lake/neighbor rendering, whole Italy or approval."})
