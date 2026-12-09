extends "res://tools/native-west-anatolia-review.gd"
## Reuse actual GPU capture, scenery-contact and original-renderer harness.
func interior_checks(view):
	var m=view.patches[0];var samples=0;var errors=0
	var rings=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/mazaka-erciyes-v1/coast/rings.json")).rings
	for z in range(100,int(m.imageSize[1])-100,61):
		for x in range(100,int(m.imageSize[0])-100,53):
			var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+z*8.);var land=false
			for ring in rings:
				if closed_contains(p.x,p.z,ring.points):land=true;break
			var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
			if not land or sample.status!="ready" or sample.land_or_water!="land" or view.patch_nodes[0].data.get_surface_height(p)<1.:errors+=1
			samples+=1
	check(samples>7000 and errors==0,"Actual fine Mazaka ground agrees with original closed continental coverage")
	return {"samples":samples,"mismatches":errors}
func run():
	out="res://evidence/terrain3d/native-anatolia-east/review-1/"
	assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_anatolia_east.tscn").instantiate();root.add_child(view)
	check(view.native_ready and view.detail_world.prepared,"Eastern Anatolian original presentation initializes")
	if not view.native_ready:quit(1);return
	check(view.marker_records.size()==5 and view.detail_world.catana_instances==0,"Five complete original identities retained without out-of-area city")
	check(view.patch_nodes[0].vertex_spacing==8. and view.patch_nodes[0].data.get_regions_active().size()==6 and view.patch_nodes[0].transform==Transform3D.IDENTITY,"Actual fine ground uses six native 8 m metre-space regions")
	check(view.parent_terrain.data.get_regions_active().size()==16 and view.parent_terrain.transform==Transform3D.IDENTITY,"Original east parent uses 16 native metre-space regions")
	check(not view.patch_nodes[0].ocean_enabled and not view.parent_terrain.ocean_enabled,"Inland Mazaka does not display coastal ocean")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"All detail consumers share one private authority without region publication")
	var interior=interior_checks(view)
	await settle(view);var source_contacts=contacts(view)
	var tree_count=view.detail_world.native_trees.active_count;check(tree_count>0 and tree_count<=256,"Original tree promotion remains bounded")
	var geo=view.frame.local_to_geo(view.focus);comparison_pose={"lon":geo.lon,"lat":geo.lat,"distanceMetres":view.distance,"pitch":view.pitch,"yaw":view.yaw,"fov":42.}
	await capture("mazaka-native-original")
	view.inspect_relief();await settle(view)
	check(view.native_terrain_at(view.focus)==view.patch_nodes[0] and view.focus.y>5000.,"Erciyes bookmark uses actual original fine volcanic relief")
	var relief_pose={"heightMetres":view.focus.y,"distanceMetres":view.distance}
	await capture("erciyes-native-relief")
	for name in ["Amaseia","Tyana","Zeugma","Samosata"]:
		view.visit_name(name);await settle(view);await capture(name.to_lower()+"-native-original")
	view.inspect_island();await capture("east-anatolia-overview")
	await view.prepare_close();view.free();for i in 6:await process_frame
	await original_reference()
	check(DirAccess.rename_absolute(out+"original-ephesus-reference.png",out+"original-mazaka-reference.png")==OK,"Original comparison retained at exact Mazaka pose")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"interior":interior,"reliefPose":relief_pose,"sceneryContacts":source_contacts,"nativeTreeInstances":tree_count,"comparisonPose":comparison_pose,"originalComparisonSha256":FileAccess.get_sha256(out+"original-mazaka-reference.png"),"scope":"Actual native east Anatolian terrain and original detail, five identities and original volcanic relief. Private rendering consumer; not gameplay cutover."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_EAST_ANATOLIA_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
