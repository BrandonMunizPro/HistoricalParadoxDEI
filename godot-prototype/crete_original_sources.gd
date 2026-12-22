extends "res://terrain_world_area_sources.gd"
## Original Mediterranean-island near/far triangles and degree-edge morph.
var island_manifest
var island_land:Image
var island_coverage:Image
var far_heights:PackedFloat32Array
func configure(_area):
	super.configure({"id":"crete","sourceSection":"mediterranean_islands"})
	island_manifest=read("res://data/mediterranean_islands/manifest.json")
	island_land=Image.load_from_file("res://data/mediterranean_islands/land.png")
	island_coverage=Image.load_from_file("res://data/mediterranean_islands/coverage.png")
	far_heights=FileAccess.get_file_as_bytes("res://data/mediterranean_islands/far-heights.bin").to_float32_array()
	for path in ["res://data/mediterranean_islands/land.png","res://data/mediterranean_islands/coverage.png","res://data/mediterranean_islands/far-heights.bin","res://eastern_surface.gd","res://frontier_regions.gd","res://data/frontier-regions.json","res://environment_rules.gd","res://crete_original_sources.gd"]:fingerprint(path)
func scope(lon,lat):
	var b=island_manifest.bounds
	if lon<=b.west or lon>=b.east or lat<=b.south or lat>=b.north:return 0.
	return preload("res://environment_rules.gd").sample_image(island_coverage,Vector2((lon-b.west)/(b.east-b.west),(b.north-lat)/(b.north-b.south))).r
func is_land(lon,lat):
	if scope(lon,lat)<=.001:return super.is_land(lon,lat)
	var b=island_manifest.bounds
	return island_land.get_pixel(clampi(roundi((lon-b.west)/(b.east-b.west)*(island_land.get_width()-1)),0,island_land.get_width()-1),clampi(roundi((b.north-lat)/(b.north-b.south)*(island_land.get_height()-1)),0,island_land.get_height()-1)).r>.5
func triangle(lon,lat,near):
	var b=island_manifest.bounds;var rate=128. if near else 32.;var width=int((b.east-b.west)*rate)+1;var rows=int((b.north-b.south)*rate)+1
	var xx=clampf((lon-b.west)*rate,0.,width-1.00001);var yy=clampf((b.north-lat)*rate,0.,rows-1.00001);var x=int(xx);var y=int(yy);var u=xx-x;var v=yy-y
	var grid=layers.back().values if near else far_heights;var a=grid[y*width+x];var bb=grid[y*width+x+1];var c=grid[(y+1)*width+x];var d=grid[(y+1)*width+x+1]
	return (a+(bb-a)*u+(c-a)*v if u+v<1. else d+(c-d)*(1.-u)+(bb-d)*(1.-v))*(1.5 if near else 1000.)
func height_metres(lon,lat):
	var weight=scope(lon,lat)
	if weight<=.001:return super.height_metres(lon,lat)
	var edge=smoothstep(0.,.08,minf(minf(fposmod(lon,1.),1.-fposmod(lon,1.)),minf(fposmod(lat,1.),1.-fposmod(lat,1.))))
	return lerpf(triangle(lon,lat,false),triangle(lon,lat,true),edge*weight)
