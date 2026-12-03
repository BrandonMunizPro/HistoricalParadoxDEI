extends RefCounted
## Render-thread RID-only MultiMesh/ArrayMesh/ImmediateMesh batch. No scene nodes or Resource
## properties are accessed off the main thread; retained resources protect RIDs.
var mutex=Mutex.new()
var held=[]
var ids=[]
var rids=[]
var surface_counts=[]
var result={}
var done=false
var cancelled=false
var elapsed_usec=0
var started=false
var task_id=-1
var keep_alive
func dispatch():
	RenderingServer.call_on_render_thread(Callable(self,"_read"))
	call_deferred("reap_completed")
func reap_completed():
	var _retained_owner=self
	if task_id<0:return
	if not WorkerThreadPool.is_task_completed(task_id):
		var tree=Engine.get_main_loop();var callback=Callable(self,"reap_completed")
		if not tree.process_frame.is_connected(callback):tree.process_frame.connect(callback,CONNECT_ONE_SHOT)
		return
	WorkerThreadPool.wait_for_task_completion(task_id);task_id=-1;keep_alive=null
func request(resources:Array):
	if started or cancelled or resources.is_empty() or resources.size()>8:return false
	for resource in resources:
		if not resource is MultiMesh and not resource is ArrayMesh and not resource is ImmediateMesh:return false
	started=true
	for resource in resources:
		held.append(resource);ids.append(resource.get_instance_id());rids.append(resource.get_rid())
		surface_counts.append(-1 if resource is MultiMesh else resource.get_surface_count())
	# Dispatch can synchronously wait for renderer work. Keep that wait off the
	# main thread; only captured RIDs/counts are accessed by the callback.
	keep_alive=self
	task_id=WorkerThreadPool.add_task(Callable(self,"dispatch"),false,"Terrain readback dispatch")
	return true
func _read():
	var started=Time.get_ticks_usec();var values={}
	mutex.lock();var abandoned=cancelled;mutex.unlock()
	if not abandoned:
		for index in rids.size():
			if surface_counts[index]<0:values[ids[index]]=RenderingServer.multimesh_get_buffer(rids[index])
			else:
				# A source can lose surfaces after request() captured the count.
				# Check on the renderer thread before indexing any surface and
				# fail the entire batch, including earlier successfully read items.
				if RenderingServer.mesh_get_surface_count(rids[index])!=surface_counts[index]:
					mutex.lock();cancelled=true;mutex.unlock()
					values.clear();break
				var surfaces=[]
				for surface in surface_counts[index]:
					surfaces.append(surface_data(rids[index],surface))
				values[ids[index]]=surfaces
	mutex.lock()
	if not cancelled:result=values
	elapsed_usec=Time.get_ticks_usec()-started;done=true
	mutex.unlock()
static func surface_data(rid,surface):
	var data=RenderingServer.mesh_get_surface(rid,surface)
	data["2d"]=(int(data.get("format",0))&Mesh.ARRAY_FLAG_USE_2D_VERTICES)!=0
	# RenderingServer uses LOD dictionaries; ArrayMesh storage uses alternating
	# distance/packed-index entries. Both immediate and array captures use this.
	if data.has("lods"):
		var lods=[]
		for lod in data.lods:lods.append(lod.edge_length);lods.append(lod.index_data)
		data.lods=lods
	if data.has("blend_shape_data"):data["blend_shapes"]=data.blend_shape_data;data.erase("blend_shape_data")
	return data
func poll():
	reap_completed()
	mutex.lock()
	# Mesh results contain nested arrays/dictionaries. Poll callers must not be
	# able to mutate this request's retained capture through a previous result.
	var state={"done":done,"cancelled":cancelled,"elapsedUsec":elapsed_usec,"buffers":result.duplicate(true) if done and not cancelled else {}}
	mutex.unlock();return state
func cancel():
	mutex.lock();cancelled=true;result.clear();mutex.unlock()
