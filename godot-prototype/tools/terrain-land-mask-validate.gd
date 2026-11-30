extends SceneTree
const Mask=preload("res://terrain_candidate_land_mask.gd")
class NativeData extends RefCounted:
	func get_regions_active():return [Vector2i.ZERO]
	func has_regionp(_point):return true
	func get_height(_point):return 10.
	func get_surface_height(_point):return 10.
	func get_normal(_point):return Vector3.UP
class NativeTerrain extends Node3D:
	var data=NativeData.new()
	var vertex_spacing=8.
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var terrain=NativeTerrain.new();root.add_child(terrain)
	var classification={"value":true}
	var provider=preload("res://terrain3d_surface_provider.gd").new(terrain,preload("res://terrain_coordinate_frame.gd").new(),func(_lon,_lat):return classification.value)
	for pair in [[true,"land"],[false,"water"],["land","land"],["water","water"],["unknown","unknown"],[{},"unknown"]]:
		classification.value=pair[0]
		check(provider.sample_surface(13.5,41.5).land_or_water==pair[1],"Native callback preserves classification: "+str(pair[0]))
	terrain.free()
	var source=Image.create(9,9,false,Image.FORMAT_R8);source.fill(Color.BLACK)
	for y in 9:
		for x in 9:source.set_pixel(x,y,Color.WHITE if x>=4 else Color.BLACK)
	var bounds={"west":0.,"east":2.,"south":0.,"north":2.};var work={"west":.5,"east":1.5,"south":.5,"north":1.5}
	var fingerprints={"path":"synthetic-fixture","sha256":"0".repeat(64),"policySha256":"1".repeat(64)}
	var mask=Mask.new()
	check(mask.capture(source,bounds,work,4.,fingerprints),"Known geographic source crop captures")
	check(not mask.capture(source,bounds,work,4.,fingerprints),"Classification snapshots are single use")
	check(mask.classify(.75,1.)=="water" and mask.classify(1.,1.)=="land","Nearest source classification preserves land and water")
	check(mask.classify(.8749,1.)=="water" and mask.classify(.875,1.)=="land","Half-grid boundary preserves campaign roundi policy")
	check(mask.classify(.4,1.)=="unknown" and mask.classify(NAN,1.)=="unknown","Uncaptured and invalid coordinates remain unknown")
	check(mask.matches_source(source),"Unchanged source crop can revalidate before candidate handoff")
	source.fill(Color.BLACK)
	check(mask.classify(1.,1.)=="land","Source image mutation cannot alter private captured classification")
	check(not mask.matches_source(source),"Changed source crop prevents accepting an obsolete snapshot")
	var binding=mask.binding();binding.workBounds.west=-1.
	check(mask.binding().workBounds.west==.5 and mask.binding().cropSha256.length()==64,"Returned provenance is isolated and crop contents are fingerprinted")
	var restored=Mask.new()
	check(restored.restore(mask.image_copy(),mask.binding()) and restored.classify(1.,1.)=="land","Independent snapshot restore retains exact classified pixels and mapping")
	var corrupt=mask.image_copy();corrupt.fill(Color.BLACK)
	check(not Mask.new().restore(corrupt,mask.binding()),"Corrupt stored classification pixels reject before restore")
	var moved=mask.binding();moved.sourcePixelOffset=[0,0]
	check(not Mask.new().restore(mask.image_copy(),moved),"Mismatched geographic crop offset rejects before restore")
	var policy=mask.binding();policy.threshold=.4
	check(not Mask.new().restore(mask.image_copy(),policy),"Unsupported stored threshold cannot silently change land classification")
	check(not Mask.new().capture(source,bounds,work,4.,{}),"Unbound source policy is rejected")
	check(not Mask.new().capture(source,bounds,{"west":-1.,"east":1.,"south":0.,"north":1.},4.,fingerprints),"Unknown source extent cannot be clamped into known land")
	check(not Mask.new().capture(source,bounds,work,5.,fingerprints),"Inconsistent source grid dimensions reject")
	var image=Image.load_from_file("res://data/regional/land.png")
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/regional/manifest.json"))
	var policy_host=preload("res://world.gd").new();policy_host.regional_land=image;policy_host.regional_manifest=manifest
	var roma={"west":12.46,"east":12.52,"south":41.86,"north":41.92}
	var regional=Mask.new();var captured=regional.capture(image,manifest.bounds,roma,512.,{"path":"res://data/regional/land.png","sha256":FileAccess.get_sha256("res://data/regional/land.png"),"policySha256":FileAccess.get_sha256("res://world.gd")})
	check(captured,"Actual regional source dimensions and policy support a bounded Roma crop")
	var comparisons=0
	if captured:
		for x in 25:
			for y in 25:
				var lon=lerpf(roma.west,roma.east,x/24.);var lat=lerpf(roma.south,roma.north,y/24.)
				var expected="land" if policy_host.is_land(lon,lat) else "water"
				if regional.classify(lon,lat)!=expected:failures.append("Actual classification mismatch")
				comparisons+=1
		check(failures.is_empty(),"625 Roma probes match the current campaign land policy")
	var coast_bounds={"west":12.2,"east":12.32,"south":41.7,"north":41.8}
	var coastal=Mask.new();var coastal_ready=coastal.capture(image,manifest.bounds,coast_bounds,512.,regional.binding())
	check(coastal_ready,"Existing Ostia coastal source can be cropped without inventing classification")
	check(coastal.binding().workBounds==coast_bounds and coastal.binding().cropSha256!=regional.binding().cropSha256,"New crop provenance replaces inherited crop metadata")
	var coastal_counts={"land":0,"water":0,"unknown":0};var coastal_matches=true
	if coastal_ready:
		for x in 25:
			for y in 25:
				var lon=lerpf(coast_bounds.west,coast_bounds.east,x/24.);var lat=lerpf(coast_bounds.south,coast_bounds.north,y/24.)
				var expected="land" if policy_host.is_land(lon,lat) else "water"
				var kind=coastal.classify(lon,lat);coastal_counts[kind]+=1;coastal_matches=coastal_matches and kind==expected
		check(coastal_matches and coastal_counts.land>0 and coastal_counts.water>0,"625 Ostia coastal probes preserve actual source land and water cells")
	policy_host.free()
	var store=preload("res://terrain_land_snapshot_store.gd").new()
	var directory=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d/land-snapshots/fixture-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]).simplify_path()
	check(store.write(directory,regional)!=null,"Regional classification snapshot persists under a new private artifact directory")
	check(store.write(directory,regional)==null,"Existing snapshot cannot be overwritten")
	var cold=store.read(directory)
	check(cold!=null and cold.binding()==regional.binding() and cold.classify(12.49,41.89)==regional.classify(12.49,41.89),"Cold-loaded PNG and descriptor retain classification and revalidate current source provenance: "+store.last_error)
	check(store.write("res://data/terrain3d/forbidden-diagnostic",regional)==null,"Private snapshot store cannot write versioned terrain directories")
	var corrupt_directory=directory+"-corrupt";store.write(corrupt_directory,regional)
	var bad=regional.image_copy();bad.fill(Color.BLACK);bad.save_png(corrupt_directory.path_join("classification.png"))
	check(store.read(corrupt_directory)==null,"Corrupt saved PNG is rejected before classification restore")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"actualComparisons":comparisons+(625 if coastal_ready else 0),"coastalCounts":coastal_counts,"coastalBinding":coastal.binding(),"regionalBinding":regional.binding(),"privateSnapshotDirectory":directory,"scope":"Immutable source-bound nearest-neighbour base land-mask crop and cold artifact reload; existing base-world policy preserved. Derived coastal/placement overrides, native water surfaces, coastline accuracy and full pilot acceptance remain separate."}
	FileAccess.open("res://evidence/terrain3d/m0c-land-mask.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("LAND_MASK_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
