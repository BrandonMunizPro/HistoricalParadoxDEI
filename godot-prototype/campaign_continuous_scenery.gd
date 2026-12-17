extends RefCounted
## Campaign-only decorator. Original generation, caches and placements stay intact.
const SAMPLE_LIMIT=128
const WORK_USEC=2000
const InstanceSource=preload("res://terrain_instance_source.gd")
var source
var owner_ref:WeakRef
var jobs=[]
var closed=false
var source_paused=false
var profile={"ticks":0,"maxTickMs":0.,"totalMs":0.,"maxSamplesPerTick":0,"samples":0,"completedNodes":0,"cancelledNodes":0,"peakPendingNodes":0,"sourceSnapshots":0,"rendererReads":0,"maxCaptureMs":0.,"maxSampleChunkMs":0.,"maxPublishMs":0.,"retainedVisibleRealignments":0}
func _init(original,owner):source=original;owner_ref=weakref(owner)
func _get(property):return source.get(property) if source!=null else null
func _set(property,value):
	if source==null:return false
	source.set(property,value);return true
func source_revision():return source.source_revision()
func pending_cells():return with_pending(source.pending_cells())
func visible_pending_cells():return with_pending(source.visible_pending_cells())
func with_pending(cells):
	for job in jobs:
		if not job.id in cells:cells.append(job.id)
	return cells
func is_ready():return jobs.is_empty() and source.is_ready()
func resident_instances():return source.resident_instances()
func resident_composition():return source.resident_composition()
func resident_vegetation():return source.resident_vegetation()
func pin_startup_cells():source.pin_startup_cells()
func has_realignments():
	for job in jobs:
		if job.get("realign",false):return true
	return false
func realign_existing():
	if closed:return
	for group in [source.roots,source.local_roots]:
		for id in group:
			var root=group[id]
			for node in root.get_children():
				if not node is MultiMeshInstance3D or not node.has_meta("native_sicily_adapted"):continue
				if node.get_meta("campaign_adapting",false):
					# A second tile publication invalidates samples already taken by
					# an unfinished job. Restart it against the current authority.
					for job in jobs:
						if job.node.get_ref()==node:job.index=0
					continue
				var snapshot=InstanceSource.snapshot(node.multimesh)
				var buffer=snapshot.data if not snapshot.is_empty() else node.multimesh.buffer
				node.set_meta("campaign_adapting",true);node.set_meta("campaign_realigning",true)
				jobs.append({"id":id,"group":group,"root":weakref(root),"node":weakref(node),"buffer":buffer,"index":0,"visible":node.visible,"transform":node.global_transform,"realign":true})
				# Keep the last complete GPU buffer on screen until replacement.
				source.actor_revision.begin();profile.retainedVisibleRealignments+=1
func tick():
	if closed:return
	if not source_paused:source.tick()
	var began=Time.get_ticks_usec();var owner=owner_ref.get_ref()
	if owner==null:return
	for group in [source.roots,source.local_roots]:
		for id in group:
			var root=group[id]
			for node in root.get_children():
				if not node is MultiMeshInstance3D or node.has_meta("native_sicily_adapted"):continue
				# The original producer binds an immutable CPU copy to its upload.
				# New, unadapted nodes have not been altered by native-tree selection.
				# Reuse that source rather than synchronizing a renderer readback.
				var snapshot=InstanceSource.snapshot(node.multimesh)
				var buffer
				if not snapshot.is_empty():buffer=snapshot.data;profile.sourceSnapshots+=1
				else:buffer=node.multimesh.buffer;profile.rendererReads+=1
				assert(buffer.size()==node.multimesh.instance_count*20,"Original scenery transform/color/custom protocol changed")
				# The sealed detail process skips claimed nodes. Keep them hidden
				# until the complete corrected buffer and material are published.
				node.set_meta("native_sicily_adapted",true);node.set_meta("campaign_adapting",true)
				jobs.append({"id":id,"group":group,"root":weakref(root),"node":weakref(node),"buffer":buffer,"index":0,"visible":node.visible,"transform":node.global_transform})
				node.visible=false;source.actor_revision.begin()
	profile.peakPendingNodes=maxi(profile.peakPendingNodes,jobs.size())
	profile.maxCaptureMs=maxf(profile.maxCaptureMs,(Time.get_ticks_usec()-began)/1000.)
	var samples=0
	while not jobs.is_empty():
		var job=jobs[0];var root=job.root.get_ref();var node=job.node.get_ref()
		if not is_instance_valid(root) or not is_instance_valid(node) or not job.group.has(job.id) or job.group[job.id]!=root:
			jobs.pop_front();source.actor_revision.end();profile.cancelledNodes+=1;continue
		var chunk_began=Time.get_ticks_usec()
		while job.index<node.multimesh.instance_count:
			var offset=job.index*20
			var point=job.transform*Vector3(job.buffer[offset+3],job.buffer[offset+7],job.buffer[offset+11])
			var geo=owner.native_view().frame.local_to_geo(point)
			var sample=owner.terrain_surface_authority.sample_surface(geo.lon,geo.lat)
			if sample.status=="ready":job.buffer[offset+7]=sample.elevation_metres*.001
			job.index+=1;samples+=1
			if samples>=SAMPLE_LIMIT or (samples%8==0 and Time.get_ticks_usec()-began>=WORK_USEC):break
		profile.maxSampleChunkMs=maxf(profile.maxSampleChunkMs,(Time.get_ticks_usec()-chunk_began)/1000.)
		if job.index==node.multimesh.instance_count:
			var publish_began=Time.get_ticks_usec()
			node.multimesh.buffer=job.buffer
			if not job.get("realign",false):
				node.multimesh.mesh=owner.adapt_mesh(node.multimesh.mesh)
				node.visibility_range_end*=1000.;node.visibility_range_end_margin*=1000.;node.extra_cull_margin*=1000.
			node.set_meta("campaign_adapting",false);node.visible=job.visible
			node.set_meta("campaign_realigning",false)
			jobs.pop_front();source.actor_revision.end();profile.completedNodes+=1
			# One wake per completed cell, rather than re-sorting every resident
			# tree after each small species batch. Proxies appear per batch.
			var root_pending=false
			for pending in jobs:
				if pending.root.get_ref()==root:root_pending=true;break
			if not root_pending:root.set_meta("campaign_adaptation_revision",int(root.get_meta("campaign_adaptation_revision",0))+1)
			profile.maxPublishMs=maxf(profile.maxPublishMs,(Time.get_ticks_usec()-publish_began)/1000.)
		if samples>=SAMPLE_LIMIT or Time.get_ticks_usec()-began>=WORK_USEC:break
	profile.ticks+=1;profile.samples+=samples;profile.maxSamplesPerTick=maxi(profile.maxSamplesPerTick,samples)
	var ms=(Time.get_ticks_usec()-began)/1000.;profile.maxTickMs=maxf(profile.maxTickMs,ms);profile.totalMs+=ms
func prepare_campaign_close():
	closed=true
	for job in jobs:
		var node=job.node.get_ref()
		if is_instance_valid(node):node.visible=false;node.remove_meta("native_sicily_adapted");node.remove_meta("campaign_adapting");node.remove_meta("campaign_realigning")
		source.actor_revision.end();profile.cancelledNodes+=1
	jobs.clear()
