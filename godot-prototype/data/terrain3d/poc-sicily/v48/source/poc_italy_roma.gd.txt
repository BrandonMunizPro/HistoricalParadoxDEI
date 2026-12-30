extends RefCounted
## Original Roma field; activated only with the shared native Tiber atlas.
const PATH="res://data/terrain3d/poc-italy/roma-source-v1/manifest.json"
const ID="poc-italy-roma-candidate-v1"
var host
var source
var enabled=false
func _init(owner):
	host=owner;source=preload("res://poc_italy_local_source.gd").new(PATH,host.frame,host.world.regional_land,host.land_texture)
func register():
	var service=host.world.terrain_surface_authority
	return service.register_provider(ID,self) and service.set_candidate(source.manifest.id,source.manifest.bounds,ID,FileAccess.get_sha256(PATH),commit)
func commit():enabled=true;return true
func active():return enabled and host.italy.active() and host.datasets[host.active].get("romaSharedAtlas",false)
func contains(lon,lat):
	var p=host.frame.geo_to_local(lon,lat);return source.rect.has_point(Vector2(p.x,p.z))
func owns(lon,lat):return active() and contains(lon,lat) and host.fine.data.has_regionp(host.frame.geo_to_local(lon,lat))
func is_ready():return host.native_ready and not host.closing and not source.manifest.is_empty()
func can_use_frame(candidate):return candidate==host.frame
func height_at(p):return source.height_at(p)
func sample_surface(lon,lat,include_normal=false):
	if not owns(lon,lat):return {"status":"out_of_coverage"}
	var p=host.frame.geo_to_local(lon,lat);var h=height_at(p);var normal=null
	if include_normal:normal=Vector3(h-height_at(p+Vector3(8,0,0)),8.,h-height_at(p+Vector3(0,0,8))).normalized()
	return {"status":"ready","elevation_metres":h,"land_or_water":"land" if h>=0. else "water","normal_local":normal}
func shader_rect():
	var r=source.rect;return Vector4(r.position.x,r.position.y,r.size.x,r.size.y) if active() else Vector4.ZERO
func bind(material):
	var b=source.manifest.sourceTile.bounds
	var values={"poc_roma_active":active(),"poc_roma_detail_rect":shader_rect(),"poc_roma_geo":Vector4(b.west,b.south,b.east,b.north),"poc_roma_geo_offset":Vector4(b.west-13.5,b.south-41.5,b.east-13.5,b.north-41.5),"poc_roma_heights":source.texture,"poc_roma_normals":source.normal_texture}
	for key in values:
		if material is Terrain3DMaterial:material.set_shader_param(key,values[key])
		else:material.set_shader_parameter(key,values[key])
