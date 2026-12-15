extends "res://tools/native-numidia-east-review.gd"
func habitat_checks(view):
	var habitat=preload("res://native_western_africa_habitat.gd").new();var authoring=preload("res://tools/native-western-africa-shore-controls.gd").new();var maximum=0.;var samples=0;var authored=0;var authored_error=0.;var witnesses=[]
	for i in 2:
		var m=view.patches[i];var t=view.patch_nodes[i]
		for y in range(100,3996,61):
			for x in range(100,3996,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var h=t.data.get_surface_height(p)
				if h<0. or not authoring.source_land(m,x,y):continue
				if h<12.:
					var expected=authoring.expected(m,view.frame,x,y,h)
					if expected.authored:
						authored+=1;authored_error=maxf(authored_error,absf(t.data.get_control_blend(p)-expected.blend));check(t.data.get_control_base_id(p)==1 and t.data.get_control_overlay_id(p)==2 and not t.data.get_control_auto(p),"Authored sandy source controls preserve explicit IDs")
						if witnesses.size()<8:witnesses.append({"id":m.id,"x":x,"y":y,"distanceMetres":expected.distanceMetres,"rawSand":expected.rawSand,"expectedBlend":expected.blend,"actualBlend":t.data.get_control_blend(p)})
						continue
				maximum=maxf(maximum,absf(t.data.get_control_blend(p)-habitat.wet(view.frame.local_to_geo(p))));samples+=1
				check(not t.data.get_control_auto(p) and t.data.get_control_overlay_id(p)==2,"Original African/Iberian habitat uses explicit native controls")
	authoring.release();check(samples>3000 and maximum<1./255.,"Original ordered African/Iberian habitat agrees with native controls");check(authored>0 and authored_error<.000001,"Original source coast/DEM predicate certifies authored sandy controls")
	return {"samples":samples,"maximumBlendDifference":maximum,"authoredCoastalSamplesSeparate":authored,"maximumAuthoredControlDifference":authored_error,"authoredControlWitnesses":witnesses}
func native_checks(view):
	var counts=[]
	for i in 2:
		var m=view.patches[i];var rings=JSON.parse_string(FileAccess.get_file_as_string(m.nativeDirectory.trim_suffix("regions")+"coast/rings.json")).rings;var samples=0;var errors=0
		for y in range(100,3996,61):
			for x in range(100,3996,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var dry=false
				for ring in rings:
					if closed_contains(p.x,p.z,ring.points):dry=true;break
				if absf(view.patch_nodes[i].data.get_surface_height(p))<.1:continue
				var g=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(g.lon,g.lat)
				if sample.status!="ready" or (sample.land_or_water=="land")!=dry:errors+=1
				samples+=1
		check(samples>4000 and errors==0,"Actual native coverage agrees with complete original closed rings");counts.append({"id":m.id,"samples":samples,"mismatches":errors,"rings":rings.size()})
	var nodes=[view.parent_terrain];nodes.append_array(view.patch_nodes)
	for t in nodes:check(t.material.get_shader_param("south_nubia_oases")!=null and t.material.get_shader_param("central_west_oases")!=null and t.material.get_shader_param("central_iberian_oases")!=null and t.material.shader_override.code.contains("hispania_climate("),"Ground material binds the original ordered African/Iberian habitat")
	return counts
func verify_ocean_land(view):
	var samples=0;var errors=0;var land=0;var water=0
	for y in range(0,4096,37):
		for x in range(0,4096,31):
			var p=Vector3(-204800.+x*100.,0,-204800.+y*100.);var dry=view.parent_terrain.data.get_surface_height(p)>=0.;var masked=view.ocean_land_mask.get_pixel(x,y).r>.5
			if dry!=masked:errors+=1
			if dry:land+=1
			else:water+=1
			samples+=1
	check(samples==14763 and land==9318 and water==5445 and errors==0,"Regional ocean land exclusion agrees with actual saved native data")
	check(view.parent_terrain.ocean_material.shader.code.contains("if(western_maghreb_parent_land(UV))discard;") and view.parent_terrain.ocean_material.get_shader_parameter("western_maghreb_original_parent_land")!=null,"Actual private regional ocean binds original land exclusion")
	return {"samples":samples,"mismatches":errors,"land":land,"water":water}
func run():
	out="res://evidence/terrain3d/native-western-maghreb/review-1/"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--review-dir="):out=arg.trim_prefix("--review-dir=")
	assert(out.begins_with("res://evidence/terrain3d/native-western-maghreb/") and out.ends_with("/") and not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_western_maghreb.tscn").instantiate();root.add_child(view)
	check(view.native_ready and view.detail_world!=null and view.detail_world.prepared,"Original western Maghreb private native viewer initializes")
	if not view.native_ready:quit(1);return
	check(view.marker_records.is_empty() and view.detail_world.catana_instances==0 and view.detail_world.town_counts.is_empty(),"Original empty work-window settlement census remains unchanged")
	check(view.parent_terrain.data.get_regions_active().size()==16 and view.patches.size()==2 and view.patches[0].id=="western_maghreb_west_coast" and view.patches[1].id=="western_maghreb_east_coast","Original parent and two fine coastal pockets have explicit ownership")
	for t in view.patch_nodes:check(t.vertex_spacing==8. and t.transform==Transform3D.IDENTITY and t.data.get_regions_active().size()==4,"Detailed original coast uses four metre-native regions")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"Original scenery uses one private surface authority without campaign publication")
	var coverage=native_checks(view);var controls=habitat_checks(view);var ocean=verify_ocean_land(view);await settle(view);var source_contacts=contacts(view);var poses=[]
	check(view.detail_world.hydrology.rivers.is_empty() and not is_instance_valid(view.detail_world.regional_river),"Original zero-river census remains empty")
	for i in 2:
		view.inspect_coast(i);await settle(view);poses.append(pose(view));await capture(["western-maghreb-native-western-coast","western-maghreb-native-eastern-coast"][i]);var active=0
		for t in view.patch_nodes:
			if t.ocean_enabled:active+=1
		check(active==1 and view.patch_nodes[i].ocean_enabled and not view.parent_terrain.ocean_enabled and view.native_terrain_at(view.focus)==view.patch_nodes[i],"Coastal bookmark activates exactly its own plugin ocean")
	for g in [Vector2(-3.239031368,35.224121765),Vector2(-.899932592,35.707531182),Vector2(-1.5,34.6),Vector2(-2.212407205,36.754765566)]:
		var c=view.detail_world.presentation.climate(g.x,g.y);climate_probes.append({"lon":g.x,"lat":g.y,"colour":[c.r,c.g,c.b,c.a]})
	view.inspect_desert();await settle(view);await capture("western-maghreb-interior");var trees=view.detail_world.native_trees.active_count;check(trees<=256,"Original native tree promotion stays bounded")
	var active=0
	for t in view.patch_nodes:
		if t.ocean_enabled:active+=1
	check(active==0 and not view.parent_terrain.ocean_enabled,"Close interior view disables marine oceans")
	view.inspect_island();await capture("western-maghreb-overview");var complete=true
	for rect in view.parent_terrain.material.get_shader_param("native_patch_rects"):complete=complete and rect==Vector4.ZERO
	for t in view.patch_nodes:check(not t.visible and not t.ocean_enabled,"Wide overview hides finite fine clipmaps and oceans")
	check(complete and view.parent_terrain.ocean_enabled,"Wide overview restores complete parent ground and land-masked ocean")
	view.inspect_coast(0);await settle(view);check(view.patch_nodes[0].visible and view.parent_terrain.material.get_shader_param("native_patch_rects")[0]!=Vector4.ZERO,"Close navigation restores detailed ownership")
	await view.prepare_close();view.free();for i in 6:await process_frame
	var references={}
	for i in 2:
		var name=["western-coast","eastern-coast"][i];comparison_pose=poses[i];await original_egypt_reference("original-"+name+"-reference");references[name]=FileAccess.get_sha256(out+"original-"+name+"-reference.png")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"coverage":coverage,"fineHabitatControls":controls,"regionalOceanLandMask":ocean,"sceneryContacts":source_contacts,"nativeTreeInstances":trees,"originalSettlements":0,"originalRivers":0,"originalLakes":0,"originalReferences":references,"referencePoses":poses,"climateProbes":climate_probes,"scope":"Actual original western Maghreb fine original coasts and plugin oceans, original African/Iberian habitat/scenery and zero original settlement/river/lake census. Original matching camera references and private shared authority; no invented towns/water or campaign publication. Shore/bank/harbor/material/zoom and full gameplay gates remain."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_WESTERN_MAGHREB_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
