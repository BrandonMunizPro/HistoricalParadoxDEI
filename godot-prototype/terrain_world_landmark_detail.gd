extends RefCounted
const PATH="res://data/terrain3d/landmarks/etna-v1/manifest.json"
var terrain
var actors
var skirt
var rect=Rect2()
var manifest={}
var last_error=""
var coast=preload("res://terrain_world_ostia_coast.gd").new()
func open(view):
	last_error=""
	if view.current_area.id!="sicily" or not view.surface_material.reference_enabled or not FileAccess.file_exists(PATH):return false
	manifest=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if absf(manifest.frameOriginLonLat[0]-view.frame.origin_lon)>1e-10 or absf(manifest.frameOriginLonLat[1]-view.frame.origin_lat)>1e-10:last_error="Landmark geographic frame changed";return false
	for file in manifest.nativeHashes:
		if FileAccess.get_sha256(manifest.nativeDirectory+"/"+file)!=manifest.nativeHashes[file]:last_error="Landmark native terrain changed";return false
	if FileAccess.get_sha256(manifest.sourceManifest)!=manifest.sourceManifestSha256:last_error="Landmark source manifest changed";return false
	var start=manifest.startRenderUnits;var size=manifest.imageSize;var spacing=manifest.spacingRenderUnits
	rect=Rect2(start[0]+spacing,start[1]+spacing,(size[0]-3)*spacing,(size[1]-3)*spacing)
	terrain=Terrain3D.new();terrain.region_size=int(manifest.nativeRegionSize);terrain.vertex_spacing=spacing;terrain.mesh_lods=10;terrain.mesh_size=64;terrain.collision_mode=0;terrain.free_editor_textures=false;terrain.data_directory=manifest.nativeDirectory
	view.surface_material.configure_native(terrain);view.add_child(terrain);terrain.set_camera(view.camera)
	# Match the demo's fine mesh interpolation while keeping photo/height
	# displacement at zero. The shared surface remains the same native DEM.
	terrain.tessellation_level=3
	var shader=Shader.new();shader.code=view.surface_material.patch(view.area_shader());terrain.material.shader_override=shader;terrain.material.shader_override_enabled=true;terrain.material.show_checkered=false
	view.surface_material.bind(terrain.material,shader,view.frame)
	terrain.material.set_shader_param("area_detail_rect",Vector4(rect.position.x,rect.position.y,rect.size.x,rect.size.y));terrain.material.set_shader_param("area_detail_clip",true)
	make_skirt(view)
	return true
func make_skirt(view):
	# A vertical, zero-footprint LOD skirt closes raster cracks where two native
	# clipmaps morph differently. Top elevations and geographic queries do not move.
	var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners=[rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]
	for edge in 4:
		var a=corners[edge];var b=corners[(edge+1)%4];var count=ceili(a.distance_to(b)/.25)
		for i in count:
			var p=a.lerp(b,float(i)/count);var q=a.lerp(b,float(i+1)/count)
			var top_a=Vector3(p.x,0,p.y);top_a.y=terrain.data.get_surface_height(top_a)
			var top_b=Vector3(q.x,0,q.y);top_b.y=terrain.data.get_surface_height(top_b)
			var low_a=top_a-Vector3(0,5.12,0);var low_b=top_b-Vector3(0,5.12,0)
			for point in [top_a,low_a,top_b,top_b,low_a,low_b]:tool.add_vertex(point)
	tool.generate_normals();var mesh=tool.commit()
	var material=load("res://demo/assets/materials/M_rock23_tp.tres").duplicate(true)
	material.uv1_scale=Vector3.ONE*100.;material.cull_mode=BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(0,material);skirt=MeshInstance3D.new();skirt.name="NativeLandmarkEdgeSkirt";skirt.mesh=mesh;view.add_child(skirt)
func contains(point):return is_instance_valid(terrain) and rect.has_point(Vector2(point.x,point.z))
func height(point):return terrain.data.get_surface_height(point)
func update(distance,surface):
	if is_instance_valid(terrain):surface.update_camera(terrain.material,distance)
func close():
	if is_instance_valid(skirt):skirt.free()
	if is_instance_valid(terrain):terrain.free()
	terrain=null;skirt=null;manifest={};rect=Rect2()
