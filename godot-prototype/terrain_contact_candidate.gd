extends RefCounted
## Private query authority for candidate contacts. Never mutates live authority.
const Authority=preload("res://terrain_surface_authority.gd")
const Guard=preload("res://terrain_coverage_guard.gd")
const Contact=preload("res://settlement_composition.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
# Isolated environment preparation inputs, never aliases of live resident state.
var distance=0.
var resident={}
var live
var service
var guard
var provider
var source_revision:Callable
var terrain_revision:Callable
var source_epoch=-1
var terrain_epoch=-1
var live_revision=-1
var frame_id=""
var private_snapshot={}
var live_snapshot={}
var last_error=""
var closed=false
func reject(reason):last_error=reason;return false
func configure(live_authority,native_provider,bounds,source_version:Callable,terrain_version:Callable):
	if live!=null or closed:return reject("Candidate context is single use")
	if live_authority==null or native_provider==null or not source_version.is_valid() or not terrain_version.is_valid():return reject("Live authority, native provider and authoritative revisions required")
	if native_provider.has_method("supports_legacy_placement") and native_provider.supports_legacy_placement():return reject("Candidate contacts require a native provider")
	var source_value=source_version.call();var terrain_value=terrain_version.call()
	if not source_value is int or source_value<0 or not terrain_value is int or terrain_value<1:return reject("Stable source and positive terrain revisions required")
	if not native_provider.is_ready() or not native_provider.can_use_frame(live_authority.frame):return reject("Candidate provider does not support the live prepared frame")
	var candidate=Authority.new(live_authority.frame)
	# This authority belongs only to this context. Its region enables the existing
	# coverage guard; no candidate is registered or published to the live service.
	if not candidate.register_provider("private-contact-provider",native_provider):return reject(candidate.last_error)
	if not candidate.stage_region("private-contact-region",bounds,"private-contact-provider",terrain_value,str(source_value)):return reject(candidate.last_error)
	if not candidate.publish_region("private-contact-region",func():return true,true):return reject(candidate.last_error)
	live=live_authority;service=candidate;guard=Guard.new(service);provider=native_provider
	source_revision=source_version;terrain_revision=terrain_version
	source_epoch=source_value;terrain_epoch=terrain_value;live_revision=live.publication_revision;frame_id=live.frame.frame_id()
	private_snapshot=service.snapshot().duplicate(true)
	live_snapshot=live.snapshot().duplicate(true)
	return current()
func current():
	if closed or live==null or service==null:return false
	if live.snapshot()!=live_snapshot or live.frame.frame_id()!=frame_id or service.snapshot()!=private_snapshot:return false
	if service.providers.get("private-contact-provider")!=provider:return false
	if not source_revision.is_valid() or not terrain_revision.is_valid():return false
	var source_value=source_revision.call();var terrain_value=terrain_revision.call()
	return source_value is int and terrain_value is int and source_value==source_epoch and terrain_value==terrain_epoch and provider.is_ready() and provider.can_use_frame(live.frame)
func unavailable():return {"status":"unavailable","reason":"Candidate source, terrain or frame changed","height":NAN,"land":false}
func sample_placement_surface(lon,lat,_legacy_policy=Callable()):
	if not current():return unavailable()
	var sampled=service.sample_surface(lon,lat)
	if not current():return unavailable()
	sampled["height"]=sampled.elevation_metres*.001 if sampled.status=="ready" else NAN
	sampled["land"]=sampled.get("land_or_water","")=="land" and sampled.status=="ready"
	return sampled
func sample_placement_land(lon,lat,_legacy_policy=Callable()):return sample_placement_surface(lon,lat).land
func unproject(point):
	var geo=Frame.unproject_precise(point.x,point.z)
	return Vector2(geo.lon,geo.lat)
func elevation(lon,lat):
	var sample=sample_placement_surface(lon,lat)
	return sample.height if sample.land else NAN
func guard_native_footprint(point,size_km,yaw=0.):
	var geo=unproject(point)
	return footprint(geo.x,geo.y,size_km*1000.,yaw)
func footprint(lon,lat,size_metres,yaw=0.,spacing_metres=5.):
	if not current():return unavailable()
	var result=guard.footprint(lon,lat,size_metres,yaw,spacing_metres,true)
	return result if current() else unavailable()
func terrain_publication_revision():return service.publication_revision if current() else -1
func building_contact(record,lon,lat,policy):
	if not current():return {"valid":false,"reason":"candidate_stale"}
	var origin=service.frame.geo_to_local(lon,lat)
	var bounds=Contact.bounds(record)
	var middle=origin+Vector3(bounds.get_center().x*1000.,0,bounds.get_center().y*1000.)
	var geographic=service.frame.local_to_geo(middle)
	var coverage=footprint(geographic.lon,geographic.lat,bounds.size*1000.,0.,float(policy.sampleSpacingM))
	if coverage.status!="ready":return {"valid":false,"reason":"candidate_coverage","coverage":coverage}
	var sampler=func(point):
		var geo=service.frame.local_to_geo(origin+Vector3(point.x*1000.,0,point.y*1000.))
		return sample_placement_surface(geo.lon,geo.lat)
	var result=Contact.contact(record,sampler,policy)
	if not current():return {"valid":false,"reason":"candidate_stale"}
	result["candidateBinding"]=binding()
	return result
func binding():return {"frame":frame_id,"sourceRevision":source_epoch,"terrainRevision":terrain_epoch,"livePublicationRevision":live_revision,"current":current(),"privateOnly":true}
func close():
	closed=true;guard=null;service=null;provider=null;live=null
	source_revision=Callable();terrain_revision=Callable()
