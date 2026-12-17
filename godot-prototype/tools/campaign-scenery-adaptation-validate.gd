extends SceneTree
class Frame:
	extends RefCounted
	func local_to_geo(p):return {"lon":p.x,"lat":p.z}
class View:
	extends Node3D
	var frame=Frame.new()
class Authority:
	extends RefCounted
	var offset=0.
	func sample_surface(lon,lat):return {"status":"ready" if lon>=0. else "missing","elevation_metres":offset+12.+lon*.01+lat*.02}
class Materials:
	extends RefCounted
	var cache={}
	var last_error=""
	func adapt(material):return material
class Source:
	extends RefCounted
	var roots={}
	var local_roots={}
	var actor_revision=preload("res://terrain_campaign_owner_revision.gd").new()
	var busy=false
	var ticks=0
	func tick():ticks+=1
	func source_revision():return actor_revision.revision()
	func pending_cells():return []
	func visible_pending_cells():return []
	func is_ready():return true
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func details(view):
	var node=preload("res://sicily_native_detail_world.gd").new();root.add_child(node)
	node.sicily_view_ref=weakref(view);node.terrain_surface_authority=Authority.new();node.native_materials=Materials.new();node.scenery=Source.new()
	node.scale=Vector3.ONE*1000.;return node
func cell(owner,id,count):
	var group=Node3D.new();owner.add_child(group);owner.scenery.local_roots[id]=group
	var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.use_custom_data=true
	var mesh=BoxMesh.new();mesh.material=StandardMaterial3D.new();mm.mesh=mesh;mm.instance_count=count
	for i in count:
		var pose=Transform3D(Basis(Vector3.UP,i*.03).scaled(Vector3(.01,.02,.03)),Vector3((i-3)*.001,.03,i*.002))
		mm.set_instance_transform(i,pose);mm.set_instance_color(i,Color(.2,.3,.4,1.));mm.set_instance_custom_data(i,Color(.1,.2,.3,.4))
	var node=MultiMeshInstance3D.new();node.multimesh=mm;node.visibility_range_end=40.;node.visibility_range_end_margin=2.;node.extra_cull_margin=.12;group.add_child(node)
	check(preload("res://terrain_instance_source.gd").publish(mm,mm.buffer),"Fixture uses the actual source-bound upload protocol")
	return node
func run():
	if DisplayServer.get_name()=="headless":push_error("This GPU buffer equivalence test requires a real rendering driver; dummy MultiMesh buffers are empty");quit(2);return
	var view=View.new();root.add_child(view)
	var original=details(view);var candidate=details(view)
	var reference=cell(original,"test",513);var node=cell(candidate,"test",513)
	var before=node.multimesh.buffer;var pose=node.transform
	original.adapt_scenery()
	var source=candidate.scenery;var adapter=preload("res://campaign_continuous_scenery.gd").new(source,candidate);candidate.scenery=adapter
	adapter.tick();candidate.adapt_scenery()
	check(adapter.profile.samples<=128 and adapter.jobs.size()==1,"Large batch yields before completion")
	check(not node.visible and node.get_meta("campaign_adapting",false),"Partially grounded batch cannot render")
	check(source.actor_revision.pending==1 and adapter.source_revision()==-1,"Partial mutation keeps owner revision pending")
	check(adapter.visible_pending_cells()==["test"] and not adapter.is_ready(),"Readiness includes native alignment work")
	check(node.multimesh.buffer==before,"Partial work never publishes a partial GPU buffer")
	adapter.source_paused=true;var paused_ticks=source.ticks
	adapter.tick()
	check(source.ticks==paused_ticks and not adapter.jobs.is_empty(),"Parking pauses new source scheduling while unfinished alignment can advance")
	adapter.source_paused=false
	var ticks=1
	while not adapter.jobs.is_empty() and ticks<1000:
		adapter.tick();candidate.adapt_scenery();ticks+=1
	check(ticks>1 and ticks<1000,"Stationary camera completes queued alignment")
	check(node.multimesh.buffer==reference.multimesh.buffer,"Final GPU buffer exactly matches sealed synchronous adapter")
	for i in 513:
		for offset in 20:
			if offset==7:continue
			check(node.multimesh.buffer[i*20+offset]==before[i*20+offset],"Only height changes; transforms/colors/custom attributes retained")
	check(node.transform==pose,"Node pose and geographic XZ unchanged")
	check(node.visibility_range_end==reference.visibility_range_end and node.visibility_range_end_margin==reference.visibility_range_end_margin and node.extra_cull_margin==reference.extra_cull_margin,"Native visibility/cull conversion matches original exactly")
	check(node.visible and not node.get_meta("campaign_adapting",false),"Completed batch becomes visible")
	check(adapter.profile.maxSamplesPerTick<=128 and adapter.profile.samples==513,"Hard sample limit holds across every update")
	check(source.actor_revision.pending==0 and adapter.is_ready(),"Completed work closes revision and readiness")
	check(node.get_parent().get_meta("campaign_adaptation_revision",0)==1,"Completed node wakes native-tree selection without camera movement")
	var grounded=node.multimesh.buffer;var visibility=node.visibility_range_end;var margin=node.extra_cull_margin
	candidate.terrain_surface_authority.offset=100.;adapter.realign_existing();adapter.tick()
	check(node.visible and node.multimesh.buffer==grounded and adapter.has_realignments(),"Realignment retains the previous complete visible GPU batch")
	check(source.actor_revision.pending==1 and not adapter.is_ready(),"Realignment participates in owner readiness")
	# Change authority again before completion: earlier samples must be restarted.
	candidate.terrain_surface_authority.offset=200.;adapter.realign_existing()
	var retries=0
	while not adapter.jobs.is_empty() and retries<1000:adapter.tick();retries+=1
	check(retries<1000 and source.actor_revision.pending==0 and adapter.is_ready(),"Repeated terrain changes finish without duplicate revision jobs")
	for i in 513:
		for offset in 20:
			var index=i*20+offset
			if offset==7 and i>=3:check(absf(node.multimesh.buffer[index]-grounded[index]-.2)<.000001,"All restarted height samples use the latest surface")
			else:check(node.multimesh.buffer[index]==grounded[index],"Realignment retains attributes and missing-surface transforms")
	check(node.visible and node.visibility_range_end==visibility and node.extra_cull_margin==margin,"Realignment never repeats native culling conversion")
	var multiple=cell(candidate,"multiple",257);var group=multiple.get_parent();var twin=multiple.duplicate();twin.multimesh=multiple.multimesh.duplicate(true);group.add_child(twin)
	adapter.tick()
	check(group.get_meta("campaign_adaptation_revision",0)==0,"Partially aligned cell does not repeatedly wake native-tree selection")
	var more=0
	while not adapter.jobs.is_empty() and more<1000:adapter.tick();more+=1
	check(group.get_meta("campaign_adaptation_revision",0)==1,"Multiple species batches wake native-tree selection once per complete cell")
	check(adapter.profile.sourceSnapshots>0 and adapter.profile.rendererReads>0,"Bound source snapshots and conservative renderer fallback both exercised")
	var cancelled=cell(candidate,"retired",513);adapter.tick();var retired=source.local_roots.retired;source.local_roots.erase("retired");retired.get_parent().remove_child(retired)
	adapter.tick();check(adapter.jobs.is_empty() and source.actor_revision.pending==0 and adapter.profile.cancelledNodes==1,"Retired owner cancels partial work and closes revision")
	check(not cancelled.visible,"Retired partial batch never becomes visible");retired.free()
	cell(candidate,"close",513);adapter.tick();adapter.prepare_campaign_close()
	check(adapter.jobs.is_empty() and source.actor_revision.pending==0 and adapter.closed,"Closing drains pending alignment without waiting for stopped detail processing")
	var old_ticks=source.ticks;adapter.tick();check(source.ticks==old_ticks,"Closed adapter cannot restart original source generation")
	var out="res://evidence/terrain3d/continuous-scenery-adaptation/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"profile":adapter.profile,"scope":"Exact sealed-adapter GPU buffer equivalence, bounded work, no partial publication, readiness/revision ownership, retirement and close. Synthetic deterministic surface, not live terrain proof."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("SCENERY_ADAPTATION_VALIDATION ",JSON.stringify(report));original.free();candidate.free();view.free();quit(0 if failures.is_empty() else 1)
