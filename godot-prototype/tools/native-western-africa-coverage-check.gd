extends SceneTree
const LEDGER="res://evidence/terrain3d/western-coverage-v1/coverage-ledger-v1.json"
const OUT="res://evidence/terrain3d/western-coverage-v1/independent-validation-v1.json"
var checks=0
var failures=[]
func _initialize():call_deferred("run")
func check(ok,message):
	checks+=1
	if not ok:failures.append(message)
func read(p):return JSON.parse_string(FileAccess.get_file_as_string(p))
func same(a,b):return JSON.stringify(a,"",true,true)==JSON.stringify(b,"",true,true)
func run():
	assert(not FileAccess.file_exists(OUT),"Retain completed independent evidence")
	var ledger=read(LEDGER);var frames={};var selected=0;var missing=0;var fine_records=0;var originals=read("res://data/settlement-presentation.json").records;var bounds=Rect2(-204800,-204800,409600,409600)
	for path in ledger.inputs:
		var b=ledger.inputs[path];var p="res://"+path.trim_prefix("godot-prototype/") if path.begins_with("godot-prototype/") else "res://../"+path
		var hash=FileAccess.get_file_as_string(p).replace("\r\n","\n").sha256_text() if b.encoding=="utf8-lf" else FileAccess.get_sha256(p)
		check(hash==b.sha256,"Bound ledger input unchanged: "+path)
	for w in ledger.verifiedPrivateWindows:
		var frame=preload("res://terrain_coordinate_frame.gd").new(w.frameOriginLonLat[0],w.frameOriginLonLat[1]);frames[w.id]=frame;var records=[]
		var proof=read("res://"+w.actualGpuProof.trim_prefix("godot-prototype/"));check(proof.passed and proof.failures.is_empty() and proof.checks==w.gpuChecks,"Actual passed GPU proof: "+w.id)
		for r in originals:
			var p=frame.geo_to_local(r.lon,r.lat)
			if bounds.has_point(Vector2(p.x,p.z)):records.append(r)
		check(same(records,w.originalRecords),"Independent complete native-frame census: "+w.id)
	check(frames.size()==7 and ledger.regionCutovers.is_empty(),"Seven actual private windows, no publication")
	var ids={}
	for r in ledger.records:
		check(not ids.has(r.record.id),"Unique canonical scoped record");ids[r.record.id]=true
		var original=originals.filter(func(x):return x.id==r.record.id);check(original.size()==1 and same(original[0],r.record),"Complete canonical identity/status unchanged")
		var expected=[];var fine=[]
		for w in ledger.verifiedPrivateWindows:
			var p=frames[w.id].geo_to_local(r.record.lon,r.record.lat)
			if not bounds.has_point(Vector2(p.x,p.z)):continue
			expected.append(w.id)
			for f in w.fine:
				var b=f.ownershipRectMetres
				if Rect2(b[0],b[1],b[2],b[3]).has_point(Vector2(p.x,p.z)):fine.append({"window":w.id,"fine":f.id})
		check(same(expected,r.selectedByVerifiedPrivateViewers) and same(fine,r.boundedFineGeometryOwners),"Independent native selection/fine-geometry ownership agrees")
		if expected.is_empty():missing+=1
		else:selected+=1
		if not fine.is_empty():fine_records+=1
	check(selected==39 and missing==30 and fine_records==15,"Independent scoped record coverage totals")
	var river_vertices=0;var uncovered_river_vertices=0
	for r in ledger.sourceRivers:
		var points=[];var lines=r.feature.geometry.coordinates if r.feature.geometry.type=="MultiLineString" else [r.feature.geometry.coordinates]
		for line in lines:points.append_array(line)
		var uncovered=0
		for point in points:
			var covered=false
			for frame in frames.values():
				var p=frame.geo_to_local(point[0],point[1])
				if bounds.has_point(Vector2(p.x,p.z)):covered=true;break
			if not covered:uncovered+=1
		check(points.size()==r.sourceVertices and uncovered==r.uncoveredSourceVertices,"Independent original river vertex coverage agrees")
		river_vertices+=points.size();uncovered_river_vertices+=uncovered
	var chosen=ledger.selectedNextArea;check(same(chosen.frameOriginLonLat,[-4.8,38.2]) and chosen.records.size()==11 and chosen.newOriginalRecords.size()==10 and chosen.sourceRivers.is_empty() and chosen.sourceLakes.size()==2,"Selected southern Hispania original census retained")
	var frame=preload("res://terrain_coordinate_frame.gd").new(-4.8,38.2);var chosen_records=[]
	for r in originals:
		var p=frame.geo_to_local(r.lon,r.lat)
		if bounds.has_point(Vector2(p.x,p.z)):chosen_records.append(r)
	check(same(chosen_records,chosen.records),"Independent selected-window complete records agree")
	for lake in chosen.sourceLakes:
		check(lake.listedOriginalSuppressedReservoir and lake.originalSuppressionMaskHidden>0 and lake.originalSuppressionMaskHidden<lake.originalSuppressionMaskProbes,"Original reservoir mask is partial; blanket visible/hidden classification forbidden")
		for v in lake.record.vertices:
			var p=frame.legacy_to_local(Vector3(v[0],v[1],v[2]));check(bounds.has_point(Vector2(p.x,p.z)) and p.x<204600. and p.z<204600.,"Whole raw original lake retained inside parent interpolation coverage")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scopedOriginalRecords":ledger.records.size(),"selectedByPrivateViewers":selected,"notSelectedByPrivateViewers":missing,"boundedFineGeometryRecords":fine_records,"riverSourceVertices":river_vertices,"uncoveredRiverSourceVertices":uncovered_river_vertices,"selectedFrame":chosen.frameOriginLonLat,"selectedOriginalRecords":chosen_records.size(),"newOriginalRecords":chosen.newOriginalRecords.size(),"rawOriginalLakeRecords":chosen.sourceLakes.size(),"viewerImplemented":false,"regionCutover":false,"scope":"Independent native coordinate-frame coverage/census and original source-geometry audit. Prior actual GPU evidence checked; ledger geometry is not feature contact, water visibility or campaign-live certification."}
	FileAccess.open(OUT,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("WESTERN_COVERAGE_CHECK ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
