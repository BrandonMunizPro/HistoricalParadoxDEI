extends SceneTree
const Materials=preload("res://terrain_campaign_materials.gd")
const Actors=preload("res://terrain_campaign_actors.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var checks=0
var failures=[]
var comparisons=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func texture(color):
	var image=Image.create(8,8,false,Image.FORMAT_RGBAF);image.fill(color)
	return ImageTexture.create_from_image(image)
func array_texture(displacement):
	var images=[]
	for layer in 3:
		var image=Image.create(32,32,false,Image.FORMAT_RGBAF)
		for y in 32:
			for x in 32:
				var phase=TAU*(x+2.*y)/32.+layer
				image.set_pixel(x,y,Color(.15*cos(phase),.45*sin(phase),.08*cos(phase),.2) if displacement else Color(.12*cos(phase),.10*sin(phase),.04,.2))
		images.append(image)
	var result=Texture2DArray.new();check(result.create_from_images(images)==OK,"Synthetic FFT array creates on GPU")
	return result
func viewport():
	var output=SubViewport.new();output.size=Vector2i(256,256);output.own_world_3d=true
	output.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(output)
	var environment=WorldEnvironment.new();var settings=Environment.new()
	settings.background_mode=Environment.BG_COLOR;settings.background_color=Color(.6,.2,.5)
	settings.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;settings.ambient_light_color=Color.WHITE;settings.ambient_light_energy=.8
	environment.environment=settings;output.add_child(environment)
	var sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-55,25,0);output.add_child(sun)
	return output
func run():
	var frame=Frame.new(12.491258174555,41.889976986485)
	var origin=frame.local_to_legacy(Vector3.ZERO)
	var source_material=ShaderMaterial.new();source_material.shader=load("res://ocean/ocean_surface.gdshader")
	var original_code=source_material.shader.code
	var black=texture(Color(0,0,0,1));var white=texture(Color.WHITE)
	for name in ["regional_land","global_land","regional_ocean","global_ocean","shore_mask","strategic_land"]:source_material.set_shader_parameter(name,black)
	for name in ["regional_shore","global_shore"]:source_material.set_shader_parameter(name,white)
	source_material.set_shader_parameter("ripple_normals",texture(Color(.6,.45,.5,1)))
	var displacement=array_texture(true);var normals=array_texture(false)
	for name in ["fft_displacement","fft_previous_displacement"]:source_material.set_shader_parameter(name,displacement)
	for name in ["fft_normal","fft_previous_normal"]:source_material.set_shader_parameter(name,normals)
	source_material.set_shader_parameter("cascade_scales",PackedVector4Array([Vector4(.01,.01,1.,1.),Vector4(.017,.017,.5,.5),Vector4(.023,.023,.25,.25)]))
	source_material.set_shader_parameter("fft_ready",true);source_material.set_shader_parameter("patch_active",true)
	source_material.set_shader_parameter("patch_center",Vector2(origin.x,origin.z));source_material.set_shader_parameter("patch_radius",.35)
	source_material.set_shader_parameter("camera_distance",.4)
	var old_view=viewport();var new_view=viewport()
	var source=Node3D.new();old_view.add_child(source)
	var ocean=MeshInstance3D.new();var grid_builder=preload("res://ocean/ocean_controller.gd").new();ocean.mesh=grid_builder.grid(65);grid_builder.free()
	ocean.position=origin;ocean.scale=Vector3(.35,1,.35);ocean.material_override=source_material;source.add_child(ocean)
	var actors=Actors.new(frame);check(actors.prepare({"ocean":source}),"Actual ocean mesh adapts through the actor bridge")
	if not actors.errors.is_empty():print(actors.errors);quit(1);return
	new_view.add_child(actors.root)
	var adapted=actors.materials.cache[source_material.get_instance_id()]
	check(adapted.get_shader_parameter("fft_displacement")==displacement and adapted.get_shader_parameter("fft_normal")==normals,"FFT texture identity survives conversion")
	check(adapted.get_shader_parameter("patch_center")==source_material.get_shader_parameter("patch_center") and adapted.get_shader_parameter("patch_radius")==.35,"Geographic patch uniforms retain kilometre units")
	var old_camera=Camera3D.new();old_view.add_child(old_camera);old_camera.current=true;old_camera.near=.001;old_camera.far=100.
	var new_camera=Camera3D.new();new_view.add_child(new_camera);new_camera.current=true;new_camera.near=1.;new_camera.far=100000.
	for patch in [false,true]:
		source_material.set_shader_parameter("patch_active",patch)
		for political in [0.,1.]:
			RenderingServer.global_shader_parameter_set("political_blend",political)
			for clock in [0.,17.5]:
				source_material.set_shader_parameter("render_patch",patch);source_material.set_shader_parameter("water_time",clock)
				check(actors.sync_shader_uniforms(),"Ocean clock/mode uniforms update without rebuilding geometry")
				old_camera.position=origin+Vector3(.04,.12,.16);old_camera.look_at(origin)
				new_camera.position=frame.legacy_to_local(old_camera.position);new_camera.look_at(Vector3.ZERO)
				for index in 3:await process_frame;RenderingServer.force_draw()
				var before=old_view.get_texture().get_image();var after=new_view.get_texture().get_image()
				if patch and political==0. and clock==0.:before.save_png("res://evidence/terrain3d/ocean-adapter-legacy.png");after.save_png("res://evidence/terrain3d/ocean-adapter-native.png")
				var total=0.;var maximum=0.;var visible=0;var edge_outliers=0
				for y in 240:
					for x in 240:
						var a=before.get_pixel(x+8,y+8);var b=after.get_pixel(x+8,y+8)
						var error=maxf(abs(a.r-b.r),maxf(abs(a.g-b.g),abs(a.b-b.b)))
						total+=error;maximum=maxf(maximum,error)
						if error>.05:edge_outliers+=1
						if a.r<.5:visible+=1
				var mean=total/(240.*240.)
				comparisons.append({"patch":patch,"political":political,"clock":clock,"meanColorError":mean,"maximumColorError":maximum,"oceanPixels":visible,"edgeOutliersAbove05":edge_outliers})
				check(visible>10000 and mean<.001 and edge_outliers<=64,"Legacy/native ocean pixels match for patch=%s political=%s clock=%s: mean=%s max=%s edge=%s"%[patch,political,clock,mean,maximum,edge_outliers])
	RenderingServer.global_shader_parameter_set("political_blend",0.)
	check(source_material.shader.code==original_code and adapted.shader!=source_material.shader,"Ocean adapter leaves campaign source shader unchanged")
	var anonymous=source_material.duplicate(true);anonymous.shader=Shader.new();anonymous.shader.code=original_code
	check(Materials.new(frame).adapt(anonymous)!=null and anonymous.shader.resource_path.is_empty(),"Anonymous duplicate accepts only the exact reviewed shader without source mutation")
	anonymous.shader.code+="\n// unreviewed change"
	check(Materials.new(frame).adapt(anonymous)==null,"Changed anonymous shader cannot inherit reviewed source identity")
	var seen={};var mirrored=actors.records.values()[0].node
	for code in preload("res://terrain_ocean_shader_review.gd").variants():
		if seen.has(code.sha256_text()):continue
		seen[code.sha256_text()]=true
		var regional=source_material.duplicate(false);regional.shader=Shader.new();regional.shader.code=code
		var converted=Materials.new(frame).adapt(regional)
		check(converted!=null,"Exact existing regional ocean decoration adapts: "+code.sha256_text())
		if converted!=null:
			mirrored.material_override=converted
			await process_frame;RenderingServer.force_draw()
	mirrored.material_override=adapted
	var changed_policy=Materials.new(frame);changed_policy.review.derivedOcean.dependencies["res://balkans_surface.gd"]="0".repeat(64)
	anonymous.shader.code=preload("res://balkans_surface.gd").decorate_water(original_code,preload("res://cartography_rollout.gd").new())
	check(changed_policy.adapt(anonymous)==null,"Changed regional decoration fingerprint rejects adaptation")
	# A changed dependency must reject a fresh adapter, even for the same shader.
	var guarded=Materials.new(frame);guarded.review.shaders["res://ocean/ocean_surface.gdshader"].dependencies["res://shoreline.gdshaderinc"]="0".repeat(64)
	check(guarded.adapt(source_material)==null,"Changed ocean include fingerprint rejects adaptation")
	actors.clear();old_view.free();new_view.free();await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"comparisons":comparisons,"scope":"Paired GPU ocean shader/actor conversion using synthetic deterministic FFT textures and water masks, patch/background and political views. Not actual coastline, harbor, campaign FFT lifecycle or publication acceptance."}
	FileAccess.open("res://evidence/terrain3d/m0c-ocean-adapter.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("OCEAN_ADAPTER_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
