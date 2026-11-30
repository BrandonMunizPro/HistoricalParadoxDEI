extends SceneTree
func _initialize():call_deferred("run")
func metrics(samples):
	var ordered=samples.duplicate();ordered.sort();var sum=0.
	for value in ordered:sum+=value
	return {"meanMs":sum/ordered.size(),"p95Ms":ordered[int((ordered.size()-1)*.95)],"maximumMs":ordered[-1]}
func run():
	root.size=Vector2i(1280,720);root.msaa_3d=Viewport.MSAA_4X
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED);Engine.max_fps=0
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	var output="res://evidence/terrain3d";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	var results=[]
	for scene in ["res://terrain3d_roma.tscn","res://terrain3d_reference.tscn"]:
		var view=load(scene).instantiate();root.add_child(view)
		if view.reference_mode:view.focus=Vector3(512,view.terrain.data.get_height(Vector3(512,0,-1600)),-1600);view.distance=950.;view.pitch=48.;view.yaw=30.
		view.update_camera()
		for frame in 90:await process_frame
		var intervals=[];var gpu=[];var cpu=[];var previous=Time.get_ticks_usec()
		for frame in 180:
			await process_frame
			var now=Time.get_ticks_usec();intervals.append((now-previous)/1000.);previous=now
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
			cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()))
		await RenderingServer.frame_post_draw
		var picture=root.get_texture().get_image();var name="reference" if view.reference_mode else "roma-comparison"
		assert(picture.save_png(output+"/"+name+".png")==OK)
		results.append({"scene":scene,"screenshot":name+".png","samples":180,"wall":metrics(intervals),"renderGpu":metrics(gpu),"renderCpu":metrics(cpu),"drawCalls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"triangles":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),"sampledVideoBytes":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),"pixels":[picture.get_width(),picture.get_height()]})
		view.free();await process_frame
	var report={"gpu":RenderingServer.get_video_adapter_name(),"renderer":"Vulkan Forward+","vsync":false,"msaa":"4x","results":results,"method":"Fixed views, 90 frame warmup then 180 process-frame wall intervals and Godot viewport render timings. Reference uses upstream demo terrain/materials and our orbit camera; not a recreation of the exact video scene, not a campaign benchmark or a universal FPS guarantee."}
	FileAccess.open(output+"/reference-profile.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("TERRAIN3D_REFERENCE_PROFILE ",JSON.stringify(report));quit()
