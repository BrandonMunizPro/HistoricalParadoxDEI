extends SceneTree
const Base=preload("res://campaign_continuous_base.gd")
const Sources=preload("res://campaign_continuous_sources.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var checks=0
var failures=[]
var out=""
func _initialize():call_deferred("run")
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func finish(extra):
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"details":extra}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true))
	print("CONTINUOUS_BASE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
func run():
	out="res://evidence/terrain3d/continuous-base/"+Time.get_datetime_string_from_system().replace(":","-")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var manifest=JSON.parse_string(FileAccess.get_file_as_string(Base.ROOT+"manifest.json"))
	var source=Sources.new();source.configure_continuous(manifest.sourceSections)
	var maximum=0.
	for p in manifest.verificationSamples:
		var expected=source.ground_height(p[3],p[4]);maximum=maxf(maximum,absf(p[2]-expected))
		check(absf(p[2]-expected)<.01,"Independent source/overview sample agrees at "+str([p[0],p[1]]))
	check(manifest.sourceSections.size()==25,"All 25 original source sections are represented")
	var records=JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-presentation.json")).records
	check(records.size()==manifest.settlementIdentities.size(),"Complete settlement census retained")
	for i in records.size():
		var r=records[i];var saved=manifest.settlementIdentities[i]
		check(saved.id==r.id and saved.lon==r.lon and saved.lat==r.lat and saved.approved==r.approved,"Original identity/coordinate/approval retained: "+r.id)
	if "--source-only" in OS.get_cmdline_user_args():finish({"scope":"Independent source/overview and settlement census only","maximumSourceDifferenceMetres":maximum});return
	root.size=Vector2i(1280,800);root.gui_disable_input=true
	var view=Base.new();root.add_child(view);check(view.base_ready,"Continuous native base initializes: "+view.last_error)
	if not view.base_ready:await view.prepare_close();view.free();finish({"scope":"Failed native initialization"});return
	check(view.marker_root.get_child_count()==records.filter(func(r):return r.approved).size(),"Only original approved campaign identities receive base labels")
	var camera=Camera3D.new();root.add_child(camera);camera.current=false;camera.fov=42.;camera.near=.003;camera.far=20000.
	var route=[[15.305,37.854,2.],[15.65,38.1,2.],[16.25,39.3,2.],[13.7,42.5,2.],[-4.,40.,2.],[28.5,38.5,800.],[30.5,30.5,800.],[13.5,41.5,5200.]]
	if "--overview-only" in OS.get_cmdline_user_args():route=[[13.5,41.5,1500.],[28.5,38.5,800.],[30.5,30.5,800.],[13.5,41.5,5200.]]
	var count=0
	for p in route:
		var target=Vector3(Frame.project_precise(p[0],p[1])[0],source.height_metres(p[0],p[1])*.001,Frame.project_precise(p[0],p[1])[1])
		camera.position=target+Vector3(0,sin(deg_to_rad(48.)),cos(deg_to_rad(48.))).rotated(Vector3.UP,deg_to_rad(70.))*p[2];camera.look_at(target)
		check(view.synchronize(camera,p[0],p[1],p[2]),"Campaign camera syncs at "+str(p))
		if p[2]<12.:
			var prior=view.completed_windows;var deadline=Time.get_ticks_msec()+120000
			while view.completed_windows==prior and Time.get_ticks_msec()<deadline:
				await process_frame;view.synchronize(camera,p[0],p[1],p[2])
			check(view.worker==null and view.completed_windows>prior,"Native 100 m window completes at "+str(p))
			check(view.terrain.data.get_regions_active().size()==4,"Native allocation bounded to four 256-node regions")
			check(view.terrain.transform==Transform3D.IDENTITY and view.terrain.vertex_spacing==100.,"Terrain3D remains identity/metres")
			var edge_maximum=0.
			for axis in 2:
				for sign_value in [-1.,1.]:
					for step in range(-7,8):
						var point=Vector3(sign_value*Base.CORE,0,step*3200.) if axis==0 else Vector3(step*3200.,0,sign_value*Base.CORE)
						var h=view.terrain.data.get_surface_height(point);var expected=view.overview_height(view.active_anchor.x+point.x,view.active_anchor.y+point.z)
						edge_maximum=maxf(edge_maximum,absf(h-expected))
			check(edge_maximum<.002,"Native/overview ownership edge matches same height field: "+str(edge_maximum))
			var local=view.frame.geo_to_local(p[0],p[1]);var native_pixel=view.camera.unproject_position(local);var campaign_pixel=camera.unproject_position(target)
			# Compare the same geographic point including source height, not sea level.
			local.y=target.y*1000.;native_pixel=view.camera.unproject_position(local)
			check(native_pixel.distance_to(campaign_pixel)<.2,"Rebased native/campaign camera projections match")
		check(view.surface_authority.sample_surface(p[0],p[1]).status=="ready","Shared private surface available through route")
		for warm in 3:await process_frame
		RenderingServer.force_draw();count+=1;var picture=root.get_texture().get_image();picture.save_png(out+"route-"+str(count)+".png")
		if p[2]>=12.:
			var color=picture.get_pixel(picture.get_width()/2,picture.get_height()/2)
			check(color.g>color.b*1.1 and color.r>color.b*.9,"Actual overview center pixel contains visible land: "+str(color))
	var metrics=view.window_metrics.duplicate(true)
	view.request_window(35.,35.);check(view.worker!=null,"Cancellation witness starts pending native work")
	await view.prepare_close();check(view.worker==null and not view.base_ready,"Close cooperatively cancels/drains native worker")
	view.free();await process_frame
	finish({"scope":"Shared visual substrate GPU/camera/native-window/edge/cancellation proof; not campaign gameplay publication or fine regional seam certification","gpu":RenderingServer.get_video_adapter_name(),"maximumSourceDifferenceMetres":maximum,"windows":metrics})
