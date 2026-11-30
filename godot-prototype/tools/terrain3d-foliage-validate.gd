extends SceneTree
const Adapter=preload("res://terrain3d_foliage_adapter.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Authority=preload("res://terrain_surface_authority.gd")
const Native=preload("res://terrain3d_surface_provider.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func transforms(terrain,mesh_id):
	var result=[]
	for region in terrain.data.get_regions_active():
		for cell in region.instances.get(mesh_id,{}).values():result.append_array(cell[0])
	return result
func positions(terrain,mesh_id):
	var result=[]
	for region in terrain.data.get_regions_active():
		var location=region.get_location();var origin=Vector3(location.x,0,location.y)*terrain.region_size*terrain.vertex_spacing
		for cell in region.instances.get(mesh_id,{}).values():
			for transform in cell[0]:result.append(transform.origin+origin)
	return result
func _initialize():call_deferred("run")
func run():
	var source_hash=FileAccess.get_sha256("res://assets/terrain3d/terrain-assets.tres")
	var view=load("res://terrain3d_roma.tscn").instantiate();root.add_child(view)
	var terrain=view.terrain
	terrain.assets=terrain.assets.duplicate(true)
	for index in 4:
		var mesh=ClassDB.instantiate("Terrain3DMeshAsset");mesh.generated_type=1;mesh.generated_size=Vector2(1,1);mesh.height_offset=0.
		terrain.assets.set_mesh_asset(index,mesh)
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/roma/manifest.json"))
	var frame=Frame.new(manifest.originLonLat[0],manifest.originLonLat[1]);var service=Authority.new(frame)
	var land={"value":true}
	var provider=Native.new(terrain,frame,func(_lon,_lat):return land.value)
	service.register_provider("native",provider)
	var bounds={"west":frame.origin_lon-.01,"east":frame.origin_lon+.01,"south":frame.origin_lat-.01,"north":frame.origin_lat+.01}
	service.stage_region("fixture",bounds,"native",1,manifest.sourceSha256);service.publish_region("fixture",func():return true,true)
	var painted:Array[Transform3D]=[Transform3D(Basis.IDENTITY,Vector3(32,50,32))]
	terrain.instancer.add_transforms(2,painted,PackedColorArray(),false)
	var adapter=Adapter.new(terrain,service,"native")
	check(adapter.register_asset("tree",0) and adapter.register_asset("crop",1),"Dedicated empty native mesh slots can be registered")
	check(not adapter.register_asset("painted",2),"Existing painted/native instances cannot be claimed")
	check(not adapter.register_asset("duplicate",0),"Mesh slot cannot have two asset aliases")
	var other=Adapter.new(terrain,service,"native")
	check(not other.register_asset("tree",0),"Another adapter cannot claim a leased slot")
	var geo=frame.local_to_geo(Vector3(16,0,16))
	var a={"id":"tree-1","asset_id":"tree","lon":geo.lon,"lat":geo.lat,"scale":Vector3(2,3,2),"yaw":.25}
	check(adapter.replace_batch("woodland",[a]),"Approved native land placements upload through real instancer")
	var stored=transforms(terrain,0)
	check(stored.size()==1 and abs(stored[0].origin.y-terrain.data.get_height(Vector3(16,0,16)))<.02,"Native instance height matches the loaded terrain in metres")
	check(stored[0].origin.distance_to(Vector3(16,stored[0].origin.y,16))<.001,"Geographic instance anchor converts to local metres")
	check(abs(stored[0].basis.y.length()-3.)<.001,"Instance scale is applied without implicit kilometre scaling")
	check(adapter.replace_batch("woodland",[a]) and transforms(terrain,0).size()==1,"Replacing the same stable ID does not duplicate a tree")
	var negative=frame.local_to_geo(Vector3(-16,0,-16));var moved=a.duplicate();moved.lon=negative.lon;moved.lat=negative.lat
	check(adapter.replace_batch("woodland",[moved]) and positions(terrain,0)[0].distance_to(Vector3(-16,positions(terrain,0)[0].y,-16))<.001,"Stable tree can move across native region/cell ownership into negative coordinates")
	check(adapter.replace_batch("woodland",[a]) and transforms(terrain,0).size()==1,"Moving back removes the old native regional placement")
	var b=a.duplicate();b.id="crop-1";b.asset_id="crop"
	check(adapter.replace_batch("field",[b]) and transforms(terrain,1).size()==1,"Separate owner batches coexist")
	check(not adapter.replace_batch("duplicate-owner",[a]),"Stable instance IDs are unique across owners")
	var invalid=a.duplicate();invalid.id="invalid";invalid.lon=frame.origin_lon+1.
	check(not adapter.replace_batch("woodland",[invalid]) and transforms(terrain,0).size()==1,"Uncovered replacement preserves existing native batch")
	invalid=a.duplicate();invalid.scale=Vector3(-1,1,1)
	check(not adapter.replace_batch("woodland",[invalid]),"Invalid transforms are rejected before native mutation")
	invalid=a.duplicate();invalid.lon=NAN
	check(not adapter.replace_batch("woodland",[invalid]),"Nonfinite geographic input rejected")
	land.value=false
	check(not adapter.refresh() and transforms(terrain,0).size()==1,"Water roots cannot replace an existing batch")
	land.value=true
	terrain.data.set_height(Vector3(16,0,16),85.);terrain.data.update_maps()
	service.invalidate_region("fixture",2,bounds)
	check(adapter.refresh() and abs(transforms(terrain,0)[0].origin.y-85.)<.02,"Native foliage refresh follows actual edited terrain data")
	check(adapter.snapshot().instances==2 and adapter.snapshot().publicationRevision==service.publication_revision,"Adapter snapshot reports owned instances and terrain revision")
	check(adapter.remove_batch("woodland") and transforms(terrain,0).is_empty() and transforms(terrain,1).size()==1,"Removing one owner preserves other crop placements")
	check(transforms(terrain,2).size()==1,"Unowned painted instances survive all managed rebuilds")
	var temporary=Adapter.new(terrain,service,"native");check(temporary.register_asset("temporary",3),"Independent dedicated asset slots can coexist")
	var temp=a.duplicate();temp.id="temporary-1";temp.asset_id="temporary"
	check(temporary.replace_batch("temporary-owner",[temp]) and temporary.release() and transforms(terrain,3).is_empty(),"Explicit release removes only the adapter's owned native instances")
	check(transforms(terrain,1).size()==1 and transforms(terrain,2).size()==1,"Releasing a separate adapter preserves crop and painted batches")
	view.focus=Vector3(16,85,16);view.distance=40.;view.update_camera()
	for index in 8:await process_frame;RenderingServer.force_draw()
	check(terrain.assets.get_mesh_asset(1).get_instance_count()==1,"Real native renderer uploads the owned crop instance")
	check(adapter.refresh(),"Renderer dirty-flag changes are not mistaken for external foliage edits")
	# An external editor/API modification of a managed slot is a conflict.
	terrain.instancer.add_transforms(1,painted,PackedColorArray(),false)
	check(not adapter.refresh() and transforms(terrain,1).size()==2,"External edits to a managed slot are detected and preserved")
	check(FileAccess.get_sha256("res://assets/terrain3d/terrain-assets.tres")==source_hash,"Validation never rewrites source asset resources")
	view.free()
	check(not adapter.refresh(),"Disposed native terrain fails explicitly")
	await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Native instancer backend with disposable generated cards; verifies data, GPU renderer instance count, ownership and actual edited terrain contact. Not final foliage art, campaign attachment, persistence or frame-budget acceptance."}
	FileAccess.open("res://evidence/terrain3d/m0c-native-foliage.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("NATIVE_FOLIAGE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
