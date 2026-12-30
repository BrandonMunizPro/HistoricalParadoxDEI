extends "res://tools/campaign-native-owner-validate.gd"
func _initialize():call_deferred("run")
func run():
	out="res://evidence/terrain3d/poc-italy-frontier-source/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var path=preload("res://poc_italy_frontier.gd").PATH;var m=JSON.parse_string(FileAccess.get_file_as_string(path));var base=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/poc-italy/ostia-shared-v2/manifest.json"));var r=base.ownershipRectMetres;var rect=Rect2(r[0],r[1],r[2],r[3])
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854);var frontier=preload("res://poc_italy_frontier.gd").new(frame,rect)
	var world=preload("res://world.gd").new();world.regional_manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/regional/manifest.json"));world.regional_land=frontier.land
	var e={"descriptor":m.sourceTile,"heights":FileAccess.get_file_as_bytes("res://"+m.sourceTile.heights).to_float32_array(),"reveal":1.,"neighbors":Vector4.ONE};var maximum=0.;var samples=0
	for y in 64:
		for x in 64:
			var lon=12.1+(float(x)+.37)/64.*.8;var lat=41.1+(float(y)+.61)/64.*.8
			var actual=world.sample_entry(e,lon,lat)*1000.;var prepared=frontier.source_height(lon,lat);maximum=maxf(maximum,absf(actual-prepared));samples+=1
			check(absf(actual-prepared)<.001,"Prepared frontier matches actual original mesh sampler")
			check(frontier.source_land(lon,lat)==world.is_land(lon,lat),"Frontier classification matches original source mask")
	var history="res://evidence/terrain3d/poc-italy-ostia-seams/2026-12-29T22-00-59/validation.json";var audit=JSON.parse_string(FileAccess.get_file_as_string(history));var outside_max=0.;var joined_max=0.;var source_land=0;var source_water=0
	for record in audit.details.records:
		for sample in record.samples:
			var lon=sample.geo[0];var lat=sample.geo[1];var p=frame.geo_to_local(lon,lat);var original=frontier.source_height(lon,lat);var delta=absf(original-sample.outsideProviderMetres);outside_max=maxf(outside_max,delta)
			check(delta<.001,"Prepared frontier matches recorded actual-boot outside provider")
			# The recorded geographic round trip can put the point centimetres
			# from the edge. Snap only the diagnostic point to the intended edge.
			if record.edge=="west":p.x=rect.position.x
			if record.edge=="east":p.x=rect.end.x
			if record.edge=="north":p.z=rect.position.y
			if record.edge=="south":p.z=rect.end.y
			var g=frame.local_to_geo(p);var h=frontier.height_at(p,sample.nativeMetres)
			if frontier.source_land(g.lon,g.lat):
				source_land+=1;joined_max=maxf(joined_max,absf(h-frontier.source_height(g.lon,g.lat)));check(absf(h-frontier.source_height(g.lon,g.lat))<.001,"Exposed frontier joins the original source height")
			else:source_water+=1;check(h<0.,"Submerged frontier stays water instead of the legacy height clamp")
	for y in range(1,32):
		for x in range(1,32):
			var p=Vector3(lerpf(rect.position.x+512.,rect.end.x-512.,float(x)/32.),0.,lerpf(rect.position.y+512.,rect.end.y-512.,float(y)/32.));check(frontier.height_at(p,123.456789)==123.456789,"Interior surface is unchanged exactly outside the join band")
	check(source_land>0 and source_water>0,"All-edge qualification contains exposed and submerged source coverage")
	var hashes={path:FileAccess.get_sha256(path),history:FileAccess.get_sha256(history)}
	for file in m.sources:check(FileAccess.get_sha256(file)==m.sources[file],"Frontier input retained: "+file);hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://poc_italy_frontier.gd","res://tools/poc-italy-frontier-source-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	world.free()
	finish({"entry":"resource-only-original-poc-frontier-source-qualification","sourceHashes":hashes,"meshSamples":samples,"maximumOriginalSamplerErrorMetres":maximum,"maximumActualBootOutsideErrorMetres":outside_max,"maximumJoinedEdgeErrorMetres":joined_max,"sourceLandEdgeSamples":source_land,"sourceWaterEdgeSamples":source_water,"scope":"Prepared N41E12 source versus actual world.gd mesh sampler, original land mask and all 256 recorded original-boot outside samples. Fixed 512 m interior join, unchanged interior arithmetic and no artificial positive seabed. Resource-only; not GPU continuity, active migration or Italy approval."})
