extends SceneTree
const Adapter=preload("res://terrain3d_foliage_adapter.gd")
const State=preload("res://terrain3d_foliage_state.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Authority=preload("res://terrain_surface_authority.gd")
const Native=preload("res://terrain3d_surface_provider.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func native_height(terrain):
	for region in terrain.data.get_regions_active():
		for cell in region.instances.get(0,{}).values():
			if not cell[0].is_empty():return cell[0][0].origin.y
	return NAN
func _initialize():call_deferred("run")
func run():
	var view=load("res://terrain3d_roma.tscn").instantiate();root.add_child(view);var terrain=view.terrain
	terrain.assets=terrain.assets.duplicate(true)
	var mesh=ClassDB.instantiate("Terrain3DMeshAsset");mesh.generated_type=1;mesh.height_offset=0.;terrain.assets.set_mesh_asset(0,mesh)
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/roma/manifest.json"))
	var frame=Frame.new(manifest.originLonLat[0],manifest.originLonLat[1]);var service=Authority.new(frame)
	var probes={"count":0}
	var provider=Native.new(terrain,frame,func(_lon,_lat):probes.count+=1;return true,Callable(),{"surfaceSha256":manifest.sourceSha256,"terrainRevision":1})
	service.register_provider("native-fixture",provider)
	var bounds={"west":frame.origin_lon-.01,"east":frame.origin_lon+.01,"south":frame.origin_lat-.01,"north":frame.origin_lat+.01}
	service.stage_region("fixture",bounds,"native-fixture",1,"fixture");service.publish_region("fixture",func():return true,true)
	var adapter=Adapter.new(terrain,service,"native-fixture");check(adapter.register_asset("tree",0),"Prepared asset can be registered before restore")
	var geo=frame.local_to_geo(Vector3(16,0,16))
	var original={"id":"tree-stable","asset_id":"tree","lon":geo.lon,"lat":geo.lat,"scale":Vector3(1.2,2.3,1.4),"color":Color(.7,.8,.9,1.),"yaw":.123456789,"height_offset_m":.125}
	check(adapter.replace_batch("region/woodland",[original]),"Initial owner batch uploads")
	var codec=State.new();var encoded=codec.encode(adapter)
	check(encoded!="" and "Object(" not in encoded and "Vector3(" not in encoded,"State is ordinary JSON without executable Variant objects")
	var saved=JSON.parse_string(encoded)
	check(saved.owners["region/woodland"][0].lon==original.lon and saved.owners["region/woodland"][0].lat==original.lat,"Geographic doubles retain full save precision")
	var path="res://../.runtime/terrain3d/foliage-state-tests/state.json"
	check(codec.save_file(path,adapter),"Geographic owner state saves to a staged local file")
	check(codec.save_file(path,adapter),"Existing state is replaced without deleting the previous file first")
	check(adapter.release(),"Old adapter releases its own native data for restart simulation")
	var restored=Adapter.new(terrain,service,"native-fixture");check(restored.register_asset("tree",0),"Fresh adapter claims empty prepared slots")
	check(codec.load_file(path,restored),"Fresh adapter restores owner state from disk")
	check(codec.encode(restored)==encoded,"Owner IDs, asset IDs, scale, tint, yaw and offsets roundtrip exactly")
	check(abs(native_height(terrain)-(terrain.data.get_height(Vector3(16,0,16))+.125))<.02,"Restore re-samples current terrain contact")
	var mutations=[
		["schemaVersion",2],["provider","other-provider"],["surfaceSha256","0".repeat(64)],["assets",{"tree":1}],["owners",[]]
	]
	for change in mutations:
		var invalid=saved.duplicate(true);invalid[change[0]]=change[1]
		check(not codec.restore(JSON.stringify(invalid),restored) and codec.encode(restored)==encoded,"Invalid state preserves live batch: "+change[0])
	for change in [["lon",181],["lat",-91],["scale",[-1,1,1]],["color",[1,1]],["yaw","bad"],["asset_id","missing"]]:
		var invalid=saved.duplicate(true);invalid.owners["region/woodland"][0][change[0]]=change[1]
		check(not codec.restore(JSON.stringify(invalid),restored),"Invalid saved instance rejected: "+change[0])
	var duplicate=saved.duplicate(true);duplicate.owners["other-owner"]=duplicate.owners["region/woodland"].duplicate(true)
	check(not codec.restore(JSON.stringify(duplicate),restored),"Duplicate stable instance ID across restored owners rejected")
	check(not codec.restore("{ malformed",restored),"Malformed save leaves native state untouched")
	check(not codec.save_file("res://data/terrain3d/roma/do-not-write.json",restored),"Persistence cannot overwrite campaign source assets")
	check(not codec.load_file("res://../.runtime/terrain3d/foliage-state-tests/missing.json",restored),"Missing save reports failure")
	var out=saved.duplicate(true);out.owners["region/woodland"][0].lon+=1.
	check(not codec.restore(JSON.stringify(out),restored) and codec.encode(restored)==encoded,"Unloaded geographic restore preserves prior owner batch")
	# Restored batches subscribe once; edited terrain is sampled after publication.
	restored.follow_surface_changes();restored.follow_surface_changes()
	var before=probes.count
	terrain.data.set_height(Vector3(16,0,16),75.);terrain.data.update_maps();service.invalidate_region("fixture",2,bounds);service.invalidate_region("fixture",3,bounds)
	check(restored.pending_refresh,"Publication marks subscribed foliage dirty before deferred mutation")
	await process_frame;await process_frame
	check(abs(native_height(terrain)-75.125)<.02 and not restored.pending_refresh,"Deferred subscription refresh follows edited native terrain")
	check(probes.count==before+1,"Same-frame edits and repeated subscription setup coalesce into one refresh")
	check(codec.encode(restored)==encoded,"Terrain edits do not rewrite geographic ownership state")
	var retained=FileAccess.get_sha256(codec.state_path(path))
	terrain.instancer.mode=0;service.invalidate_region("fixture",4,bounds)
	await process_frame;await process_frame
	check(restored.pending_refresh,"Unavailable native rendering retains pending work without an endless deferred retry")
	check(not codec.save_file(path,restored) and FileAccess.get_sha256(codec.state_path(path))==retained,"Failed save preparation preserves the previous valid file")
	terrain.instancer.mode=1
	check(restored.flush_surface_changes() and not restored.pending_refresh,"Owner can retry pending refresh when native rendering returns")
	provider.prepared_surface_binding.surfaceSha256="1".repeat(64)
	check(not codec.load_file(path,restored),"Stale bundle identity blocks disk restore")
	check(FileAccess.get_sha256(codec.state_path(path))==retained,"Failed load never modifies the valid save file")
	provider.prepared_surface_binding.surfaceSha256=manifest.sourceSha256
	check(restored.release() and not restored.pending_refresh,"Release disconnects surface following")
	service.invalidate_region("fixture",5,bounds)
	check(not restored.pending_refresh,"Released adapter receives no new surface work")
	view.free();await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Geographic foliage JSON save/load, restart simulation and explicit surface-change subscription on disposable native fixtures; not campaign save/UI integration or persistence of edited native region files"}
	FileAccess.open("res://evidence/terrain3d/m0c-foliage-state.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("FOLIAGE_STATE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
