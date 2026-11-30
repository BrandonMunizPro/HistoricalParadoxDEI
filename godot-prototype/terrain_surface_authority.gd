extends RefCounted
## One published visual surface and coordinate frame for all presentation clients.
## No source data, campaign state or renderer node transforms are modified here.
signal surface_changed(change)
var frame
var providers={}
var regions={}
var staged={}
var history={}
var default_provider=""
var subscribers=[]
var last_error=""
var publication_revision=0
var publishing=false

func _init(coordinate_frame):frame=coordinate_frame
func reject(message):last_error=message;return false
static func valid_bounds(b):
	if not b is Dictionary:return false
	for key in ["west","south","east","north"]:
		if not b.has(key) or not (b[key] is float or b[key] is int) or not is_finite(b[key]):return false
	return b.west<b.east and b.south<b.north and b.west>=-180. and b.east<=180. and b.south>=-90. and b.north<=90.
static func contains(b,lon,lat):return lon>=b.west and lon<=b.east and lat>=b.south and lat<=b.north
static func overlaps(a,b):return a.west<=b.east and a.east>=b.west and a.south<=b.north and a.north>=b.south
static func interiors_overlap(a,b):return a.west<b.east and a.east>b.west and a.south<b.north and a.north>b.south
static func union_bounds(a,b):return {"west":minf(a.west,b.west),"south":minf(a.south,b.south),"east":maxf(a.east,b.east),"north":maxf(a.north,b.north)}
func register_provider(id,provider,as_default=false):
	if id=="" or provider==null or not provider.has_method("sample_surface") or not provider.has_method("is_ready") or not provider.has_method("can_use_frame"):return reject("Invalid terrain provider")
	if providers.has(id):return reject("Provider IDs are immutable; register a new version")
	if as_default and default_provider!="":return reject("Default provider changes require a prepared frame transaction")
	providers[id]=provider
	if as_default:default_provider=id
	last_error="";return true
func stage_region(id,bounds,provider_id,terrain_revision,source_revision,priority=0):
	if id=="" or not valid_bounds(bounds) or not providers.has(provider_id) or not terrain_revision is int or terrain_revision<1 or str(source_revision)=="":return reject("Invalid staged region")
	if regions.has(id) and terrain_revision<=regions[id].terrain_revision:return reject("Terrain revision must increase")
	for other_id in regions:
		if other_id!=id and regions[other_id].priority==priority and interiors_overlap(regions[other_id].bounds,bounds):return reject("Overlapping region ownership requires an explicit priority")
	staged[id]={"id":id,"bounds":bounds.duplicate(true),"provider_id":provider_id,"terrain_revision":terrain_revision,"source_revision":str(source_revision),"priority":priority}
	last_error="";return true
func publish_region(id,publish_renderer:Callable,consumers_ready=false):
	if publishing:return reject("Surface publication is already in progress")
	if not staged.has(id):return reject("No staged region")
	var candidate=staged[id];var provider=providers[candidate.provider_id]
	if not consumers_ready or not provider.is_ready() or not provider.can_use_frame(frame):return reject("Replacement surface/consumers/frame are not ready")
	for other_id in regions:
		if other_id!=id and regions[other_id].priority==candidate.priority and interiors_overlap(regions[other_id].bounds,candidate.bounds):return reject("Published ownership changed after staging")
	if not publish_renderer.is_valid():return reject("No prepared renderer commit")
	publishing=true;var committed=publish_renderer.call();publishing=false
	if committed!=true:return reject("Renderer did not commit its prepared surface")
	if not history.has(id):history[id]=[]
	history[id].append(regions[id].duplicate(true) if regions.has(id) else {})
	var affected=union_bounds(regions[id].bounds,candidate.bounds) if regions.has(id) else candidate.bounds
	regions[id]=candidate;staged.erase(id);publication_revision+=1
	notify(affected,"published",candidate.terrain_revision);last_error="";return true
func rollback_region(id,restore_renderer:Callable):
	if publishing:return reject("Surface publication is already in progress")
	if not regions.has(id) or history.get(id,[]).is_empty():return reject("No retained region state")
	var previous=history[id][-1]
	if not previous.is_empty():
		var provider=providers[previous.provider_id]
		if not provider.is_ready() or not provider.can_use_frame(frame):return reject("Retained provider is unavailable")
	elif default_provider=="" or not providers[default_provider].is_ready() or not providers[default_provider].can_use_frame(frame):return reject("Default provider is unavailable")
	if not restore_renderer.is_valid():return reject("No prepared renderer restoration")
	publishing=true;var committed=restore_renderer.call();publishing=false
	if committed!=true:return reject("Renderer did not restore its previous surface")
	var bounds=regions[id].bounds if previous.is_empty() else union_bounds(regions[id].bounds,previous.bounds)
	history[id].pop_back()
	if previous.is_empty():regions.erase(id)
	else:regions[id]=previous
	publication_revision+=1;notify(bounds,"rolled_back",previous.get("terrain_revision",0));last_error="";return true
func assignment(lon,lat):
	var selected={}
	for region in regions.values():
		var b=region.bounds
		var inside=lon>=b.west and (lon<b.east or b.east==180.) and lat>=b.south and (lat<b.north or b.north==90.)
		if inside and (selected.is_empty() or region.priority>selected.priority):selected=region
	return selected
func unavailable(status,reason):
	return {"status":status,"reason":reason,"elevation_metres":null,"normal_local":null,"land_or_water":"unknown","coordinate_frame_id":frame.frame_id(),"origin_revision":frame.origin_revision,"publication_revision":publication_revision}
func sample_surface(lon:float,lat:float,include_normal=false,expected_revision=-1)->Dictionary:
	if not is_finite(lon) or not is_finite(lat) or abs(lon)>180. or abs(lat)>90.:return unavailable("unavailable","Invalid geographic position")
	var region=assignment(lon,lat);var id=region.get("provider_id",default_provider)
	if id=="" or not providers.has(id):return unavailable("out_of_coverage","No published surface")
	if expected_revision>=0 and expected_revision!=region.get("terrain_revision",0):return unavailable("pending","Requested terrain revision is not published")
	var provider=providers[id]
	if not provider.is_ready() or not provider.can_use_frame(frame):return unavailable("unavailable","Published provider is unavailable; no silent backend switch")
	var result=provider.sample_surface(lon,lat,include_normal).duplicate(true)
	if result.get("status","")!="ready":return unavailable(result.get("status","unavailable"),result.get("reason","Surface data unavailable"))
	var height=result.get("elevation_metres")
	if not (height is float or height is int) or not is_finite(height):return unavailable("unavailable","Nonfinite or missing surface height")
	var normal=result.get("normal_local")
	if normal!=null and (not normal is Vector3 or not normal.is_finite()):return unavailable("unavailable","Invalid surface normal")
	if normal!=null and normal.length_squared()<.00001:return unavailable("unavailable","Surface normal has zero length")
	result.normal_local=normal.normalized() if normal!=null else null
	if not result.get("land_or_water","unknown") in ["land","water","unknown"]:return unavailable("unavailable","Invalid land/water classification")
	result.land_or_water=result.get("land_or_water","unknown")
	result.merge({"provider":id,"region_id":region.get("id",""),"terrain_revision":region.get("terrain_revision",0),"source_revision":region.get("source_revision","legacy-current"),"coordinate_frame_id":frame.frame_id(),"origin_revision":frame.origin_revision,"publication_revision":publication_revision},true)
	if include_normal and normal==null:
		var normal_result=finite_normal(lon,lat,result)
		if normal_result.status!="ready":return normal_result
		result.normal_local=normal_result.normal_local
	return result
func sample_placement(lon:float,lat:float,legacy_policy:Callable):
	var context=placement_context(lon,lat)
	if context.status!="ready":return context
	var provider=context.provider_object
	# Existing placement variants are compatibility policy only. A published
	# native surface must never be overridden by source tiles or coastal profiles.
	if not provider.has_method("supports_legacy_placement") or not provider.supports_legacy_placement():return sample_surface(lon,lat)
	if not legacy_policy.is_valid():return unavailable("unavailable","Legacy placement policy is unavailable")
	var placement=legacy_policy.call()
	if not placement is Dictionary:return unavailable("unavailable","Invalid legacy placement result")
	var height=placement.get("height")
	if not (height is float or height is int) or not is_finite(height):return unavailable("unavailable","Legacy placement height is unavailable")
	var land=placement.get("land")
	if land!=null and not land is bool:return unavailable("unavailable","Invalid legacy placement classification")
	var sample=placement_metadata(context)
	sample["elevation_metres"]=float(height)*1000.;sample["normal_local"]=null
	sample.land_or_water="unknown" if land==null else ("land" if land else "water")
	sample["legacy_placement_policy"]=true
	return sample
func placement_context(lon,lat):
	if not is_finite(lon) or not is_finite(lat) or abs(lon)>180. or abs(lat)>90.:return unavailable("unavailable","Invalid placement position")
	var region=assignment(lon,lat);var id=region.get("provider_id",default_provider)
	if id=="" or not providers.has(id):return unavailable("out_of_coverage","No published placement provider")
	var provider=providers[id]
	if not provider.is_ready() or not provider.can_use_frame(frame):return unavailable("unavailable","Published placement provider unavailable")
	return {"status":"ready","provider":id,"provider_object":provider,"region":region}
func placement_metadata(context):
	return {"status":"ready","provider":context.provider,"region_id":context.region.get("id",""),"terrain_revision":context.region.get("terrain_revision",0),"source_revision":context.region.get("source_revision","legacy-current"),"coordinate_frame_id":frame.frame_id(),"origin_revision":frame.origin_revision,"publication_revision":publication_revision}
func sample_placement_land(lon:float,lat:float,legacy_land:Callable):
	var context=placement_context(lon,lat)
	if context.status!="ready":return context
	var provider=context.provider_object
	if not provider.has_method("supports_legacy_placement") or not provider.supports_legacy_placement():return sample_surface(lon,lat)
	if not legacy_land.is_valid():return unavailable("unavailable","Legacy land policy unavailable")
	var land=legacy_land.call()
	if not land is bool:return unavailable("unavailable","Invalid legacy land policy")
	var result=placement_metadata(context);result["land_or_water"]="land" if land else "water";return result
func finite_normal(lon,lat,center):
	var anchor=frame.geo_to_local(lon,lat);var values=[]
	for offset in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		var geo=frame.local_to_geo(anchor+offset);var sample=sample_surface(geo.lon,geo.lat)
		if sample.status!="ready" or sample.get("provider","")!=center.provider or sample.get("terrain_revision",-1)!=center.terrain_revision:return unavailable("pending","Normal probes cross unpublished or incompatible surface coverage")
		values.append(sample.elevation_metres)
	return {"status":"ready","normal_local":Vector3(-(values[1]-values[0])*.5,1.,-(values[3]-values[2])*.5).normalized()}
func sample_footprint(lon:float,lat:float,size_m:Vector2,yaw_radians=0.,spacing_m=5.):
	if not size_m.is_finite() or size_m.x<=0. or size_m.y<=0. or not is_finite(spacing_m) or spacing_m<=0. or not is_finite(yaw_radians):return unavailable("unavailable","Invalid footprint")
	if size_m.x/spacing_m>65535. or size_m.y/spacing_m>65535.:return unavailable("unavailable","Footprint exceeds bounded sample budget")
	var nx=ceili(size_m.x/spacing_m);var nz=ceili(size_m.y/spacing_m)
	if (nx+1)*(nz+1)>65536:return unavailable("unavailable","Footprint exceeds bounded sample budget")
	var anchor=frame.geo_to_local(lon,lat);var center_sample=sample_surface(lon,lat)
	if center_sample.status!="ready":return center_sample
	var low=float(center_sample.elevation_metres);var high=low
	var samples=[{"local_offset_metres":Vector3.ZERO,"surface":center_sample}];var revisions={center_sample.region_id:center_sample.terrain_revision}
	for x in nx+1:
		for z in nz+1:
			var offset=Vector3((float(x)/nx-.5)*size_m.x,0,(float(z)/nz-.5)*size_m.y).rotated(Vector3.UP,yaw_radians)
			var geo=frame.local_to_geo(anchor+offset);var sample=sample_surface(geo.lon,geo.lat)
			if sample.status!="ready":return sample
			low=minf(low,sample.elevation_metres);high=maxf(high,sample.elevation_metres)
			revisions[sample.region_id]=sample.terrain_revision;samples.append({"local_offset_metres":offset,"surface":sample})
	return {"status":"ready","minimum_metres":low,"maximum_metres":high,"relief_metres":high-low,"samples":samples,"region_revisions":revisions,"coordinate_frame_id":frame.frame_id(),"origin_revision":frame.origin_revision}
func sample_water_surface(lon:float,lat:float):
	if not is_finite(lon) or not is_finite(lat) or abs(lon)>180. or abs(lat)>90.:return unavailable("unavailable","Invalid geographic water position")
	var region=assignment(lon,lat);var id=region.get("provider_id",default_provider)
	if id=="" or not providers.has(id) or not providers[id].has_method("sample_water_surface"):return unavailable("unavailable","No water surface provider")
	if not providers[id].is_ready() or not providers[id].can_use_frame(frame):return unavailable("unavailable","Published water provider is unavailable")
	var result=providers[id].sample_water_surface(lon,lat)
	if result.get("status","")!="ready":return unavailable(result.get("status","unavailable"),result.get("reason","Water surface unavailable"))
	var height=result.get("elevation_metres")
	if not (height is int or height is float) or not is_finite(height):return unavailable("unavailable","Invalid water elevation")
	result=result.duplicate(true);result.merge({"provider":id,"terrain_revision":region.get("terrain_revision",0),"coordinate_frame_id":frame.frame_id(),"origin_revision":frame.origin_revision},true);return result
func subscribe_surface_changes(bounds,consumer:Callable):
	if not valid_bounds(bounds) or not consumer.is_valid():return reject("Invalid surface subscription")
	subscribers.append({"bounds":bounds.duplicate(true),"consumer":consumer});return true
func notify(bounds,reason,terrain_revision):
	var change={"bounds":bounds.duplicate(true),"reason":reason,"terrain_revision":terrain_revision,"publication_revision":publication_revision,"coordinate_frame_id":frame.frame_id(),"origin_revision":frame.origin_revision}
	surface_changed.emit(change)
	for index in range(subscribers.size()-1,-1,-1):
		var subscriber=subscribers[index]
		if not subscriber.consumer.is_valid():subscribers.remove_at(index)
		elif overlaps(bounds,subscriber.bounds):subscriber.consumer.call(change.duplicate(true))
func invalidate_region(id,new_revision,changed_bounds):
	if not regions.has(id) or not new_revision is int or new_revision<=regions[id].terrain_revision or not valid_bounds(changed_bounds):return reject("Invalid published surface edit")
	var extent=regions[id].bounds
	if not contains(extent,changed_bounds.west,changed_bounds.south) or not contains(extent,changed_bounds.east,changed_bounds.north):return reject("Edit bounds escape the published region")
	regions[id].terrain_revision=new_revision;publication_revision+=1;notify(changed_bounds,"edited",new_revision);return true
func publish_frame(candidate,publish_renderer:Callable,replacements={}):
	if publishing:return reject("Surface publication is already in progress")
	if candidate.origin_revision<=frame.origin_revision:return reject("Origin revision must increase")
	for id in replacements:
		if not providers.has(id) or not providers.has(replacements[id]):return reject("Origin replacements must refer to registered immutable provider versions")
	var next_default=replacements.get(default_provider,default_provider);var next_regions=regions.duplicate(true);var active_ids={}
	if next_default!="":active_ids[next_default]=true
	for region in next_regions.values():
		region.provider_id=replacements.get(region.provider_id,region.provider_id);active_ids[region.provider_id]=true
	for id in active_ids:
		if not providers[id].is_ready() or not providers[id].can_use_frame(candidate):return reject("Provider has not staged the new origin")
	if not publish_renderer.is_valid():return reject("No prepared origin commit")
	publishing=true;var committed=publish_renderer.call();publishing=false
	if committed!=true:return reject("Renderer did not commit the new origin")
	frame=candidate;regions=next_regions;default_provider=next_default;publication_revision+=1
	notify({"west":-180.,"south":-90.,"east":180.,"north":90.},"origin_changed",-1);return true
func snapshot():
	return {"contractVersion":1,"frame":frame.snapshot(),"publicationRevision":publication_revision,"defaultProvider":default_provider,"publishedRegions":regions.duplicate(true),"stagedRegions":staged.duplicate(true)}
