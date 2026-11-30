extends SceneTree
const Adapter=preload("res://terrain3d_foliage_adapter.gd")
const Regions=preload("res://terrain3d_foliage_regions.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Authority=preload("res://terrain_surface_authority.gd")
const Native=preload("res://terrain3d_surface_provider.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func count_instances(terrain,id):
	var count=0
	for region in terrain.data.get_regions_active():
		for cell in region.instances.get(id,{}).values():count+=cell[0].size()
	return count
func _initialize():call_deferred("run")
func run():
	var view=load("res://terrain3d_roma.tscn").instantiate();root.add_child(view);var terrain=view.terrain
	terrain.assets=terrain.assets.duplicate(true)
	for index in 2:
		var asset=ClassDB.instantiate("Terrain3DMeshAsset");asset.generated_type=1;asset.height_offset=0.;terrain.assets.set_mesh_asset(index,asset)
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/roma/manifest.json"))
	var frame=Frame.new(data.originLonLat[0],data.originLonLat[1]);var service=Authority.new(frame)
	var land={"ready":true}
	var provider=Native.new(terrain,frame,func(_lon,_lat):return land.ready,Callable(),{"surfaceSha256":data.sourceSha256,"terrainRevision":1})
	service.register_provider("native",provider)
	var bounds={"west":frame.origin_lon-.01,"east":frame.origin_lon+.01,"south":frame.origin_lat-.01,"north":frame.origin_lat+.01}
	service.stage_region("surface",bounds,"native",1,data.sourceSha256);service.publish_region("surface",func():return true,true)
	var painted:Array[Transform3D]=[Transform3D(Basis.IDENTITY,Vector3(64,50,64))]
	terrain.instancer.add_transforms(1,painted,PackedColorArray(),false)
	var adapter=Adapter.new(terrain,service,"native");adapter.register_asset("tree",0)
	var manager=Regions.new(adapter)
	check(manager.initialized,"Prepared empty adapter can enter region management")
	var ga=frame.local_to_geo(Vector3(16,0,16));var gb=frame.local_to_geo(Vector3(128,0,128))
	var a={"id":"tree-a","asset_id":"tree","lon":ga.lon,"lat":ga.lat}
	var b={"id":"tree-b","asset_id":"tree","lon":gb.lon,"lat":gb.lat}
	check(manager.stage_region("a",bounds,1,{"owner-a":[a]}),"Region A stages a valid geographic batch")
	check(count_instances(terrain,0)==0 and adapter.batches.is_empty(),"Staging never mutates native drawing")
	check(manager.activate_region("a") and count_instances(terrain,0)==1,"Activation uploads prepared work region")
	check(manager.stage_region("b",bounds,1,{"owner-b":[b]}) and manager.activate_region("b"),"Second work region can coexist in the same native provider")
	check(count_instances(terrain,0)==2 and count_instances(terrain,1)==1,"Loaded batches preserve unowned painted foliage")
	var rejected_manager=Regions.new(adapter)
	check(not rejected_manager.initialized and not rejected_manager.stage_region("other",bounds,1,{}),"A populated adapter cannot be silently taken over by another region manager")
	check(not manager.close("res://data/do-not-write-region-state.json") and not manager.closed and count_instances(terrain,0)==2,"Failed save-and-close preserves loaded regions")
	var external=a.duplicate();external.id="external-edit"
	check(adapter.replace_batch("external-owner",[external]),"External logical edit fixture can be detected")
	check(not manager.unload_region("a") and count_instances(terrain,0)==3,"Manager refuses to overwrite externally modified logical batches")
	check(adapter.remove_batch("external-owner"),"Explicit conflict resolution restores managed ownership")
	var far=b.duplicate();far.id="unloaded-root";far.lon+=1.
	var broad=bounds.duplicate();broad.east+=2.
	check(manager.stage_region("not-ready",broad,1,{"not-ready-owner":[far]}),"A future work region can stage before its native coverage loads")
	check(not manager.activate_region("not-ready") and count_instances(terrain,0)==2,"Unavailable native coverage blocks activation without disturbing loaded regions")
	check(manager.discard_staged("not-ready"),"Failed future region can be discarded safely")
	check(manager.unload_region("a") and count_instances(terrain,0)==1 and manager.catalog.has("a"),"Unloading removes draw data and retains geographic region data")
	check(manager.reload_region("a") and count_instances(terrain,0)==2,"Retained region reloads without duplicate IDs")
	check(not manager.stage_region("a",bounds,1,{"owner-a":[a]}),"Committed region revisions cannot be replayed as changed content")
	var escaped=a.duplicate();escaped.lon+=1.
	check(not manager.stage_region("escaped",bounds,1,{"escape":[escaped]}),"Declared work-region bounds contain every root")
	check(not manager.stage_region("malformed",bounds,1,{"malformed":[{"lon":ga.lon,"lat":ga.lat}]}),"Malformed staged record fails without changing native batches")
	check(not manager.stage_region("collision",bounds,1,{"owner-a":[b]}),"Owners cannot be silently shared by work regions")
	var before=manager.encode()
	check(manager.stage_region("a",bounds,2,{"owner-a":[a]}),"Newer version stages independently of active version")
	land.ready=false
	check(not manager.activate_region("a") and count_instances(terrain,0)==2 and manager.encode()==before,"Failed activation preserves committed metadata and native data")
	land.ready=true;check(manager.activate_region("a"),"Staged replacement can retry when native land readiness returns")
	# Prove staged dependency ordering cannot overwrite an existing owner's data.
	check(manager.stage_region("a",bounds,3,{}),"Releasing region can stage removal of its owner")
	var moved=a.duplicate();moved.id="tree-a-moved"
	check(manager.stage_region("c",bounds,1,{"owner-a":[moved]}),"Future owner transfer can be staged after explicit release")
	check(not manager.activate_region("c") and count_instances(terrain,0)==2,"Activating transfer before releasing region is rejected")
	check(manager.activate_region("a") and manager.activate_region("c"),"Transfer succeeds after the releasing version commits")
	check(count_instances(terrain,0)==2 and manager.catalog.c.owners["owner-a"][0].id=="tree-a-moved","Owner transfer keeps exactly the intended stable instance")
	check(manager.unload_region("b"),"Region B unloads before save")
	var path="res://../.runtime/terrain3d/foliage-region-tests/state.json"
	check(manager.save_file(path),"Region catalog and active selection save to disk")
	var saved=manager.encode();var saved_root=JSON.parse_string(saved)
	check(saved_root.regions.has("b") and not "b" in saved_root.active_ids,"Unloaded region remains in saved catalog without being marked active")
	check(manager.close(),"Manager releases dedicated draw slots on close")
	check(count_instances(terrain,0)==0 and count_instances(terrain,1)==1,"Shutdown preserves unowned painted instances")
	var next_adapter=Adapter.new(terrain,service,"native");next_adapter.register_asset("tree",0)
	var restored=Regions.new(next_adapter)
	check(restored.load_file(path),"Fresh manager restores loaded/unloaded selection from disk")
	check(count_instances(terrain,0)==1 and restored.catalog.has("b") and not restored.active.has("b"),"Cold restore draws only selected regions")
	check(restored.encode()==saved,"Region catalog, revisions and owner IDs roundtrip exactly")
	check(restored.reload_region("b") and count_instances(terrain,0)==2,"Previously unloaded region can stream in after restart")
	var current=restored.encode()
	var invalid=saved_root.duplicate(true);invalid.active_ids.append("unknown")
	check(not restored.restore(JSON.stringify(invalid)) and restored.encode()==current,"Unknown saved active region preserves current loaded state")
	invalid=saved_root.duplicate(true);invalid.regions.b.owner_ids.append("owner-a")
	check(not restored.restore(JSON.stringify(invalid)),"Saved multiply claimed owner rejected")
	invalid=saved_root.duplicate(true);invalid.regions.b.revision=0
	check(not restored.restore(JSON.stringify(invalid)),"Invalid saved region revision rejected")
	invalid=saved_root.duplicate(true);invalid.regions.erase("b")
	check(not restored.restore(JSON.stringify(invalid)),"Unassigned saved owners cannot disappear from catalog")
	check(not restored.restore("{ invalid"),"Malformed region JSON fails without native mutation")
	check(restored.stage_region("unused",bounds,1,{}) and restored.discard_staged("unused"),"Unused stage can be discarded without touching active regions")
	check(restored.close(path),"Save-and-close persists state before releasing native data")
	check(not restored.reload_region("b"),"Closed manager cannot reactivate released slots")
	check(count_instances(terrain,1)==1,"Painted foliage survives load, unload, restore and close")
	view.free();await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Native foliage work-region lifecycle, retained catalogs, staged owner transfers and restart simulation on disposable fixtures; not terrain-data streaming, campaign save/UI integration or a live region cutover"}
	FileAccess.open("res://evidence/terrain3d/m0c-foliage-regions.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("FOLIAGE_REGIONS_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
