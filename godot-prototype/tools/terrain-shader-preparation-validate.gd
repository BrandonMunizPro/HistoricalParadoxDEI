extends SceneTree
const Materials=preload("res://terrain_campaign_materials.gd")
const Preparation=preload("res://terrain_shader_preparation.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func finish(adapter):
	var state={}
	for index in 1000:
		state=adapter.poll_shader_preparation()
		if state.done:return state
		await process_frame
	return state
func view(material):
	var viewport=SubViewport.new();viewport.size=Vector2i(64,64);viewport.own_world_3d=true;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
	var world=Node3D.new();viewport.add_child(world)
	var camera=Camera3D.new();world.add_child(camera);camera.position=Vector3(0,0,3);camera.look_at(Vector3.ZERO);camera.current=true
	var light=DirectionalLight3D.new();world.add_child(light);light.rotation_degrees=Vector3(-30,-20,0)
	var object=MeshInstance3D.new();object.mesh=BoxMesh.new();object.material_override=material;world.add_child(object)
	return viewport
func run():
	if DisplayServer.get_name()=="headless":print("SHADER_PREPARATION_REQUIRES_GPU");quit(2);return
	var coordinates=Frame.new(12.491258174555,41.889976986485)
	var source=ShaderMaterial.new();source.shader=load("res://roma_stone.gdshader");source.resource_name="Prepared stone";source.render_priority=4
	var texture_image=Image.create(4,4,false,Image.FORMAT_RGBA8);texture_image.fill(Color(.7,.5,.3))
	var texture=ImageTexture.create_from_image(texture_image);source.set_shader_parameter("stone",texture)
	var next_pass=StandardMaterial3D.new();next_pass.albedo_color=Color(.3,.4,.5);next_pass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;next_pass.albedo_color.a=.2;source.next_pass=next_pass
	var adapter=Materials.new(coordinates);adapter.profiling=true
	check(adapter.prepare_material_shaders(source),"Main-thread review collects shader and next-pass chain")
	check(adapter.shaders.size()==1,"Converted shader collection deduplicates reviewed paths")
	check(adapter.prepare_material_shaders(source) and adapter.shaders.size()==1,"Repeated source collection keeps one private converted shader")
	check(adapter.begin_shader_preparation(),"Worker preparation starts")
	check(adapter.adapt(source)==null,"Main-thread adaptation fails closed until preparation is polled ready")
	var state=await finish(adapter)
	check(state.done and not state.failed and state.compiled==1 and state.taskReclaimed,"Private shader compile completes and task is reclaimed")
	var prepared=adapter.adapt(source)
	check(prepared!=null,"Prepared shader can be adapted after exclusive worker handoff")
	var sync=Materials.new(coordinates);var synchronous=sync.adapt(source)
	check(synchronous!=null and prepared.shader.code==synchronous.shader.code,"Worker and synchronous converted shader code match")
	check(prepared.shader!=source.shader and prepared.shader!=synchronous.shader,"Prepared shader resource is private")
	check(prepared.get_shader_parameter("stone")==texture and synchronous.get_shader_parameter("stone")==texture,"Exact source texture identity survives both paths")
	check(prepared.render_priority==4 and prepared.resource_name==source.resource_name,"Material metadata survives preparation")
	check(prepared.next_pass!=source.next_pass and prepared.next_pass.albedo_color==source.next_pass.albedo_color,"Next-pass material remains independently adapted")
	var first=view(prepared);var second=view(synchronous)
	for index in 8:await process_frame
	await RenderingServer.frame_post_draw
	var first_image=first.get_texture().get_image();var second_image=second.get_texture().get_image()
	check(first_image!=null and second_image!=null and first_image.get_data()==second_image.get_data(),"Prepared and synchronous materials render identical GPU pixels")
	check(first_image.get_pixel(32,32).r>0.02,"Equivalence image contains visible shaded geometry")
	first.queue_free();second.queue_free()
	var changed=Materials.new(coordinates);check(changed.prepare_material_shaders(source) and changed.begin_shader_preparation(),"Separate preparation begins for source-edit guard")
	var original=source.shader.code;source.shader.code=original+"\n"
	var changed_state=await finish(changed)
	check(changed_state.done and changed.adapt(source)==null,"Changed source shader cannot publish a prepared conversion")
	source.shader.code=original
	var unreviewed=ShaderMaterial.new();unreviewed.shader=Shader.new();unreviewed.shader.code="shader_type spatial;void fragment(){ALBEDO=vec3(1.);}"
	var rejected=Materials.new(coordinates);check(not rejected.prepare_material_shaders(unreviewed),"Unreviewed shader fails before worker submission")
	var canceled=Materials.new(coordinates);check(canceled.prepare_material_shaders(source) and canceled.begin_shader_preparation(),"Cancelable preparation starts")
	canceled.cancel_shader_preparation();var canceled_state=await finish(canceled)
	check(canceled_state.done and canceled_state.cancelled and canceled_state.taskReclaimed and canceled.adapt(source)==null,"Canceled task is reclaimed and cannot hand off a shader")
	var orphan=Preparation.new();var private_shader=Shader.new();private_shader.code=original
	check(orphan.request([private_shader]),"Unpolled private shader task starts")
	var weak_owner=weakref(orphan);orphan.cancel();orphan=null;private_shader=null
	var release_deadline=Time.get_ticks_msec()+5000
	while weak_owner.get_ref()!=null and Time.get_ticks_msec()<release_deadline:await process_frame
	check(weak_owner.get_ref()==null,"Canceled unpolled task retains resources until completion then releases its owner")
	var empty=Materials.new(coordinates);check(empty.begin_shader_preparation(),"Empty shader collection starts without a task")
	check(empty.poll_shader_preparation().done,"Empty shader preparation is immediately ready")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"worker":state,"preparedMaterialProfile":adapter.operation_profile,"scope":"GPU private converted-shader worker preparation, exact shader/material/pixel equivalence, review/source-change rejection, cancellation and nonblocking task reclamation. Worker wall time includes renderer synchronization; no campaign budget acceptance."}
	FileAccess.open("res://evidence/terrain3d/m0c-shader-preparation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("SHADER_PREPARATION_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
