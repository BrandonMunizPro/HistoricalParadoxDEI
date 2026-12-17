extends RefCounted
## Bounded retained original scenery, never an extra map renderer. Only the
## active entry may schedule source detail work or own shared native GPU maps.
const CAPACITY=2
var owner
var entries={}
var clock=0
var profile={"coldLoads":0,"reuses":0,"evictions":0,"peakEntries":0,"parkMs":[],"restoreMs":[]}
func _init(renderer):owner=renderer
func remember(id,view,environment,coarse):
	clock+=1;entries[id]={"view":view,"environment":environment,"coarse":coarse,"fine":{},"used":clock}
	profile.coldLoads+=1;profile.peakEntries=maxi(profile.peakEntries,entries.size())
func park_active():
	if not is_instance_valid(owner.view):return
	var began=Time.get_ticks_msec();var view=owner.view;var detail=view.detail_world
	if not entries.has(owner.area_id):
		# A source can fail its manifest/readiness gate before adoption. It is
		# never a cache entry and must be disposed without touching shared data.
		if detail!=null:
			if detail.scenery!=null and detail.scenery.has_method("prepare_campaign_close"):detail.scenery.prepare_campaign_close()
			await view.prepare_close()
		view.free();owner.view=null;owner.area_id="";return
	var scenery=detail.scenery
	detail.set_process(false);scenery.source_paused=true
	# Restore source proxies before releasing shared native instancer assets.
	detail.native_trees.restore();detail.native_trees.terrains.clear()
	# Existing asynchronous source/rivers must finish against THIS frame and
	# terrain. Pause scheduling, not their completion signals or upload ownership.
	while scenery.busy or detail.river_building or not scenery.jobs.is_empty():
		scenery.tick();await owner.get_tree().process_frame
	var entry=entries[owner.area_id];entry.fine=owner.fine_stream.retain_source()
	await owner.fine_stream.prepare_close()
	owner.coarse_stream.clear_tiles()
	view.visible=false;view.process_mode=Node.PROCESS_MODE_DISABLED
	owner.coarse_stream.terrain.visible=false;owner.coarse_stream.terrain.ocean_enabled=false
	owner.view=null;owner.area_id="";owner.adopted_view=0;owner.regional_environment=null
	profile.parkMs.append(Time.get_ticks_msec()-began)
func activate(id):
	var began=Time.get_ticks_msec();var entry=entries[id];clock+=1;entry.used=clock
	owner.view=entry.view;owner.area_id=id;owner.adopted_view=entry.view.get_instance_id();owner.regional_environment=entry.environment
	owner.coarse_stream.activate(entry.coarse);owner.fine_stream.resume_view(entry.view,entry.fine)
	owner.background.bind_region(entry.view)
	entry.view.process_mode=Node.PROCESS_MODE_INHERIT
	owner.synchronize_camera()
	entry.view.detail_world.scenery.source_paused=false;entry.view.detail_world.set_process(true)
	owner.show_native();profile.reuses+=1;profile.restoreMs.append(Time.get_ticks_msec()-began)
func make_room():
	while entries.size()>=CAPACITY:
		var oldest="";var used=9223372036854775807
		for id in entries:
			if entries[id].used<used:oldest=id;used=entries[id].used
		await evict(oldest)
func evict(id):
	var entry=entries[id];var view=entry.view
	view.detail_world.scenery.prepare_campaign_close()
	await view.prepare_close();view.free();entries.erase(id);profile.evictions+=1
func close():
	await park_active()
	for id in entries.keys():await evict(id)
func snapshot():
	var states={}
	for id in entries:
		var entry=entries[id];var d=entry.view.detail_world
		states[id]={"viewId":entry.view.get_instance_id(),"active":entry.view==owner.view,"sourcePaused":d.scenery.source_paused,"producerBusy":d.scenery.busy,"pendingAlignments":d.scenery.jobs.size(),"localCells":d.scenery.local_roots.size(),"ownerPending":d.scenery.source.actor_revision.pending}
	return {"capacity":CAPACITY,"entries":states,"profile":profile.duplicate(true),"scope":"Two retained native regional scenery/source entries. Cold scene initialization remains; inactive entries are hidden and drained before shared terrain changes."}
