extends SceneTree
const Guard=preload("res://terrain_coverage_guard.gd")
const Authority=preload("res://terrain_surface_authority.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Legacy=preload("res://terrain_legacy_provider.gd")
class TestSurface extends RefCounted:
	var ready=true
	var land="land"
	var holes=false
	var frame
	var on_probe=Callable()
	func _init(coordinates):frame=coordinates
	func is_ready():return ready
	func can_use_frame(_frame):return true
	func sample_surface(lon,lat,_normal=false):
		if on_probe.is_valid():var callback=on_probe;on_probe=Callable();callback.call()
		var point=frame.geo_to_local(lon,lat)
		if holes and abs(point.x)<3.:return {"status":"unavailable","reason":"Synthetic native data hole"}
		return {"status":"ready","elevation_metres":50.+point.x*.1,"normal_local":Vector3.UP,"land_or_water":land}
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var frame=Frame.new(12.491258174554883,41.8899769864849);var service=Authority.new(frame)
	service.register_provider("legacy",Legacy.new(func(_lon,_lat):return .012),true)
	var guard=Guard.new(service)
	check(guard.footprint(frame.origin_lon,frame.origin_lat,Vector2(20,20)).status!="ready","Unpublished legacy coverage cannot approve native contact")
	var native=TestSurface.new(frame);service.register_provider("native",native)
	var left={"west":frame.origin_lon-.01,"east":frame.origin_lon,"south":frame.origin_lat-.01,"north":frame.origin_lat+.01}
	var right=left.duplicate();right.west=left.east;right.east+=.01
	service.stage_region("left",left,"native",1,"fixture");service.publish_region("left",func():return true,true)
	check(guard.footprint(frame.origin_lon,frame.origin_lat,Vector2(20,20)).status!="ready","Footprint cannot straddle native and legacy ownership")
	service.stage_region("right",right,"native",1,"fixture");service.publish_region("right",func():return true,true)
	var full=guard.footprint(frame.origin_lon,frame.origin_lat,Vector2(20,20))
	check(full.status=="ready" and abs(full.relief_metres-2.)<.01,"Adjacent published regions support a complete footprint")
	check(full.samples.size()==26,"Footprint includes center and bounded full grid")
	check(guard.footprint(frame.origin_lon,frame.origin_lat,Vector2(20,20),PI/4.).status=="ready","Rotated native footprint is covered")
	check(guard.footprint(frame.origin_lon,frame.origin_lat,Vector2(-1,20)).status=="unavailable","Invalid footprint dimensions rejected")
	check(guard.footprint(frame.origin_lon,frame.origin_lat,Vector2(1e20,1e20),0.,.01).status=="unavailable","Oversized footprint bounded before integer conversion")
	check(guard.footprint(NAN,0,Vector2(20,20)).status=="unavailable","Nonfinite geographic input rejected")
	native.land="water"
	check(guard.footprint(frame.origin_lon,frame.origin_lat,Vector2(20,20)).status=="blocked","Land-only footprint excludes water")
	check(guard.footprint(frame.origin_lon,frame.origin_lat,Vector2(20,20),0.,5.,false).status=="ready","Explicit water-inclusive contact is available separately")
	native.land="unknown"
	check(guard.footprint(frame.origin_lon,frame.origin_lat,Vector2(20,20)).status=="blocked","Unknown native masks cannot authorize field placement")
	native.land="land";native.ready=false
	check(guard.footprint(frame.origin_lon,frame.origin_lat,Vector2(20,20)).status=="unavailable","Unready provider cannot approve coverage")
	native.ready=true;native.holes=true
	check(guard.footprint(frame.origin_lon,frame.origin_lat,Vector2(20,20)).status=="unavailable","Native data hole blocks footprint")
	native.holes=false
	var path=[frame.local_to_geo(Vector3(-40,0,0)),frame.local_to_geo(Vector3(40,0,0))]
	check(guard.route(path,10.).status=="ready","Route corridor can cross a loaded region seam")
	check(guard.route(path,1e20,.01).status=="unavailable","Route width sample budget is bounded")
	check(guard.route([path[0],path[0]],10.).status=="unavailable","Degenerate route rejected")
	check(guard.route([{},path[0]],10.).status=="unavailable","Malformed route position rejected")
	check(guard.route(path,10.,0.).status=="unavailable","Zero route sample spacing rejected")
	native.holes=true
	check(guard.route(path,10.).status=="unavailable","Route centerline detects native data holes")
	native.holes=false
	service.rollback_region("right",func():return true)
	right.west=left.east+.0000001
	service.stage_region("right",right,"native",2,"fixture");service.publish_region("right",func():return true,true)
	var narrow=guard.footprint(frame.origin_lon+.0002,frame.origin_lat,Vector2(80,40),0.,20.)
	check(narrow.status=="out_of_coverage" and "crosses" in narrow.reason,"Sub-centimetre ownership gap blocks a footprint even between 20m grid probes")
	check(guard.route(path,10.,20.).status=="out_of_coverage","Narrow unpublished gap blocks a route corridor")
	service.rollback_region("right",func():return true);right.west=left.east
	service.stage_region("right",right,"native",3,"fixture");service.publish_region("right",func():return true,true)
	native.on_probe=func():service.invalidate_region("left",2,left)
	check(guard.footprint(frame.origin_lon,frame.origin_lat,Vector2(20,20)).status=="pending","Mid-query edit cannot return a mixed-revision footprint")
	native.on_probe=func():service.invalidate_region("left",3,left)
	check(guard.route(path,10.).status=="pending","Mid-query edit cannot return a mixed-revision route")
	# Centerline remains covered; a wide corridor reaches outside the loaded region.
	var outside=[{"lon":left.west+.00001,"lat":frame.origin_lat-.0001},{"lon":left.west+.00001,"lat":frame.origin_lat+.0001}]
	check(guard.route(outside,20.).status=="out_of_coverage","Route edges require coverage, not just centerline")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"M0C.2b conservative geographic ownership coverage and finite-spacing native footprint/route probes; synthetic providers, not campaign seam/rendering acceptance"}
	FileAccess.open("res://evidence/terrain3d/m0c-coverage.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("TERRAIN_COVERAGE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
