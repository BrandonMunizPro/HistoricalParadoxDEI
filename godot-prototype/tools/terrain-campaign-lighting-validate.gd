extends SceneTree
var checks=0
var failures=[]
var fog_metrics=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func render(viewport):
	for index in 5:await process_frame;RenderingServer.force_draw()
	return viewport.get_texture().get_image()
func fog_pair():
	var views=[];var scenes=[];var cameras=[]
	for scale in [1.,1000.]:
		var viewport=SubViewport.new();viewport.size=Vector2i(96,96);viewport.own_world_3d=true;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport);views.append(viewport)
		var scene=Node3D.new();viewport.add_child(scene);scenes.append(scene)
		var mesh=MeshInstance3D.new();var plane=PlaneMesh.new();plane.size=Vector2(3.,3.)*scale;mesh.mesh=plane
		var material=StandardMaterial3D.new();material.albedo_color=Color(.6,.5,.3);material.roughness=1.;mesh.material_override=material;scene.add_child(mesh)
		var camera=Camera3D.new();camera.near=.001*scale;camera.far=10.*scale;camera.position=Vector3(0,2,2)*scale;scene.add_child(camera);camera.look_at(Vector3.ZERO);camera.current=true;cameras.append(camera)
	var environment=Environment.new();environment.background_mode=Environment.BG_COLOR;environment.background_color=Color(.2,.3,.4);environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;environment.ambient_light_color=Color.WHITE;environment.ambient_light_energy=.7;environment.fog_enabled=true;environment.fog_light_color=Color(.4,.5,.6);environment.fog_depth_begin=.5;environment.fog_depth_end=4.
	var original=WorldEnvironment.new();original.environment=environment;scenes[0].add_child(original)
	var sun=DirectionalLight3D.new();scenes[0].add_child(sun);sun.rotation_degrees=Vector3(-28,-48,0);sun.shadow_enabled=false
	var bridge=preload("res://terrain_campaign_lighting.gd").new();var frame=preload("res://terrain_coordinate_frame.gd").new(0.,0.)
	check(bridge.configure(frame,environment,sun,scenes[1]),"Paired GPU lighting fixture stages")
	for mode in [Environment.FOG_MODE_DEPTH,Environment.FOG_MODE_EXPONENTIAL]:
		environment.fog_mode=mode;environment.fog_density=.4;bridge.sync()
		var a=await render(views[0]);var b=await render(views[1]);var total=0.;var worst=0.
		for y in a.get_height():
			for x in a.get_width():
				var c=a.get_pixel(x,y)-b.get_pixel(x,y);var error=max(abs(c.r),max(abs(c.g),abs(c.b)));total+=error;worst=max(worst,error)
		check(total/float(a.get_width()*a.get_height())<.002 and worst<.02,"Kilometre/metre fog and sun pixel parity in mode "+str(mode)+": mean="+str(total/float(a.get_width()*a.get_height()))+", max="+str(worst))
		fog_metrics.append({"mode":mode,"meanMaxChannelError":total/float(a.get_width()*a.get_height()),"maxChannelError":worst})
	for viewport in views:viewport.free()
func run():
	var source=Node3D.new();root.add_child(source)
	var sun=DirectionalLight3D.new();source.add_child(sun)
	sun.rotation_degrees=Vector3(-28,-48,0);sun.light_energy=1.65;sun.directional_shadow_max_distance=3.;sun.directional_shadow_pancake_size=.02;sun.shadow_normal_bias=.8
	var environment=Environment.new();environment.fog_enabled=true;environment.fog_mode=Environment.FOG_MODE_DEPTH;environment.fog_depth_begin=.4;environment.fog_depth_end=2.;environment.fog_density=.00012;environment.ssao_radius=.035
	var parent=Node3D.new();root.add_child(parent)
	var frame=preload("res://terrain_coordinate_frame.gd").new(12.5,41.9)
	var bridge=preload("res://terrain_campaign_lighting.gd").new()
	check(bridge.configure(frame,environment,sun,parent),"Campaign lighting stages independently")
	check(bridge.target_environment.environment!=environment and bridge.target_sun!=sun,"Native environment and directional light have independent identities")
	var native=bridge.target_environment.environment
	check(is_equal_approx(native.fog_depth_begin,400.) and is_equal_approx(native.fog_depth_end,2000.),"Depth fog distances convert kilometres to metres")
	check(is_equal_approx(native.fog_density,environment.fog_density),"Depth fog maximum opacity is dimensionless")
	environment.fog_mode=Environment.FOG_MODE_EXPONENTIAL;bridge.sync()
	check(is_equal_approx(native.fog_density,environment.fog_density/1000.),"Exponential fog attenuation per unit converts inversely")
	environment.fog_mode=Environment.FOG_MODE_DEPTH;bridge.sync()
	check(is_equal_approx(native.fog_density,environment.fog_density),"Live fog mode switch restores depth opacity")
	check(is_equal_approx(native.ssao_radius,35.),"Contact occlusion radius converts to metres")
	check(is_equal_approx(bridge.target_sun.directional_shadow_max_distance,3000.) and is_equal_approx(bridge.target_sun.directional_shadow_pancake_size,20.),"Directional shadow distances convert to metres")
	check(bridge.target_sun.global_basis.is_equal_approx(sun.global_basis) and bridge.target_sun.light_energy==sun.light_energy and bridge.target_sun.shadow_normal_bias==sun.shadow_normal_bias,"Sun orientation, energy and dimensionless bias survive conversion")
	check(environment.fog_depth_end==2. and sun.directional_shadow_max_distance==3.,"Original campaign light and fog remain untouched")
	environment.tonemap_exposure=1.2;environment.fog_depth_end=4.;sun.light_color=Color.RED;sun.visible=false
	check(bridge.sync() and native.tonemap_exposure==environment.tonemap_exposure and is_equal_approx(native.fog_depth_end,4000.) and bridge.target_sun.light_color==Color.RED and not bridge.target_sun.visible,"Live exposure, fog, sun color and visibility synchronize")
	native.fog_depth_end=10.;check(environment.fog_depth_end==4. and bridge.sync() and is_equal_approx(native.fog_depth_end,4000.),"Private environment edits cannot mutate source and are reconciled")
	frame.origin_revision+=1;check(not bridge.current() and not bridge.sync(),"Changed origin invalidates staged lighting")
	frame.origin_revision-=1;bridge.target_environment.environment=Environment.new()
	check(not bridge.current() and not bridge.sync(),"Replaced private environment invalidates staged lighting")
	parent.free();source.free();check(not bridge.current(),"Disposed source/native nodes invalidate lighting")
	var gpu=DisplayServer.get_name()!="headless"
	if gpu:await fog_pair()
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"pairedGpuFog":gpu,"fogMetrics":fog_metrics,"scope":"Private source environment/directional light conversion and synchronization; optional paired GPU fixture for depth/exponential fog and sun. No full campaign pixel parity, terrain contact or campaign publication."}
	FileAccess.open("res://evidence/terrain3d/m0c-campaign-lighting.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("CAMPAIGN_LIGHTING_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
