extends SceneTree
## Query-only actual derived shoreline policy. No scene startup or terrain edits.
func _initialize():call_deferred("run")
func run():
	var world=preload("res://northern_italy_world.gd").new()
	world.regional_manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/regional/manifest.json"))
	world.regional_land=Image.load_from_file("res://data/regional/land.png")
	var coast=preload("res://world_coast.gd").new();coast.world=world
	coast.config=JSON.parse_string(FileAccess.get_file_as_string("res://data/coastal-focus/pellaro.json"))
	coast.catalog=preload("res://coast_catalog.gd").new();world.coastal_focus=coast
	var bounds={"west":12.2,"east":12.32,"south":41.7,"north":41.8}
	var mask=preload("res://terrain_candidate_land_mask.gd").new()
	var ready=mask.capture(world.regional_land,world.regional_manifest.bounds,bounds,512.,{"path":"res://data/regional/land.png","sha256":FileAccess.get_sha256("res://data/regional/land.png"),"policySha256":FileAccess.get_sha256("res://world.gd")})
	var mismatches=[];var counts={"baseLand":0,"derivedLand":0,"probes":0}
	var classifier=preload("res://terrain_tiber_land_classifier.gd").new()
	var compiled=ready and classifier.capture(mask,coast.catalog);var compiled_mismatches=0
	if ready:
		for x in 51:
			for y in 51:
				var lon=lerpf(bounds.west,bounds.east,x/50.);var lat=lerpf(bounds.south,bounds.north,y/50.)
				var base=mask.classify(lon,lat)=="land";var derived=world.is_land(lon,lat)
				counts.probes+=1
				if base:counts.baseLand+=1
				if derived:counts.derivedLand+=1
				if base!=derived:mismatches.append({"lon":lon,"lat":lat,"baseLand":base,"derivedLand":derived})
				if compiled and (classifier.classify(lon,lat)=="land")!=derived:compiled_mismatches+=1
	var edge_probes=0
	if compiled:
		for row in mismatches.slice(0,10):
			var sample=coast.coastal_sample(row.lon,row.lat)
			if sample==null:continue
			for distance in [-.2201,-.2199,-.12,0.,.0059,.0061,.0349,.0351,.12,.2199,.2201]:
				var point=sample.coast_point+sample.normal*distance;var geo=world.unproject(Vector3(point.x,0,point.y))
				if classifier.classify(geo.x,geo.y)=="unknown":continue
				if (classifier.classify(geo.x,geo.y)=="land")!=world.is_land(geo.x,geo.y):compiled_mismatches+=1
				edge_probes+=1
	var passed=compiled and compiled_mismatches==0 and classifier.source_files_current()
	var report={"auditCompleted":ready,"passed":passed,"counts":counts,"mismatchCount":mismatches.size(),"mismatches":mismatches,"edgeProbes":edge_probes,"compiledMismatches":compiled_mismatches,"classifierBinding":classifier.binding(),"scope":"Actual derived world_coast clearance versus base raster and private compiled Tiber classifier at Ostia. Query-only diagnostic; no full coastal candidate acceptance or terrain publication."}
	FileAccess.open("res://evidence/terrain3d/coastal-policy-census.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("COASTAL_POLICY_CENSUS ",JSON.stringify({"passed":passed,"counts":counts,"mismatchCount":mismatches.size(),"compiledMismatches":compiled_mismatches,"error":classifier.last_error}))
	world.free();coast.free();quit(0 if passed else 1)
