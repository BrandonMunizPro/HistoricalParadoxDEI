extends MeshInstance3D
## Distant reference geography in the active native world/frame, never a second
## map viewport. The actual regional tile mask excludes overlapping ground.
var ground:ShaderMaterial
func _init(base):
	name="NativeDistantGeography";mesh=base.overview.mesh
	ground=base.overview_material.duplicate(false)
	var code=ground.shader.code
	code=code.replace("uniform bool native_active=false;","uniform sampler2D native_owned_tiles:filter_nearest,repeat_disable;uniform vec4 native_tile_grid;uniform float native_tile_span;uniform bool native_active=false;")
	code=code.replace("if(native_active&&max(abs(local_point.x),abs(local_point.z))<native_core)discard;","vec2 cell=floor(local_point.xz/native_tile_span);vec2 q=(cell-native_tile_grid.xy+.5)/native_tile_grid.zw;if(all(greaterThanEqual(q,vec2(0.)))&&all(lessThan(q,vec2(1.)))&&texture(native_owned_tiles,q).r>.5)discard;")
	var shader=Shader.new();shader.code=code;ground.shader=shader;material_override=ground
func bind_region(view):
	var frame=view.frame;position=Vector3(-frame.origin_projected_km[0]*1000.,0,-frame.origin_projected_km[1]*1000.)
	ground.set_shader_parameter("sicily_detail_origin_km",Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1]))
	var regions=view.parent_terrain.data.get_regions_active();var low=Vector2i(100000,100000);var high=-low
	for region in regions:low=low.min(region.location);high=high.max(region.location)
	var size=high-low+Vector2i.ONE;var image=Image.create(size.x,size.y,false,Image.FORMAT_R8)
	for region in regions:image.set_pixelv(region.location-low,Color.WHITE)
	ground.set_shader_parameter("native_owned_tiles",ImageTexture.create_from_image(image));ground.set_shader_parameter("native_tile_grid",Vector4(low.x,low.y,size.x,size.y))
	ground.set_shader_parameter("native_tile_span",view.parent_terrain.region_size*view.parent_terrain.vertex_spacing)
