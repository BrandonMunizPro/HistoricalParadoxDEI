extends SceneTree
const Bridge=preload("res://terrain_campaign_camera.gd")
const Authority=preload("res://terrain_surface_authority.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Legacy=preload("res://terrain_legacy_provider.gd")
var checks=0
var failures=[]
var worst=0.
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var frame=Frame.new(12.491258174554883,41.8899769864849);var service=Authority.new(frame)
	service.register_provider("legacy",Legacy.new(func(_lon,_lat):return .03),true)
	var bridge=Bridge.new(service)
	var source_view=SubViewport.new();source_view.size=Vector2i(1280,720);source_view.own_world_3d=true;root.add_child(source_view)
	var native_view=SubViewport.new();native_view.size=Vector2i(960,540);native_view.own_world_3d=true;root.add_child(native_view)
	var source=Camera3D.new();source_view.add_child(source);source.current=true
	var native=Camera3D.new();native_view.add_child(native);native.current=true
	var anchor=frame.local_to_legacy(Vector3.ZERO)
	source.position=anchor+Vector3(.04,.08,.12);source.look_at(anchor+Vector3(0,.03,0))
	source.near=.003;source.far=500.;source.fov=42.;source.size=.05
	source.h_offset=.002;source.v_offset=-.001;source.frustum_offset=Vector2(.005,-.003)
	for projection in [Camera3D.PROJECTION_PERSPECTIVE,Camera3D.PROJECTION_ORTHOGONAL,Camera3D.PROJECTION_FRUSTUM]:
		for aspect in [Camera3D.KEEP_WIDTH,Camera3D.KEEP_HEIGHT]:
			source.projection=projection;source.keep_aspect=aspect
			var unchanged=bridge.signature(source)
			check(bridge.sync(source,native),"Campaign camera synchronizes projection/aspect mode")
			check(bridge.signature(source)==unchanged,"Native synchronization never modifies source camera")
			check(abs(native.near-source.near*1000.)<.0001 and abs(native.far-source.far*1000.)<.1,"Clip planes convert from kilometres to metres")
			for x in range(-2,3):
				for z in range(-2,3):
					var point=anchor+Vector3(x*.012,.025,z*.012)
					var a=source.unproject_position(point);var b=native.unproject_position(frame.legacy_to_local(point))*Vector2(1280,720)/Vector2(960,540)
					var error=a.distance_to(b);worst=maxf(worst,error)
					check(error<.75,"Native screen projection preserves campaign marker placement")
			for point in [Vector2(256,144),Vector2(640,360),Vector2(1024,504)]:
				var ray=bridge.legacy_ray(point)
				check(ray!=null and ray.origin_km.distance_to(source.project_ray_origin(point))<.00002,"Picking ray origin survives unit/frame conversion")
				check(ray!=null and ray.direction.distance_to(source.project_ray_normal(point))<.0001,"Picking ray direction survives unit/frame conversion")
	var prepared=bridge.prepare(source,native_view)
	source.position.x+=.001
	check(not bridge.commit(native,prepared,frame),"Moved source cannot commit a stale prepared camera")
	check(bridge.map_screen_position(Vector2(640,360))==null,"Stale camera binding cannot pick")
	check(bridge.sync(source,native),"New source pose can synchronize")
	native_view.size=Vector2i(1000,540)
	check(not bridge.sync(source,native),"Aspect mismatch blocks publication instead of stretching picking")
	native_view.size=Vector2i(960,540)
	source.attributes=CameraAttributesPractical.new()
	check(bridge.prepare(source,native_view).is_empty(),"Unit-dependent camera attributes require explicit adaptation")
	source.attributes=null
	var next=frame.rebased(frame.origin_lon+.001,frame.origin_lat)
	prepared=bridge.prepare(source,native_view,next)
	check(not bridge.commit(native,prepared,frame),"Prepared new-origin camera cannot commit under old frame")
	check(service.publish_frame(next,func():return bridge.commit(native,prepared,next)),"Prepared camera can commit within authority origin transaction")
	check(bridge.legacy_ray(Vector2(640,360))!=null,"Picking resumes under the coherently committed new frame")
	native.position.x+=1.
	check(bridge.legacy_ray(Vector2(640,360))==null,"Externally changed native camera cannot return stale picking rays")
	check(bridge.sync(source,native),"Camera synchronization recovers after an external pose change")
	check(bridge.legacy_ray(Vector2(NAN,0))==null,"Nonfinite input cannot produce a picking ray")
	check(not bridge.sync(source,null),"Missing native camera fails without dereferencing it")
	check(not bridge.commit(native,{},frame),"Incomplete camera transaction cannot mutate the native camera")
	check(not bridge.commit(native,{},null),"Missing expected frame fails explicitly")
	var native_fixture=false
	if OS.get_cmdline_user_args().has("--native"):
		root.size=Vector2i(960,540)
		var view=load("res://terrain3d_roma.tscn").instantiate();root.add_child(view);view.set_process(false);view.set_process_unhandled_input(false)
		for child in view.get_children():
			if child is Label3D:child.visible=false
		var actual=Bridge.new(view.surface_authority);var actual_frame=view.surface_authority.frame
		var height=view.terrain.data.get_height(Vector3.ZERO);var origin=actual_frame.local_to_legacy(Vector3.ZERO)
		source.projection=Camera3D.PROJECTION_PERSPECTIVE;source.h_offset=0.;source.v_offset=0.;source.frustum_offset=Vector2.ZERO
		source.position=origin+Vector3(.04,height*.001+.04,.06);source.look_at(origin+Vector3(0,height*.001,0))
		check(actual.sync(source,view.camera),"Campaign camera bridge synchronizes the real cold-loaded native terrain camera")
		var src_pixel=source.unproject_position(actual_frame.local_to_legacy(Vector3(0,height,0)))
		var dst_pixel=view.camera.unproject_position(Vector3(0,height,0))*actual.binding.source_size/actual.binding.target_size
		worst=maxf(worst,src_pixel.distance_to(dst_pixel))
		check(src_pixel.distance_to(dst_pixel)<.75,"Actual native terrain anchor preserves source screen placement")
		check(actual.legacy_ray(Vector2(640,360))!=null,"Actual native camera exposes a legacy-space picking ray")
		for index in 8:await process_frame;RenderingServer.force_draw()
		check(root.get_texture().get_image().save_png("res://evidence/terrain3d/native-campaign-camera.png")==OK,"Native camera rendering evidence captured")
		native_fixture=true;view.free();await process_frame
	source.free()
	check(bridge.legacy_ray(Vector2(640,360))==null,"Released source camera cannot be used for picking")
	source_view.free();native_view.free();await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"maximumProjectionErrorPixels":worst,"nativeTerrainFixture":native_fixture,"scope":"M0C.3 camera projection/picking boundary across kilometre/metre frames; synthetic projections and optional cold-loaded native terrain. Not native campaign viewport attachment, material parity or a region cutover"}
	FileAccess.open("res://evidence/terrain3d/m0c-camera.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("TERRAIN_CAMERA_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
