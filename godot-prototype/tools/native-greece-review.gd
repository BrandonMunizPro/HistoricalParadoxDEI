extends SceneTree
var out="res://evidence/terrain3d/native-greece/review-2/"
var reference=""
var failures=[]
var checks=0
var comparison_pose={}
func _initialize():call_deferred("run")
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func settle(view):
	var deadline=Time.get_ticks_msec()+120000;var stable=0
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if view.detail_world.visible_detail_ready() else 0
		if stable>=6:break
	check(stable>=6,"Original Western Greek scenery producers settle: "+view.review_title)
func capture(name):
	for i in 12:await process_frame
	RenderingServer.force_draw();check(root.get_texture().get_image().save_png(out+name+".png")==OK,"Actual GPU capture "+name)
func closed_coast(view):
	var m=view.patches[0];var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/patraic-gulf-v1/coast/rings.json"))
	var count=0;var mismatches=0
	for y in range(100,int(m.imageSize[1])-100,61):
		for x in range(100,int(m.imageSize[0])-100,53):
			var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var expected=false
			for ring in data.rings:
				if closed_contains(p.x,p.z,ring.points):expected=true;break
			var h=view.patch_nodes[0].data.get_surface_height(p)
			if absf(h)<.1:continue
			var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
			if sample.status!="ready" or (sample.land_or_water=="land")!=expected:mismatches+=1
			count+=1
	check(count>6000 and mismatches==0,"Original closed Patraic Gulf rings match actual native coast queries")
	return {"samples":count,"mismatches":mismatches,"predicate":"Independent scalar float64 even-odd original rings; avoid float32 polygon vertex collapse"}
func contacts(view):
	var count=0;var maximum=0.
	for group in [view.detail_world.scenery.roots,view.detail_world.scenery.local_roots]:
		for cell in group.values():
			if not cell.visible:continue
			for node in cell.get_children():
				for i in range(0,node.multimesh.instance_count,37):
					var p=node.global_transform*node.multimesh.get_instance_transform(i).origin;var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
					check(sample.status=="ready" and sample.land_or_water=="land","Original Western Greek scenery stays on native land")
					maximum=maxf(maximum,absf(sample.elevation_metres-p.y));count+=1
	check(count>50 and maximum<.03,"Original Western Greek scenery agrees with actual native height")
	return {"samples":count,"maximumErrorMetres":maximum}
func original_reference():
	if not reference.is_empty():check(DirAccess.copy_absolute(reference,out+"original-patraic-reference.png")==OK,"Retain actual original Patraic Gulf comparison");return
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world);world.capture_done=true;world.focus=Vector2(comparison_pose.lon,comparison_pose.lat);world.goal_focus=world.focus;world.distance=comparison_pose.distanceMetres*.001;world.goal_distance=world.distance;world.yaw=comparison_pose.yaw;world.view_yaw=world.yaw;world.pitch=comparison_pose.pitch;world.view_pitch=world.pitch;world.queue_tiles()
	var deadline=Time.get_ticks_msec()+180000;var stable=0
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if world.is_settled() else 0
		if stable>=6:break
	check(stable>=6,"Actual original Patraic Gulf reference settles");world.set_process(false)
	while world.scenery.busy or world.river_building or world.settlements.busy:await process_frame
	# Freeze the original renderer at the exact final native geographic bookmark
	# and range, preserving each renderer's own source elevation at that point.
	var target=world.project(comparison_pose.lon,comparison_pose.lat);target.y=world.elevation(comparison_pose.lon,comparison_pose.lat);var distance_km=comparison_pose.distanceMetres*.001
	var direction=Vector3(0,sin(deg_to_rad(comparison_pose.pitch)),cos(deg_to_rad(comparison_pose.pitch))).rotated(Vector3.UP,deg_to_rad(comparison_pose.yaw));world.camera.position=target+direction*distance_km;world.camera.look_at(target);world.camera.fov=42.;world.camera.near=maxf(.003,distance_km*.025)
	await capture("original-patraic-reference");world.free();for i in 6:await process_frame
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.trim_prefix("--out=")
		if arg.begins_with("--reference="):reference=arg.trim_prefix("--reference=")
	assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_greece.tscn").instantiate();root.add_child(view);check(view.native_ready and view.detail_world.prepared,"Western Greek original presentation initializes")
	if not view.native_ready:await view.prepare_close();view.free();quit(1);return
	check(view.marker_records.size()==61 and view.detail_world.catana_instances==0,"Exactly 61 original Western Greek identities retained without an out-of-area city")
	check(view.patch_nodes[0].vertex_spacing==8. and view.patch_nodes[0].data.get_regions_active().size()==6 and view.patch_nodes[0].transform==Transform3D.IDENTITY,"Actual native 8 m Patraic Gulf geometry uses identity metre transform")
	check(view.patch_nodes[0].ocean_enabled,"Native close ocean is enabled on Patraic Gulf coast")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1,"All Western Greek presentation clients share exactly one private authority")
	check(view.review_title.contains("rocky") and view.focus.y>=16. and view.focus.y<=120. and view.patch_nodes[0].data.get_control_base_id(view.focus)!=1,"Opening bookmark is an actual raised original rocky coast")
	var geo=view.frame.local_to_geo(view.focus);comparison_pose={"lon":geo.lon,"lat":geo.lat,"distanceMetres":view.distance,"pitch":view.pitch,"yaw":view.yaw,"fov":42.}
	check(view.patch_nodes[0].ocean_material.get_shader_parameter("regional_shore_type")!=null,"Derived ocean retains original rocky/sandy field")
	check(view.parent_terrain.data.get_regions_active().size()==16 and view.parent_terrain.transform==Transform3D.IDENTITY,"Bounded original Greek parent uses actual native metre geometry")
	var coast=closed_coast(view);await settle(view);var source_contacts=contacts(view);await capture("patraic-native-coast")
	check(view.detail_world.native_trees.active_count>0 and view.detail_world.native_trees.active_count<=256,"Western Greek original tree anchors use bounded real native instances")
	view.inspect_beach();await settle(view)
	check(view.patch_nodes[0].data.get_control_base_id(view.focus)==1 and not view.patch_nodes[0].data.get_control_auto(view.focus) and view.patch_nodes[0].data.get_control_blend(view.focus)<.5,"Gulf beach bookmark uses actual visible native sand controls")
	check(view.focus.y>0. and view.focus.y<12.,"Gulf beach bookmark is a low original sandy shore")
	var beach_geo=view.frame.local_to_geo(view.focus);var beach_pose={"lon":beach_geo.lon,"lat":beach_geo.lat,"distanceMetres":view.distance,"pitch":view.pitch,"yaw":view.yaw,"fov":42.}
	await capture("patraic-native-sand")
	for entry in [["patrae-native-original",func():view.visit_name("Patrae")],["naupactus-native-original",func():view.visit_name("Naupactus")],["corinth-native-original",func():view.visit_name("Corinth")],["sparta-native-original",func():view.visit_name("Sparta")]]:
		entry[1].call();await settle(view);await capture(entry[0])
	view.inspect_island();await capture("western-greece-native-overview");check(view.parent_terrain.ocean_enabled and not view.patch_nodes[0].ocean_enabled,"Western Greek regional view uses parent ocean")
	await view.prepare_close();view.free();for i in 6:await process_frame
	await original_reference()
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"closedCoast":coast,"beachPose":beach_pose,"comparisonPose":comparison_pose,"sceneryContacts":source_contacts,"originalComparisonSha256":FileAccess.get_sha256(out+"original-patraic-reference.png"),"scope":"Actual native Western Greek coast, original Greek relief, rocky/sandy controls, original identities/scenery and shared visible surface authority. Private visual consumer, not gameplay or bank-contact cutover."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_GREECE_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)

func closed_contains(x,z,points):
	# Retain original JSON scalar precision. PackedVector2Array collapses near
	# coincident original ring vertices and misclassifies one inland sample.
	var inside=false;var j=points.size()-1
	for i in points.size():
		var a=points[j];var b=points[i]
		if (a[1]>z)!=(b[1]>z) and x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0]:inside=not inside
		j=i
	return inside
