extends RefCounted
## Versioned geographic owner batches. No Variant/object deserialization.
const MAX_BYTES=32*1024*1024
const MAX_OWNERS=1024
const MAX_INSTANCES=65536
var last_error=""
func reject(message):last_error=message;return false
func finite_number(value):return (value is float or value is int) and is_finite(value)
func valid_hash(value):
	if not value is String or value.length()!=64:return false
	for character in value:
		if not character in "0123456789abcdef":return false
	return true
func identifier(value):return value is String and not value.is_empty() and value.length()<=256
func binding(adapter):
	var provider=adapter.authority.providers.get(adapter.provider_id)
	if provider==null or not provider.has_method("migration_binding"):return {}
	return provider.migration_binding()
func encode(adapter,owner_batches=null):
	last_error=""
	var current=binding(adapter)
	if not adapter.ready() or not valid_hash(current.get("surfaceSha256")):reject("Prepared surface bundle identity is required for persistence");return ""
	var owners={}
	var batches=adapter.batches if owner_batches==null else owner_batches
	if not batches is Dictionary:reject("Invalid foliage owner batches");return ""
	if batches.size()>MAX_OWNERS:reject("Foliage owner budget exceeded");return ""
	var count=0
	for owner in batches:
		if not identifier(owner) or not batches[owner] is Array:reject("Invalid foliage owner records");return ""
		if batches[owner].size()>MAX_INSTANCES-count:reject("Foliage instance budget exceeded");return ""
		count+=batches[owner].size()
		var records=[]
		for source in batches[owner]:
			if not source is Dictionary or not source.has_all(["id","asset_id","lon","lat"]):reject("Malformed foliage record");return ""
			var scale=source.get("scale",Vector3.ONE);var color=source.get("color",Color.WHITE)
			if not scale is Vector3 or not color is Color:reject("Invalid foliage scale/color");return ""
			records.append({"id":source.id,"asset_id":source.asset_id,"lon":source.lon,"lat":source.lat,"yaw":source.get("yaw",0.),"height_offset_m":source.get("height_offset_m",0.),"scale":[scale.x,scale.y,scale.z],"color":[color.r,color.g,color.b,color.a]})
		owners[owner]=records
	var state={"schemaVersion":1,"kind":"terrain3d_foliage_state","provider":adapter.provider_id,"surfaceSha256":current.surfaceSha256,"assets":adapter.assets.duplicate(true),"owners":owners}
	if not validate(state,adapter):return ""
	# Full precision preserves geographic doubles across repeated saves.
	var text=JSON.stringify(state,"  ",true,true)
	if text.to_utf8_buffer().size()>MAX_BYTES:reject("Foliage state exceeds file budget");return ""
	return text
func validate(state,adapter):
	if not state is Dictionary or state.size()!=6 or not state.has_all(["schemaVersion","kind","provider","surfaceSha256","assets","owners"]):return reject("Invalid foliage state envelope")
	if state.schemaVersion!=1 or state.kind!="terrain3d_foliage_state" or state.provider!=adapter.provider_id:return reject("Foliage state version/provider mismatch")
	var current=binding(adapter)
	if not valid_hash(state.surfaceSha256) or state.surfaceSha256!=current.get("surfaceSha256"):return reject("Foliage state surface bundle mismatch")
	if not state.assets is Dictionary or state.assets.size()!=adapter.assets.size():return reject("Prepared foliage asset mapping differs from save")
	for asset_id in state.assets:
		var slot=state.assets[asset_id]
		if not adapter.assets.has(asset_id) or not finite_number(slot) or slot!=adapter.assets[asset_id]:return reject("Prepared foliage asset mapping differs from save")
	if not state.owners is Dictionary or state.owners.size()>MAX_OWNERS:return reject("Foliage owner budget exceeded")
	var total=0;var ids={}
	for owner in state.owners:
		var records=state.owners[owner]
		if not identifier(owner) or not records is Array:return reject("Invalid foliage owner records")
		if records.size()>MAX_INSTANCES-total:return reject("Foliage instance budget exceeded")
		total+=records.size()
		for record in records:
			if not record is Dictionary or record.size()!=8 or not record.has_all(["id","asset_id","lon","lat","scale","color","yaw","height_offset_m"]):return reject("Malformed saved foliage record")
			if not identifier(record.id) or ids.has(record.id) or not identifier(record.asset_id) or not adapter.assets.has(record.asset_id):return reject("Duplicate instance identity or unknown saved asset")
			ids[record.id]=true
			if not finite_number(record.lon) or not finite_number(record.lat) or abs(record.lon)>180. or abs(record.lat)>90.:return reject("Invalid saved geographic position")
			if not finite_number(record.yaw) or not finite_number(record.height_offset_m):return reject("Invalid saved orientation/offset")
			if not record.scale is Array or record.scale.size()!=3 or not record.color is Array or record.color.size()!=4:return reject("Invalid saved scale/color")
			for value in record.scale:
				if not finite_number(value) or value<=0. or value>1e6:return reject("Invalid saved scale component")
			for value in record.color:
				if not finite_number(value) or abs(value)>1e6:return reject("Invalid saved color component")
	return true
func decode(text:String,adapter):
	last_error=""
	if text.to_utf8_buffer().size()>MAX_BYTES:reject("Foliage state exceeds file budget");return null
	var parser=JSON.new()
	if parser.parse(text)!=OK:reject("Invalid foliage state JSON");return null
	var state=parser.data
	if not validate(state,adapter):return null
	var candidate={}
	for owner in state.owners:
		var records=[]
		for saved in state.owners[owner]:
			var record=saved.duplicate(true)
			record.scale=Vector3(saved.scale[0],saved.scale[1],saved.scale[2])
			record.color=Color(saved.color[0],saved.color[1],saved.color[2],saved.color[3]);records.append(record)
		candidate[owner]=records
	return candidate
func restore(text:String,adapter):
	var candidate=decode(text,adapter)
	if candidate==null:return false
	# Restore re-samples current ground heights; stale local transforms are never
	# stored. Failed validation/preparation leaves the prior batches untouched.
	if not adapter.rebuild(candidate):return reject(adapter.last_error)
	return true
func state_path(path:String):
	# User application state or workspace-local development evidence only.
	var full=ProjectSettings.globalize_path(path).replace("\\","/").simplify_path()
	var local_root=ProjectSettings.globalize_path("res://../.runtime/terrain3d").replace("\\","/").simplify_path()
	var user_root=ProjectSettings.globalize_path("user://terrain3d").replace("\\","/").simplify_path()
	if not full.begins_with(local_root+"/") and not full.begins_with(user_root+"/"):return ""
	var root=local_root if full.begins_with(local_root+"/") else user_root
	var directory=DirAccess.open(root)
	if directory!=null:
		var cursor=root
		for component in full.trim_prefix(root+"/").split("/"):
			cursor=cursor.path_join(component)
			if directory.is_link(cursor):return ""
	return full
func save_file(path:String,adapter):
	var text=encode(adapter)
	if text=="":return false
	return write_text_file(path,text)
func write_text_file(path:String,text:String):
	if text.to_utf8_buffer().size()>MAX_BYTES:return reject("Foliage state exceeds file budget")
	var full=state_path(path)
	if full=="":return reject("Foliage save path must be user state or local migration workspace")
	if DirAccess.make_dir_recursive_absolute(full.get_base_dir())!=OK:return reject("Cannot create foliage save directory")
	var temporary=full+".tmp-"+str(Time.get_ticks_usec());var file=FileAccess.open(temporary,FileAccess.WRITE)
	if file==null:return reject("Cannot open staged foliage save")
	file.store_string(text);file.flush();var error=file.get_error();file.close()
	if error!=OK or DirAccess.rename_absolute(temporary,full)!=OK:
		DirAccess.remove_absolute(temporary);return reject("Cannot replace foliage save; prior file retained")
	return true
func read_text_file(path:String):
	var full=state_path(path)
	if full=="":reject("Invalid foliage state path");return ""
	var file=FileAccess.open(full,FileAccess.READ)
	if file==null:reject("Foliage state file missing/unreadable");return ""
	if file.get_length()>MAX_BYTES:file.close();reject("Foliage state exceeds file budget");return ""
	var text=file.get_as_text();file.close();return text
func load_file(path:String,adapter):
	var text=read_text_file(path)
	if text=="":return false
	return restore(text,adapter)
