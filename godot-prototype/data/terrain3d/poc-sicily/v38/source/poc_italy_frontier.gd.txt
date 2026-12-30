extends RefCounted
## Fixed original-source join; it does not change with zoom or camera distance.
const PATH="res://data/terrain3d/poc-italy/ostia-frontier-v1/manifest.json"
var frame
var rect:Rect2
var manifest={}
var texture:Texture2D
var values=PackedFloat32Array()
var land:Image
var land_texture:Texture2D
func _init(shared_frame,ownership,source_land=null,source_texture=null):
	frame=shared_frame;rect=ownership;manifest=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	assert(manifest.status=="cold_verified_original_poc_frontier_source")
	texture=load(manifest.heightTexture);values=texture.get_image().get_data().to_float32_array()
	land=source_land if source_land!=null else Image.load_from_file(manifest.sourceLand)
	land_texture=source_texture if source_texture!=null else ImageTexture.create_from_image(land)
func source_height(lon,lat):
	var b=manifest.sourceTile.bounds;var grid=int(manifest.sourceTile.grid);var w=grid+1
	var x=clampf((lon-b.west)/(b.east-b.west)*grid,0.,float(grid)-.00001);var y=clampf((b.north-lat)/(b.north-b.south)*grid,0.,float(grid)-.00001)
	var ix=int(x);var iy=int(y);var fx=x-ix;var fy=y-iy;var k=iy*w+ix
	var a=values[k];var bb=values[k+1];var c=values[k+w];var d=values[k+w+1]
	return a+(bb-a)*fx+(c-a)*fy if fx+fy<1. else d+(c-d)*(1.-fx)+(bb-d)*(1.-fy)
func source_land(lon,lat):return land.get_pixel(clampi(roundi((lon-6.)*512.),0,land.get_width()-1),clampi(roundi((49.-lat)*512.),0,land.get_height()-1)).r>.5
func edge_distance(p):return minf(minf(p.x-rect.position.x,rect.end.x-p.x),minf(p.z-rect.position.y,rect.end.y-p.z))
func height_at(p,interior_height):
	var edge=edge_distance(p)
	if edge>=manifest.bandMetres:return interior_height
	var geo=frame.local_to_geo(p)
	var target=source_height(geo.lon,geo.lat) if source_land(geo.lon,geo.lat) else minf(interior_height,-.1)
	return lerpf(target,interior_height,smoothstep(0.,manifest.bandMetres,edge))
func bind(material,active):
	var b=manifest.sourceTile.bounds
	var params={"poc_italy_frontier_active":active,"poc_italy_frontier_heights":texture,"poc_italy_frontier_land":land_texture,"poc_italy_frontier_geo":Vector4(b.west,b.south,b.east,b.north),"poc_italy_frontier_rect":Vector4(rect.position.x,rect.position.y,rect.size.x,rect.size.y),"poc_italy_frontier_origin":Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1]),"poc_italy_frontier_band":float(manifest.bandMetres)}
	for key in params:
		if material is Terrain3DMaterial:material.set_shader_param(key,params[key])
		else:material.set_shader_parameter(key,params[key])
