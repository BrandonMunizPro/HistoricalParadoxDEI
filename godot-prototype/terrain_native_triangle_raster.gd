extends RefCounted
## Private full-window proof capture. Provider must be prepared, not yet verified.
const Probe=preload("res://terrain_rendered_boundary_probe.gd")
func certify(view,viewport,provider,hidden:Array,output_dir:String):
	if not provider.geometry_current() or provider.is_ready() or view.terrain.can_process():return {"completed":false,"reason":"Fresh frozen triangle candidate required"}
	var target=view.terrain.material;var code=Probe.instrument(RenderingServer.shader_get_code(target.get_shader_rid()),true)
	if code.is_empty():return {"completed":false,"reason":"Native vertex contract unavailable"}
	var saved={"override":target.shader_override,"enabled":target.shader_override_enabled,"parameters":target.get("_shader_parameters").duplicate(),"size":viewport.size,"msaa_3d":viewport.msaa_3d,"screen_space_aa":viewport.screen_space_aa,"use_taa":viewport.use_taa,"use_debanding":viewport.use_debanding,"scaling_3d_scale":viewport.scaling_3d_scale,"scaling_3d_mode":viewport.scaling_3d_mode,"update":viewport.render_target_update_mode}
	var camera=viewport.get_camera_3d();var lod=view.terrain.get_camera();var visibility=[]
	for node in hidden:
		if is_instance_valid(node):visibility.append([node,node.visible]);node.visible=false
	var rect=provider.rect;viewport.size=Vector2i(roundi(rect.size.x),roundi(rect.size.y));viewport.msaa_3d=Viewport.MSAA_DISABLED;viewport.screen_space_aa=Viewport.SCREEN_SPACE_AA_DISABLED;viewport.use_taa=false;viewport.use_debanding=false;viewport.scaling_3d_scale=1.;viewport.scaling_3d_mode=Viewport.SCALING_3D_MODE_BILINEAR;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var probe_camera=Camera3D.new();view.add_child(probe_camera);probe_camera.projection=Camera3D.PROJECTION_ORTHOGONAL;probe_camera.keep_aspect=Camera3D.KEEP_HEIGHT;probe_camera.size=rect.size.y;probe_camera.near=.5;probe_camera.far=8192.
	var center=rect.get_center();probe_camera.position=Vector3(center.x,2048,center.y);probe_camera.look_at(Vector3(center.x,0,center.y),Vector3.FORWARD)
	var environment=Environment.new();environment.background_mode=Environment.BG_COLOR;environment.background_color=Color.WHITE;environment.tonemap_mode=Environment.TONE_MAPPER_LINEAR;probe_camera.environment=environment;probe_camera.make_current();view.terrain.set_camera(lod)
	var shader=Shader.new();shader.code=code;target.shader_override=shader;target.shader_override_enabled=true
	var probe=Probe.new();var images=[];var written=true
	for mode in 2:
		target.set_shader_param("migration_probe_mode",mode);var image=await probe.capture(viewport,100 if mode==0 else 0);images.append(image);written=written and image.save_png(output_dir.path_join("interior-native-"+str(mode)+".png"))==OK
	target.shader_override=saved.override;target.shader_override_enabled=saved.enabled;target.set("_shader_parameters",saved.parameters);camera.make_current();view.terrain.set_camera(lod);probe_camera.free()
	for property in ["size","msaa_3d","screen_space_aa","use_taa","use_debanding","scaling_3d_scale","scaling_3d_mode"]:viewport.set(property,saved[property])
	viewport.render_target_update_mode=saved.update
	for row in visibility:row[0].visible=row[1]
	var samples=[];var missing=0
	for y in range(0,roundi(rect.size.y),4):
		for x in range(0,roundi(rect.size.x),4):
			var point=Vector3(rect.position.x+x+.5,0,rect.position.y+y+.5);var height=Probe.height(images[0],x,y);var value=provider.index.sample(point)
			if not is_finite(height) or not value.ready:missing+=1;continue
			var sample={"point":point,"height":height};var same=value.minimumBarycentric>.01
			for delta in [Vector3(1,0,0),Vector3(0,0,1),Vector3(1,0,1)]:
				var other=provider.index.sample(point+delta)
				if not other.ready or other.triangle!=value.triangle or other.minimumBarycentric<=.01:same=false
			if same:sample["normal"]=Probe.normal(images[1],x,y)
			samples.append(sample)
	var restored=provider.geometry_current() and target.shader_override==saved.override and target.shader_override_enabled==saved.enabled and target.get("_shader_parameters")==saved.parameters and viewport.get_camera_3d()==camera and view.terrain.get_camera()==lod
	for property in ["size","msaa_3d","screen_space_aa","use_taa","use_debanding","scaling_3d_scale","scaling_3d_mode"]:restored=restored and viewport.get(property)==saved[property]
	for row in visibility:restored=restored and row[0].visible==row[1]
	var verified=written and restored and missing==0 and provider.verify_raster_samples(samples)
	var report={"completed":verified,"restored":restored,"missingSamples":missing,"samples":samples.size(),"certificate":provider.certificate.duplicate(true),"reason":provider.last_error,"eligibleForPublication":false,"scope":"Actual frozen campaign native shader and original LOD camera; all-cell interior verification before private authored contacts."}
	FileAccess.open(output_dir.path_join("triangle-certificate.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"  "));return report
