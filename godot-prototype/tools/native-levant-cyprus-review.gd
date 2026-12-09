extends "res://tools/native-west-anatolia-review.gd"
## Retain the actual GPU/original renderer and source-scenery contact harness.
func closed_coast(view):
	var results=[]
	for i in view.patches.size():
		var m=view.patches[i];var rings=JSON.parse_string(FileAccess.get_file_as_string(m.nativeDirectory.trim_suffix("regions")+"coast/rings.json")).rings
		var count=0;var errors=0
		for y in range(100,int(m.imageSize[1])-100,61):
			for x in range(100,int(m.imageSize[0])-100,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var expected=false
				for ring in rings:
					if closed_contains(p.x,p.z,ring.points):expected=true;break
				if absf(view.patch_nodes[i].data.get_surface_height(p))<.1:continue
				var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
				if sample.status!="ready" or (sample.land_or_water=="land")!=expected or view.native_terrain_at(p)!=view.patch_nodes[i]:errors+=1
				count+=1
		check(count>4000 and errors==0,"Original closed coastline agrees with native authority: "+m.id)
		results.append({"id":m.id,"samples":count,"mismatches":errors,"originalClosedRings":rings.size()})
	return results
func shore_checks(view,cyprus,sandy):
	var index=1 if cyprus else 0;var t=view.patch_nodes[index]
	check(view.native_terrain_at(view.focus)==t and t.ocean_enabled and not view.patch_nodes[1-index].ocean_enabled and not view.parent_terrain.ocean_enabled,"Exactly the selected native coast supplies close plugin ocean")
	var sand=t.data.get_control_base_id(view.focus)==1 and not t.data.get_control_auto(view.focus) and t.data.get_control_blend(view.focus)<.5
	check((sand and view.focus.y>.05 and view.focus.y<12.) if sandy else (not sand and view.focus.y>=16. and view.focus.y<=120.),"Rocky/sandy bookmark has actual appropriate ground controls and height")
	check(t.ocean_material.get_shader_parameter("regional_shore_type")!=null,"Selected plugin ocean retains original shore-type wave field")
	var geo=view.frame.local_to_geo(view.focus)
	return {"lon":geo.lon,"lat":geo.lat,"distanceMetres":view.distance,"pitch":view.pitch,"yaw":view.yaw,"fov":42.,"cyprus":cyprus,"sandy":sandy}
func run():
	out="res://evidence/terrain3d/native-levant-cyprus/review-1/"
	assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_levant.tscn").instantiate();root.add_child(view)
	check(view.native_ready and view.detail_world.prepared,"Original Levant/Cyprus presentation initializes")
	if not view.native_ready:quit(1);return
	check(view.marker_records.size()==28 and view.detail_world.catana_instances==0,"All 28 original identities retained without an out-of-area city")
	check(view.parent_terrain.data.get_regions_active().size()==20 and view.parent_terrain.transform==Transform3D.IDENTITY,"Widened native parent retains full original Cyprus coverage")
	for geo in [Vector2(32.2,34.4),Vector2(32.2,35.8),Vector2(34.7,34.4),Vector2(34.7,35.8)]:check(view.parent_terrain.data.has_regionp(view.frame.geo_to_local(geo.x,geo.y)),"Full Cyprus geographic envelope has native data")
	check(view.patch_nodes.size()==2 and view.patches[0].id=="byblos_berytus_coast" and view.patches[1].id=="kourion_cyprus_coast","Two fine coasts retain the intended native ownership order")
	for i in 2:check(view.patch_nodes[i].vertex_spacing==8. and view.patch_nodes[i].transform==Transform3D.IDENTITY and view.patch_nodes[i].data.get_regions_active().size()==(6 if i==0 else 4),"Actual fine plugin ground uses native metre geometry")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"Original detail clients share one private native authority without publication")
	var coast=closed_coast(view);var poses=[];var tree_counts=[]
	await settle(view);var source_contacts=contacts(view)
	for cyprus in [false,true]:
		for sandy in [false,true]:
			if sandy:view.inspect_beach(cyprus)
			else:view.inspect_rock(cyprus)
			await settle(view);poses.append(shore_checks(view,cyprus,sandy));await capture(("cyprus" if cyprus else "byblos-berytus")+("-native-sand" if sandy else "-native-rock"))
			var count=view.detail_world.native_trees.active_count;check(count<=256,"Native original tree promotion stays bounded after coast travel");tree_counts.append(count)
	for name in ["Byblos","Berytus","Kourion","Nea Paphos","Salamis","Tyre","Damascus"]:
		view.visit_name(name);await settle(view);await capture(name.to_lower().replace(" ","-")+"-native-original")
		if name=="Kourion":check(view.patch_nodes[1].ocean_enabled and not view.patch_nodes[0].ocean_enabled,"Canonical Kourion town uses its own fine native ocean")
		if name=="Nea Paphos":check(view.focus.x< -204800. and view.parent_terrain.ocean_enabled,"Original Nea Paphos remains at its canonical western guard location")
	view.inspect_island();await capture("levant-cyprus-overview");check(view.parent_terrain.ocean_enabled and not view.patch_nodes[0].ocean_enabled and not view.patch_nodes[1].ocean_enabled,"Regional overview uses only the native parent ocean")
	await view.prepare_close();view.free();for i in 6:await process_frame
	for i in [0,2]:
		comparison_pose=poses[i];await original_reference();check(DirAccess.rename_absolute(out+"original-ephesus-reference.png",out+("original-byblos-reference.png" if i==0 else "original-cyprus-reference.png"))==OK,"Retain actual original coast comparison at exact native pose")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"closedCoasts":coast,"shorePoses":poses,"sceneryContacts":source_contacts,"nativeTreeInstances":tree_counts,"originalReferences":{"byblos":FileAccess.get_sha256(out+"original-byblos-reference.png"),"cyprus":FileAccess.get_sha256(out+"original-cyprus-reference.png")},"scope":"Actual two native coasts/plugin oceans, original 28 identities and detail, shared surface authority and full original Cyprus coverage. Private visual consumer, not gameplay or bank/harbor contact cutover."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_LEVANT_CYPRUS_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
