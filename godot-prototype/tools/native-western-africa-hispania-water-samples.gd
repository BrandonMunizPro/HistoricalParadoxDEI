extends "res://tools/native-western-maghreb-source-check.gd"
const SAMPLE_OUT="res://evidence/terrain3d/native-hispania-south/water-samples-v1.json"
func cross(a,b,c):return (b-a).cross(c-a)
func triangle(p,a,b,c):
	var d=cross(a,b,c)
	if absf(d)<.000001:return false
	var u=cross(a,p,c)/d;var v=cross(a,b,p)/d
	return u>=0. and v>=0. and u+v<=1.
func run():
	assert(not FileAccess.file_exists(SAMPLE_OUT),"Retain completed water samples")
	var frame=preload("res://terrain_coordinate_frame.gd").new(-4.8,38.2);var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/hispania-south-parent-v1/manifest.json"));var water=JSON.parse_string(FileAccess.get_file_as_string(m.lakeData));var t=native_terrain(m.nativeDirectory);var topology=preload("res://native_region_topology_lakes.gd").new(m.lakeData);var mask=Image.load_from_file(water.historicalSuppression.mask);var bounds=JSON.parse_string(FileAccess.get_file_as_string("res://data/hispania/manifest.json")).bounds
	var owner=OriginalOwner.new();var sampler=setup_iberian(owner);load_original(sampler);var samples=[];var summary=[];var failures=[]
	for lake in water.lakes:
		var raw=water.originalRawRecords.filter(func(r):return r.id==lake.id)[0];var vertices=[];var triangles=[]
		for v in raw.vertices:vertices.append(Vector2((v[0]-frame.origin_projected_km[0])*1000.,(v[2]-frame.origin_projected_km[1])*1000.))
		for i in range(0,raw.indices.size(),3):triangles.append([vertices[raw.indices[i]],vertices[raw.indices[i+1]],vertices[raw.indices[i+2]]])
		var points=[];var b=lake.boundsMetres
		for y in range(49):
			for x in range(65):points.append(Vector2(lerpf(b[0]-100.,b[2]+100.,(x+.5)/65.),lerpf(b[1]-100.,b[3]+100.,(y+.5)/49.)))
		for tr in triangles:
			points.append_array(tr);points.append((tr[0]+tr[1]+tr[2])/3.)
		var raw_count=0;var hidden_count=0;var source_visible=0;var native_visible=0;var mismatches=0;var topology_errors=0;var guarded=0;var maximum=0.;var differences=[]
		for p in points:
			var inside=false
			for tr in triangles:
				if triangle(p,tr[0],tr[1],tr[2]):inside=true;break
			var record=topology.at(p);var by_ring=not record.is_empty() and record.id==lake.id
			# Triangle/ring boundaries are not interior classification witnesses.
			var boundary=false
			for ring in lake.ringsMetres:
				for i in ring.size():
					var a=Vector2(ring[i][0],ring[i][1]);var c=ring[(i+1)%ring.size()];var edge=Vector2(c[0],c[1])-a;var u=clampf((p-a).dot(edge)/maxf(.000001,edge.length_squared()),0.,1.)
					if p.distance_to(a+u*edge)<2.:boundary=true;break
				if boundary:break
			if inside!=by_ring and not boundary:topology_errors+=1
			var local=Vector3(p.x,0,p.y);var legacy=frame.local_to_legacy(local);var geo=frame.unproject_precise(legacy.x,legacy.z);var px=(geo.lon-bounds.west)/(bounds.east-bounds.west)*(mask.get_width()-1);var py=(bounds.north-geo.lat)/(bounds.north-bounds.south)*(mask.get_height()-1)
			var hidden=mask.get_pixel(clampi(roundi(px),0,mask.get_width()-1),clampi(roundi(py),0,mask.get_height()-1)).r>.5
			var edge_metres=minf(absf(fposmod(px,1.)-.5)*111000.*cos(deg_to_rad(geo.lat))*(bounds.east-bounds.west)/(mask.get_width()-1),absf(fposmod(py,1.)-.5)*111000.*(bounds.north-bounds.south)/(mask.get_height()-1))
			var dry=sampler.land_at(Vector2(geo.lon,geo.lat));var source_height=maxf(1.,sampler.elevation(Vector2(geo.lon,geo.lat),0.,true)*1000.) if dry else -80.;var native_height=t.data.get_surface_height(local);var level=lake.waterLevelMetres
			var source_water=inside and not hidden and source_height<level;var native_water=inside and not hidden and native_height<level
			if inside:
				raw_count+=1
				if hidden:hidden_count+=1
				if source_water:source_visible+=1
				if native_water:native_visible+=1
				if source_water!=native_water:
					mismatches+=1
					if differences.size()<12:differences.append({"localMetres":[p.x,p.y],"sourceHeightMetres":source_height,"nativeHeightMetres":native_height,"levelMetres":level,"sourceWater":source_water,"nativeWater":native_water})
				maximum=maxf(maximum,absf(source_height-native_height))
			if edge_metres<10.:guarded+=1
			samples.append({"lake":lake.id,"legacyXZ":[legacy.x,legacy.z],"localMetres":[p.x,p.y],"rawTriangle":inside,"boundaryGuard":boundary,"originalMaskHidden":hidden,"maskTexelBoundaryDistanceMetres":edge_metres,"originalSourceHeightMetres":source_height,"coldNativeHeightMetres":native_height,"waterLevelMetres":level,"sourceHeightAllowsWater":source_water,"nativeHeightAllowsWater":native_water})
		if topology_errors:failures.append("Original triangle/hole classification differs away from boundaries: "+lake.id)
		summary.append({"id":lake.id,"samples":points.size(),"rawTriangleSamples":raw_count,"originalMaskHiddenRawSamples":hidden_count,"originalSourceHeightWaterSamples":source_visible,"coldNativeHeightWaterSamples":native_visible,"sourceVsNativeWaterDifferences":mismatches,"triangleRingInteriorMismatches":topology_errors,"maskBoundaryGuardSamples":guarded,"maximumSourceNativeHeightDifferenceMetres":maximum,"differenceWitnesses":differences})
	var result={"passed":failures.is_empty(),"failures":failures,"summary":summary,"samples":samples,"waterProviderReady":false,"visibilityCertified":false,"regionCutover":false,"scope":"Raw triangle/holes and exact original nearest-mask cohorts, independent original placement-height reference versus actual cold native height. Height allowance is an occlusion diagnostic, not actual original renderer visibility. Ten-metre mask-boundary guards are reported for GPU precision comparison. No water provider or viewer publication."}
	FileAccess.open(SAMPLE_OUT,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("HISPANIA_WATER_SAMPLES ",JSON.stringify(summary)," failures=",JSON.stringify(failures));t.free();sampler.world=null;quit(0 if failures.is_empty() else 1)
