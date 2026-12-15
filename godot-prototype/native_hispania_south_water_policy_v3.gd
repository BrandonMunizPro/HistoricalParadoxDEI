extends "res://native_hispania_south_water_policy.gd"
## GPU resolves supported guards; exact source-shore float precision remains open.
var oracle
func _init(gpu_oracle=null):
	super()
	oracle=gpu_oracle
static func float32_ulp(value):
	return pow(2.,floor(log(maxf(absf(value),.0000001))/log(2.))-23.)
func shore_precision_metres(local):
	var legacy=frame.local_to_legacy(local)
	return maxf(float32_ulp(legacy.x),float32_ulp(legacy.z))*1000.+maxf(float32_ulp(local.x),float32_ulp(local.z))
func sample(lon,lat,ground_height_metres):
	var answer=super.sample(lon,lat,ground_height_metres)
	if answer.status=="ready" or answer.reason=="ground-unavailable":return answer
	var local=frame.geo_to_local(lon,lat)
	if answer.reason=="raw-shore-precision-guard":
		var p=Vector2(local.x,local.z);var precision=shore_precision_metres(local)
		for lake in topology.records:
			if shore_distance(p,lake)<=precision:return {"status":"unavailable","reason":"raw-shore-float32-precision","uncertainty_metres":precision}
	if oracle==null:return {"status":"unavailable","reason":"gpu-boundary-authority-unavailable"}
	return oracle.request(local,ground_height_metres)
