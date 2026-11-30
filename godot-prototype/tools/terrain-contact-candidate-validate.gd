extends SceneTree
const Candidate=preload("res://terrain_contact_candidate.gd")
const Authority=preload("res://terrain_surface_authority.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
class Native extends RefCounted:
	var land="land"
	var available=true
	var during_sample:Callable
	func is_ready():return available
	func can_use_frame(_frame):return true
	func sample_surface(_lon,_lat,_normal=false):
		if during_sample.is_valid():during_sample.call()
		return {"status":"ready","elevation_metres":125.,"land_or_water":land,"normal_local":Vector3.UP}
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var live=Authority.new(Frame.new(12.5,41.9));var before=live.snapshot().duplicate(true)
	var native=Native.new();var epochs={"source":1,"terrain":1}
	var source=func():return epochs.source
	var terrain=func():return epochs.terrain
	var bounds={"west":12.49,"east":12.51,"south":41.89,"north":41.91}
	var context=Candidate.new()
	check(context.configure(live,native,bounds,source,terrain),"Private context binds prepared frame, source and native terrain versions")
	check(live.snapshot()==before and live.providers.is_empty(),"Candidate registration and private coverage leave live authority untouched")
	var fallback={"called":false};var legacy=func():fallback.called=true;return {"height":99.,"land":true}
	var sample=context.sample_placement_surface(12.5,41.9,legacy)
	check(sample.status=="ready" and sample.height==.125 and sample.land and not fallback.called,"Candidate samples native metres as consumer kilometres without calling legacy fallback")
	check(context.footprint(12.5,41.9,Vector2(20,20)).status=="ready","Private native footprint uses the existing bounded coverage guard")
	var building={"position":Vector2.ZERO,"angle":.4,"footprint":Vector2(.02,.01)}
	var policy={"sampleSpacingM":5.,"maxReliefM":10.,"maxGrade":.5}
	var contact=context.building_contact(building,12.5,41.9,policy)
	check(contact.valid and contact.low==.125 and contact.candidateBinding.current,"Existing building contact planner samples privately and binds its native contact result")
	check(context.sample_placement_surface(13.,42.).status=="out_of_coverage","Outside candidate coverage never falls back to live terrain")
	check(context.footprint(12.51,41.9,Vector2(20,20)).status!="ready","Boundary-crossing footprints are rejected")
	native.land="unknown"
	check(not context.sample_placement_land(12.5,41.9) and context.footprint(12.5,41.9,Vector2(20,20)).status!="ready","Unknown land remains explicitly excluded from candidate placement")
	check(not is_finite(context.elevation(12.5,41.9)),"Environment elevation cannot build district geometry on unknown native land")
	check(not context.building_contact(building,12.5,41.9,policy).valid,"Building contacts cannot accept unknown native land")
	native.land="water"
	check(not context.sample_placement_land(12.5,41.9),"Water is excluded from candidate land placement")
	native.land="land";epochs.source+=1
	check(not context.current() and context.sample_placement_surface(12.5,41.9).status=="unavailable","Source mutation invalidates captured candidate queries")
	check(not context.building_contact(building,12.5,41.9,policy).valid,"Stale candidate cannot prepare building contacts")
	context=Candidate.new();check(context.configure(live,native,bounds,source,terrain),"A fresh context can bind the new source generation")
	epochs.terrain+=1
	check(not context.current(),"Terrain mutation invalidates candidate handoff")
	context=Candidate.new();context.configure(live,native,bounds,source,terrain)
	native.during_sample=func():epochs.source+=1
	check(context.sample_placement_surface(12.5,41.9).status=="unavailable","Mid-query source changes reject sampled results")
	native.during_sample=Callable();context=Candidate.new();context.configure(live,native,bounds,source,terrain)
	live.frame.origin_revision+=1
	check(not context.current(),"Prepared frame mutation invalidates candidate context")
	live.frame.origin_revision-=1;context=Candidate.new();context.configure(live,native,bounds,source,terrain)
	native.available=false;check(not context.current(),"Provider loss invalidates candidate context")
	native.available=true;context.close()
	check(not context.current() and context.terrain_publication_revision()==-1,"Closed candidate cannot provide contacts or a stable revision")
	check(live.snapshot()==before and live.providers.is_empty(),"All private queries and failures leave source authority unchanged")
	if DisplayServer.get_name()!="headless":
		context=Candidate.new();context.configure(live,native,bounds,source,terrain)
		var farm=preload("res://grain_farm_environment.gd").new();root.add_child(farm)
		var center=Frame.project_precise(12.5,41.9)
		farm.setup(context,Vector3(center[0],0,center[1]),.2,{"yard":{"centerM":[0,0],"sizeM":[4,4]},"fields":[{"centerM":[8,0],"sizeM":[4,4]}],"threshing":{"centerM":[0,8],"radiusM":1}})
		check(farm.visible and farm.crops.multimesh.instance_count>0,"Existing farm builds isolated native candidate surfaces and crop instances")
		check(abs(farm.crops.multimesh.get_instance_transform(0).origin.y-.12494)<.000001,"Private crop buffer uses candidate terrain height and preserved crop offset")
		check(farm.surfaces[0].node.mesh!=null,"Private farm ground mesh is generated")
		epochs.terrain+=1;farm.update_surface(true)
		check(not farm.visible,"Terrain revision loss hides the private farm instead of using legacy height")
		check(live.snapshot()==before,"Private farm resources leave live authority unchanged")
		farm.free();context.close()
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Private candidate query authority, coverage/land exclusions and source/terrain/frame freshness. Synthetic component only; no actual native campaign contact resources or cutover."}
	FileAccess.open("res://evidence/terrain3d/m0c-contact-candidate.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("CONTACT_CANDIDATE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
