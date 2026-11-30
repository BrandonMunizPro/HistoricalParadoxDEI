extends SceneTree
const Authority=preload("res://terrain_surface_authority.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Legacy=preload("res://terrain_legacy_provider.gd")
const Native=preload("res://terrain3d_surface_provider.gd")
const Sampler=preload("res://settlement_visual_renderer.gd")
const Buildings=preload("res://settlement_building_system.gd")
const Scenery=preload("res://regional_scenery.gd")
const Farm=preload("res://grain_farm_environment.gd")
const District=preload("res://roman_district_environment.gd")
class TestWorld extends "res://northern_italy_world.gd":
	func _ready():pass
	func is_land(_lon,_lat,_local=null):return true
class Coast extends RefCounted:
	func local_contains(_point):return true
	func coastal_sample(_lon,_lat):return {"distance":.01}
	func profile_sample_height(_sample):return .007
class EditableSurface extends RefCounted:
	var height=50.
	var ready=true
	var land="land"
	func is_ready():return ready
	func can_use_frame(_frame):return true
	func sample_surface(_lon,_lat,_normal=false):return {"status":"ready","elevation_metres":height,"normal_local":Vector3.UP,"land_or_water":land}
class SlowPacker extends RefCounted:
	static func pack(_batches,_colours,_customs):
		OS.delay_msec(40)
		return []
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var world=TestWorld.new();root.add_child(world);world.set_process(false)
	world.regional_active=false;world.distance=.2
	world.resident={"context":{"descriptor":{"id":"context","kind":"context","grid":1,"width":2,"height":2,"bounds":{"west":-180.,"east":180.,"south":-90.,"north":90.}},"heights":PackedFloat32Array([20.,20.,20.,20.]),"reveal":1.}}
	world.sites=world.read_json("data/sites.json");var site=world.sites[0]
	world.coastal_focus=Coast.new()
	var coordinates=Frame.new(site.lon,site.lat);var service=Authority.new(coordinates)
	world.terrain_surface_authority=service
	service.register_provider("legacy",Legacy.new(Callable(world,"legacy_surface_elevation")),true)
	var sampler=Sampler.new(world);sampler.configure_sampling(site)
	var buildings=Buildings.new(world,sampler);buildings.autosave=false
	world.presentation=preload("res://environment_rules.gd").new(world)
	world.base_material=ShaderMaterial.new();world.base_material.shader=Shader.new();world.base_material.shader.code="shader_type spatial; uniform sampler2D quality_rock;"
	var scenery=Scenery.new(world)
	var point=world.project(site.lon,site.lat);var geo=world.unproject(point)
	check(abs(sampler.sample(Vector2.ZERO).height-.007)<1e-9,"Legacy settlement coastal placement remains unchanged")
	check(abs(scenery.ground_height(geo.x,geo.y)-.007)<1e-9 and scenery.ground_land(geo.x,geo.y),"Legacy vegetation coastal policy remains unchanged")
	var calls=[]
	var policy=func():calls.append(true);return {"height":.019,"land":true}
	check(abs(service.sample_placement(geo.x,geo.y,policy).elevation_metres-19.)<1e-8 and calls.size()==1,"Legacy placement callback runs once with metre conversion")
	var mask_calls=[]
	check(service.sample_placement_land(geo.x,geo.y,func():mask_calls.append(true);return true).land_or_water=="land" and mask_calls.size()==1,"Land-only policy has its own query")
	check(service.sample_placement(geo.x,geo.y,func():return {"height":NAN}).status=="unavailable","Nonfinite placement policy rejected")
	check(service.sample_placement_land(geo.x,geo.y,func():return "land").status=="unavailable","Nonboolean legacy land policy rejected")
	# Real native fixture overrides source tiles and coastal height policy.
	var view=load("res://terrain3d_roma.tscn").instantiate();root.add_child(view)
	var native=Native.new(view.terrain,coordinates,func(_lon,_lat):return true)
	var bounds={"west":site.lon-.01,"east":site.lon+.01,"south":site.lat-.01,"north":site.lat+.01}
	service.register_provider("native",native);service.stage_region("test",bounds,"native",1,"fixture")
	check(service.publish_region("test",func():return true,true),"Saved native fixture can publish to test world")
	var actual=world.elevation(geo.x,geo.y)
	check(abs(sampler.sample(Vector2.ZERO).height-actual)<1e-8,"Settlement cache refreshes to actual native height")
	check(abs(scenery.ground_height(geo.x,geo.y)-actual)<1e-8,"Vegetation uses same published native height")
	service.sample_placement(geo.x,geo.y,policy)
	check(calls.size()==1,"Native surface never invokes a legacy placement override")
	check(service.rollback_region("test",func():return true),"Native test fixture rolls back")
	check(abs(sampler.sample(Vector2.ZERO).height-.007)<1e-9,"Rollback invalidates settlement sample cache")
	# Editable synthetic region exercises geometry and revision handling.
	var editable=EditableSurface.new();service.register_provider("editable",editable)
	service.stage_region("test",bounds,"editable",2,"edit-fixture");service.publish_region("test",func():return true,true)
	var farm=Farm.new();world.add_child(farm)
	farm.setup(world,point,0.,{"yard":{"centerM":[0,0],"sizeM":[4,4]},"fields":[{"centerM":[8,0],"sizeM":[4,4]}],"threshing":{"centerM":[0,8],"radiusM":1}})
	var district=District.new();world.add_child(district);district.setup(world,point,0.,{"surfaces":[{"centerM":[0,0],"sizeM":[4,4]}]})
	var farm_mesh=farm.surfaces[0].node.mesh;var district_mesh=district.surfaces[0].node.mesh
	var part={"domain":"land","worldCenter":point,"footprint":Vector2(.02,.02),"angle":0.}
	check(abs(buildings.rendered_floor(part)-.05)<1e-8,"Building footprint follows published height, bypassing legacy coast profile")
	var crossing=part.duplicate();crossing.worldCenter=world.project(bounds.east-.00001,site.lat)
	check(is_nan(buildings.rendered_floor(crossing)),"Native foundation crossing into legacy coverage is rejected as a whole")
	buildings.plans["old"]={"fixture":true};buildings.dirty=false
	sampler.entries["fixture"]={"revision":0,"plan":{"old":true},"pendingLayers":[]}
	var coarse=Node3D.new();world.add_child(coarse);var local=Node3D.new();world.add_child(local)
	scenery.roots["coarse"]=coarse;scenery.local_roots["local"]=local;scenery.startup_pins["local"]=true
	editable.height=65.;service.invalidate_region("test",3,bounds)
	check(abs(sampler.sample(Vector2.ZERO).height-.065)<1e-8,"Edited surface invalidates cached settlement height")
	check(sampler.entries.fixture.plan.is_empty() and sampler.entries.fixture.revision==1 and "fixture" in sampler.queue,"Settlement plans are revised and queued after terrain edit")
	buildings.sync_surface_revision();check(buildings.plans.is_empty() and buildings.dirty,"Building contact plans invalidate without changing model state")
	farm.update_surface();district.update_surface()
	check(farm.surfaces[0].node.mesh!=farm_mesh and district.surfaces[0].node.mesh!=district_mesh,"Farm and district meshes rebuild after native revision")
	check(abs(farm.crops.multimesh.get_instance_transform(0).origin.y-(.065-.00006))<1e-7,"Crop transforms follow edited height")
	check(abs(farm.fence_nodes[0].multimesh.get_instance_transform(0).origin.y-.065)<1e-7,"Fence transforms follow edited height")
	check(abs(buildings.rendered_floor(part)-.065)<1e-8,"Building foundation resamples edited surface")
	scenery.sync_surface_revision()
	check(scenery.roots.is_empty() and scenery.local_roots.is_empty() and scenery.startup_pins.is_empty(),"Vegetation invalidates ready, in-flight and pinned cells")
	check(not coarse.visible and coarse.is_queued_for_deletion() and local.is_queued_for_deletion(),"Stale vegetation hides immediately and releases roots")
	check(scenery.read_cache("never-reuse-legacy")==null,"Published surfaces cannot reuse legacy disk placements")
	var writes=scenery.cache_writes;scenery.write_cache("native-no-disk",{})
	check(scenery.cache_writes==writes,"Native placements cannot overwrite legacy disk caches")
	editable.land="water"
	service.invalidate_region("test",4,bounds)
	check(not scenery.ground_land(geo.x,geo.y) and not sampler.sample(Vector2(.001,0)).land,"Published water classification wins over legacy land")
	farm.update_surface();check(not farm.visible,"Native agricultural plot excludes water across its fields and fence footprint")
	editable.land="land";service.invalidate_region("test",5,bounds);farm.update_surface()
	editable.ready=false
	check(is_nan(scenery.ground_height(geo.x,geo.y)) and not scenery.ground_land(geo.x,geo.y),"Unavailable native provider does not fall back to legacy vegetation")
	check(sampler.sample(Vector2(.002,0)).status=="unavailable","Unavailable native settlement contact remains explicit")
	check(sampler.sample(Vector2.ZERO).status=="unavailable","Cached contact is rejected when provider disappears without a revision change")
	check(is_nan(buildings.rendered_floor(part)),"Unavailable building footprint never produces an infinite/zero substitute")
	farm.update_surface();district.update_surface()
	check(not farm.visible and not district.visible,"Unavailable terrain hides farm/district geometry without writing invalid transforms")
	editable.ready=true
	check(abs(sampler.sample(Vector2.ZERO).height-.065)<1e-8,"Provider recovery can be queried after an unavailable result")
	farm.update_surface();district.update_surface()
	check(farm.visible and district.visible,"Farm and district recover without requiring another terrain revision")
	var in_flight=Node3D.new();world.add_child(in_flight);scenery.local_roots["flight"]=in_flight
	scenery.buffer_packer=SlowPacker;scenery.busy=true
	var cancelled=scenery.work_profile.cancelled
	scenery.upload_batches("flight",in_flight,{},true,false,[],[],[],0,0)
	service.invalidate_region("test",6,bounds);scenery.sync_surface_revision()
	var began=Time.get_ticks_msec()
	while scenery.busy and Time.get_ticks_msec()-began<2000:await process_frame
	check(not scenery.busy and scenery.work_profile.cancelled==cancelled+1,"Terrain edits cancel an actual asynchronous foliage upload before stale attachment")
	check(scenery.local_roots.is_empty(),"Cancelled async upload cannot restore its old cell")
	view.free();world.free();await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"M0C.2 placement adapters and revision invalidation; real native height fixture plus synthetic edit geometry. No campaign cutover, native foliage import, seam proof or atomic renderer switch."}
	FileAccess.open("res://evidence/terrain3d/m0c-placement.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("TERRAIN_PLACEMENT_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)

