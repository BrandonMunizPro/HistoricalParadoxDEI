extends "res://tools/campaign-native-owner-validate.gd"
const BASE="res://data/terrain3d/sicily-native/island-coast-v2/"
var groups={}
var rings=[]
var winding_bins={}
var distance_bins={}
func read(path):return JSON.parse_string(FileAccess.get_file_as_string(path))
func field(group):
	var manifest=read(BASE+group+"/manifest.json");var maps={}
	for name in manifest.nativeHashes:
		var region=load(manifest.nativeDirectory+"/"+name);maps[region.location]=region.get_height_map()
	return {"manifest":manifest,"maps":maps,"spacing":float(manifest.spacingMetres),"size":int(manifest.nativeRegionSize)}
func vertex(group,pixel):
	var data=groups[group];var size=data.size;var location=Vector2i(floori(float(pixel.x)/size),floori(float(pixel.y)/size))
	if not data.maps.has(location):return sample("parent",Vector2(pixel)*data.spacing) if group!="parent" else NAN
	return data.maps[location].get_pixel(posmod(pixel.x,size),posmod(pixel.y,size)).r
func sample(group,point):
	var grid=point/groups[group].spacing;var pixel=Vector2i(floori(grid.x),floori(grid.y));var fraction=grid-Vector2(pixel)
	return lerpf(lerpf(vertex(group,pixel),vertex(group,pixel+Vector2i(1,0)),fraction.x),lerpf(vertex(group,pixel+Vector2i(0,1)),vertex(group,pixel+Vector2i.ONE),fraction.x),fraction.y)
func on_source(point,only=-1):
	# Independent float64 winding oracle. Geometry2D's float32 long ray test gave
	# wrong sides 100 m from several coast segments in this large native frame.
	var winding={}
	for edge in winding_bins.get(floori(point.y/1000.),[]):
		if only>=0 and edge[4]!=only:continue
		var cross=(edge[2]-edge[0])*(point.y-edge[1])-(point.x-edge[0])*(edge[3]-edge[1])
		if edge[1]<=point.y and edge[3]>point.y and cross>0.:winding[edge[4]]=winding.get(edge[4],0)+1
		elif edge[1]>point.y and edge[3]<=point.y and cross<0.:winding[edge[4]]=winding.get(edge[4],0)-1
	for count in winding.values():
		if count!=0:return true
	return false
func coast_distance(point):
	var result=INF
	for edge in distance_bins.get(Vector2i(floori(point.x/1000.),floori(point.y/1000.)),[]):
		var dx=edge[2]-edge[0];var dz=edge[3]-edge[1];var length2=dx*dx+dz*dz
		if length2<.000001:continue
		var along=clampf(((point.x-edge[0])*dx+(point.y-edge[1])*dz)/length2,0.,1.)
		result=minf(result,sqrt(pow(point.x-edge[0]-along*dx,2)+pow(point.y-edge[1]-along*dz,2)))
	return result
func run():
	out="res://evidence/terrain3d/sicily-island-coast-source/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var root_manifest=read(BASE+"manifest.json")
	for source in root_manifest.sources:check(FileAccess.get_sha256(source)==root_manifest.sources[source],"Frozen coast source binding: "+source)
	for source in root_manifest.nativeHashesByPath:check(FileAccess.get_sha256(source)==root_manifest.nativeHashesByPath[source],"Cold native coast binding: "+source)
	for group in ["parent","taormina","etna","coast"]:groups[group]=field(group)
	var protected=[]
	for spec in [["taormina","taormina-v7",500.],["etna","etna-v2",1000.]]:
		var old=read("res://data/terrain3d/sicily-native/"+spec[1]+"/manifest.json");var current=read(BASE+spec[0]+"/manifest.json")
		var spacing=float(old.spacingMetres);var size=int(old.nativeRegionSize);var margin=ceili(spec[2]/spacing)
		var core=Rect2i(margin,margin,int(old.imageSize[0])-2*margin,int(old.imageSize[1])-2*margin)
		var origin=Vector2i(roundi(old.startMetres[0]/spacing),roundi(old.startMetres[1]/spacing))
		for name in old.nativeHashes:
			var original=load(old.nativeDirectory+"/"+name);var replacement=load(current.nativeDirectory+"/"+name)
			check(original.get_control_map().get_data()==replacement.get_control_map().get_data(),"Accepted source control bits retained: "+spec[0]+name)
			var tile=Rect2i(original.location*size-origin,Vector2i(size,size));var intersection=tile.intersection(core)
			if intersection.has_area():
				var local=Rect2i(intersection.position-tile.position,intersection.size)
				check(original.get_height_map().get_region(local).get_data()==replacement.get_height_map().get_region(local).get_data(),"Accepted source height core retained: "+spec[0]+name)
		protected.append({"source":spec[1],"unchangedCorePixels":core.size.x*core.size.y})
	for ring in read(BASE+"rings.json").rings:
		var polygon=PackedVector2Array();var bounds=Rect2(Vector2(ring.points[0][0],ring.points[0][1]),Vector2.ZERO)
		for p in ring.points:
			var point=Vector2(p[0],p[1]);polygon.append(point);bounds=bounds.expand(point)
		var id=rings.size()
		for index in range(1,ring.points.size()):
			var a=ring.points[index-1];var b=ring.points[index];var edge=[float(a[0]),float(a[1]),float(b[0]),float(b[1]),id]
			for row in range(floori(minf(a[1],b[1])/1000.),floori(maxf(a[1],b[1])/1000.)+1):
				if not winding_bins.has(row):winding_bins[row]=[]
				winding_bins[row].append(edge)
			for y in range(floori((minf(a[1],b[1])-200.)/1000.),floori((maxf(a[1],b[1])+200.)/1000.)+1):
				for x in range(floori((minf(a[0],b[0])-200.)/1000.),floori((maxf(a[0],b[0])+200.)/1000.)+1):
					var key=Vector2i(x,y)
					if not distance_bins.has(key):distance_bins[key]=[]
					distance_bins[key].append(edge)
		rings.append({"sourceId":ring.sourceId,"bounds":bounds,"polygon":polygon})
	var old_parent=read("res://data/terrain3d/sicily-native/sicily-v2/manifest.json");var old_maps={}
	for name in old_parent.nativeHashes:
		var region=load(old_parent.nativeDirectory+"/"+name);old_maps[region.location]=region.get_height_map()
	groups["original"]={"maps":old_maps,"size":1024,"spacing":100.}
	var missing=[];var ring_results=[];var cross_checks=0;var cross_misses=[];var near_misses=[];var coast_queries=0;var negative_misses=0
	for ring_index in rings.size():
		var ring=rings[ring_index];var bounds=ring.bounds;var hits=0
		# Every source island needs actual native land, including small offshore rings.
		var first=Vector2i(ceili(bounds.position.x/25.),ceili(bounds.position.y/25.));var last=Vector2i(floori(bounds.end.x/25.),floori(bounds.end.y/25.))
		for y in range(first.y,last.y+1):
			for x in range(first.x,last.x+1):
				var point=Vector2(x,y)*25.
				if on_source(point,ring_index) and sample("coast",point)>=0.:hits+=1;break
			if hits>0:break
		if hits==0:missing.append(ring.sourceId)
		ring_results.append({"sourceId":ring.sourceId,"nativeLandFound":hits>0,"boundsMetres":str(bounds)})
		var polygon=ring.polygon
		for index in range(1,polygon.size(),8):
			var a=polygon[index-1];var b=polygon[index];var tangent=b-a
			if tangent.length()<1.:continue
			var center=(a+b)*.5;var normal=Vector2(tangent.y,-tangent.x).normalized()
			for offset in [-100.,100.]:
				var point=center+normal*offset;var expected=on_source(point);var actual=sample("coast",point);coast_queries+=1
				check(is_finite(actual),"Coast source query finite")
				var margin=coast_distance(point)
				if expected!=(actual>=0.):
					var miss={"ring":ring.sourceId,"point":[point.x,point.y],"expectedLand":expected,"height":actual,"nearestCoastMetres":margin}
					if margin>sqrt(2.)*25.:cross_misses.append(miss)
					else:near_misses.append(miss)
				if expected!=(sample("original",point)>=0.) and margin>sqrt(2.)*25.:negative_misses+=1
				cross_checks+=1
		await process_frame
	check(missing.is_empty(),"Every original source island has native land: missing="+str(missing))
	check(cross_misses.is_empty(),"Independent 100 m source coast side probes agree: misses="+str(cross_misses.size()))
	check(negative_misses>0,"Original parent negative control reproduces clear-shore errors")
	finish({"scope":"Independent float64 closed-polygon winding oracle. Points within one 25 m cell diagonal of any source shore are recorded as sub-grid uncertainty, not exact sign acceptance. GPU geometry, contacts and feature tests remain separate.","protected":protected,"rings":ring_results,"missingNativeIslands":missing,"crossShoreChecks":cross_checks,"crossShoreMismatches":cross_misses,"subgridSideMismatches":near_misses,"originalParentNegativeControlMismatches":negative_misses,"nativeQueries":coast_queries,"coldChecks":root_manifest.coldChecks})
