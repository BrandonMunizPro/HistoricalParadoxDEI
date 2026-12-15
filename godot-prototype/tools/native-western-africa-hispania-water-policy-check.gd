extends SceneTree
const OUT="res://evidence/terrain3d/native-hispania-south/water-query-validation-v1.json"
func _initialize():call_deferred("run")
func run():
	assert(not FileAccess.file_exists(OUT),"Retain completed query proof")
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/terrain3d/native-hispania-south/water-samples-v1.json"));var policy=preload("res://native_hispania_south_water_policy.gd").new();var count=0;var errors=[];var unavailable={};var water=0;var ground=0;var reasons={}
	for s in data.samples:
		var geo=policy.frame.unproject_precise(s.legacyXZ[0],s.legacyXZ[1]);var result=policy.sample(geo.lon,geo.lat,s.coldNativeHeightMetres)
		if result.status=="unavailable":unavailable[result.reason]=unavailable.get(result.reason,0)+1;continue
		count+=1;var wet=result.classification=="water";reasons[result.reason]=reasons.get(result.reason,0)+1
		if wet:water+=1
		else:ground+=1
		if wet!=s.nativeHeightAllowsWater or (wet and (result.lake_id!=s.lake or absf(result.elevation_metres-s.waterLevelMetres)>.000001)):errors.append({"lake":s.lake,"localMetres":s.localMetres,"actual":result,"expectedWater":s.nativeHeightAllowsWater})
	var missing=policy.sample(-5.,39.,NAN);var passed=data.passed and count>5000 and water>0 and errors.is_empty() and missing.status=="unavailable"
	var result={"passed":passed,"tested":count,"water":water,"ground":ground,"mismatches":errors,"unavailablePrecisionGuards":unavailable,"groundReasons":reasons,"missingGroundRejected":missing.status=="unavailable","providerRegistered":false,"boundaryParityCertified":false,"viewerImplemented":false,"regionCutover":false,"scope":"Candidate preserves ground for outside/masked/occluded raw polygons, returns exact original level only for unmasked above-ground water. Unsupported two-metre raw shore and ten-metre mask precision bands are explicitly unavailable, not silently wet or dry. No campaign/provider publication."}
	FileAccess.open(OUT,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("HISPANIA_WATER_QUERY ",JSON.stringify(result));quit(0 if passed else 1)
