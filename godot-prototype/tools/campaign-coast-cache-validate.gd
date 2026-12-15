extends SceneTree
class SourceCoast:
	extends RefCounted
	var patch_cache={}
	var cache_order=[]
	var global_meshes=[]
	var metrics={}
	func remember_patch():pass
func _initialize():
	var coast=SourceCoast.new()
	var beach=ArrayMesh.new();var surf=ArrayMesh.new()
	coast.global_meshes=[beach,surf]
	coast.patch_cache["sicily"]={"meshes":coast.global_meshes,"bounds":Vector4.ONE,"texture":"preserved","slot":2}
	coast.cache_order=["sicily"]
	var guard=preload("res://campaign_coast_cache_guard.gd").new()
	assert(guard.configure(coast))
	coast.global_meshes.clear()
	assert(coast.patch_cache.sicily.meshes==[beach,surf],"Clearing working coast must preserve cached meshes")
	assert(coast.patch_cache.sicily.slot==2 and coast.patch_cache.sicily.texture=="preserved","GPU cache bindings must remain unchanged")
	coast.patch_cache["broken"]={"meshes":[]};coast.cache_order.append("broken")
	guard.protect_cache()
	assert(not coast.patch_cache.has("broken") and not "broken" in coast.cache_order,"Incomplete entries must be rebuilt rather than restored")
	assert(coast.patch_cache.sicily.meshes[0]==beach,"Mesh resource identity must survive detachment")
	assert(guard.detached==1 and guard.rejected==1 and coast.metrics.cacheEntries==1)
	guard.free()
	print("CAMPAIGN_COAST_CACHE_VALIDATION checks=6 passed=true")
	quit()
