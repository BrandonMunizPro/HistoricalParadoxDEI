extends RefCounted
## Original local mesh vertex/morph field, with the unchanged original parent
## outside its geographic extent. Resource only until a native owner binds it.
var manifest={}
var frame
var rect:Rect2
var texture:Texture2D
var normal_texture:Texture2D
var values=PackedFloat32Array()
var parent
func _init(path,shared_frame,source_land=null,source_land_texture=null):
	manifest=JSON.parse_string(FileAccess.get_file_as_string(path));assert(manifest.status=="cold_verified_original_poc_local_source" and manifest.coldBytesEqual)
	frame=shared_frame;var r=manifest.ownershipRectMetres;rect=Rect2(r[0],r[1],r[2],r[3]);texture=load(manifest.heightTexture);normal_texture=load(manifest.normalTexture);values=texture.get_image().get_data().to_float32_array()
	parent=preload("res://poc_italy_frontier.gd").new(frame,rect,source_land,source_land_texture)
func inside(lon,lat):
	var b=manifest.sourceTile.bounds;return lon>=b.west and lon<=b.east and lat>=b.south and lat<=b.north
func height_geo(lon,lat):
	if not inside(lon,lat):return parent.source_height(lon,lat)
	var d=manifest.sourceTile;var b=d.bounds;var grid=int(d.grid);var w=grid+1
	var x=clampf((lon-b.west)/(b.east-b.west)*grid,0.,float(grid)-.00001);var y=clampf((b.north-lat)/(b.north-b.south)*grid,0.,float(grid)-.00001);var ix=int(x);var iy=int(y);var fx=x-ix;var fy=y-iy;var k=iy*w+ix
	var a=values[k];var bb=values[k+1];var c=values[k+w];var dd=values[k+w+1]
	return a+(bb-a)*fx+(c-a)*fy if fx+fy<1. else dd+(c-dd)*(1.-fx)+(bb-dd)*(1.-fy)
func height_at(p):
	var g=frame.local_to_geo(p);return height_geo(g.lon,g.lat)
