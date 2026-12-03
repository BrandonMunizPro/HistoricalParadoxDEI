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
func texture(width,height,color):
	var pixels=Image.create(width,height,false,Image.FORMAT_RGBAF);pixels.fill(color);return ImageTexture.create_from_image(pixels)
func viewport():
	var result=SubViewport.new();result.size=Vector2i(192,192);result.own_world_3d=true;result.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(result)
	var environment=WorldEnvironment.new();var settings=Environment.new();settings.background_mode=Environment.BG_COLOR;settings.background_color=Color.MAGENTA;settings.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;settings.ambient_light_color=Color.WHITE;settings.ambient_light_energy=.8;environment.environment=settings;result.add_child(environment)
	var sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-55,25,0);result.add_child(sun);return result
func flat_strip(origin,rock=false):
	var arrays=[];arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=PackedVector3Array([origin+Vector3(-.15,0,-.04),origin+Vector3(.15,0,-.04),origin+Vector3(-.15,0,.12),origin+Vector3(.15,0,.12)])
	var normal=Vector3(0,.8,.6) if rock else Vector3.UP;var style=Color(0,1,1) if rock else Color(1,0,1)
	arrays[Mesh.ARRAY_NORMAL]=PackedVector3Array([normal,normal,normal,normal])
	arrays[Mesh.ARRAY_COLOR]=PackedColorArray([style,style,style,style])
	arrays[Mesh.ARRAY_TEX_UV]=PackedVector2Array([Vector2(0,-.04),Vector2(.3,-.04),Vector2(0,.12),Vector2(.3,.12)])
	arrays[Mesh.ARRAY_INDEX]=PackedInt32Array([0,1,2,1,3,2]);var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays);return mesh
func configure_material(material,origin,encoded):
	material.set_shader_parameter("sand_texture",texture(4,4,Color(.4,.4,.35,1)));material.set_shader_parameter("ground_texture",texture(4,4,Color(.3,.4,.25,1)));material.set_shader_parameter("rock_texture",texture(4,4,Color(.4,.4,.4,1)))
	if not encoded:
		material.set_shader_parameter("focus_coast_enabled",true);material.set_shader_parameter("focus_coast_streamed",false)
		material.set_shader_parameter("focus_coast_bounds",Vector4(origin.x-.5,origin.z-.5,1.,1.));material.set_shader_parameter("focus_coast_coverage",texture(4,4,Color.WHITE));material.set_shader_parameter("focus_coast_distance",texture(4,4,Color(0,0,1,0)))
	else:
		material.set_shader_parameter("focus_coast_enabled",false);material.set_shader_parameter("coast_baseline_enabled",true)
		material.set_shader_parameter("coast_baseline_page_origin",Vector2(floor(origin.x/16.)-1.,floor(origin.z/16.)-1.))
		material.set_shader_parameter("coast_baseline_pages",texture(3,3,Color(1,0,0,0)))
		material.set_shader_parameter("coast_baseline_cells",texture(32,32,Color(0,1,0,0)))
		material.set_shader_parameter("coast_baseline_indices",texture(1,1,Color(0,0,0,0)))
		var pixels=Image.create(3,1,false,Image.FORMAT_RGBAF);pixels.set_pixel(0,0,Color(origin.x-.15,origin.z,origin.x+.15,origin.z));pixels.set_pixel(1,0,Color(0,1,0,.3));pixels.set_pixel(2,0,Color(1,0,0,0));material.set_shader_parameter("coast_baseline_segments",ImageTexture.create_from_image(pixels))
func run():
	if DisplayServer.get_name()=="headless":printerr("Coast shader validation requires GPU");quit(2);return
	var frame=Frame.new(12.491258174555,41.889976986485);var origin=frame.local_to_legacy(Vector3.ZERO)
	var old_view=viewport();var new_view=viewport()
	var old_camera=Camera3D.new();old_view.add_child(old_camera);old_camera.current=true;old_camera.near=.001;old_camera.far=100.;old_camera.position=origin+Vector3(.015,.16,.20);old_camera.look_at(origin)
	var new_camera=Camera3D.new();new_view.add_child(new_camera);new_camera.current=true;new_camera.near=1.;new_camera.far=100000.;new_camera.transform=Transform3D(old_camera.basis,frame.legacy_to_local(old_camera.position))
	var native_transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*1000.),Vector3(-origin.x*1000.,0,-origin.z*1000.))
	for kind in ["beach","rock","surf","encoded"]:
		var source=ShaderMaterial.new()
		if kind=="encoded":source.shader=Shader.new();source.shader.code=preload("res://coast_baseline.gd").decorate_beach(FileAccess.get_file_as_string("res://coastal_beach.gdshader"))
		else:source.shader=load("res://coastal_"+("beach" if kind=="rock" else kind)+".gdshader")
		var original_code=source.shader.code;configure_material(source,origin,kind=="encoded")
		if kind=="rock":source.set_shader_parameter("focus_coast_streamed",true)
		var adapter=Materials.new(frame);var converted=adapter.adapt(source)
		check(converted!=null,"Reviewed coast material adapts: "+kind)
		if converted==null:continue
		var old_node;var new_node
		if kind=="encoded":
			var builder=preload("res://coast_baseline.gd").new(null,null)
			var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.use_custom_data=true;mm.mesh=builder.strip();mm.instance_count=1
			mm.buffer=PackedFloat32Array([origin.x-.15,origin.z,origin.x+.15,origin.z,0,1,0,.3,1,0,0,0,.5,.75,.5,.75,1,0,1,0])
			mm.custom_aabb=AABB(origin+Vector3(-.3,-.05,-.2),Vector3(.6,.1,.4))
			old_node=MultiMeshInstance3D.new();new_node=MultiMeshInstance3D.new();old_node.multimesh=mm;new_node.multimesh=mm
			check(old_node.multimesh==new_node.multimesh,"Encoded coast instance asset is shared without rewriting source data")
		else:
			old_node=MeshInstance3D.new();new_node=MeshInstance3D.new();old_node.mesh=flat_strip(origin,kind=="rock");new_node.mesh=old_node.mesh
		old_node.material_override=source;new_node.material_override=converted
		if kind=="encoded":
			var bounds=old_node.multimesh.custom_aabb
			new_node.custom_aabb=AABB(frame.legacy_to_local(bounds.position),bounds.size*1000.)
		else:new_node.transform=native_transform
		old_view.add_child(old_node);new_view.add_child(new_node)
		if kind=="encoded":
			var ordinary=preload("res://terrain_campaign_actors.gd").new(frame)
			check(not ordinary.prepare({"encoded":old_node}),"General actor conversion rejects encoded coast matrices before spatial scaling")
		for clock in [0.,17.5]:
			source.set_shader_parameter("water_time",clock);var updates=adapter.plan_updates(true);check(updates!=null,"Coast clock remains compatible: "+kind)
			if updates!=null:adapter.apply_updates(updates)
			for index in 4:await process_frame;RenderingServer.force_draw()
			var before=old_view.get_texture().get_image();var after=new_view.get_texture().get_image();var total=0.;var maximum=0.;var visible=0;var outliers=0
			for y in 176:
				for x in 176:
					var a=before.get_pixel(x+8,y+8);var b=after.get_pixel(x+8,y+8);var error=maxf(abs(a.r-b.r),maxf(abs(a.g-b.g),abs(a.b-b.b)))
					total+=error;maximum=maxf(maximum,error)
					if a.g>.05:visible+=1
					if error>.1:outliers+=1
			var mean=total/(176.*176.)
			comparisons.append({"kind":kind,"clock":clock,"meanColorError":mean,"maximumColorError":maximum,"visiblePixels":visible,"outliersAbove01":outliers})
			check(visible>(500 if kind=="surf" else 1000) and mean<.001 and outliers<=8,"Legacy/native coast pixels agree: "+kind+" mean="+str(mean)+" visible="+str(visible)+" outliers="+str(outliers))
		check(source.shader.code==original_code,"Coast source shader is unchanged: "+kind)
		old_node.free();new_node.free();await process_frame
	old_view.free();new_view.free();await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"comparisons":comparisons,"scope":"Paired GPU local beach/surf and fixed encoded-matrix coast conversion with synthetic catalog/instance data. Shared immutable instance asset; no full campaign coast ownership, visual acceptance or publication."}
	FileAccess.open("res://evidence/terrain3d/m0c-coast-shader.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("COAST_SHADER_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
