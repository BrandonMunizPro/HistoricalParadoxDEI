extends RefCounted
## Conservative rectangle ownership coverage plus bounded surface probes.
## Sampling is not a proof of arbitrary sub-grid holes or historical land use.
const Surface=preload("res://terrain_surface_authority.gd")
var authority
func _init(service):authority=service
func failure(reason,status="out_of_coverage"):return {"status":status,"reason":reason}
func extent(points):
	var b={"west":180.,"east":-180.,"south":90.,"north":-90.}
	for point in points:
		var geo=authority.frame.local_to_geo(point)
		b.west=minf(b.west,geo.lon);b.east=maxf(b.east,geo.lon)
		b.south=minf(b.south,geo.lat);b.north=maxf(b.north,geo.lat)
	return b
func native_at(lon,lat):
	var region=authority.assignment(lon,lat)
	if region.is_empty():return false
	var provider=authority.providers[region.provider_id]
	return not provider.has_method("supports_legacy_placement") or not provider.supports_legacy_placement()
func ownership_coverage(bounds):
	# Split at every published ownership boundary. Even a gap much narrower than
	# the sampling interval must block the complete conservative work rectangle.
	var xs=[bounds.west,bounds.east];var ys=[bounds.south,bounds.north]
	for region in authority.regions.values():
		if not Surface.overlaps(region.bounds,bounds):continue
		for x in [region.bounds.west,region.bounds.east]:
			if x>bounds.west and x<bounds.east and not x in xs:xs.append(x)
		for y in [region.bounds.south,region.bounds.north]:
			if y>bounds.south and y<bounds.north and not y in ys:ys.append(y)
	if xs.size()*ys.size()>16384:return failure("Ownership coverage exceeds bounded cell budget","unavailable")
	xs.sort();ys.sort()
	for x in xs.size()-1:
		for y in ys.size()-1:
			if not native_at((xs[x]+xs[x+1])*.5,(ys[y]+ys[y+1])*.5):return failure("Footprint/route crosses unpublished or legacy coverage")
	return {"status":"ready"}
func needed(bounds):
	for region in authority.regions.values():
		if Surface.overlaps(bounds,region.bounds):return true
	return false
func corners(center,size,yaw):
	var result=[]
	for x in [-.5,.5]:
		for z in [-.5,.5]:result.append(center+Vector3(x*size.x,0,z*size.y).rotated(Vector3.UP,yaw))
	return result
func probe(point,revision,land_required):
	if authority.publication_revision!=revision:return failure("Surface changed during coverage query","pending")
	var geo=authority.frame.local_to_geo(point)
	if not native_at(geo.lon,geo.lat):return failure("Probe leaves published native coverage")
	var sample=authority.sample_surface(geo.lon,geo.lat)
	if sample.status!="ready":return sample
	if authority.publication_revision!=revision:return failure("Surface changed during coverage query","pending")
	if land_required and sample.land_or_water!="land":return failure("Land mask is water or unknown","blocked")
	return sample
func footprint(lon,lat,size_m:Vector2,yaw=0.,spacing_m=5.,land_required=true):
	if not is_finite(lon) or not is_finite(lat) or abs(lon)>180. or abs(lat)>90. or not size_m.is_finite() or size_m.x<=0. or size_m.y<=0. or not is_finite(yaw) or not is_finite(spacing_m) or spacing_m<=0.:return failure("Invalid footprint","unavailable")
	if size_m.x/spacing_m>65535. or size_m.y/spacing_m>65535.:return failure("Footprint sample budget exceeded","unavailable")
	var nx=maxi(1,ceili(size_m.x/spacing_m));var nz=maxi(1,ceili(size_m.y/spacing_m))
	if (nx+1)*(nz+1)+1>65536:return failure("Footprint sample budget exceeded","unavailable")
	var revision=authority.publication_revision;var center=authority.frame.geo_to_local(lon,lat)
	var bounds=extent(corners(center,size_m,yaw));var coverage=ownership_coverage(bounds)
	if coverage.status!="ready":return coverage
	var low=INF;var high=-INF;var samples=[]
	var offsets=[Vector3.ZERO]
	for x in nx+1:
		for z in nz+1:offsets.append(Vector3((float(x)/nx-.5)*size_m.x,0,(float(z)/nz-.5)*size_m.y).rotated(Vector3.UP,yaw))
	for offset in offsets:
		var sample=probe(center+offset,revision,land_required)
		if sample.status!="ready":return sample
		low=minf(low,sample.elevation_metres);high=maxf(high,sample.elevation_metres);samples.append(sample)
	return {"status":"ready","minimum_metres":low,"maximum_metres":high,"relief_metres":high-low,"samples":samples,"publication_revision":revision,"origin_revision":authority.frame.origin_revision,"bounds":bounds,"spacing_metres":spacing_m}
func route(geographic_points:Array,width_m:float,spacing_m=5.,land_required=true):
	if geographic_points.size()<2 or geographic_points.size()>1024 or not is_finite(width_m) or width_m<=0. or not is_finite(spacing_m) or spacing_m<=0.:return failure("Invalid route","unavailable")
	var points=[]
	for geo in geographic_points:
		if not geo is Dictionary or not geo.has_all(["lon","lat"]):return failure("Invalid route position","unavailable")
		if not (geo.lon is float or geo.lon is int) or not (geo.lat is float or geo.lat is int) or not is_finite(geo.lon) or not is_finite(geo.lat) or abs(geo.lon)>180. or abs(geo.lat)>90.:return failure("Invalid route position","unavailable")
		points.append(authority.frame.geo_to_local(geo.lon,geo.lat))
	if width_m/spacing_m>65535.:return failure("Route sample budget exceeded","unavailable")
	var revision=authority.publication_revision;var samples=[];var budget=0;var across=maxi(1,ceili(width_m/spacing_m))
	for index in points.size()-1:
		var delta=points[index+1]-points[index];var length=delta.length()
		if length<.00001:return failure("Degenerate route segment","unavailable")
		if length/spacing_m>65535.:return failure("Route sample budget exceeded","unavailable")
		var along=maxi(1,ceili(length/spacing_m));budget+=(along+1)*(across+2)
		if budget>65536:return failure("Route sample budget exceeded","unavailable")
	# Validate the full budget before probing or constructing route transforms.
	for index in points.size()-1:
		var delta=points[index+1]-points[index];var length=delta.length();var side=Vector3(-delta.z,0,delta.x).normalized()*width_m*.5
		var coverage=ownership_coverage(extent([points[index]-side,points[index]+side,points[index+1]-side,points[index+1]+side]))
		if coverage.status!="ready":return coverage
		var along=maxi(1,ceili(length/spacing_m))
		for step in along+1:
			var center_sample=probe(points[index].lerp(points[index+1],float(step)/along),revision,land_required)
			if center_sample.status!="ready":return center_sample
			samples.append(center_sample)
			for lane in across+1:
				var sample=probe(points[index].lerp(points[index+1],float(step)/along)+side*(2.*float(lane)/across-1.),revision,land_required)
				if sample.status!="ready":return sample
				samples.append(sample)
	return {"status":"ready","samples":samples,"publication_revision":revision,"origin_revision":authority.frame.origin_revision,"spacing_metres":spacing_m}
