extends RefCounted
## Compiles only private converted Shader resources. Source resources and scene
## nodes stay on the main thread. Task results are exposed only after completion.
var mutex=Mutex.new()
var held=[]
var task_id=-1
var started=false
var done=false
var cancelled=false
var error=""
var elapsed_usec=0
var compiled=0
var shader_count=0
var keep_alive
func request(shaders:Array):
	if started or cancelled or not Engine.get_main_loop() is SceneTree:return false
	for shader in shaders:
		if not shader is Shader or shader.get_script()!=null:return false
	started=true;held=shaders.duplicate();shader_count=held.size()
	if held.is_empty():done=true;return true
	# Keep ownership explicit so reclaiming a task releases its callback as well
	# as the shaders, including when the original caller stopped polling.
	keep_alive=self
	task_id=WorkerThreadPool.add_task(Callable(self,"_compile"),false,"Terrain converted shaders")
	return true
func _compile():
	var started_usec=Time.get_ticks_usec();var failure="";var count=0
	for shader in held:
		mutex.lock();var abandoned=cancelled;mutex.unlock()
		if abandoned:break
		if not shader.get_rid().is_valid():failure="Converted shader compilation returned an invalid RID";break
		count+=1
	mutex.lock();elapsed_usec=Time.get_ticks_usec()-started_usec;compiled=count;error=failure;done=true;mutex.unlock()
	# Task records must be reclaimed, including canceled/unpolled tasks. The
	# deferred main-thread reaper waits only after is_task_completed is true.
	call_deferred("reap_completed")
func reap_completed():
	# Hold the object through removal of its explicit pending-work reference.
	var _retained_owner=self
	if task_id<0:return
	if not WorkerThreadPool.is_task_completed(task_id):
		var tree=Engine.get_main_loop()
		var callback=Callable(self,"reap_completed")
		if not tree.process_frame.is_connected(callback):tree.process_frame.connect(callback,CONNECT_ONE_SHOT)
		return
	WorkerThreadPool.wait_for_task_completion(task_id);task_id=-1
	held.clear()
	keep_alive=null
func poll():
	reap_completed()
	mutex.lock()
	var state={"done":done and task_id<0,"cancelled":cancelled,"failed":not error.is_empty(),"error":error,"elapsedUsec":elapsed_usec,"shaderCount":shader_count,"compiled":compiled,"taskReclaimed":task_id<0}
	mutex.unlock();return state
func cancel():
	mutex.lock();cancelled=true;mutex.unlock()
	reap_completed()
