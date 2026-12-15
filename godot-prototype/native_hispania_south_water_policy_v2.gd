extends "res://native_hispania_south_water_policy.gd"
var oracle
func _init(gpu_oracle=null):
	super()
	oracle=gpu_oracle
func sample(lon,lat,ground_height_metres):
	var answer=super.sample(lon,lat,ground_height_metres)
	if answer.status=="ready" or answer.reason=="ground-unavailable":return answer
	if oracle==null:return {"status":"unavailable","reason":"gpu-boundary-authority-unavailable"}
	return oracle.request(frame.geo_to_local(lon,lat),ground_height_metres)
