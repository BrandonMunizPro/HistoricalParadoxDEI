extends SceneTree
## Actual campaign captures. Never instantiates the separate native map.
var world
var failures=[]
var checks=0
var coast_review=false
func _initialize():call_deferred("run")
func check(ok,message):
	checks+=1
	if not ok:failures.append(message);push_error(message)
func draw():RenderingServer.force_draw(true)
func set_surface(enabled):
	if coast_review:
		world.italy_sicily_coast.enabled=enabled;world.italy_sicily_coast.update(world);return
	var materials=[world.base_material]
	for node in world.find_children("*","MeshInstance3D",true,false):
		if node.material_override is ShaderMaterial:materials.append(node.material_override)
	for node in world.find_children("*","MultiMeshInstance3D",true,false):
		if node.material_override is ShaderMaterial:materials.append(node.material_override)
	var visited={}
	for mat in materials:
		if visited.has(mat.get_instance_id()):continue
		visited[mat.get_instance_id()]=true
		for u in mat.shader.get_shader_uniform_list():
			if u.name=="italy_surface_enabled":mat.set_shader_parameter("italy_surface_enabled",enabled);break
func run():
	coast_review="--coast-review" in OS.get_cmdline_user_args()
	var baseline="--italy-surface-baseline" in OS.get_cmdline_user_args()
	var out="res://evidence/italy-sicily-in-place/"+("before" if baseline else "candidate-1")
	var only="";var paired="--paired" in OS.get_cmdline_user_args()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):out=arg.trim_prefix("--output=")
		if arg.begins_with("--only="):only=arg.trim_prefix("--only=")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var fingerprints={}
	for path in ["res://data/regional/land.png","res://data/regional/ocean.png","res://data/regional/shore.png","res://data/world-coasts/manifest.json","res://data/world-coast-baseline/manifest.json","res://data/sites.json","res://data/hydrology.json"]:
		fingerprints[path]=FileAccess.get_sha256(path)
	RenderingServer.render_loop_enabled=false;process_frame.connect(draw)
	world=load("res://world.tscn").instantiate();world.startup_preparation_requested=false;root.add_child(world)
	world.capture_done=true;world.automation_input_locked=true
	if coast_review:world.italy_sicily_coast.enabled=true
	# Direct scene capture bypasses campaign_boot's loading cover. Prepare the
	# same original persistent shore layer explicitly before comparing views.
	await world.coastal_focus.prepare_baseline(self)
	world.detail_loading.allow_background_detail=true
	Engine.max_fps=0;DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for child in world.get_children():
		if child is CanvasLayer:child.visible=false
	RenderingServer.global_shader_parameter_set("political_blend",0.)
	var views={"tarquinii":[11.685180528317233,42.24207622287223,1.2,22.,-3.712528039645873],"pellaro":[15.644,38.024,1.2,22.,-125.],"syracuse-coast":[15.29,37.06,1.2,25.,-90.],"sicily-regional":[14.7,37.5,180.,42.,0.],"etna-oblique":[15.11,37.7,65.,28.,65.],"central-italy":[12.5,42.3,430.,48.,0.]}
	var records=[]
	if coast_review:views["taormina-coast"]=[15.305,37.854,2.,32.,90.]
	for name in views:
		if only!="" and not name in only.split(","):continue
		var v=views[name].duplicate()
		if name in ["syracuse-coast","taormina-coast"]:
			# Locate the existing source coast, rather than invent a shoreline point.
			var p=world.project(v[0],v[1]);var center=Vector2(p.x,p.z);var best=INF;var chosen=center
			for y in range(floori(center.y)-10,floori(center.y)+11):
				for x in range(floori(center.x)-10,floori(center.x)+11):
					for id in world.coastal_focus.catalog.ids_at(Vector2(x,y)):
						var s=world.coastal_focus.catalog.segment(id);var a=Vector2(s[0],s[1]);var b=Vector2(s[2],s[3]);var d=b-a
						var q=a+d*clampf((center-a).dot(d)/maxf(d.length_squared(),.0000001),0.,1.)
						if q.distance_squared_to(center)<best:best=q.distance_squared_to(center);chosen=q
			var geo=world.unproject(Vector3(chosen.x,0,chosen.y));v[0]=geo.x;v[1]=geo.y
		world.focus=Vector2(v[0],v[1]);world.goal_focus=world.focus;world.distance=v[2];world.goal_distance=v[2];world.pitch=v[3];world.yaw=v[4];world.queue_tiles()
		var start=Time.get_ticks_msec();var ready=false
		for i in 60000:
			await process_frame
			var coast=world.coastal_focus
			if i>24 and world.is_settled() and (v[2]>12. or (coast.built and coast.active and not coast.busy)):
				ready=true;break
			if Time.get_ticks_msec()-start>480000:break
		check(ready,"Actual campaign settles: "+name)
		if not ready:break
		world.water_animation_enabled=false;world.water_time=0.;world.water_material.set_shader_parameter("water_time",0.)
		if v[2]<12.:
			world.coastal_focus.beach.material_override.set_shader_parameter("water_time",0.)
			world.coastal_focus.surf.material_override.set_shader_parameter("water_time",0.)
		await world.ocean_renderer.capture_time(0.)
		for i in 4:await process_frame
		RenderingServer.global_shader_parameter_set("political_blend",0.);draw()
		var image=root.get_texture().get_image();check(image.save_png(out+"/"+name+".png")==OK,"Saved campaign render: "+name)
		check(world.ocean_renderer.gpu_ready,"Existing FFT ocean remains ready: "+name)
		check(world.coastal_focus.baseline.ready,"Original persistent coast remains ready: "+name)
		var probes=[]
		for offset in [Vector2.ZERO,Vector2(.001,0),Vector2(-.001,0),Vector2(0,.001),Vector2(0,-.001)]:
			var lon=v[0]+offset.x;var lat=v[1]+offset.y
			probes.append({"lon":lon,"lat":lat,"heightKm":world.elevation(lon,lat),"land":world.is_land(lon,lat)})
		var c=world.camera
		var comparison={}
		if paired:
			set_surface(false)
			for i in 4:await process_frame
			draw();var old=root.get_texture().get_image()
			check(old.save_png(out+"/"+name+"-original.png")==OK,"Saved matched original surface: "+name)
			var changed=0
			for y in range(0,image.get_height(),3):
				for x in range(0,image.get_width(),3):
					var a=image.get_pixel(x,y);var b=old.get_pixel(x,y)
					if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)>.035:changed+=1
			check(changed>100 if v[2]<8. else changed<100,"Close ground changes / original regional response retained: "+name)
			comparison={"changedSamplePixels":changed,"sameSceneAndCamera":true}
			for p in probes:
				check(world.elevation(p.lon,p.lat)==p.heightKm and world.is_land(p.lon,p.lat)==p.land,"Material toggle preserves source height/land query: "+name)
			set_surface(true)
		records.append({"name":name,"preset":v,"cameraPosition":[c.position.x,c.position.y,c.position.z],"cameraBasis":[c.basis.x.x,c.basis.x.y,c.basis.x.z,c.basis.y.x,c.basis.y.y,c.basis.y.z,c.basis.z.x,c.basis.z.y,c.basis.z.z],"sourceProbes":probes,"comparison":comparison,"coast":world.coastal_focus.metrics.duplicate(true),"oceanReady":world.ocean_renderer.gpu_ready,"referenceOceanActive":world.italy_sicily_coast.active,"readyMs":Time.get_ticks_msec()-start})
		FileAccess.open(out+"/views.json",FileAccess.WRITE).store_string(JSON.stringify(records,"  ",true,true))
		print("ITALY_SICILY_CAPTURE ",name)
		world.water_animation_enabled=true;world.ocean_renderer.resume_animation()
	for path in fingerprints:check(FileAccess.get_sha256(path)==fingerprints[path],"Source preserved: "+path)
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"baseline":baseline,"captures":records.size(),"sourceFingerprints":fingerprints,"scope":"Original campaign renders and existing coastline/ocean/height query preservation. No new Terrain3D ground renderer or regional cutover claim. Visual quality requires inspection."}
	FileAccess.open(out+"/validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true))
	print("ITALY_SICILY_REVIEW ",JSON.stringify(report));world.queue_free()
	for i in 8:await process_frame
	quit(0 if failures.is_empty() else 1)
