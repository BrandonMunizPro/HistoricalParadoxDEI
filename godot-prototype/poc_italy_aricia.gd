extends RefCounted
## Prepared provider only; V49 does not instantiate/register this class.
const PATH="res://data/terrain3d/poc-italy/aricia-source-v1/manifest.json"
const ID="poc-italy-aricia-candidate-v1"
var host
var source
var enabled=false
func _init(owner):
	host=owner;var world=host.get("world");source=preload("res://poc_italy_parent_source.gd").new(PATH,host.frame,world.regional_land if world!=null else null,host.get("land_texture"))
func register():
	var service=host.world.terrain_surface_authority
	return service.register_provider(ID,self) and service.set_candidate(source.manifest.id,source.manifest.bounds,ID,FileAccess.get_sha256(PATH),commit)
func commit():enabled=true;return true
func active():return enabled and host.active>=0 and host.italy.active() and host.datasets[host.active].get("ariciaSharedAtlas",false) and not host.closing
func contains(lon,lat):
	var p=host.frame.geo_to_local(lon,lat);return source.rect.has_point(Vector2(p.x,p.z))
func owns(lon,lat):return active() and contains(lon,lat) and host.fine.data.has_regionp(host.frame.geo_to_local(lon,lat))
func is_ready():return host.native_ready and not host.closing and not source.manifest.is_empty()
func can_use_frame(candidate):return candidate==host.frame
func height_at(p):return source.height_at(p)
func sample_surface(lon,lat,include_normal=false):
	if not owns(lon,lat):return {"status":"out_of_coverage"}
	var h=source.height_geo(lon,lat);var p=host.frame.geo_to_local(lon,lat);var normal=null
	if include_normal:normal=Vector3(h-height_at(p+Vector3(8,0,0)),8.,h-height_at(p+Vector3(0,0,8))).normalized()
	return {"status":"ready","elevation_metres":h,"land_or_water":"land" if source.land_geo(lon,lat) else "water","normal_local":normal}
func shader_rect():
	var r=source.rect;return Vector4(r.position.x,r.position.y,r.size.x,r.size.y) if active() else Vector4.ZERO
func bind(material):
	for key in {"poc_aricia_active":active(),"poc_aricia_detail_rect":shader_rect()}:
		var value=active() if key=="poc_aricia_active" else shader_rect()
		if material is Terrain3DMaterial:material.set_shader_param(key,value)
		else:material.set_shader_parameter(key,value)
