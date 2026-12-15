extends "res://tools/native-aegean-source-check.gd"
## Read-only audit of the cold native parent and complete original records.
## No viewer, rendered water, settlement approval or campaign publication.
const PARENT="res://data/terrain3d/native-regions/numidia-east-parent-v3/manifest.json"
const CENSUS="res://evidence/terrain3d/native-numidia/next-numidia-east-census-v2.json"
const RIVERS="res://evidence/terrain3d/native-numidia/numidia-east-v2-original-river-census.json"
const OUT="res://evidence/terrain3d/native-numidia-east/data-audit-v1.json"
var failures=[]
var checks=0
func check(ok,message):
	checks+=1
	if not ok:failures.append(message)
func read(path):return JSON.parse_string(FileAccess.get_file_as_string(path))
func same(a,b):return JSON.stringify(a,"",true,true)==JSON.stringify(b,"",true,true)
func triangle_contains(p,a,b,c):
	var d=(b-a).cross(c-a)
	if absf(d)<.000001:return false
	var u=(p-a).cross(c-a)/d;var v=(b-a).cross(p-a)/d
	return u>=0. and v>=0. and u+v<=1.
func boundary_distance(p,lake):
	var nearest=INF
	for ring in lake.ringsMetres:
		for i in ring.size():
			var a=Vector2(ring[i][0],ring[i][1]);var next=ring[(i+1)%ring.size()];var edge=Vector2(next[0],next[1])-a
			var u=clampf((p-a).dot(edge)/maxf(.000001,edge.length_squared()),0.,1.)
			nearest=minf(nearest,p.distance_to(a+u*edge))
	return nearest
func run():
	assert(not FileAccess.file_exists(OUT),"Retain completed audit; use a new evidence revision")
	var m=read(PARENT);var frame=preload("res://terrain_coordinate_frame.gd").new(7.6,35.7)
	check(same(m.frameOriginLonLat,[7.6,35.7]) and not m.regionCutover,"Corrected frame remains private")
	for path in m.sources:check(FileAccess.get_sha256(path)==m.sources[path],"Bound original source unchanged: "+path)
	for name in m.nativeHashes:check(FileAccess.get_sha256(m.nativeDirectory+"/"+name)==m.nativeHashes[name],"Cold native region unchanged: "+name)
	check(m.nativeHashes.size()==16 and m.importChecks==4356 and m.maximumImportErrorMetres<.002,"All sixteen cold native regions verified")
	var t=native_terrain(m.nativeDirectory);var bounds=Rect2(-204800,-204800,409600,409600)
	var census=read(CENSUS);var records=[];var identities=[];var seen={};var targets={"Calama":false,"Thubursicum Numidarum":false}
	for record in read("res://data/settlement-presentation.json").records:
		var p=frame.geo_to_local(record.lon,record.lat)
		if bounds.has_point(Vector2(p.x,p.z)):records.append(record)
	check(same(records,census.records) and records.size()==20,"All twenty complete original settlement records and statuses retained")
	for record in records:
		check(not seen.has(record.id),"Canonical identity unique within this window: "+record.id);seen[record.id]=true
		var p=frame.geo_to_local(record.lon,record.lat);var h=t.data.get_surface_height(p)
		check(t.data.has_regionp(p) and is_finite(h),"Original settlement has cold native coverage: "+record.name)
		identities.append({"id":record.id,"name":record.name,"originalApproved":record.get("approved",false),"nativeHeightMetres":h,"localMetres":[p.x,p.z]})
		if targets.has(record.name):targets[record.name]=true
	for target in targets:check(targets[target],"Previous viewing-window gap identity retained: "+target)
	var selected=[];var river_points=0;var covered=0;var outside=0;var covered_segments=0;var river_coverage=[]
	for feature in read("res://data/hydrology.json").rivers:
		var lines=feature.geometry.coordinates if feature.geometry.type=="MultiLineString" else [feature.geometry.coordinates];var included=false
		for line in lines:
			for point in line:
				var p=frame.geo_to_local(point[0],point[1])
				if bounds.has_point(Vector2(p.x,p.z)):included=true;break
			if included:break
		if included:selected.append(feature)
	check(same(selected,read(RIVERS).records) and selected.size()==3,"All three unchanged complete original river features selected by original native-detail predicate")
	# The existing renderer clips contiguous vertices inside a 500 m inset.
	# Count feasible source segments; this does not render or certify banks.
	for feature in selected:
		var lines=feature.geometry.coordinates if feature.geometry.type=="MultiLineString" else [feature.geometry.coordinates];var local_covered=0;var local_outside=0;var segments=0
		for line in lines:
			var previous=false
			for point in line:
				var p=frame.geo_to_local(point[0],point[1]);var inside=bounds.grow(-500.).has_point(Vector2(p.x,p.z));river_points+=1
				if inside:
					check(t.data.has_regionp(p) and is_finite(t.data.get_surface_height(p)),"Source river vertex has cold native coverage")
					local_covered+=1
					if previous:segments+=1
				else:local_outside+=1
				previous=inside
		covered+=local_covered;outside+=local_outside;covered_segments+=segments
		river_coverage.append({"coveredSourceVertices":local_covered,"outsideInsetVertices":local_outside,"contiguousCoveredSegments":segments})
	check(covered_segments>0,"Original river source has covered contiguous segments for later rendering")
	var lakes=preload("res://native_region_topology_lakes.gd").new(m.lakeData)
	check(same(lakes.records,census.lakes) and lakes.records.size()==1,"Complete corrected-window lake census unchanged")
	var samples=0;var wet=0;var mismatches=0;var near_bank=0;var deep=0;var deep_errors=0;var maximum_bed_error=0.;var minimum_clearance=INF
	for lake in lakes.records:
		var b=lake.boundsMetres
		check(b[0]>=-204800 and b[1]>=-204800 and b[2]<204700 and b[3]<204700,"Whole original lake and interpolation margin inside saved native grid")
		check(lake.id=="source-lake-116-0" and lake.waterLevelMetres==2. and lake.render.vertices.size()==21 and lake.render.indices.size()==57,"Original lake identity, water level and triangle census retained")
		var vertices=[]
		for v in lake.render.vertices:vertices.append(Vector2((v[0]-frame.origin_projected_km[0])*1000.,(v[2]-frame.origin_projected_km[1])*1000.))
		for y in range(1,51):
			for x in range(1,51):
				var p=Vector2(lerpf(b[0],b[2],x/51.),lerpf(b[1],b[3],y/51.));var original_water=false
				for i in range(0,lake.render.indices.size(),3):
					if triangle_contains(p,vertices[lake.render.indices[i]],vertices[lake.render.indices[i+1]],vertices[lake.render.indices[i+2]]):original_water=true;break
				if original_water!=(lakes.at(p).get("id","")==lake.id):mismatches+=1
				samples+=1
				if not original_water:continue
				wet+=1
				if boundary_distance(p,lake)<300.:near_bank+=1;continue
				var point=Vector3(p.x,0,p.y);var bed=t.data.get_surface_height(point);deep+=1
				if not t.data.has_regionp(point) or not is_finite(bed):deep_errors+=1;continue
				var error=absf(bed-(lake.waterLevelMetres-25.));maximum_bed_error=maxf(maximum_bed_error,error);minimum_clearance=minf(minimum_clearance,lake.waterLevelMetres-bed)
				if error>.002:deep_errors+=1
	check(samples==2500 and wet>1000 and mismatches==0,"Original triangles and lake-query boundary agree at 2500 independent probes")
	check(deep>1000 and deep_errors==0 and maximum_bed_error<.002,"Cold native deep bed retains authored 25 m clearance; banks remain separate")
	var proof=read("res://evidence/terrain3d/native-numidia-east/source-validation-v1.json");check(proof.passed,"Independent original-function source and habitat audit passed")
	var inputs={}
	for path in [PARENT,CENSUS,RIVERS,m.lakeData,"res://data/settlement-presentation.json","res://data/hydrology.json","res://tools/native-numidia-east-data-audit.gd","res://tools/native-numidia-east-source-check.gd","res://terrain_coordinate_frame.gd","res://native_region_topology_lakes.gd","res://native_region_lakes.gd","res://evidence/terrain3d/native-numidia-east/source-validation-v1.json"]:inputs[path]=FileAccess.get_sha256(path)
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"inputs":inputs,"boundParentSources":m.sources.size(),"nativeRegions":m.nativeHashes.size(),"identities":identities,"rivers":{"completeOriginalFeatures":selected.size(),"sourceVertices":river_points,"coveredInsetVertices":covered,"outsideInsetVertices":outside,"contiguousCoveredSegments":covered_segments,"perFeature":river_coverage},"lake":{"originalRecords":lakes.records.size(),"originalTriangles":19,"waterLevelMetres":2.,"topologySamples":samples,"waterSamples":wet,"classificationMismatches":mismatches,"nearBankSamplesNotCertified":near_bank,"deepBedSamples":deep,"deepBedErrors":deep_errors,"maximumAuthoredBedErrorMetres":maximum_bed_error,"minimumDeepClearanceMetres":minimum_clearance},"viewerImplemented":false,"regionCutover":false,"scope":"Cold parent data/source/identity audit only. River records and feasible contiguous source segments retained; no river meshes or bank contact proof. Original triangle-derived lake classification and authored deep bed agree; no rendered water/ocean or shore/harbor certification. Original settlement statuses remain unchanged; no duplicate campaign state."}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT.get_base_dir()));FileAccess.open(OUT,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true))
	print("NUMIDIA_EAST_DATA_AUDIT passed=",result.passed," checks=",checks," identities=",identities.size()," river_segments=",covered_segments," lake_samples=",samples," deep_bed_error=",maximum_bed_error," failures=",JSON.stringify(failures));t.free();quit(0 if failures.is_empty() else 1)
