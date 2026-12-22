extends "res://macedonia_original_sources.gd"
## Original northern physical buffers precede island/frontier and Alpine/Balkan.
var gaul={}
var central={}
var alpine_manifest
var alpine_heights:PackedFloat32Array
func load_buffer(region):
	var root="res://data/"+region+"/";var data={"manifest":read(root+"manifest.json")}
	data.near=FileAccess.get_file_as_bytes(root+"source-metres.bin").to_float32_array();data.far=FileAccess.get_file_as_bytes(root+"far-heights.bin").to_float32_array();data.land=Image.load_from_file(root+"land.png")
	for name in ["manifest.json","source-metres.bin","far-heights.bin","land.png"]:fingerprint(root+name)
	if region=="europe_central":data.coverage=Image.load_from_file(root+"coverage.png");fingerprint(root+"coverage.png")
	return data
func configure(area):
	super.configure(area);gaul=load_buffer("gaul");central=load_buffer("europe_central")
	alpine_manifest=read("res://data/alpine/manifest.json");alpine_heights=FileAccess.get_file_as_bytes("res://data/alpine/source-metres.bin").to_float32_array()
	for path in ["res://data/alpine/manifest.json","res://data/alpine/source-metres.bin","res://alpine_surface.gd","res://northern_regions.gd","res://data/northern-regions.json","res://africa_regions.gd","res://hispania_regions.gd","res://istria_original_sources.gd"]:fingerprint(path)
func buffer_scope(region,lon,lat):
	if region=="gaul":return preload("res://northern_regions.gd").weight(region,Vector2(lon,lat))
	return preload("res://frontier_regions.gd").weight(region,Vector2(lon,lat),null)
func buffer_triangle(data,g:Vector2,near):
	var b=data.manifest.bounds;var rate=128. if near else 32.;var width=int((b.east-b.west)*rate)+1;var rows=int((b.north-b.south)*rate)+1
	var xx=clampf((g.x-b.west)*rate,0.,width-1.00001);var yy=clampf((b.north-g.y)*rate,0.,rows-1.00001);var x=int(xx);var y=int(yy);var u=xx-x;var v=yy-y;var values=data.near if near else data.far
	var a=values[y*width+x];var bb=values[y*width+x+1];var c=values[(y+1)*width+x];var d=values[(y+1)*width+x+1]
	return (a+(bb-a)*u+(c-a)*v if u+v<1. else d+(c-d)*(1.-u)+(bb-d)*(1.-v))*(1.5 if near else 1000.)
func buffer_height(data,region,g:Vector2):
	var edge=smoothstep(0.,.08,minf(minf(fposmod(g.x,1.),1.-fposmod(g.x,1.)),minf(fposmod(g.y,1.),1.-fposmod(g.y,1.))))
	return lerpf(buffer_triangle(data,g,false),buffer_triangle(data,g,true),edge*buffer_scope(region,g.x,g.y))
func alpine_weight(g:Vector2):return smoothstep(0.,.15,minf(minf(g.x-6.,16.-g.x),minf(g.y-44.,48.-g.y)))
func alpine_height(g:Vector2,parent):
	var blend=alpine_weight(g)
	if blend<=0.:return parent
	var xx=clampf((g.x-6.)*128.,0.,alpine_manifest.width-1.0001);var yy=clampf((48.-g.y)*128.,0.,alpine_manifest.height-1.0001);var x=int(xx);var y=int(yy);var u=xx-x;var v=yy-y;var width=int(alpine_manifest.width)
	var a=alpine_heights[y*width+x];var b=alpine_heights[y*width+x+1];var c=alpine_heights[(y+1)*width+x];var d=alpine_heights[(y+1)*width+x+1];var h=a+(b-a)*u+(c-a)*v if u+v<1. else d+(c-d)*(1.-u)+(b-d)*(1.-v)
	return lerpf(parent,maxf(1.,h*1.5),blend)
func height_metres(lon,lat):
	var g=Vector2(lon,lat)
	if buffer_scope("gaul",lon,lat)>.001:return buffer_height(gaul,"gaul",g)
	if scope(lon,lat)>.001:return super.height_metres(lon,lat)
	if buffer_scope("europe_central",lon,lat)>.001:return buffer_height(central,"europe_central",g)
	return balkan_height(lon,lat,alpine_height(g,base_height(lon,lat)))
func buffer_land(data,lon,lat):
	var b=data.manifest.bounds;var image=data.land
	return image.get_pixel(clampi(roundi((lon-b.west)/(b.east-b.west)*(image.get_width()-1)),0,image.get_width()-1),clampi(roundi((b.north-lat)/(b.north-b.south)*(image.get_height()-1)),0,image.get_height()-1)).r>.5
func is_land(lon,lat):
	if buffer_scope("gaul",lon,lat)>.001:return buffer_land(gaul,lon,lat)
	if scope(lon,lat)>.001:return super.is_land(lon,lat)
	if buffer_scope("europe_central",lon,lat)>.001:return buffer_land(central,lon,lat)
	return super.is_land(lon,lat)
