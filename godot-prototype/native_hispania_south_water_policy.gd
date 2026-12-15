extends RefCounted
## Candidate shared query policy; not registered with the campaign or a viewer.
## Preserve original ground classification whenever original lake water is absent.
var frame
var topology
var mask
var bounds
func _init():
	frame=preload("res://terrain_coordinate_frame.gd").new(-4.8,38.2)
	topology=preload("res://native_region_topology_lakes.gd").new("res://data/terrain3d/native-regions/hispania-south-parent-v1/lakes.json")
	mask=Image.load_from_file("res://data/hispania/reservoir-mask.png")
	bounds=JSON.parse_string(FileAccess.get_file_as_string("res://data/hispania/manifest.json")).bounds
func shore_distance(p,lake):
	var minimum=INF
	for ring in lake.ringsMetres:
		for i in ring.size():
			var a=Vector2(ring[i][0],ring[i][1]);var b=ring[(i+1)%ring.size()];var edge=Vector2(b[0],b[1])-a;var u=clampf((p-a).dot(edge)/maxf(.000001,edge.length_squared()),0.,1.);minimum=minf(minimum,p.distance_to(a+edge*u))
	return minimum
func sample(lon,lat,ground_height_metres):
	if not is_finite(ground_height_metres):return {"status":"unavailable","reason":"ground-unavailable"}
	var local=frame.geo_to_local(lon,lat);var p=Vector2(local.x,local.z)
	# Raw triangle boundaries are not certified by the interior witnesses.
	for lake in topology.records:
		var b=lake.boundsMetres
		if Rect2(b[0]-2.,b[1]-2.,b[2]-b[0]+4.,b[3]-b[1]+4.).has_point(p) and shore_distance(p,lake)<2.:return {"status":"unavailable","reason":"raw-shore-precision-guard"}
	var lake=topology.at(p)
	if lake.is_empty():return {"status":"ready","classification":"ground","reason":"outside-original-triangles"}
	var legacy=frame.local_to_legacy(local);var g=frame.unproject_precise(legacy.x,legacy.z)
	var x=(g.lon-bounds.west)/(bounds.east-bounds.west)*(mask.get_width()-1);var y=(bounds.north-g.lat)/(bounds.north-bounds.south)*(mask.get_height()-1)
	var distance=minf(absf(fposmod(x,1.)-.5)*111000.*cos(deg_to_rad(g.lat))*(bounds.east-bounds.west)/(mask.get_width()-1),absf(fposmod(y,1.)-.5)*111000.*(bounds.north-bounds.south)/(mask.get_height()-1))
	if distance<10.:return {"status":"unavailable","reason":"mask-precision-guard"}
	if mask.get_pixel(clampi(roundi(x),0,mask.get_width()-1),clampi(roundi(y),0,mask.get_height()-1)).r>.5:return {"status":"ready","classification":"ground","reason":"original-reservoir-mask"}
	if ground_height_metres>=lake.waterLevelMetres:return {"status":"ready","classification":"ground","reason":"native-ground-occludes-water"}
	return {"status":"ready","classification":"water","lake_id":lake.id,"elevation_metres":lake.waterLevelMetres,"ground_elevation_metres":ground_height_metres,"reason":"original-unsuppressed-visible-height"}
