extends "res://tools/native-west-anatolia-review.gd"
var climate_probes=[]
func original_egypt_reference(name):
	if not reference.is_empty():check(DirAccess.copy_absolute(reference,out+"original-ephesus-reference.png")==OK,"Retain actual original Ephesus/Kusadasi comparison");return
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world);world.capture_done=true;world.focus=Vector2(comparison_pose.lon,comparison_pose.lat);world.goal_focus=world.focus;world.distance=comparison_pose.distanceMetres*.001;world.goal_distance=world.distance;world.yaw=comparison_pose.yaw;world.view_yaw=world.yaw;world.pitch=comparison_pose.pitch;world.view_pitch=world.pitch;world.queue_tiles()
	var deadline=Time.get_ticks_msec()+180000;var stable=0
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if world.is_settled() else 0
		if stable>=6:break
	check(stable>=6,"Actual original Ephesus/Kusadasi reference settles");world.set_process(false)
	while world.scenery.busy or world.river_building or world.settlements.busy:await process_frame
	# Freeze the original renderer at the exact final native geographic bookmark
	# and range, preserving each renderer's own source elevation at that point.
	var target=world.project(comparison_pose.lon,comparison_pose.lat);target.y=world.elevation(comparison_pose.lon,comparison_pose.lat);var distance_km=comparison_pose.distanceMetres*.001
	var direction=Vector3(0,sin(deg_to_rad(comparison_pose.pitch)),cos(deg_to_rad(comparison_pose.pitch))).rotated(Vector3.UP,deg_to_rad(comparison_pose.yaw));world.camera.position=target+direction*distance_km;world.camera.look_at(target);world.camera.fov=42.;world.camera.near=maxf(.003,distance_km*.025)

	for probe in climate_probes:
		var actual=world.presentation.climate(probe.lon,probe.lat);var expected=Color(probe.colour[0],probe.colour[1],probe.colour[2],probe.colour[3]);check(absf(actual.g-expected.g)<.00001 and absf(actual.b-expected.b)<.00001 and absf(actual.a-expected.a)<.00001,"Original and native Egypt scenery retain the same alluvium climate")
	await capture(name);world.free();for i in 6:await process_frame
func native_checks(view):
	var counts=[]
	for i in 2:
		var m=view.patches[i];var rings=JSON.parse_string(FileAccess.get_file_as_string(m.originalFineDirectory+"coast/rings.json")).rings;var samples=0;var errors=0
		for y in range(100,int(m.imageSize[1])-100,61):
			for x in range(100,int(m.imageSize[0])-100,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var dry=false
				for ring in rings:
					if closed_contains(p.x,p.z,ring.points):dry=true;break
				if absf(view.patch_nodes[i].data.get_surface_height(p))<.1:continue
				var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
				if sample.status!="ready" or (sample.land_or_water=="land")!=dry:errors+=1
				samples+=1
		check(samples>4000 and errors==0,"Actual native Egypt fine coverage agrees with original closed land rings")
		counts.append({"id":m.id,"samples":samples,"mismatches":errors,"rings":rings.size()})
	for t in [view.parent_terrain,view.patch_nodes[0],view.patch_nodes[1]]:check(t.material.get_shader_param("egypt_native_alluvium")!=null and t.material.shader_override.code.contains("egypt_campaign_ground("),"Native PBR ground binds the original Egypt alluvium field")
	return counts
func pose(view):
	var g=view.frame.local_to_geo(view.focus);return {"lon":g.lon,"lat":g.lat,"distanceMetres":view.distance,"pitch":view.pitch,"yaw":view.yaw,"fov":42.}
func run():
	out="res://evidence/terrain3d/native-egypt-delta/review-2/";assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_egypt.tscn").instantiate();root.add_child(view)
	check(view.native_ready and view.detail_world.prepared,"Original Egypt native presentation initializes")
	if not view.native_ready:quit(1);return
	check(view.marker_records.size()==17 and view.detail_world.catana_instances==0 and view.detail_world.hydrology.rivers.size()==10,"Seventeen complete original identities and ten source rivers retained")
	check(view.parent_terrain.data.get_regions_active().size()==16 and view.parent_terrain.transform==Transform3D.IDENTITY,"Egypt parent uses native metre geometry")
	check(view.patch_nodes.size()==2 and view.patches[0].id=="alexandria_canopus_coast" and view.patches[1].id=="memphis_nile_interior","Egypt coast and inland ownership order is correct")
	for i in 2:check(view.patch_nodes[i].vertex_spacing==8. and view.patch_nodes[i].transform==Transform3D.IDENTITY and view.patch_nodes[i].data.get_regions_active().size()==(6 if i==0 else 4),"Both fine Egypt pockets use actual native 8 m geometry")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"Egypt actors share one private native authority without publication")
	var coverage=native_checks(view);await settle(view)
	check(view.patch_nodes[0].ocean_enabled and not view.patch_nodes[1].ocean_enabled and not view.parent_terrain.ocean_enabled,"Only the coastal plugin ocean is active at the beach")
	check(view.patch_nodes[0].data.get_control_base_id(view.focus)==1 and not view.patch_nodes[0].data.get_control_auto(view.focus) and view.focus.y>0. and view.focus.y<12.,"Original sandy shore uses actual native sand controls")
	var coast_pose=pose(view);await capture("canopus-native-sand")
	view.inspect_nile();await settle(view);var source_contacts=contacts(view);var nile_pose=pose(view)
	check(view.native_terrain_at(view.focus)==view.patch_nodes[1] and not view.parent_terrain.ocean_enabled and not view.patch_nodes[0].ocean_enabled and not view.patch_nodes[1].ocean_enabled,"Inland Nile uses fine native ground and original river water without coastal ocean")
	var river=view.detail_world.regional_river;var triangles=0
	if is_instance_valid(river):
		for surface in river.mesh.get_surface_count():triangles+=int(river.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX].size()/3)
	check(triangles>0 and view.detail_world.nile_material!=null,"Original Nile river client draws actual native-adapted water triangles")
	await capture("nile-native-original-river")
	for g in [Vector2(31.25,30.5),Vector2(29.2,30.1),Vector2(30.8444,29.3083)]:
		var c=view.detail_world.presentation.climate(g.x,g.y);climate_probes.append({"lon":g.x,"lat":g.y,"colour":[c.r,c.g,c.b,c.a]})
	check(climate_probes[0].colour[1]>.7 and climate_probes[1].colour[1]<.1 and climate_probes[1].colour[2]>.9,"Original alluvium keeps the Nile fertile and western desert dry")
	view.inspect_desert();await settle(view);await capture("western-desert-native-original")
	var tree_count=view.detail_world.native_trees.active_count;check(tree_count<=256,"Egypt native tree promotion remains bounded; original palm proxies remain")
	for name in ["Alexandria","Canopus","Herakleion","Memphis","Naucratis","Sais","Krokodilopolis"]:
		view.visit_name(name);await settle(view);await capture(name.to_lower()+"-native-original")
	view.inspect_island();await capture("egypt-delta-overview");check(view.parent_terrain.ocean_enabled and not view.patch_nodes[0].ocean_enabled,"Regional Egypt view uses parent ocean")
	await view.prepare_close();view.free();for i in 6:await process_frame
	comparison_pose=coast_pose;await original_egypt_reference("original-canopus-reference");comparison_pose=nile_pose;await original_egypt_reference("original-nile-reference")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"coverage":coverage,"sceneryContacts":source_contacts,"riverTriangles":triangles,"climateProbes":climate_probes,"nativeTreeInstances":tree_count,"coastPose":coast_pose,"nilePose":nile_pose,"originalReferences":{"coast":FileAccess.get_sha256(out+"original-canopus-reference.png"),"nile":FileAccess.get_sha256(out+"original-nile-reference.png")},"scope":"Actual native Egypt coast/interior and original alluvium climate, ten source rivers and seventeen identities. River meshes are original visual ribbons; bank/harbor contact and campaign gameplay parity are not certified."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_EGYPT_DELTA_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
