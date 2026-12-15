extends "res://tools/native-western-africa-hispania-south-source-check.gd"
## Data and original eligibility proof; this does not instantiate a viewer.
const AUDIT_OUT="res://evidence/terrain3d/native-hispania-south/data-audit-v1.json"
var checks=0
var errors=[]
func check(ok,message):
	checks+=1
	if not ok:errors.append(message)
func read(path):return JSON.parse_string(FileAccess.get_file_as_string(path))
func same(a,b):return JSON.stringify(a,"",true,true)==JSON.stringify(b,"",true,true)
func run():
	assert(not FileAccess.file_exists(AUDIT_OUT),"Preserve completed audit")
	var parent_path="res://data/terrain3d/native-regions/hispania-south-parent-v1/manifest.json";var m=read(parent_path);var census_path="res://evidence/terrain3d/western-coverage-v1/coverage-ledger-v1.json";var census=read(census_path);var candidate=census.selectedNextArea
	var frame=preload("res://terrain_coordinate_frame.gd").new(-4.8,38.2);var terrain=native_terrain(m.nativeDirectory);var bounds=Rect2(-204800,-204800,409600,409600)
	check(same(m.frameOriginLonLat,[-4.8,38.2]) and m.id=="hispania_south" and not m.regionCutover,"Private Southern Hispania identity/frame retained")
	check(m.nativeHashes.size()==16 and m.importChecks==4356 and m.maximumImportErrorMetres<.002,"Complete cold native parent")
	for path in m.sources:check(FileAccess.get_sha256(path)==m.sources[path],"Parent source unchanged: "+path)
	for name in m.nativeHashes:check(FileAccess.get_sha256(m.nativeDirectory+"/"+name)==m.nativeHashes[name],"Native region unchanged: "+name)
	var selected=[]
	for record in read("res://data/settlement-presentation.json").records:
		var p=frame.geo_to_local(record.lon,record.lat)
		if bounds.has_point(Vector2(p.x,p.z)):selected.append(record)
	check(same(selected,candidate.records) and selected.size()==11,"All eleven complete canonical records/statuses retained")
	var owner=OriginalOwner.new();var samplers=[]
	for region in m.auditedAfricaRegions:samplers.append(setup_original(region,owner))
	samplers.append(setup_iberian(owner))
	for sampler in samplers:load_original(sampler)
	var fallback=original_sampler("res://world.gd",["contains","is_land"],"var regional_manifest\nvar regional_land\nvar global_land");fallback.regional_manifest=read("res://data/regional/manifest.json");fallback.global_land=Image.load_from_file("res://data/global/land.png");fallback.regional_land=Image.load_from_file("res://data/regional/land.png")
	# Retain the scoped original function body, including its Vector2 mask calls.
	# Adapt only its super fallback to an instance executing the original base body.
	var land_body=function_source("res://northern_italy_world.gd","is_land");check(land_body.count("return super.is_land(lon,lat)")==1,"Only expected original base-land delegation adapted")
	var world_script=GDScript.new();world_script.source_code="extends RefCounted\nvar coastal_focus=null\nvar eastern_surfaces=[]\nvar anatolia_surface=null\nvar cartographic_rollout=null\nvar fallback_mask\nvar source_records=[]\nfunc read_json(_path):return {\"records\":source_records}\n"+land_body.replace("return super.is_land(lon,lat)","return fallback_mask.is_land(lon,lat)");check(world_script.reload()==OK,"Original ordered placement land function compiles")
	var original_world=world_script.new();original_world.eastern_surfaces=samplers;original_world.fallback_mask=fallback;original_world.source_records=selected
	var population_body=function_source("res://settlement_population.gd","_init");var start=population_body.find("\tfor r in world.read_json(\"data/settlement-presentation.json\").records:");var end=population_body.find("\tif OS.get_cmdline_user_args()",start)
	check(start>=0 and end>start,"Original eligibility loop boundaries found")
	var eligibility_body=population_body.substr(start,end-start);var eligibility_script=GDScript.new();eligibility_script.source_code="extends RefCounted\nvar world\nvar records=[]\nvar stats={\"eligible\":0,\"landAccepted\":0,\"waterRejected\":[]}\nfunc collect():\n"+eligibility_body;check(eligibility_script.reload()==OK,"Unchanged original eligibility loop compiles")
	var population=eligibility_script.new();population.world=original_world;population.collect()
	check(population.stats.eligible==11 and population.records.size()==11 and population.stats.waterRejected.is_empty(),"Original eligibility accepts all eleven source-land records")
	var projection=original_sampler("res://world.gd",["project"],"const RADIUS=6371.0088\nconst ORIGIN=Vector2(13.5,41.5)");var original_origin=projection.project(-4.8,38.2);var identities=[];var seen={};var maximum_projection_delta=0.
	var source=read(OUT);check(source.passed and source.originalSettlements==11,"Independent source/anchor audit passed")
	for record in selected:
		check(not seen.has(record.id) and record.approved==false,"Unique original unapproved identity: "+record.id);seen[record.id]=true
		var p=frame.geo_to_local(record.lon,record.lat);var legacy=(projection.project(record.lon,record.lat)-original_origin)*1000.;var delta=Vector2(p.x,p.z).distance_to(Vector2(legacy.x,legacy.z));maximum_projection_delta=maxf(maximum_projection_delta,delta)
		check(delta<.25,"Original float32 kilometre projection agrees within quantization: "+record.name)
		check(terrain.data.has_regionp(p) and is_finite(terrain.data.get_surface_height(p)),"Complete native coverage: "+record.name)
		var visible=population.records.any(func(r):return r.id==record.id);var witness=source.settlementWitnesses.filter(func(w):return w.record.id==record.id)
		check(witness.size()==1 and same(witness[0].record,record),"Exact complete source witness retained: "+record.name)
		identities.append({"record":record,"originalPopulationEligible":visible,"originalScopedLand":original_world.is_land(record.lon,record.lat),"localMetres":[p.x,p.z],"legacyProjectionDifferenceMetres":delta,"nativeHeightMetres":terrain.data.get_surface_height(p),"requiresFineShoreBeforeSettlementRendering":visible and terrain.data.get_surface_height(p)<0.,"placementVerified":false})
	var rivers=[]
	for feature in read("res://data/hydrology.json").rivers:
		var lines=feature.geometry.coordinates if feature.geometry.type=="MultiLineString" else [feature.geometry.coordinates];var included=false
		for line in lines:
			for point in line:
				var p=frame.geo_to_local(point[0],point[1])
				if bounds.has_point(Vector2(p.x,p.z)):included=true
		if included:rivers.append(feature)
	check(rivers.is_empty() and same(rivers,candidate.sourceRivers),"Independent complete original river selection stays empty")
	var lakes=[]
	for lake in read("res://data/lakes.json"):
		var min_x=INF;var max_x=-INF;var min_z=INF;var max_z=-INF
		for v in lake.vertices:
			var x=(v[0]-frame.origin_projected_km[0])*1000.;var z=(v[2]-frame.origin_projected_km[1])*1000.;min_x=minf(min_x,x);max_x=maxf(max_x,x);min_z=minf(min_z,z);max_z=maxf(max_z,z)
		if max_x>=-204800. and min_x<204800. and max_z>=-204800. and min_z<204800.:lakes.append(lake)
	check(lakes.size()==2 and candidate.sourceLakes.size()==2 and read(m.lakeData).lakes.size()==2 and same(lakes,read(m.lakeData).originalRawRecords),"Two complete original raw lake records remain unchanged")
	var inputs={}
	for path in [parent_path,census_path,OUT,m.lakeData,"res://data/settlement-presentation.json","res://data/hydrology.json","res://data/lakes.json","res://world.gd","res://northern_italy_world.gd","res://settlement_population.gd","res://tools/native-western-africa-hispania-south-data-audit.gd","res://tools/native-western-africa-hispania-south-source-check.gd","res://terrain_coordinate_frame.gd"]:inputs[path]=FileAccess.get_sha256(path)
	var result={"passed":errors.is_empty(),"checks":checks,"failures":errors,"inputs":inputs,"identities":identities,"originalPopulation":{"eligibleRecords":11,"acceptedRecords":11,"waterRejected":population.stats.waterRejected,"unchangedEligibilityLoop":eligibility_body,"landFunctionAdaptation":"Only original super base fallback delegated to separately executed original world.is_land; original ordered scoped branches and Vector2 mask calls unchanged."},"maximumLegacyProjectionDifferenceMetres":maximum_projection_delta,"originalRivers":rivers.size(),"originalLakes":lakes.size(),"viewerImplemented":false,"regionCutover":false,"remaining":"All eleven original records remain unapproved and population eligible. Sexi requires native fine shore coverage: coarse interpolation crosses original mask edge. Raw lake visibility/query policy is separate; no automatic polygon water authority. Detailed placement/GPU/window/gameplay remain."}
	FileAccess.open(AUDIT_OUT,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("HISPANIA_SOUTH_DATA_AUDIT passed=",result.passed," checks=",checks," original_records=",selected.size()," population_accepted=",population.records.size()," water_rejected=",JSON.stringify(population.stats.waterRejected)," failures=",JSON.stringify(errors));terrain.free();original_world.eastern_surfaces=[]
	for sampler in samplers:sampler.world=null
	population.world=null;quit(0 if errors.is_empty() else 1)
