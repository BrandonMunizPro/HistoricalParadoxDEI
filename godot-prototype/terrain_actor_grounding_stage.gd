extends RefCounted
## Reversible private Roma floor overrides. Source resources never receive writes.
var actors
var context
var rows=[]
var serial=-1
var frame_id=""
var committed=false
var last_error=""
var instance_count=0
func reject(reason):last_error=reason;return false
func prepare(bridge,source_root,source_contacts,floors,candidate):
	if actors!=null:return reject("Grounding stage is single use")
	if not is_instance_valid(source_root) or not candidate.current() or not bridge.sources_current():return reject("Grounding inputs are stale")
	if bridge.root.has_meta("private_grounding_stage"):return reject("Private actors already grounded")
	if source_contacts.is_empty() or source_contacts.size()!=floors.size():return reject("Complete source support records required")
	var lookup={}
	for i in source_contacts.size():
		var key=Vector2(source_contacts[i].center.x,source_contacts[i].center.z)
		if lookup.has(key) or not is_finite(floors[i]):return reject("Duplicate support position or nonfinite floor")
		lookup[key]={"index":i,"height":floors[i]}
	var matched={}
	for record in bridge.records.values():
		var source=record.source.get_ref();var target=record.node
		if not source is MultiMeshInstance3D or not (source==source_root or source_root.is_ancestor_of(source)):continue
		var original=source.multimesh
		if original==null or original.visible_instance_count==0:continue
		var edits=[];var mm=target.multimesh
		if mm==original:return reject("Grounding requires independent private buffers")
		for i in original.instance_count:
			var point=(source.global_transform*original.get_instance_transform(i)).origin
			var key=Vector2(point.x,point.z)
			if not lookup.has(key):continue
			var support=lookup[key]
			if matched.has(support.index):return reject("Support matched more than once")
			matched[support.index]=true
			var transform=mm.get_instance_transform(i)
			var current=target.global_transform*transform.origin
			# Keep the established compatibility coordinates, horizontal position,
			# authored basis, and color/custom channels. Only shift global height.
			transform.origin+=target.global_basis.inverse()*Vector3(0,support.height-current.y,0)
			if not transform.is_finite():return reject("Grounding transform overflow")
			edits.append({"index":i,"transform":transform,"height":support.height})
		if edits.is_empty():continue
		if edits.size()!=original.instance_count:return reject("Partial building bank is unsupported")
		if target.custom_aabb!=AABB() or mm.custom_aabb!=AABB():return reject("Explicit culling bounds require separate grounding adaptation")
		rows.append({"node":weakref(target),"mm":mm,"before":mm.buffer.duplicate(),"pose":target.global_transform,"edits":edits})
	if matched.size()!=source_contacts.size():rows.clear();return reject("Not all authored supports matched private instances")
	actors=bridge;context=candidate;serial=actors.update_serial;frame_id=actors.frame.frame_id();instance_count=matched.size()
	return inputs_current()
func inputs_current():
	return actors!=null and context.current() and actors.update_serial==serial and actors.frame.frame_id()==frame_id and actors.sources_current()
func buffers_match(field):
	for row in rows:
		var node=row.node.get_ref()
		if node==null or node.multimesh!=row.mm or node.global_transform!=row.pose or row.mm.buffer!=row[field]:return false
	return true
func commit():
	if committed or not inputs_current() or actors.root.has_meta("private_grounding_stage") or not buffers_match("before"):return reject("Grounding changed before commit")
	for row in rows:
		for edit in row.edits:row.mm.set_instance_transform(edit.index,edit.transform)
		row["after"]=row.mm.buffer.duplicate()
	actors.root.set_meta("private_grounding_stage",get_instance_id());committed=true
	return current()
func current():return committed and inputs_current() and actors.root.get_meta("private_grounding_stage",0)==get_instance_id() and buffers_match("after")
func maximum_height_error():
	if not current():return INF
	var error=0.
	for row in rows:
		var node=row.node.get_ref()
		for edit in row.edits:error=maxf(error,abs((node.global_transform*row.mm.get_instance_transform(edit.index).origin).y-edit.height))
	return error
func rollback():
	if not committed:return false
	# A stale query context must still permit restoration. Refuse foreign edits.
	if not buffers_match("after"):return reject("Private actor changed; cannot overwrite foreign edits")
	for row in rows:row.mm.buffer=row.before
	if actors.root.get_meta("private_grounding_stage",0)==get_instance_id():actors.root.remove_meta("private_grounding_stage")
	committed=false
	return buffers_match("before")
