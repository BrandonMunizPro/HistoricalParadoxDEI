extends RefCounted
## Dedicated native mesh slots, stable game IDs and explicit ownership batches.
## Does not save terrain files or switch campaign backends.
var terrain_ref:WeakRef
var authority
var provider_id:String
var assets={}
var batches={}
var fingerprints={}
var last_error=""
var revision=-1
var pending_refresh=false
var refreshing=false
const MAX_INSTANCES=65536
func _init(terrain,surface_authority,native_provider_id):
	terrain_ref=weakref(terrain);authority=surface_authority;provider_id=native_provider_id
func follow_surface_changes(enabled=true):
	var callback=Callable(self,"surface_changed")
	if enabled and not authority.surface_changed.is_connected(callback):authority.surface_changed.connect(callback)
	elif not enabled and authority.surface_changed.is_connected(callback):authority.surface_changed.disconnect(callback)
func surface_changed(_change):
	pending_refresh=true
	# Deferral avoids rewriting native instances while the authority is still
	# notifying consumers. Multiple same-frame edits collapse into one refresh.
	Callable(self,"flush_surface_changes").call_deferred()
func flush_surface_changes():
	if not pending_refresh or refreshing:return true
	refreshing=true;pending_refresh=false
	var result=refresh();refreshing=false
	if not result:pending_refresh=true
	return result
func reject(reason):last_error=reason;return false
func ready():
	var terrain=terrain_ref.get_ref();var provider=authority.providers.get(provider_id)
	return terrain!=null and terrain.assets!=null and terrain.instancer.mode==1 and provider!=null and provider.has_method("migration_binding") and provider.migration_binding().get("backend")=="terrain3d" and provider.get("terrain_ref")!=null and provider.terrain_ref.get_ref()==terrain and provider.is_ready() and provider.can_use_frame(authority.frame)
func slot_count(mesh_id):
	var count=0;var terrain=terrain_ref.get_ref()
	for region in terrain.data.get_regions_active():
		for cell in region.instances.get(mesh_id,{}).values():count+=cell[0].size()
	return count
func fingerprint(mesh_id):
	var hash=HashingContext.new();hash.start(HashingContext.HASH_SHA256)
	for region in terrain_ref.get_ref().data.get_regions_active():
		var cells=region.instances.get(mesh_id,{});var keys=cells.keys()
		keys.sort_custom(func(a,b):return a.x<b.x or (a.x==b.x and a.y<b.y))
		for key in keys:
			# Terrain3D toggles triple[2] after renderer upload. Only transforms
			# and colors are ownership content; its dirty flag is not an edit.
			hash.update(var_to_bytes([region.get_location(),key,cells[key][0],cells[key][1]]))
	return hash.finish().hex_encode()
func register_asset(asset_id:String,mesh_id:int):
	if not ready():return reject("Native terrain/provider/frame not ready")
	if asset_id=="" or assets.has(asset_id) or mesh_id in assets.values():return reject("Asset IDs and mesh slots must be unique")
	var terrain=terrain_ref.get_ref()
	if mesh_id<0 or mesh_id>=terrain.assets.get_mesh_count() or terrain.assets.get_mesh_asset(mesh_id)==null:return reject("Mesh slot is not prepared")
	if not terrain.assets.get_mesh_asset(mesh_id).enabled:return reject("Mesh slot is disabled")
	if terrain.assets.get_mesh_asset(mesh_id).height_offset!=0.:return reject("Bake root offset or declare it per instance; implicit mesh offsets are not supported")
	var leases=terrain.get_meta("campaign_foliage_leases",{})
	if leases.has(mesh_id) and leases[mesh_id].get_ref()!=null:return reject("Mesh slot is owned by another adapter")
	if slot_count(mesh_id)!=0:return reject("Mesh slot contains unowned instances")
	leases[mesh_id]=weakref(self);terrain.set_meta("campaign_foliage_leases",leases)
	assets[asset_id]=mesh_id;fingerprints[mesh_id]=fingerprint(mesh_id);last_error="";return true
func replace_batch(owner_id:String,records:Array):
	if owner_id=="":return reject("Batch owner ID is required")
	var candidate=batches.duplicate(true);candidate[owner_id]=records.duplicate(true)
	return rebuild(candidate)
func remove_batch(owner_id:String):
	if not batches.has(owner_id):return reject("Unknown batch owner")
	var candidate=batches.duplicate(true);candidate.erase(owner_id);return rebuild(candidate)
func refresh():return rebuild(batches.duplicate(true))
func rebuild(candidate):
	if not ready():return reject("Native terrain/provider/frame not ready")
	var terrain=terrain_ref.get_ref();var epoch=authority.publication_revision
	for mesh_id in assets.values():
		if terrain.assets.get_mesh_asset(mesh_id)==null or not terrain.assets.get_mesh_asset(mesh_id).enabled or terrain.assets.get_mesh_asset(mesh_id).height_offset!=0.:return reject("Prepared mesh asset changed")
		if fingerprint(mesh_id)!=fingerprints[mesh_id]:return reject("Owned mesh slot was edited externally; refusing to overwrite it")
	var payload={};var seen={};var count=0
	for mesh_id in assets.values():
		var transforms:Array[Transform3D]=[]
		payload[mesh_id]={"transforms":transforms,"colors":PackedColorArray()}
	for records in candidate.values():
		if records.size()>MAX_INSTANCES-count:return reject("Instance budget exceeded")
		count+=records.size()
		for record in records:
			if not record is Dictionary or not record.has_all(["id","asset_id","lon","lat"]):return reject("Malformed foliage record")
			if not record.id is String or record.id=="" or seen.has(record.id) or not assets.has(record.asset_id):return reject("Duplicate instance ID or unknown asset")
			seen[record.id]=true
			if not (record.lon is float or record.lon is int) or not (record.lat is float or record.lat is int):return reject("Invalid geographic position")
			var scale=record.get("scale",Vector3.ONE);var yaw=record.get("yaw",0.);var offset=record.get("height_offset_m",0.);var color=record.get("color",Color.WHITE)
			if not scale is Vector3 or not scale.is_finite() or minf(scale.x,minf(scale.y,scale.z))<=0.:return reject("Invalid instance scale")
			if not (yaw is float or yaw is int) or not is_finite(yaw) or not (offset is float or offset is int) or not is_finite(offset):return reject("Invalid instance orientation/offset")
			if not color is Color or not is_finite(color.r) or not is_finite(color.g) or not is_finite(color.b) or not is_finite(color.a):return reject("Invalid instance color")
			var sample=authority.sample_surface(record.lon,record.lat)
			if sample.status!="ready" or sample.provider!=provider_id or sample.land_or_water!="land":return reject("Instance root is outside ready native land coverage")
			var point=authority.frame.geo_to_local(record.lon,record.lat,sample.elevation_metres+offset)
			var entry=payload[assets[record.asset_id]]
			entry.transforms.append(Transform3D(Basis(Vector3.UP,yaw).scaled(scale),point));entry.colors.append(color)
	if authority.publication_revision!=epoch:return reject("Surface changed while preparing foliage")
	# All input validation precedes mutation. The native API queues renderer work;
	# this is not the campaign renderer/state publication transaction.
	for mesh_id in payload:
		terrain.instancer.clear_by_mesh(mesh_id)
		if not payload[mesh_id].transforms.is_empty():terrain.instancer.add_transforms(mesh_id,payload[mesh_id].transforms,payload[mesh_id].colors,false)
	terrain.instancer.update_mmis()
	for mesh_id in payload:fingerprints[mesh_id]=fingerprint(mesh_id)
	batches=candidate;revision=epoch;last_error="";return true
func snapshot():
	var count=0
	for records in batches.values():count+=records.size()
	return {"schemaVersion":1,"provider":provider_id,"publicationRevision":revision,"batches":batches.size(),"instances":count,"assets":assets.duplicate(true)}
func release():
	if not rebuild({}):return false
	follow_surface_changes(false);pending_refresh=false
	var terrain=terrain_ref.get_ref();var leases=terrain.get_meta("campaign_foliage_leases",{})
	for mesh_id in assets.values():leases.erase(mesh_id)
	terrain.set_meta("campaign_foliage_leases",leases);assets.clear();fingerprints.clear();return true
