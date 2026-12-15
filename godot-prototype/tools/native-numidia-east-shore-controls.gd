extends RefCounted
## Independent source-coast/DEM reconstruction of authored sandy control cells.
## The displayed shore texture is smoothed and cannot certify the raw predicate.
const Frame=preload("res://terrain_coordinate_frame.gd")
var helper=preload("res://tools/terrain3d-build-sicily-native.gd").new()
var coast=preload("res://coast_catalog.gd").new()
var sources={}
var masks={}
func original_relief(geo,layers):
	for layer in layers:
		var m=layer.meta;var px=(geo.lon-m.firstSampleLonLat[0])/m.pixelStepLonLat[0];var py=(geo.lat-m.firstSampleLonLat[1])/m.pixelStepLonLat[1]
		if px<0. or py<0. or px>=m.width-1 or py>=m.height-1:continue
		var x=int(px);var y=int(py);var u=px-x;var v=py-y;var w=int(m.width);var h=layer.values
		return 1.5*lerpf(lerpf(h[y*w+x],h[y*w+x+1],u),lerpf(h[(y+1)*w+x],h[(y+1)*w+x+1],u),v)
	return NAN
func prepare(m):
	if sources.has(m.id):return
	var directory=m.nativeDirectory.trim_suffix("regions");var manifest=JSON.parse_string(FileAccess.get_file_as_string(directory+"source/manifest.json"));var layers=[]
	for meta in manifest.layers:
		assert(FileAccess.get_sha256(meta.path)==meta.sha256);layers.append({"meta":meta,"values":FileAccess.get_file_as_bytes(meta.path).to_float32_array()})
	sources[m.id]=layers;masks[m.id]=FileAccess.get_file_as_bytes(directory+"coast/land.r8")
func source_land(m,x,y):
	prepare(m);return masks[m.id][y*int(m.imageSize[0])+x]>127
func expected(m,frame,x,y,height):
	prepare(m)
	var fx=x/4.;var fy=y/4.;var ix=floori(fx);var iy=floori(fy);var u=fx-ix;var v=fy-iy;var field=[]
	for offset in [Vector2i(0,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)]:
		var p=Vector3(m.startMetres[0]+(ix+offset.x)*32.,0,m.startMetres[1]+(iy+offset.y)*32.);var legacy=frame.local_to_legacy(p);var nearest=helper.source_nearest(coast,Vector2(legacy.x,legacy.z));var sample=Vector2(2000.,0.)
		if nearest!=null:
			var inward=nearest.coast_point+nearest.normal*.3;var shore=original_relief(Frame.unproject_precise(inward.x,inward.y),sources[m.id]);assert(is_finite(shore),"Independent shoreline DEM support required")
			sample=Vector2(absf(nearest.distance)*1000.,minf(nearest.beach,1.-smoothstep(25.,85.,shore)))
		field.append(sample)
	var value=field[0].lerp(field[1],u).lerp(field[2].lerp(field[3],u),v);var distance=value.x;var sand=value.y
	if distance<96.:
		var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var legacy=frame.local_to_legacy(p);var nearest=helper.source_nearest(coast,Vector2(legacy.x,legacy.z))
		if nearest!=null:distance=absf(nearest.distance)*1000.
	if not source_land(m,x,y):distance=-distance
	return {"authored":distance<120. and sand>.5 and height<12.,"blend":roundi(smoothstep(25.,100.,maxf(0.,distance))*255.)/255.,"distanceMetres":distance,"rawSand":sand}
func release():helper.free()
