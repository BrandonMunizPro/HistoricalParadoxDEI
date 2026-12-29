extends SceneTree
class RenderSpace extends RefCounted:
	func original_mesh(mesh):return mesh
class Instancer extends RefCounted:
	var mode=0
	var clears=0
	func clear_by_mesh(_slot):clears+=1
func _initialize():call_deferred("run")
func run():
	var container=Node3D.new();root.add_child(container)
	var cell=Node3D.new();container.add_child(cell);cell.set_meta("ready",true);cell.set_meta("reveal",1.)
	var source=MultiMeshInstance3D.new();var mesh=QuadMesh.new();source.multimesh=MultiMesh.new();source.multimesh.mesh=mesh;cell.add_child(source)
	var instancer=Instancer.new();var world={"distance":22.,"water_time":0.,"political_map":{"blend":0.},"vegetation_root":container,"scenery":{"quality":{"sprite_cache":{"0-sprite":mesh}},"local_roots":{"cell":cell},"roots":{}}}
	var owner={"world":world,"coarse":{"instancer":instancer},"publications":0,"render_space":RenderSpace.new()}
	var foliage=preload("res://poc_sicily_vegetation.gd").new(owner);foliage.publication=0
	var id=source.get_instance_id();foliage.entries[id]={"node":weakref(source),"slot":0,"hidden":[],"poses":[],"colors":[]}
	var asset=Terrain3DMeshAsset.new();asset.set_meta("stand",false);foliage.assets[0]=asset
	cell.visible=false;foliage.scan()
	assert(foliage.entries.has(id) and instancer.clears==0)
	foliage.next_scan=9223372036854775807
	world.distance=80.;foliage.tick()
	assert(not asset.enabled and foliage.entries.has(id) and instancer.clears==0)
	world.distance=22.;cell.visible=true;foliage.tick()
	assert(asset.enabled and foliage.entries.has(id) and instancer.clears==0)
	container.remove_child(cell);foliage.scan()
	assert(foliage.entries.is_empty() and instancer.clears==1)
	foliage.assets.clear();foliage.world=null;foliage.plugin=null;foliage=null;cell.free();container.free()
	print("POC_VEGETATION_CACHE PASS hidden resident cache retained, zoom domain hides/restores without rebuild, retired source clears native data")
	quit()
