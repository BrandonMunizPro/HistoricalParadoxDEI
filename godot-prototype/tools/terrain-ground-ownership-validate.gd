extends SceneTree
const Ownership=preload("res://terrain_ground_ownership.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	if DisplayServer.get_name()=="headless":printerr("Ground ownership validation requires desktop GPU");quit(2);return
	var frame=Frame.new(12.491258174555,41.889976986485)
	var ground_code=preload("res://terrain_campaign_ground_shader.gd").decorate(FileAccess.get_file_as_string("res://terrain.gdshader"),preload("res://cartography_rollout.gd").new())
	var ground_material=ShaderMaterial.new();ground_material.shader=Shader.new();ground_material.shader.code=ground_code
	var adapter=preload("res://terrain_campaign_materials.gd").new(frame)
	var converted=adapter.adapt(ground_material)
	check(converted!=null and converted.shader.code==ground_code,"Full derived campaign ground retains its original kilometre mesh-local shader logic")
	check(ground_material.shader.code==ground_code and ground_material.shader.resource_path.is_empty(),"Derived ground review preserves source shader identity")
	var changed=preload("res://terrain_campaign_materials.gd").new(frame);changed.review.derivedGround.dependencies["res://terrain_campaign_ground_shader.gd"]="0".repeat(64)
	check(changed.adapt(ground_material)==null,"Changed ground construction fingerprint rejects adaptation")
	ground_material.shader.code+="\n// changed geometry"
	check(preload("res://terrain_campaign_materials.gd").new(frame).adapt(ground_material)==null,"Unreviewed runtime ground code cannot acquire mesh-local acceptance")
	var image=Image.create(8,8,false,Image.FORMAT_R8);image.fill(Color.WHITE)
	image.set_pixel(3,3,Color.BLACK);image.set_pixel(4,3,Color.BLACK)
	var bounds=Rect2(-256,-256,512,512);var ownership=Ownership.new()
	check(ownership.configure(frame,bounds,image),"Explicit binary ownership image configures privately")
	check(not ownership.configure(frame,bounds,image),"Ownership binding is single use")
	check(ownership.current(),"Private frame/image/texture ownership binding is current")
	image.fill(Color.BLACK)
	check(ownership.owns_local(Vector2(-200,-200)),"Caller image mutation cannot remove native ownership")
	check(not ownership.owns_local(Vector2(-32,-32)) and ownership.owns_local(Vector2(-96,-32)),"Explicit interior holes retain legacy ground")
	check(ownership.owns_local(Vector2(-256,-256)) and not ownership.owns_local(Vector2(256,0)) and not ownership.owns_local(Vector2(0,256)),"CPU coverage uses half-open pixel/bounds ownership")
	check(not ownership.owns_local(Vector2(NAN,0)),"Nonfinite points cannot acquire native ownership")
	var invalid=Image.create(1,1,false,Image.FORMAT_R8);invalid.fill(Color(.5,0,0))
	check(not Ownership.new().configure(frame,bounds,invalid),"Ambiguous fractional ownership rejects")
	var native_source=""
	if DisplayServer.get_name()!="headless":
		var viewport=SubViewport.new();viewport.size=Vector2i(256,256);viewport.own_world_3d=true;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
		var view=load("res://terrain3d_roma.tscn").instantiate();viewport.add_child(view);view.set_process(false)
		view.terrain.material=view.terrain.material.duplicate(true)
		for child in view.get_children():
			if child is CanvasLayer or child is Label3D:child.visible=false
			if child is WorldEnvironment:
				child.environment=child.environment.duplicate(true);child.environment.background_mode=Environment.BG_COLOR;child.environment.background_color=Color.MAGENTA
		view.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;view.camera.size=1024.;view.camera.position=Vector3(0,3000,0);view.camera.look_at(Vector3.ZERO,Vector3.FORWARD)
		native_source=RenderingServer.shader_get_code(view.terrain.material.get_shader_rid())
		var native_code=ownership.patch_shader(native_source,true)
		check(not native_code.is_empty(),"Generated native shader exposes the reviewed world-coordinate clipping point")
		# Diagnostic colours make depth ownership measurable independently of art.
		var end=native_code.rfind("}")
		native_code=native_code.substr(0,end)+"ALBEDO=vec3(0.,1.,0.);EMISSION=vec3(0.,1.,0.);\n"+native_code.substr(end)
		var native_shader=Shader.new();native_shader.code=native_code
		view.terrain.material.shader_override=native_shader;view.terrain.material.shader_override_enabled=true
		check(ownership.bind(view.terrain.material),"Same explicit ownership texture binds the actual Terrain3D material")
		var legacy_code="shader_type spatial;render_mode unshaded,cull_disabled;varying vec3 world_pos;void vertex(){world_pos=VERTEX;}void fragment(){ALBEDO=vec3(1.,0.,0.);}"
		var legacy_material=ShaderMaterial.new();legacy_material.shader=Shader.new();legacy_material.shader.code=ownership.patch_shader(legacy_code,false)
		check(ownership.bind(legacy_material),"Complementary legacy shader uses the identical ownership binding")
		var plane=MeshInstance3D.new();var origin=frame.local_to_legacy(Vector3.ZERO)
		var vertices=PackedVector3Array([origin+Vector3(-1,0,-1),origin+Vector3(1,0,-1),origin+Vector3(-1,0,1),origin+Vector3(1,0,1)])
		var arrays=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_INDEX]=PackedInt32Array([0,1,2,1,3,2])
		plane.mesh=ArrayMesh.new();plane.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays);plane.material_override=legacy_material
		plane.transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*1000.),Vector3(-origin.x*1000.,0,-origin.z*1000.));view.add_child(plane)
		for owner in ["native","legacy"]:
			plane.visible=owner=="legacy";view.terrain.visible=owner=="native"
			for index in 3:await process_frame;RenderingServer.force_draw()
			var isolated=viewport.get_texture().get_image();var isolated_wrong=0
			for y in 256:
				for x in 256:
					var point=Vector2((x+.5-128.)*4.,(y+.5-128.)*4.)
					var owns=ownership.owns_local(point) if owner=="native" else not ownership.owns_local(point)
					var color=isolated.get_pixel(x,y)
					var surface=color.g>.8 and color.r<.2 if owner=="native" else color.r>.8 and color.g<.2 and color.b<.2
					var background=color.r>.8 and color.g<.2 and color.b>.8
					if (owns and not surface) or (not owns and not background):isolated_wrong+=1
			check(isolated_wrong==0,"Isolated "+owner+" ground draws only its declared pixels; wrong="+str(isolated_wrong))
		plane.visible=true;view.terrain.visible=true
		for index in 8:await process_frame;RenderingServer.force_draw()
		var rendered=viewport.get_texture().get_image();var wrong=0;var native_pixels=0;var legacy_pixels=0
		for y in 256:
			for x in 256:
				var point=Vector2((x+.5-128.)*4.,(y+.5-128.)*4.)
				var color=rendered.get_pixel(x,y);var native=color.g>.8 and color.r<.2;var legacy=color.r>.8 and color.g<.2 and color.b<.2
				if native:native_pixels+=1
				if legacy:legacy_pixels+=1
				if (ownership.owns_local(point) and not native) or (not ownership.owns_local(point) and not legacy):wrong+=1
		check(wrong==0 and native_pixels>10000 and legacy_pixels>40000,"Every GPU pixel has its declared native/legacy owner, including holes and exterior: wrong="+str(wrong))
		check(rendered.save_png("res://evidence/terrain3d/ground-ownership.png")==OK,"Complementary ground ownership image captured")
		check(ownership.current(),"Rendering preserves the immutable ownership binding")
		viewport.free();await process_frame
	var preserved=ownership.mask.duplicate();ownership.mask.resize(4,16,Image.INTERPOLATE_NEAREST)
	check(not ownership.current() and not ownership.owns_local(Vector2(-200,-200)),"Changed image dimensions invalidate ownership despite equal byte count")
	ownership.mask=preserved
	check(ownership.current(),"Restored immutable coverage image retains its original binding")
	check(ownership.patch_shader("shader_type spatial;void fragment(){}",true).is_empty(),"Unsupported native world-coordinate contract rejects")
	frame.origin_revision+=1
	check(not ownership.current() and not ownership.owns_local(Vector2(-200,-200)),"Origin revision change invalidates local ground ownership")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Private binary complementary ground clipping, actual generated Terrain3D shader plus synthetic legacy ground, explicit interior holes and exterior. No regional coverage acceptance, real legacy ground bridge, seam blending or campaign publication."}
	FileAccess.open("res://evidence/terrain3d/m0c-ground-ownership.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("GROUND_OWNERSHIP_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
