extends RefCounted
const MANIFEST="res://data/terrain3d/italy-coast/ostia-v3/manifest.json"
var manifest={}
var actors
var frame
var probe
var last_error=""
var water_time=0.
func prepare(coordinates):
	frame=coordinates
	if not FileAccess.file_exists(MANIFEST):last_error="Missing Ostia coastline derivative";return false
	manifest=JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	if manifest.key!="ostia" or manifest.frameOriginLonLat!=[frame.origin_lon,frame.origin_lat] or manifest.metresPerRenderUnit!=100.:last_error="Ostia coastline identity/frame mismatch";return false
	for path in manifest.sources:
		if FileAccess.get_sha256(path)!=manifest.sources[path]:last_error="Coastline source changed: "+path;return false
	for name in manifest.nativeHashes:
		if FileAccess.get_sha256(manifest.nativeDirectory+"/"+name)!=manifest.nativeHashes[name]:last_error="Ostia shoreline bed changed";return false
	if FileAccess.get_sha256(manifest.actorScene)!=manifest.actorSha256 or FileAccess.get_sha256(manifest.field)!=manifest.fieldSha256:last_error="Ostia coastline scene/field changed";return false
	return true
func open(view):
	actors=load(manifest.actorScene).instantiate();actors.name="TransferredOstiaCoast"
	actors.transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*10.),Vector3(-frame.origin_projected_km[0]*10.,0,-frame.origin_projected_km[1]*10.));view.add_child(actors)
	var b=manifest.fieldBounds;probe=preload("res://terrain_world_coast_probe.gd").new()
	probe.configure(actors.get_child(0).mesh,frame,load(manifest.field).get_image(),Vector4(b[0],b[1],b[2],b[3]))
func bind(material):
	var b=manifest.fieldBounds
	material.set_shader_param("focus_coast_enabled",true);material.set_shader_param("focus_coast_streamed",true);material.set_shader_param("coast_baseline_enabled",false)
	material.set_shader_param("focus_coast_bounds",Vector4(b[0],b[1],b[2],b[3]));material.set_shader_param("focus_coast_distance",load(manifest.field))
func land_at(point,original):
	if probe==null:return original
	var value=probe.field_at(frame.local_to_legacy(point*100.)).r
	return value>=0. if absf(value)<.2 else original
func tick(delta):
	if not is_instance_valid(actors):return
	water_time+=delta
	for i in 2:actors.get_child(i).material_override.set_shader_parameter("water_time",water_time)
func surface(point,native_metres):
	if probe==null or not is_instance_valid(actors) or not actors.visible:return {"ready":false}
	var result=probe.sample(point*100.,frame.local_to_legacy(point*100.))
	if result.ready and result.height<native_metres:result.ready=false
	return result
func close():
	if is_instance_valid(actors):actors.free()
	actors=null;probe=null;manifest={};last_error="";water_time=0.
