extends RefCounted
## A source-bound CPU copy of a game-owned upload, not a renderer freshness proof.
const META="terrain_campaign_instance_source_v1"
const MAX_INSTANCES=65536
static var sequence=0
class Upload extends RefCounted:
	var source_ref:WeakRef
	var layout=[]
	var revision=0
	var _data=PackedFloat32Array()
static func describe(source):
	return [source.transform_format,source.instance_count,source.use_colors,source.use_custom_data]
static func record_for(source):
	if not is_instance_valid(source) or not source is MultiMesh or source.get_script()!=null or not source.has_meta(META):return null
	var record=source.get_meta(META)
	if not record is Upload or record.source_ref==null or record.source_ref.get_ref()!=source or record.layout!=describe(source):return null
	return record
static func publish(source:MultiMesh,values:PackedFloat32Array):
	if source==null or source.get_script()!=null or source.transform_format!=MultiMesh.TRANSFORM_3D or source.instance_count>MAX_INSTANCES:return false
	var stride=12+(4 if source.use_colors else 0)+(4 if source.use_custom_data else 0)
	if values.size()!=source.instance_count*stride:return false
	for value in values:
		if not is_finite(value):return false
	var record=Upload.new();sequence+=1
	record.source_ref=weakref(source);record.layout=describe(source);record.revision=sequence;record._data=values.duplicate()
	source.buffer=record._data;source.set_meta(META,record);return true
static func snapshot(source):
	var record=record_for(source)
	if record==null:return {}
	return {"ticket":record,"revision":record.revision,"source":weakref(source),"data":record._data.duplicate()}
static func is_current(snapshot_value):
	var source=snapshot_value.source.get_ref()
	var record=record_for(source)
	return record!=null and record==snapshot_value.ticket and record.revision==snapshot_value.revision
static func release(source):
	if is_instance_valid(source) and source.has_meta(META):source.remove_meta(META)
