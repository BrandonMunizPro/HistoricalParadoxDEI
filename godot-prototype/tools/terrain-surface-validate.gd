extends SceneTree
const Frame=preload("res://terrain_coordinate_frame.gd")
const Authority=preload("res://terrain_surface_authority.gd")
const Legacy=preload("res://terrain_legacy_provider.gd")
const NativeProvider=preload("res://terrain3d_surface_provider.gd")
class SamplePlane extends RefCounted:
	var frame
	var ready=true
	var elevation=50.
	func _init(coordinates):frame=coordinates
	func is_ready():return ready
	func can_use_frame(_candidate):return true
	func sample_surface(lon,lat,normal=false):
		var point=frame.geo_to_local(lon,lat)
		return {"status":"ready","elevation_metres":elevation+point.x*.1+point.z*.05,"normal_local":Vector3(-.1,1.,-.05).normalized() if normal else null,"land_or_water":"land"}
var checks=0
var failures=[]
var changes=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var sites=JSON.parse_string(FileAccess.get_file_as_string("res://data/sites.json"))
	var presentation=JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-presentation.json"))
	var frame=Frame.new(sites[0].lon,sites[0].lat)
	var worst=0.
	for site in presentation.records:
		var point=frame.geo_to_local(site.lon,site.lat,12.5);var geo=frame.local_to_geo(point)
		var a=Frame.project_precise(site.lon,site.lat);var b=Frame.project_precise(geo.lon,geo.lat)
		var error=sqrt(pow(a[0]-b[0],2)+pow(a[1]-b[1],2))*1000.;worst=maxf(worst,error)
		check(error<.75,"Sub-metre float rendering roundtrip for "+site.id)
		check(abs(point.y-12.5)<.00001,"Vertical metres are not converted twice")
	for site in sites:
		var local_frame=frame.rebased(site.lon,site.lat)
		check(local_frame.geo_to_local(site.lon,site.lat).length()<.00001,"Exact source anchor becomes render origin: "+site.key)
		var nearby=local_frame.local_to_geo(Vector3(10,0,10));var local=local_frame.geo_to_local(nearby.lon,nearby.lat)
		check(local.distance_to(Vector3(10,0,10))<.001,"Centimetre-scale local stability after rebase: "+site.key)
	var service=Authority.new(frame)
	var legacy=Legacy.new(func(_lon,_lat):return .012,func(_lon,_lat):return true)
	check(service.register_provider("legacy-v1",legacy,true),"Legacy provider registered once")
	check(not service.register_provider("legacy-v1",legacy),"Provider versions cannot overwrite retained state")
	var origin=sites[0];var bounds={"west":origin.lon-.01,"south":origin.lat-.01,"east":origin.lon+.01,"north":origin.lat+.01}
	var far_bounds={"west":14.,"south":40.,"east":15.,"north":41.}
	service.subscribe_surface_changes(bounds,func(change):changes.append(change))
	var distant_changes=[];service.subscribe_surface_changes(far_bounds,func(change):distant_changes.append(change))
	check(service.sample_surface(origin.lon,origin.lat).elevation_metres==12.,"Legacy kilometres convert to metres once")
	check(service.sample_surface(origin.lon,origin.lat,true).normal_local.distance_to(Vector3.UP)<.00001,"Legacy normal probes use the same surface provider")
	check(service.sample_water_surface(origin.lon,origin.lat).status=="unavailable","Water is not fabricated from terrain height")
	var plane=SamplePlane.new(frame);plane.ready=false;service.register_provider("terrain-v1",plane)
	check(service.stage_region("pilot",bounds,"terrain-v1",1,"source-fixture"),"Stage a replacement without publishing it")
	check(not service.publish_region("pilot",func():return true,true),"An unready replacement cannot become visible authority")
	check(service.sample_surface(origin.lon,origin.lat).elevation_metres==12.,"Last published provider survives pending load")
	plane.ready=true
	check(not service.publish_region("pilot",func():return true,false),"Consumers must be ready too")
	check(not service.publish_region("pilot",func():return false,true),"Failed renderer commit retains old authority")
	check(service.sample_surface(origin.lon,origin.lat).elevation_metres==12.,"Renderer failure does not switch query surface")
	check(service.publish_region("pilot",func():return true,true),"Surface and renderer publication succeeds")
	check(service.sample_surface(origin.lon,origin.lat).elevation_metres==50.,"Published terrain owns height queries")
	check(service.sample_surface(origin.lon,origin.lat,false,2).status=="pending","Unpublished terrain revision cannot leak")
	check(changes.size()==1 and distant_changes.is_empty(),"Only intersecting consumers receive publication changes")
	var footprint=service.sample_footprint(origin.lon,origin.lat,Vector2(100,100))
	check(footprint.status=="ready" and abs(footprint.relief_metres-15.)<.01,"100 metre footprint samples the real plane relief")
	check(footprint.samples.size()==442,"Footprint includes centre and bounded grid samples")
	check(service.sample_footprint(origin.lon,origin.lat,Vector2(100000,100000),0.,.01).status=="unavailable","Oversized footprint requests are bounded")
	plane.elevation=55.
	check(service.invalidate_region("pilot",2,bounds),"Published edit invalidates matching consumer revisions")
	check(service.sample_surface(origin.lon,origin.lat).terrain_revision==2 and changes.size()==2,"Edit revisions are observable by all consumers")
	check(not service.invalidate_region("pilot",1,bounds),"Stale edit revision rejected")
	check(not service.stage_region("overlap",bounds,"terrain-v1",1,"source-fixture"),"Overlapping ownership requires an explicit priority")
	var adjacent=bounds.duplicate();adjacent.west=bounds.east;adjacent.east+=.01
	check(service.stage_region("neighbor",adjacent,"terrain-v1",1,"source-fixture"),"Adjacent regions can share an exact edge")
	check(service.publish_region("neighbor",func():return true,true),"Adjacent region publishes")
	check(service.assignment(bounds.east,origin.lat).id=="neighbor","Shared border has deterministic half-open ownership")
	var rebased=frame.rebased(origin.lon+.002,origin.lat)
	check(not service.publish_frame(rebased,func():return false),"Failed origin transaction retains old coordinate frame")
	check(service.frame.origin_revision==0,"Origin does not change before renderer commits")
	check(service.publish_frame(rebased,func():return true),"Geographic provider can commit a coherent origin change")
	check(service.sample_surface(origin.lon,origin.lat).origin_revision==1,"Consumers receive the new origin revision")
	check(service.rollback_region("pilot",func():return true),"Rollback restores retained legacy provider")
	check(service.sample_surface(origin.lon,origin.lat).elevation_metres==12.,"Rollback does not retain replacement terrain heights")
	check(service.sample_surface(NAN,0).status=="unavailable","Invalid geographic inputs never become zero heights")
	# Use actual saved Terrain3D regions in a fresh scene, not just a fake provider.
	var view=load("res://terrain3d_roma.tscn").instantiate();root.add_child(view)
	check(view.surface_authority!=null,"Roma preview uses the shared authority")
	check(abs(view.focus.y-view.terrain.data.get_height(Vector3.ZERO))<.02,"Preview camera and rendered origin have the same ground height")
	view.focus=Vector3(512,0,128);view.terrain.data.emit_signal("height_maps_changed")
	check(view.surface_authority.regions["roma-preview"].terrain_revision==2,"Native height edit signal advances shared preview revision")
	check(abs(view.focus.y-view.terrain.data.get_height(view.focus))<.02,"Camera refreshes from the published edited surface")
	view.reset_view()
	check(abs(view.focus.y-view.terrain.data.get_height(Vector3.ZERO))<.02,"Reset keeps camera on the authoritative surface")
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/roma/manifest.json"))
	var native_frame=Frame.new(manifest.originLonLat[0],manifest.originLonLat[1])
	var native_service=Authority.new(native_frame);native_service.register_provider("legacy",legacy,true)
	var native=NativeProvider.new(view.terrain,native_frame,func(_lon,_lat):return true)
	check(native_service.register_provider("terrain3d-roma",native),"Real native provider registers")
	check(native_service.stage_region("roma",bounds,"terrain3d-roma",1,manifest.sourceSha256),"Real region can be staged")
	check(native_service.publish_region("roma",func():return true,true),"Real Terrain3D data publishes under matching frame")
	for offset in [Vector3.ZERO,Vector3(256,0,256),Vector3(-256,0,-256)]:
		var geo=native_frame.local_to_geo(offset);var sample=native_service.sample_surface(geo.lon,geo.lat,true)
		check(sample.status=="ready" and abs(sample.elevation_metres-view.terrain.data.get_height(offset))<.02,"Actual Terrain3D and authority agree in metres")
	check(not native_service.publish_frame(native_frame.rebased(origin.lon+.001,origin.lat),func():return true),"Native terrain cannot pretend its regions moved to a new origin")
	view.free();await process_frame
	check(native_service.sample_surface(origin.lon,origin.lat).status=="unavailable","Disposed native provider never silently falls back to a mismatched surface")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"presentationRecords":presentation.records.size(),"approvedAnchors":sites.size(),"worstRoundtripMetres":worst,"scope":"M0A foundation modules; existing campaign height paths not yet rerouted"}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://evidence/terrain3d"))
	FileAccess.open("res://evidence/terrain3d/m0a-surface-authority.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("TERRAIN_SURFACE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)

