extends SceneTree
class Provider:
	extends RefCounted
	var frame
	var bounds
	var height
	func _init(f,b,h):frame=f;bounds=b;height=h
	func is_ready():return true
	func can_use_frame(f):return f==frame
	func owns(lon,lat):return lon>=bounds.west and lon<bounds.east and lat>=bounds.south and lat<bounds.north
	func sample_surface(_lon,_lat,_normal=false):return {"status":"ready","elevation_metres":height,"land_or_water":"land","normal_local":Vector3.UP}
func _initialize():
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854)
	var service=preload("res://poc_surface_authority.gd").new(frame)
	var all={"west":-180.,"east":180.,"south":-90.,"north":90.};var sicily={"west":12.,"east":15.8,"south":36.4,"north":38.35};var italy={"west":12.1,"east":12.4,"south":41.7,"north":41.9}
	assert(service.register_provider("legacy",Provider.new(frame,all,1.),true))
	assert(service.register_provider("sicily",Provider.new(frame,sicily,10.)))
	assert(service.register_provider("ostia",Provider.new(frame,italy,20.)))
	assert(service.set_candidate("sicily",sicily,"sicily","source-sicily",func():return true))
	assert(service.set_candidate("ostia",italy,"ostia","source-italy",func():return true))
	assert(service.sample_surface(15.1,37.7).provider=="sicily")
	assert(service.sample_surface(12.25,41.8).provider=="ostia")
	assert(service.sample_surface(12.49,41.89).provider=="legacy")
	var revision=service.publication_revision
	assert(not service.set_candidate("duplicate",italy,"ostia","overlap",func():return true))
	assert(service.publication_revision==revision and service.regions.is_empty())
	assert(service.snapshot().developmentCandidate.id=="sicily" and service.snapshot().additionalDevelopmentCandidates.size()==1)
	assert(not service.snapshot().regionalImplementationApproved)
	print("POC_ITALY_AUTHORITY PASS Sicily retained, disjoint Ostia candidate, original outside provider, overlap rejection and no approved publication")
	quit()
