extends RefCounted
## First Italy witness, streamed through the SAME bounded native fine owner.
const PATH="res://data/terrain3d/poc-italy/ostia-shared-v2/manifest.json"
const ID="poc-italy-ostia-candidate-v1"
const DETAIL="res://data/terrain3d/poc-italy/ostia-detail-v1/manifest.json"
var host
var manifest={}
var rect=Rect2()
var enabled=false
var detail={}
var height_texture
var height_values=PackedFloat32Array()
var height_start=Vector2.ZERO
var water_shader:Shader
var water_backup={}
var frontier
var frontier_material
func _init(owner):
	host=owner;manifest=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	assert(manifest.status=="cold_verified_original_poc_shared_frame" and manifest.frameOriginLonLat==host.runtime_manifest.frameOriginLonLat)
	var r=manifest.ownershipRectMetres;rect=Rect2(r[0],r[1],r[2],r[3])
	detail=JSON.parse_string(FileAccess.get_file_as_string(DETAIL));height_texture=load(detail.heightTexture)
	height_values=height_texture.get_image().get_data().to_float32_array();height_start=Vector2(detail.startMetres[0],detail.startMetres[1])
	var original=owner.get("world")
	frontier=preload("res://poc_italy_frontier.gd").new(host.frame,rect,original.regional_land if original!=null else null,owner.get("land_texture"))
	frontier_material=preload("res://poc_italy_frontier_material.gd").new(owner)
func dataset():
	var maps={}
	for name in manifest.nativeHashes:
		var region=load(manifest.nativeDirectory+"/"+name);var color=region.get_color_map()
		if color!=null and color.is_compressed():color=color.duplicate();color.decompress()
		maps[region.location]={"height":region.get_height_map(),"control":region.get_control_map(),"color":color}
	return {"id":"italy-ostia","maps":maps,"size":int(manifest.nativeRegionSize),"spacing":float(manifest.spacingMetres),"rect":rect,"retainInView":true,"viewHeightRange":Vector2(-256.,1024.)}
func register():
	var service=host.world.terrain_surface_authority
	if not service.register_provider(ID,self):return false
	return service.set_candidate(manifest.id,manifest.bounds,ID,FileAccess.get_sha256(PATH),commit)
func commit():enabled=true;return true
func active():return enabled and host.active>=0 and host.datasets[host.active].id=="italy-ostia" and not host.closing
func contains(lon,lat):
	var p=host.frame.geo_to_local(lon,lat);return rect.has_point(Vector2(p.x,p.z))
func owns(lon,lat):return active() and contains(lon,lat) and host.fine.data.has_regionp(host.frame.geo_to_local(lon,lat))
func is_ready():return not manifest.is_empty() and host.native_ready and not host.closing
func can_use_frame(candidate):return candidate==host.frame
func sample_surface(lon,lat,include_normal=false):
	if not owns(lon,lat):return {"status":"out_of_coverage"}
	var p=host.frame.geo_to_local(lon,lat);var h=height_at(p);var normal=null
	if include_normal:normal=Vector3(h-height_at(p+Vector3(8,0,0)),8.,h-height_at(p+Vector3(0,0,8))).normalized()
	return {"status":"ready","elevation_metres":h,"land_or_water":"land" if h>=0. else "water","normal_local":normal}
func height_at(p):
	return frontier.height_at(p,raw_height_at(p))
func raw_height_at(p):
	var q=((Vector2(p.x,p.z)-height_start)/8.).clamp(Vector2.ZERO,Vector2.ONE*2046.999);var x=floori(q.x);var y=floori(q.y);var f=q-Vector2(x,y);var k=y*2048+x
	return lerpf(lerpf(height_values[k],height_values[k+1],f.x),lerpf(height_values[k+2048],height_values[k+2049],f.x),f.y)
static func decorate(code):
	code=code.replace("shader_type spatial;","shader_type spatial;\n"+FileAccess.get_file_as_string("res://poc_italy_detail.gdshaderinc"))
	var uv="UV = v_vertex.xz * _vertex_density;";var height="v_vertex.y = h;";var colour="ALBEDO=sicily_campaign_ground(ALBEDO,v_vertex,w_normal);"
	assert(code.count(uv)==1 and code.count(height)==1 and code.count(colour)==1,"Native high-resolution detail hooks changed")
	code=code.replace(uv,"if(poc_italy_detail_active)v_vertex.xz+=poc_italy_grid_shift;"+uv)
	code=code.replace(height,"v_vertex.y=poc_italy_detail_active?poc_italy_height(v_vertex.xz):h;")
	return preload("res://poc_italy_frontier_material.gd").decorate(code.replace(colour,"if(poc_italy_detail_active){w_normal=poc_italy_normal(v_vertex.xz);NORMAL=mat3(VIEW_MATRIX)*w_normal;}"+colour))
func bind_detail():
	var material=host.fine.material
	material.set_shader_param("poc_italy_detail_active",active());material.set_shader_param("poc_italy_height_map",height_texture)
	material.set_shader_param("poc_italy_height_rect",Vector4(height_start.x,height_start.y,16384.,16384.))
	material.set_shader_param("poc_italy_grid_shift",Vector2(fposmod(height_start.x+4.,8.)-4.,fposmod(height_start.y+4.,8.)-4.))
	var water=host.fine.ocean_material
	water.set_shader_parameter("poc_italy_detail_active",active());water.set_shader_parameter("poc_italy_height_map",height_texture)
	water.set_shader_parameter("poc_italy_height_rect",Vector4(height_start.x,height_start.y,16384.,16384.))
	frontier.bind(material,active());frontier.bind(water,active())
	frontier_material.bind(active())
	host.fine.cull_margin=128. if active() else 0.
func shader_rect():return Vector4(rect.position.x,rect.position.y,rect.size.x,rect.size.y) if active() else Vector4.ZERO
func sync_water_mode():
	# Keep the plugin ocean clipmap, but shade Italy with the original campaign
	# water on both sides of its temporary migration boundary. Sicily retains its
	# native near-water material. Preserve native parameters across every return.
	var material=host.fine.ocean_material;var entry=host.water_lod.entries[material.get_instance_id()]
	if active() and water_backup.is_empty():
		var values={}
		for uniform in entry.detail.get_shader_uniform_list():values[uniform.name]=entry.saved.get(uniform.name,material.get_shader_parameter(uniform.name)) if entry.far else material.get_shader_parameter(uniform.name)
		water_backup={"detail":entry.detail,"flat":entry.flat,"saved":entry.saved.duplicate(),"values":values}
		if water_shader==null:
			var code=host.far_water_shader.code.replace("shader_type spatial;","shader_type spatial;\n"+FileAccess.get_file_as_string("res://poc_italy_detail.gdshaderinc"))
			assert(code.count("void fragment(){")==1,"Campaign-water fragment hook changed")
			code=code.replace("void fragment(){","void fragment(){if(poc_italy_detail_active&&poc_italy_height(v_vertex.xz)>=sea_level)discard;")
			water_shader=Shader.new();water_shader.code=code
		entry.detail=water_shader;entry.flat=water_shader;entry.saved={};material.shader=water_shader
		host.far_water_stamps.clear();bind_detail()
	elif not active() and not water_backup.is_empty():
		var tracking={}
		for uniform in water_shader.get_shader_uniform_list():
			if uniform.name.begins_with("_"):tracking[uniform.name]=material.get_shader_parameter(uniform.name)
		entry.detail=water_backup.detail;entry.flat=water_backup.flat;entry.saved=water_backup.saved
		material.shader=entry.flat if entry.far else entry.detail
		for name in water_backup.values:
			if water_backup.values[name]!=null:material.set_shader_parameter(name,water_backup.values[name])
		for name in tracking:
			if tracking[name]!=null:material.set_shader_parameter(name,tracking[name]);entry.saved[name]=tracking[name]
		water_backup.clear();host.far_water_stamps.clear();bind_detail()
func bind_shore():
	var material=host.fine.ocean_material
	if active():
		var start=manifest.startMetres;var size=manifest.imageSize;var spacing=manifest.spacingMetres
		material.set_shader_parameter("sicily_shore_type",load(manifest.shoreType));material.set_shader_parameter("sicily_shore_rect",Vector4(start[0],start[1],size[0]*spacing,size[1]*spacing))
	else:
		material.set_shader_parameter("sicily_shore_type",load(host.BASE+"water-shore-type.res"));material.set_shader_parameter("sicily_shore_rect",Vector4(-307200,-102400,409600,307200))
