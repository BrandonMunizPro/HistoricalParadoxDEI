extends RefCounted
## Keep boundary-straddling fine clipmap triangles finite. Outside vertices use
## the already resident native parent height array; ownership still clips every
## fragment to published fine tiles. No raster edits or additional height copies.
static func decorate(code):
	if "shared_parent_heights" in code:return code
	var helper="""
uniform sampler2DArray shared_parent_heights : filter_nearest, repeat_disable;
uniform int shared_parent_regions[1024];
uniform float shared_parent_spacing=100.;
uniform float shared_parent_size=1024.;
bool shared_support_band(vec2 point,float scale) {
 vec2 low=max(shared_fine_rect.xy,shared_fine_grid.xy*shared_fine_span);
 vec2 high=min(shared_fine_rect.xy+shared_fine_rect.zw,(shared_fine_grid.xy+shared_fine_grid.zw)*shared_fine_span);
 vec2 outside=max(max(low-point,point-high),vec2(0.));
 return max(outside.x,outside.y)<=scale*4.+_vertex_spacing*2.;
}
float shared_parent_vertex(vec2 pixel) {
 ivec2 cell=ivec2(floor(pixel/shared_parent_size))+ivec2(16);
 if(any(lessThan(cell,ivec2(0)))||any(greaterThanEqual(cell,ivec2(32))))return 0.;
 int layer=shared_parent_regions[cell.y*32+cell.x]-1;
 if(layer<0)return 0.;
 return texelFetch(shared_parent_heights,ivec3(ivec2(mod(pixel,shared_parent_size)),layer),0).r;
}
float shared_parent_height(vec2 point) {
 vec2 pixel=point/shared_parent_spacing;vec2 low=floor(pixel);vec2 f=fract(pixel);
 return mix(mix(shared_parent_vertex(low),shared_parent_vertex(low+vec2(1,0)),f.x),
  mix(shared_parent_vertex(low+vec2(0,1)),shared_parent_vertex(low+vec2(1,1)),f.x),f.y);
}
float shared_supported_height(vec2 pixel) {
 ivec3 cell=get_index_coord(pixel);
 if(cell.z>=0)return texelFetch(_height_maps,cell,0).r;
 return shared_parent_height(round(pixel)*_vertex_spacing);
}
"""
	var anchor="float interpolated_height(vec2 pos) {"
	assert(code.count(anchor)==1,"Native fine interpolation entry changed")
	code=code.replace(anchor,helper+"\n"+anchor)
	for i in 4:
		var offset=["xy","yy","yx","xx"][i]
		var source="texelFetch(_height_maps, index["+str(i)+"], 0).r"
		assert(code.count(source)==1,"Native fine interpolated height fetch changed")
		code=code.replace(source,"shared_supported_height(index_id+offsets."+offset+")")
	var height="h = mix(texelFetch(_height_maps, coord_a, 0).r, texelFetch(_height_maps, coord_b, 0).r, vertex_lerp);"
	assert(code.count(height)==1,"Native fine clipmap height fetch changed")
	code=code.replace(height,"h = mix(shared_supported_height(start_pos),shared_supported_height(end_pos),vertex_lerp);")
	var missing="|| (_background_mode == 0u && is_none_bg(UV))"
	assert(code.count(missing)==1,"Native fine boundary cull changed")
	# Retain culling far outside the active patch. Only a clipmap-sized support
	# band needs finite vertices; do not rasterize the full fine background.
	code=code.replace(missing,"|| !shared_support_band(v_vertex.xz,scale)")
	var hole="bool hole =  bool(control >>2u & 0x1u) ;"
	assert(code.count(hole)==1,"Native fine hole control changed")
	return code.replace(hole,"bool hole = v_region.z>=0 && bool(control >>2u & 0x1u);")
static func bind(fine,parent):
	var material=fine.material.get_material_rid()
	# Same public RID binding used by the installed Terrain3D particle adapter.
	RenderingServer.material_set_param(material,"shared_parent_heights",parent.data.get_height_maps_rid())
	RenderingServer.material_set_param(material,"shared_parent_regions",parent.data.get_region_map())
	RenderingServer.material_set_param(material,"shared_parent_spacing",parent.vertex_spacing)
	RenderingServer.material_set_param(material,"shared_parent_size",float(parent.region_size))
