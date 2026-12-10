extends "res://tools/native-egypt-south-review.gd"
func fine_habitat_checks(view):
	var habitat=preload("res://native_egypt_south_habitat.gd").new();var maximum=0.;var samples=0
	for i in 2:
		var m=view.patches[i]
		for y in range(100,3996,61):
			for x in range(100,3996,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var geo=view.frame.local_to_geo(p);var t=view.patch_nodes[i]
				maximum=maxf(maximum,absf(t.data.get_control_blend(p)-habitat.wet(geo)));samples+=1
				if t.data.get_control_auto(p) or t.data.get_control_overlay_id(p)!=2 or t.data.get_control_base_id(p)!=0:check(false,"Original Nubia fine native controls retain rock/grass without auto painting")
	check(samples==9472 and maximum<1./255.,"Imported batch habitat agrees with independent original GDScript recipe")
	return {"samples":samples,"maximumBlendDifference":maximum}
func run():
	out="res://evidence/terrain3d/native-nubia-kush/review-2/";assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_nubia.tscn").instantiate();root.add_child(view)
	check(view.parent_terrain.assets.get_texture_asset(0).normal_depth<.23 and view.parent_terrain.assets.get_texture_asset(0).uv_scale<.19,"Arid native surface retains subdued normal depth and broader detiled detail")
	check(view.native_ready and view.detail_world.prepared,"Original Nubia/Kush native presentation initializes")
	if not view.native_ready:quit(1);return
	check(view.marker_records.size()==4 and view.detail_world.catana_instances==0,"Four original identities retained without campaign duplication")
	check(view.parent_terrain.data.get_regions_active().size()==16 and view.parent_terrain.transform==Transform3D.IDENTITY,"Native Nubia parent has sixteen original metre-space regions")
	check(view.patches[0].id=="meroe_nile" and view.patches[1].id=="kawa_nile","Meroe and Kawa fine ownership follows original anchors")
	for t in view.patch_nodes:check(t.vertex_spacing==8. and t.transform==Transform3D.IDENTITY and t.data.get_regions_active().size()==4,"Original fine ground uses four native regions at eight metres")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"All Nubia clients share one private authority without publication")
	var coverage=native_checks(view);var controls=fine_habitat_checks(view);await settle(view);var source_contacts=contacts(view);var meroe_pose=pose(view)
	check(not view.parent_terrain.ocean_enabled and not view.patch_nodes[0].ocean_enabled and not view.patch_nodes[1].ocean_enabled,"Close original inland views have no coastal ocean")
	await capture("meroe-native-original")
	var river_sources=view.detail_world.hydrology.rivers.size();var triangles=0;var river=view.detail_world.regional_river
	if is_instance_valid(river):
		for surface in river.mesh.get_surface_count():triangles+=int(river.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX].size()/3)
	check(river_sources>0 and triangles>0 and view.detail_world.nile_material!=null,"Original Nile ribbons render on native terrain")
	var native_trees=view.detail_world.native_trees.active_count;check(native_trees<=256,"Original native tree promotion remains bounded")
	for entry in [Vector2(33.75,16.94),Vector2(32.,18.55),Vector2(32.5,18.2),Vector2(33.27,16.27)]:
		var c=view.detail_world.presentation.climate(entry.x,entry.y);climate_probes.append({"lon":entry.x,"lat":entry.y,"colour":[c.r,c.g,c.b,c.a]})
	view.visit_name("Kawa");await settle(view);var kawa_pose=pose(view);await capture("kawa-native-original")
	check(view.native_terrain_at(view.focus)==view.patch_nodes[1] and view.patch_nodes[1].visible,"Canonical Kawa uses original fine inland terrain")
	for name in ["Musawwarat es-Sufra","Naqa"]:
		view.visit_name(name);await settle(view);await capture(name.to_lower().replace(" ","-")+"-native-original")
		var geo=view.frame.local_to_geo(view.focus);check(view.surface_authority.sample_surface(geo.lon,geo.lat).status=="ready","Original southern-edge identity retains native coverage")
	view.inspect_nile();await settle(view);await capture("kawa-nile-habitat")
	view.inspect_desert();await settle(view);await capture("nubian-desert")
	view.inspect_island();await capture("nubia-kush-overview")
	var complete=true
	for rect in view.parent_terrain.material.get_shader_param("native_patch_rects"):complete=complete and rect==Vector4.ZERO
	check(complete and not view.patch_nodes[0].visible and not view.patch_nodes[1].visible,"Wide parent rendering has no uncovered finite fine draw cutouts")
	view.visit_name("Meroe");await settle(view)
	check(view.patch_nodes[0].visible and view.parent_terrain.material.get_shader_param("native_patch_rects")[0]!=Vector4.ZERO,"Close navigation restores fine terrain and parent ownership clipping")
	await view.prepare_close();view.free();for i in 6:await process_frame
	comparison_pose=meroe_pose;await original_egypt_reference("original-meroe-reference");comparison_pose=kawa_pose;await original_egypt_reference("original-kawa-reference")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"coverage":coverage,"fineHabitatControls":controls,"sceneryContacts":source_contacts,"sourceRivers":river_sources,"riverTriangles":triangles,"nativeTreeInstances":native_trees,"climateProbes":climate_probes,"meroePose":meroe_pose,"kawaPose":kawa_pose,"originalReferences":{"meroe":FileAccess.get_sha256(out+"original-meroe-reference.png"),"kawa":FileAccess.get_sha256(out+"original-kawa-reference.png")},"scope":"Actual native Nubia/Kush original detail, oasis/global habitat and source Nile ribbons. Original lake census zero. Four original identities; no campaign state fork/publication. Bank/harbor contacts, zoom edges and gameplay parity remain cutover gates."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_NUBIA_KUSH_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)

func original_egypt_reference(name):
	var prior="res://evidence/terrain3d/native-nubia-kush/review-1/";var proof=JSON.parse_string(FileAccess.get_file_as_string(prior+"validation.json"));check(proof.passed,"Actual original renderer comparison passed before image reuse")
	var key="meroe" if name.contains("meroe") else "kawa";var original_pose=proof[key+"Pose"]
	for field in ["lon","lat","distanceMetres","pitch","yaw","fov"]:check(absf(comparison_pose[field]-original_pose[field])<.000000001,"Original reference geographic pose remains equal: "+field)
	check(climate_probes.size()==proof.climateProbes.size(),"Original habitat comparison keeps all probes")
	for i in climate_probes.size():
		check(absf(climate_probes[i].lon-proof.climateProbes[i].lon)<.000000001 and absf(climate_probes[i].lat-proof.climateProbes[i].lat)<.000000001,"Original habitat probe coordinate remains equal")
		for c in 4:check(absf(climate_probes[i].colour[c]-proof.climateProbes[i].colour[c])<.000001,"Original habitat probe value remains equal")
	check(FileAccess.get_sha256(prior+name+".png")==proof.originalReferences[key],"Actual original image hash remains bound")
	check(DirAccess.copy_absolute(prior+name+".png",out+name+".png")==OK and FileAccess.get_sha256(out+name+".png")==proof.originalReferences[key],"Retain actual original reference image")
