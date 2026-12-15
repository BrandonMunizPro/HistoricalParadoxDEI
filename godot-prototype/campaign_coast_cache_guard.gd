extends Node
## Preserve coast cache ownership while integrating immutable source scripts.
## The original coast's working array is cleared on local/global transitions;
## its cached array must retain independent ownership of the mesh references.
var coast_ref:WeakRef
var detached=0
var rejected=0
func configure(coast):
	if coast==null or not coast.has_method("remember_patch"):return false
	coast_ref=weakref(coast);process_priority=-1000
	protect_cache();return true
func _process(_delta):protect_cache()
func protect_cache():
	var coast=coast_ref.get_ref() if coast_ref!=null else null
	if coast==null:return
	for key in coast.patch_cache.keys():
		var entry=coast.patch_cache[key]
		var meshes=entry.get("meshes",[])
		if not meshes is Array or meshes.size()!=2 or not meshes[0] is Mesh or not meshes[1] is Mesh:
			coast.patch_cache.erase(key);coast.cache_order.erase(key);rejected+=1
		elif is_same(meshes,coast.global_meshes):
			entry.meshes=meshes.duplicate();detached+=1
	coast.metrics["cacheEntries"]=coast.patch_cache.size()
