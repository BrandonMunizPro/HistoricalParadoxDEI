extends "res://crete_original_sources.gd"
## Original island/frontier precedence, then original Anatolian placement rules.
var central={}
var anatolian={}
var rollout=preload("res://cartography_rollout.gd").new()
func load_original(region):
	var root="res://data/"+region+"/";var result={"manifest":read(root+"manifest.json")}
	result.near=FileAccess.get_file_as_bytes(root+"source-metres.bin").to_float32_array();result.far=FileAccess.get_file_as_bytes(root+"far-heights.bin").to_float32_array();result.land=Image.load_from_file(root+"land.png")
	for name in ["manifest.json","source-metres.bin","far-heights.bin","land.png"]:fingerprint(root+name)
	if region=="europe_central":result.coverage=Image.load_from_file(root+"coverage.png");fingerprint(root+"coverage.png")
	return result
func configure(area):
	super.configure(area);central=load_original("europe_central");anatolian=load_original("anatolia")
	for path in ["res://cartography_rollout.gd","res://data/cartographic-rollout.json","res://anatolia_surface.gd","res://anatolia_scope.gdshaderinc","res://thrace_original_sources.gd"]:fingerprint(path)
func central_scope(lon,lat):
	var b=central.manifest.bounds
	if lon<=b.west or lon>=b.east or lat<=b.south or lat>=b.north:return 0.
	return preload("res://environment_rules.gd").sample_image(central.coverage,Vector2((lon-b.west)/(b.east-b.west),(b.north-lat)/(b.north-b.south))).r
func source_triangle(data,geo:Vector2,near):
	var b=data.manifest.bounds;var rate=128. if near else 32.;var width=int((b.east-b.west)*rate)+1;var rows=int((b.north-b.south)*rate)+1
	var xx=clampf((geo.x-b.west)*rate,0.,width-1.0001);var yy=clampf((b.north-geo.y)*rate,0.,rows-1.0001);var x=int(xx);var y=int(yy);var u=xx-x;var v=yy-y;var values=data.near if near else data.far
	var a=values[y*width+x];var bb=values[y*width+x+1];var c=values[(y+1)*width+x];var d=values[(y+1)*width+x+1]
	return (a+(bb-a)*u+(c-a)*v if u+v<1. else d+(c-d)*(1.-u)+(bb-d)*(1.-v))*(1.5 if near else 1000.)
func degree_edge(geo:Vector2):return smoothstep(0.,.08,minf(minf(fposmod(geo.x,1.),1.-fposmod(geo.x,1.)),minf(fposmod(geo.y,1.),1.-fposmod(geo.y,1.))))
func anatolia_height(geo:Vector2):
	return lerpf(source_triangle(anatolian,geo,false),maxf(1.,source_triangle(anatolian,geo,true)),degree_edge(geo)*rollout.anatolia_weight(geo))
func base_height(lon,lat):
	var height=grid(layers[0],lon,lat);var layer=layers[1];var b=layer.bounds
	if contains(b,lon,lat):
		var edge=minf(minf(lon-b.west,b.east-lon),minf(lat-b.south,b.north-lat));height=lerpf(height,grid(layer,lon,lat),smoothstep(0.,.25,edge))
	return maxf(1.,height)
func height_metres(lon,lat):
	if scope(lon,lat)>.001:return super.height_metres(lon,lat)
	var g=Vector2(lon,lat);var weight=central_scope(lon,lat)
	if weight>.001:return lerpf(source_triangle(central,g,false),source_triangle(central,g,true),degree_edge(g)*weight)
	if rollout.anatolia_weight(g)>.001:return anatolia_height(g)
	return base_height(lon,lat)
func regional_land(data,lon,lat):
	var b=data.manifest.bounds;var image=data.land
	return image.get_pixel(clampi(roundi((lon-b.west)/(b.east-b.west)*(image.get_width()-1)),0,image.get_width()-1),clampi(roundi((b.north-lat)/(b.north-b.south)*(image.get_height()-1)),0,image.get_height()-1)).r>.5
func is_land(lon,lat):
	if scope(lon,lat)>.001:return super.is_land(lon,lat)
	if central_scope(lon,lat)>.001:return regional_land(central,lon,lat)
	if rollout.anatolia_weight(Vector2(lon,lat))>.001:return regional_land(anatolian,lon,lat)
	return contains(world_bounds,lon,lat) and global_pixel(land,lon,lat).r>.5
