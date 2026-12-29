extends SceneTree
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var stream=preload("res://world_coast.gd").new()
	stream.metrics["cacheHits"]=0
	stream.beach=MeshInstance3D.new();stream.surf=MeshInstance3D.new()
	stream.add_child(stream.beach);stream.add_child(stream.surf)
	var first=ArrayMesh.new();var second=ArrayMesh.new();var active=[first,second]
	stream.remember_patch("coast",active,Vector4(1,2,3,4),null,{})
	active.clear()
	check(stream.patch_cache.coast.meshes.size()==2,"Releasing the producer's active list retains the cached mesh pair")
	check(stream.restore_patch("coast"),"Original cached coast restores after producer release")
	check(stream.beach.mesh==first and stream.surf.mesh==second,"Restoration retains the exact original source mesh resources")
	stream.global_meshes.clear()
	check(stream.patch_cache.coast.meshes.size()==2,"Releasing a restored active list cannot empty the cached pair")
	check(stream.restore_patch("coast"),"The same original coast restores a second time")
	check(stream.beach.mesh==first and stream.surf.mesh==second,"Repeated restoration preserves source resource identities")
	stream.patch_cache["incomplete"]={"meshes":[]}
	check(not stream.restore_patch("incomplete"),"Incomplete cached pairs become cache misses")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"sourceHashes":{"world_coast.gd":FileAccess.get_sha256("res://world_coast.gd"),"tools/world-coast-cache-validate.gd":FileAccess.get_sha256("res://tools/world-coast-cache-validate.gd")},"scope":"Original shoreline cache release/restore lifecycle and source mesh identities; no replacement geometry or GPU visual claim."}
	var output="res://evidence/terrain3d/world-coast-cache/"+Time.get_datetime_string_from_system().replace(":","-")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	FileAccess.open(output+"/validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	stream.free();print("WORLD_COAST_CACHE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
