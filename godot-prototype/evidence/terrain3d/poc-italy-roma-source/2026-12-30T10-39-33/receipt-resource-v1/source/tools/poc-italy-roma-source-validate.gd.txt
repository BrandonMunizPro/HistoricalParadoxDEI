extends "res://tools/campaign-native-owner-validate.gd"
func _initialize():call_deferred("run")
func run():
	out="res://evidence/terrain3d/poc-italy-roma-source/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var path="res://data/terrain3d/poc-italy/roma-source-v1/manifest.json";var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854);var source=preload("res://poc_italy_local_source.gd").new(path,frame);var m=source.manifest;var d=m.sourceTile
	var metadata=JSON.parse_string(FileAccess.get_file_as_string("res://data/world.json"));var p={}
	for item in metadata.tiles:
		if item.id==d.parentId:p=item
	var world=preload("res://world.gd").new();world.regional_manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/regional/manifest.json"));world.regional_heights=FileAccess.get_file_as_bytes("res://"+world.regional_manifest.heights).to_float32_array()
	world.resident[p.id]={"descriptor":p,"heights":FileAccess.get_file_as_bytes("res://"+p.heights).to_float32_array(),"neighbors":Vector4.ONE,"reveal":1.}
	var entry={"descriptor":d,"heights":FileAccess.get_file_as_bytes("res://"+d.heights).to_float32_array(),"neighbors":Vector4.ZERO,"reveal":1.};var maximum=0.;var samples=0
	for y in 100:
		for x in 100:
			var lon=lerpf(d.bounds.west,d.bounds.east,(float(x)+.37)/100.);var lat=lerpf(d.bounds.south,d.bounds.north,(float(y)+.61)/100.)
			var original=world.sample_entry(entry,lon,lat)*1000.;var candidate=source.height_geo(lon,lat);maximum=maxf(maximum,absf(original-candidate));samples+=1
			check(absf(original-candidate)<.001,"Prepared Roma retains original local mesh and parent morph at sub-cell positions")
	var r=source.rect;var boundary_max=0.
	for edge in ["west","east","north","south"]:
		for i in range(1,65):
			var fraction=float(i)/65.;var point=Vector3(r.position.x if edge=="west" else r.end.x,0.,lerpf(r.position.y,r.end.y,fraction)) if edge in ["west","east"] else Vector3(lerpf(r.position.x,r.end.x,fraction),0.,r.position.y if edge=="north" else r.end.y)
			var g=frame.local_to_geo(point);check(not source.inside(g.lon,g.lat),"Outer guard remains outside the original local mesh footprint")
			var original=world.sample_entry(world.resident[p.id],g.lon,g.lat)*1000.;var candidate=source.height_at(point);boundary_max=maxf(boundary_max,absf(original-candidate));check(absf(original-candidate)<.001,"Prepared Roma ownership edge joins the actual original parent")
	var hashes={path:FileAccess.get_sha256(path)}
	for file in m.sources:check(FileAccess.get_sha256(file)==m.sources[file],"Roma source input retained: "+file);hashes[file]=FileAccess.get_sha256(file)
	for file in ["res://poc_italy_local_source.gd","res://poc_italy_frontier.gd",preload("res://poc_italy_frontier.gd").PATH,"res://tools/poc-italy-roma-source-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	for file in source.parent.manifest.sources:hashes[file]=FileAccess.get_sha256(file)
	world.free();finish({"entry":"resource-only-original-roma-local-source","sourceHashes":hashes,"samples":samples,"maximumOriginalLocalDifferenceMetres":maximum,"maximumOuterGuardDifferenceMetres":boundary_max,"scope":"Cold original Roma mesh/morph field versus actual world.gd CPU interpolation at 10,000 sub-cell locations, plus 256 outside-guard parent joins. Actual source heights/normals preserved. Not Terrain3D residency, active original-boot migration, whole Italy or approval."})
