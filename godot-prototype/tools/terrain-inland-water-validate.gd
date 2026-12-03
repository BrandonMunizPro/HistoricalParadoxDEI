extends SceneTree
const Materials=preload("res://terrain_campaign_materials.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var checks=0
var failures=[]
var comparisons=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func flat_texture(color):
	var pixels=Image.create(8,8,false,Image.FORMAT_RGBA8);pixels.fill(color);return ImageTexture.create_from_image(pixels)
func wave_texture():
	var images=[]
	for layer in 3:
		var pixels=Image.create(32,32,false,Image.FORMAT_RGBAF)
		for y in 32:
			for x in 32:pixels.set_pixel(x,y,Color(.12*sin(TAU*x/32.+layer),.1*cos(TAU*y/32.),.05,.1))
		pixels.generate_mipmaps();images.append(pixels)
	var texture=Texture2DArray.new();check(texture.create_from_images(images)==OK,"Deterministic inland FFT slope array creates")
	return texture
func viewport():
	var output=SubViewport.new();output.size=Vector2i(128,128);output.own_world_3d=true;output.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(output)
	var environment=WorldEnvironment.new();var settings=Environment.new();settings.background_mode=Environment.BG_COLOR;settings.background_color=Color.MAGENTA;settings.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;settings.ambient_light_color=Color.WHITE;settings.ambient_light_energy=.8;environment.environment=settings;output.add_child(environment)
	var sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-55,25,0);output.add_child(sun);return output
func run():
	if DisplayServer.get_name()=="headless":printerr("Inland water validation requires GPU");quit(2);return
	# Inside the actual Hispania bounds, so both historical exclusion variants
	# can be exercised. Africa's explicit rectangle is synthetic in this fixture.
	var frame=Frame.new(-4.,39.5);var origin=frame.local_to_legacy(Vector3.ZERO)
	var black=flat_texture(Color.BLACK);var white=flat_texture(Color.WHITE);var normals=wave_texture()
	var old_view=viewport();var new_view=viewport()
	var old_mesh=MeshInstance3D.new();old_mesh.mesh=PlaneMesh.new();old_mesh.mesh.size=Vector2(.6,.6);old_mesh.position=origin;old_view.add_child(old_mesh)
	var new_mesh=MeshInstance3D.new();new_mesh.mesh=old_mesh.mesh;new_mesh.transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*1000.),Vector3.ZERO);new_view.add_child(new_mesh)
	var old_camera=Camera3D.new();old_view.add_child(old_camera);old_camera.current=true;old_camera.near=.001;old_camera.far=100.;old_camera.position=origin+Vector3(.03,.15,.18);old_camera.look_at(origin)
	var new_camera=Camera3D.new();new_view.add_child(new_camera);new_camera.current=true;new_camera.near=1.;new_camera.far=100000.;new_camera.position=frame.legacy_to_local(old_camera.position);new_camera.look_at(Vector3.ZERO)
	for code in preload("res://terrain_inland_water_shader.gd").variants():
		var source=ShaderMaterial.new();source.shader=Shader.new();source.shader.code=code
		source.set_shader_parameter("fft_normal",normals);source.set_shader_parameter("fft_previous_normal",normals);source.set_shader_parameter("fft_ready",true)
		source.set_shader_parameter("ripple_normals",flat_texture(Color(.55,.45,.5,1)))
		source.set_shader_parameter("cascade_scales",PackedVector4Array([Vector4(.01,.01,1,1),Vector4(.017,.017,.5,.5),Vector4(.023,.023,.25,.25)]))
		var africa="uniform sampler2D africa_reservoir_mask" in code;var hispania="uniform sampler2D hispania_reservoir_mask" in code
		if africa:source.set_shader_parameter("africa_reservoir_rect",Vector4(-4.02,39.48,.04,.04));source.set_shader_parameter("africa_reservoir_mask",black)
		if hispania:source.set_shader_parameter("hispania_reservoir_mask",black)
		var adapter=Materials.new(frame);var converted=adapter.adapt(source)
		check(converted!=null,"Existing inland source/historical-exclusion variant adapts: "+code.sha256_text())
		if converted==null:continue
		old_mesh.material_override=source;new_mesh.material_override=converted
		check(converted.get_shader_parameter("fft_normal")==normals and converted.get_shader_parameter("fft_previous_normal")==normals,"Inland wave history texture identity survives conversion")
		for excluded in [false,true] if africa or hispania else [false]:
			if africa:source.set_shader_parameter("africa_reservoir_mask",white if excluded else black)
			if hispania:source.set_shader_parameter("hispania_reservoir_mask",white if excluded else black)
			for political in [0.,1.]:
				RenderingServer.global_shader_parameter_set("political_blend",political)
				for clock in [0.,17.5]:
					source.set_shader_parameter("water_time",clock)
					var updates=adapter.plan_updates(true);check(updates!=null,"Inland clock/mask updates remain compatible with the prepared material")
					if updates!=null:adapter.apply_updates(updates)
					for index in 3:await process_frame;RenderingServer.force_draw()
					var before=old_view.get_texture().get_image();var after=new_view.get_texture().get_image();var total=0.;var maximum=0.;var water_pixels=0
					for y in 120:
						for x in 120:
							var a=before.get_pixel(x+4,y+4);var b=after.get_pixel(x+4,y+4);var error=maxf(abs(a.r-b.r),maxf(abs(a.g-b.g),abs(a.b-b.b)))
							total+=error;maximum=maxf(maximum,error)
							if a.r<.5:water_pixels+=1
					var mean=total/(120.*120.)
					comparisons.append({"africa":africa,"hispania":hispania,"excluded":excluded,"political":political,"clock":clock,"meanColorError":mean,"maximumColorError":maximum,"waterPixels":water_pixels})
					check(mean<.001 and maximum<.05 and (water_pixels==0 if excluded else water_pixels>5000),"Inland legacy/native pixels and historical exclusions agree: mean=%s max=%s visible=%s"%[mean,maximum,water_pixels])
		check(source.shader.code==code and source.shader!=converted.shader,"Inland source shader stays independent and unchanged")
	RenderingServer.global_shader_parameter_set("political_blend",0.)
	old_view.free();new_view.free();await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"comparisons":comparisons,"scope":"Paired GPU kilometre/metre inland-water shader pixels, deterministic FFT slopes, original historical reservoir variants and mask rejection. Synthetic surface/masks, not actual campaign hydrology or shoreline/harbor acceptance."}
	FileAccess.open("res://evidence/terrain3d/m0c-inland-water.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("INLAND_WATER_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
