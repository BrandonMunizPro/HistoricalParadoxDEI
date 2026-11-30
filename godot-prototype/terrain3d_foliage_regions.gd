extends RefCounted
## Foliage work-region lifecycle, independent of political/cutover manifests.
## A dedicated adapter must be prepared and empty before management begins.
const State=preload("res://terrain3d_foliage_state.gd")
const Surface=preload("res://terrain_surface_authority.gd")
const MAX_REGIONS=256
var adapter
var codec=State.new()
var catalog={}
var active={}
var staged={}
var closed=false
var last_error=""
var initialized=false
func _init(native_adapter):
	adapter=native_adapter
	initialized=adapter.ready() and adapter.batches.is_empty()
	if initialized:adapter.follow_surface_changes()
	else:last_error="Region manager requires an empty, ready dedicated adapter"
func reject(message):last_error=message;return false
func usable():return initialized and not closed
func expected_batches():
	var result={}
	for id in active:
		for owner in catalog[id].owners:result[owner]=catalog[id].owners[owner]
	return result
func intact():return adapter.batches==expected_batches()
func valid_region(id,bounds,revision,owners):
	if not codec.identifier(id) or not Surface.valid_bounds(bounds) or not (revision is int or revision is float) or not is_finite(revision) or revision!=floor(revision) or revision<1 or not owners is Dictionary:return reject("Invalid foliage region")
	for owner in owners:
		if not codec.identifier(owner) or not owners[owner] is Array:return reject("Invalid region owner")
		for record in owners[owner]:
			if not record is Dictionary or not record.has_all(["lon","lat"]):return reject("Malformed region instance")
			if not codec.finite_number(record.lon) or not codec.finite_number(record.lat) or not Surface.contains(bounds,record.lon,record.lat):return reject("Instance anchor escapes declared work region")
	return true
func all_batches(regions):
	var result={}
	for region in regions.values():
		for owner in region.owners:
			if result.has(owner):return null
			result[owner]=region.owners[owner]
	return result
func stage_region(id,bounds,revision,owners):
	if not usable() or not intact():return reject("Region manager is closed, unprepared or modified externally")
	if not valid_region(id,bounds,revision,owners):return false
	if catalog.has(id) and revision<=catalog[id].revision:return reject("Changed region content requires a newer revision")
	var region_ids=catalog.keys()
	for pending in staged:
		if not pending in region_ids:region_ids.append(pending)
	if not id in region_ids and region_ids.size()>=MAX_REGIONS:return reject("Foliage region budget exceeded")
	var candidate={"bounds":bounds.duplicate(true),"revision":int(revision),"owners":owners.duplicate(true)}
	var combined=catalog.duplicate(true)
	for pending in staged:combined[pending]=staged[pending]
	combined[id]=candidate
	var batches=all_batches(combined)
	if batches==null:return reject("Foliage owner belongs to multiple work regions")
	# Roundtrip the bounded data contract before staging. No GPU changes here.
	if codec.encode(adapter,batches)=="":return reject(codec.last_error)
	staged[id]=candidate;last_error="";return true
func activate_region(id):
	if not usable() or not intact():return reject("Region manager is closed, unprepared or modified externally")
	if not staged.has(id):return reject("No staged region")
	var prepared=staged[id]
	if not valid_region(id,prepared.bounds,prepared.revision,prepared.owners):return false
	if catalog.has(id) and prepared.revision<=catalog[id].revision:return reject("Staged region revision is stale")
	var candidate=catalog.duplicate(true);candidate[id]=staged[id]
	var loaded=active.duplicate();loaded[id]=true
	if not commit_loaded(candidate,loaded):return false
	staged.erase(id);return true
func commit_loaded(candidate,loaded):
	var all_owners=all_batches(candidate)
	if all_owners==null:return reject("Foliage owner belongs to multiple work regions; publish its releasing region first")
	if codec.encode(adapter,all_owners)=="":return reject(codec.last_error)
	var owners={}
	for id in loaded:
		for owner in candidate[id].owners:owners[owner]=candidate[id].owners[owner]
	if not adapter.rebuild(owners):return reject(adapter.last_error)
	catalog=candidate;active=loaded;last_error="";return true
func unload_region(id):
	if not usable() or not intact():return reject("Region manager is closed, unprepared or modified externally")
	if not active.has(id):return reject("Work region is not loaded")
	var loaded=active.duplicate();loaded.erase(id)
	return commit_loaded(catalog.duplicate(true),loaded)
func reload_region(id):
	if not usable() or not intact():return reject("Region manager is closed, unprepared or modified externally")
	if not catalog.has(id) or active.has(id):return reject("No retained unloaded work region")
	var loaded=active.duplicate();loaded[id]=true
	return commit_loaded(catalog.duplicate(true),loaded)
func discard_staged(id):
	if not usable() or not staged.has(id):return reject("No staged region")
	staged.erase(id);return true
func tick():
	if not usable() or not intact():return reject("Region manager is closed, unprepared or modified externally")
	if not adapter.flush_surface_changes():return reject(adapter.last_error)
	last_error="";return true
func encode():
	if not usable() or not intact():reject("Region manager is closed, unprepared or modified externally");return ""
	var owners=all_batches(catalog)
	var encoded=codec.encode(adapter,owners)
	if encoded=="":reject(codec.last_error);return ""
	var regions={}
	for id in catalog:regions[id]={"bounds":catalog[id].bounds,"revision":catalog[id].revision,"owner_ids":catalog[id].owners.keys()}
	var value={"schemaVersion":1,"kind":"terrain3d_foliage_regions","regions":regions,"active_ids":active.keys(),"foliage":JSON.parse_string(encoded)}
	var text=JSON.stringify(value,"  ",true,true)
	if text.to_utf8_buffer().size()>State.MAX_BYTES:reject("Foliage region state exceeds file budget");return ""
	last_error="";return text
func restore(text:String):
	if not usable() or not intact():return reject("Region manager is closed, unprepared or modified externally")
	if text.to_utf8_buffer().size()>State.MAX_BYTES:return reject("Foliage region state exceeds file budget")
	var parser=JSON.new()
	if parser.parse(text)!=OK:return reject("Invalid region state JSON")
	var state=parser.data
	if not state is Dictionary or state.size()!=5 or not state.has_all(["schemaVersion","kind","regions","active_ids","foliage"]):return reject("Invalid region state envelope")
	if state.schemaVersion!=1 or state.kind!="terrain3d_foliage_regions" or not state.regions is Dictionary or state.regions.size()>MAX_REGIONS or not state.active_ids is Array:return reject("Invalid region state version/budget")
	var owners=codec.decode(JSON.stringify(state.foliage,"",true,true),adapter)
	if owners==null:return reject(codec.last_error)
	var candidate={};var claimed={}
	for id in state.regions:
		var saved=state.regions[id]
		if not saved is Dictionary or saved.size()!=3 or not saved.has_all(["bounds","revision","owner_ids"]) or not saved.owner_ids is Array:return reject("Malformed saved region")
		var batches={}
		for owner in saved.owner_ids:
			if claimed.has(owner) or not owners.has(owner):return reject("Missing or multiply claimed saved owner")
			claimed[owner]=true;batches[owner]=owners[owner]
		if not valid_region(id,saved.bounds,saved.revision,batches):return false
		candidate[id]={"bounds":saved.bounds.duplicate(true),"revision":int(saved.revision),"owners":batches}
	if claimed.size()!=owners.size():return reject("Saved owner has no region")
	var loaded={}
	for id in state.active_ids:
		if not candidate.has(id) or loaded.has(id):return reject("Unknown or duplicate loaded work region")
		loaded[id]=true
	if not commit_loaded(candidate,loaded):return false
	staged.clear();return true
func save_file(path):
	var text=encode()
	if text=="":return false
	if not codec.write_text_file(path,text):return reject(codec.last_error)
	return true
func load_file(path):
	var text=codec.read_text_file(path)
	if text=="":return reject(codec.last_error)
	return restore(text)
func close(path=""):
	if not usable() or not intact():return reject("Region manager is closed, unprepared or modified externally")
	if path!="" and not save_file(path):return false
	if not adapter.release():return reject(adapter.last_error)
	closed=true;last_error="";return true
func snapshot():return {"regions":catalog.size(),"loaded":active.keys(),"staged":staged.keys(),"closed":closed,"adapter":adapter.snapshot()}
