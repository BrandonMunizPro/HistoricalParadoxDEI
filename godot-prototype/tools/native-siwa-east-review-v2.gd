extends "res://tools/native-egypt-south-review.gd"
func habitat_checks(view):
	var habitat=preload("res://native_siwa_habitat.gd").new();var maximum=0.;var samples=0;var authored_coast=0
	for i in 2:
		var m=view.patches[i];var t=view.patch_nodes[i]
		for y in range(100,3996,61):
			for x in range(100,3996,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var h=t.data.get_surface_height(p)
				if h<0.:continue
				if i==0 and h<12. and t.data.get_control_base_id(p)==1:authored_coast+=1;continue
				maximum=maxf(maximum,absf(t.data.get_control_blend(p)-habitat.wet(view.frame.local_to_geo(p))));samples+=1
				if t.data.get_control_auto(p) or t.data.get_control_overlay_id(p)!=2:check(false,"Siwa and coastal native habitat controls retain original explicit blends")
	check(samples>5000 and maximum<1./255.,"Imported native Siwa/oasis controls agree with independent original habitat functions")
	return {"samples":samples,"maximumBlendDifference":maximum,"authoredCoastalSamplesSeparate":authored_coast}
func run():
	out="res://evidence/terrain3d/native-siwa-east/review-2/";assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_siwa.tscn").instantiate();root.add_child(view)
	check(view.native_ready and view.detail_world.prepared,"Original eastern Cyrenaica/Siwa native presentation initializes")
	if not view.native_ready:quit(1);return
	check(view.marker_records.size()==2 and view.detail_world.catana_instances==0,"Both complete original records remain without campaign state duplication")
	check(view.parent_terrain.data.get_regions_active().size()==16 and view.parent_terrain.transform==Transform3D.IDENTITY,"Eastern parent uses sixteen native metre-space regions")
	check(view.patches[0].id=="antipyrgos_coast" and view.patches[1].id=="siwa_oasis","Coast and oasis native ownership follows the original anchors")
	for t in view.patch_nodes:check(t.vertex_spacing==8. and t.transform==Transform3D.IDENTITY and t.data.get_regions_active().size()==4,"Original coastal/oasis fine pockets use four native regions at eight metres")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"All clients use one shared private native authority without publication")
	var mask_checks=verify_ocean_land(view);var coverage=native_checks(view);var controls=habitat_checks(view);await settle(view);var contacts_result=contacts(view);var siwa_pose=pose(view);await capture("siwa-native-original")
	check(view.native_terrain_at(view.focus)==view.patch_nodes[1] and not view.parent_terrain.ocean_enabled and not view.patch_nodes[0].ocean_enabled and not view.patch_nodes[1].ocean_enabled,"Close Siwa uses original fine inland ground without coastal ocean")
	var source_rivers=view.detail_world.hydrology.rivers.size();var triangles=0;var river=view.detail_world.regional_river
	if is_instance_valid(river):
		for surface in river.mesh.get_surface_count():triangles+=int(river.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX].size()/3)
	for g in [Vector2(25.5167,29.2),Vector2(25.8,29.05),Vector2(23.9761,32.0889),Vector2(27.5,30.5)]:
		var c=view.detail_world.presentation.climate(g.x,g.y);climate_probes.append({"lon":g.x,"lat":g.y,"colour":[c.r,c.g,c.b,c.a]})
	check(climate_probes[0].colour[1]>climate_probes[1].colour[1]+.1 and climate_probes[0].colour[2]<climate_probes[1].colour[2]-.1,"Original Siwa oasis remains distinct from surrounding source desert")
	view.inspect_oasis();await settle(view);await capture("siwa-oasis-habitat")
	check(not view.parent_terrain.ocean_enabled and not view.patch_nodes[0].ocean_enabled,"Oasis overview keeps coastal ocean disabled")
	view.inspect_desert();await settle(view);await capture("siwa-surrounding-desert")
	var native_trees=view.detail_world.native_trees.active_count;check(native_trees<=256,"Original native tree promotion stays bounded")
	view.inspect_coast();await settle(view);var coast_pose=pose(view);await capture("antipyrgos-native-coast")
	check(view.native_terrain_at(view.focus)==view.patch_nodes[0] and view.patch_nodes[0].ocean_enabled and not view.patch_nodes[1].ocean_enabled and not view.parent_terrain.ocean_enabled,"Antipyrgos switches to its actual native coastal plugin ocean")
	view.inspect_island();await capture("siwa-eastern-cyrenaica-overview");var complete=true
	for rect in view.parent_terrain.material.get_shader_param("native_patch_rects"):complete=complete and rect==Vector4.ZERO
	check(complete and not view.patch_nodes[0].visible and not view.patch_nodes[1].visible,"Distant view uses complete parent ground without finite fine cutouts")
	view.visit_name("Siwa");await settle(view);check(view.patch_nodes[1].visible and view.parent_terrain.material.get_shader_param("native_patch_rects")[1]!=Vector4.ZERO and not view.parent_terrain.ocean_enabled,"Close return restores fine oasis clipping and inland ocean state")
	await view.prepare_close();view.free();for i in 6:await process_frame
	comparison_pose=siwa_pose;await original_egypt_reference("original-siwa-reference");comparison_pose=coast_pose;await original_egypt_reference("original-antipyrgos-reference")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"coverage":coverage,"regionalOceanLandMask":mask_checks,"fineHabitatControls":controls,"sceneryContacts":contacts_result,"sourceRivers":source_rivers,"riverTriangles":triangles,"nativeTreeInstances":native_trees,"climateProbes":climate_probes,"siwaPose":siwa_pose,"coastPose":coast_pose,"originalReferences":{"siwa":FileAccess.get_sha256(out+"original-siwa-reference.png"),"antipyrgos":FileAccess.get_sha256(out+"original-antipyrgos-reference.png")},"scope":"Actual native eastern Cyrenaica/Siwa original settlement detail, source oasis/global and Egypt climate, original Antipyrgos coast/plugin ocean. Original lake census zero; no invented lake or campaign publication. Remaining bank/harbor contacts, materials, zoom edges and gameplay parity remain cutover gates."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_SIWA_EAST_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)

func verify_ocean_land(view):
	var samples=0;var mismatches=0;var land=0;var water=0
	for y in range(0,4096,37):
		for x in range(0,4096,31):
			var p=Vector3(-204800.+x*100.,0,-204800.+y*100.);var dry=view.parent_terrain.data.get_surface_height(p)>=0.;var masked=view.ocean_land_mask.get_pixel(x,y).r>.5
			if dry!=masked:mismatches+=1
			if dry:land+=1
			else:water+=1
			samples+=1
	check(samples>14000 and land>10000 and water>1000 and mismatches==0,"Regional ocean exclusion equals independently sampled actual original-scope native parent land")
	check(view.parent_terrain.ocean_material.shader.code.contains("if(siwa_parent_land(UV))discard;") and view.parent_terrain.ocean_material.get_shader_parameter("siwa_original_parent_land")!=null,"Actual private plugin ocean applies the original parent-land exclusion")
	return {"samples":samples,"land":land,"water":water,"mismatches":mismatches}

func original_egypt_reference(name):
	var prior="res://evidence/terrain3d/native-siwa-east/review-1/";var proof=JSON.parse_string(FileAccess.get_file_as_string(prior+"validation.json"));check(proof.passed,"Actual original renderer comparison passed before image reuse")
	var key="siwa" if name.contains("siwa") else "antipyrgos";var original_pose=proof.siwaPose if key=="siwa" else proof.coastPose
	for field in ["lon","lat","distanceMetres","pitch","yaw","fov"]:check(absf(comparison_pose[field]-original_pose[field])<.000000001,"Original reference geographic pose remains equal: "+field)
	check(climate_probes.size()==proof.climateProbes.size(),"Original habitat comparison keeps all probes")
	for i in climate_probes.size():
		check(absf(climate_probes[i].lon-proof.climateProbes[i].lon)<.000000001 and absf(climate_probes[i].lat-proof.climateProbes[i].lat)<.000000001,"Original habitat probe coordinate remains equal")
		for c in 4:check(absf(climate_probes[i].colour[c]-proof.climateProbes[i].colour[c])<.000001,"Original habitat probe value remains equal")
	check(FileAccess.get_sha256(prior+name+".png")==proof.originalReferences[key],"Actual original image hash remains bound")
	check(DirAccess.copy_absolute(prior+name+".png",out+name+".png")==OK and FileAccess.get_sha256(out+name+".png")==proof.originalReferences[key],"Retain actual original reference image")
