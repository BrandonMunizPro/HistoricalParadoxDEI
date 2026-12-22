extends "res://crete_original_sources.gd"
## Original Balkan near triangles/scopes, with original island-source precedence.
var balkan_manifest
var balkan_heights:PackedFloat32Array
var balkan_land:Image
var rollout
func configure(area):
	super.configure(area)
	balkan_manifest=read("res://data/balkans/manifest.json");rollout=read("res://data/cartographic-rollout.json")
	balkan_heights=FileAccess.get_file_as_bytes("res://data/balkans/source-metres.bin").to_float32_array();balkan_land=Image.load_from_file("res://data/balkans/land.png")
	for path in ["res://data/balkans/manifest.json","res://data/balkans/source-metres.bin","res://data/balkans/land.png","res://data/cartographic-rollout.json","res://balkans_surface.gd","res://balkans_surface.gdshaderinc","res://macedonia_original_sources.gd"]:fingerprint(path)
func balkan_weight(geo:Vector2):
	var result=0.
	for r in rollout.extensionRects:
		result=max(result,smoothstep(r[0]-.2,r[0]+.2,geo.x)*(1.-smoothstep(r[2]-.2,r[2]+.2,geo.x))*smoothstep(r[1]-.2,r[1]+.2,geo.y)*(1.-smoothstep(r[3]-.2,r[3]+.2,geo.y)))
	for c in rollout.extensionCorridors:
		var a=Vector2(c[0]*.75,c[1]);var b=Vector2(c[2]*.75,c[3]);var d=b-a;var p=geo*Vector2(.75,1.);var t=clamp((p-a).dot(d)/d.length_squared(),0.,1.)
		result=max(result,1.-smoothstep(c[4]-.15,c[4]+.15,p.distance_to(a+d*t)))
	return result
func base_height(lon,lat):
	var height=grid(layers[0],lon,lat)
	var layer=layers[1];var b=layer.bounds
	if contains(b,lon,lat):
		var edge=minf(minf(lon-b.west,b.east-lon),minf(lat-b.south,b.north-lat));height=lerpf(height,grid(layer,lon,lat),smoothstep(0.,.25,edge))
	return maxf(1.,height)
func balkan_height(lon,lat,parent):
	var weight=balkan_weight(Vector2(lon,lat))
	if weight<=0.:return parent
	var x=clampf((lon-14.)*128.,0.,balkan_manifest.width-1.0001);var y=clampf((46.-lat)*128.,0.,balkan_manifest.height-1.0001);var i=int(x);var j=int(y);var u=x-floor(x);var v=y-floor(y);var width=int(balkan_manifest.width)
	var a=balkan_heights[j*width+i];var b=balkan_heights[j*width+i+1];var c=balkan_heights[(j+1)*width+i];var d=balkan_heights[(j+1)*width+i+1]
	var h=a+(b-a)*u+(c-a)*v if u+v<1. else d+(c-d)*(1.-u)+(b-d)*(1.-v)
	return lerpf(parent,maxf(1.,h*1.5),weight)
func height_metres(lon,lat):
	if scope(lon,lat)>.001:return super.height_metres(lon,lat)
	return balkan_height(lon,lat,base_height(lon,lat))
func is_land(lon,lat):
	if scope(lon,lat)>.001:return super.is_land(lon,lat)
	if balkan_weight(Vector2(lon,lat))<=.001:return contains(world_bounds,lon,lat) and global_pixel(land,lon,lat).r>.5
	var b=balkan_manifest.bounds
	return balkan_land.get_pixel(clampi(roundi((lon-b.west)/(b.east-b.west)*(balkan_land.get_width()-1)),0,balkan_land.get_width()-1),clampi(roundi((b.north-lat)/(b.north-b.south)*(balkan_land.get_height()-1)),0,balkan_land.get_height()-1)).r>.5
