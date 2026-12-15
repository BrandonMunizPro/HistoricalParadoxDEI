extends "res://tools/native-numidia-east-review.gd"
func habitat_checks(view):
	var habitat=preload("res://native_western_africa_habitat.gd").new();var authoring=preload("res://tools/native-western-africa-shore-controls.gd").new();var maximum=0.;var samples=0;var authored=0;var authored_error=0.;var witnesses=[]
	for i in 4:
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
	for i in 4:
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
	check(samples==14763 and land==8581 and water==6182 and errors==0,"Regional ocean land exclusion agrees with actual saved native data")
	check(view.parent_terrain.ocean_material.shader.code.contains("if(tingitana_parent_land(UV))discard;") and view.parent_terrain.ocean_material.get_shader_parameter("tingitana_original_parent_land")!=null,"Actual private regional ocean binds original land exclusion")
	return {"samples":samples,"mismatches":errors,"land":land,"water":water}
var town_counts_snapshot={}
func town_contacts(view):
	var count=0;var maximum=0.;var footprint_samples=0;var minimum_support=INF
	for town in view.detail_world.town_root.get_children():
		check(town.get_child_count()==2,"Eligible original town has houses and foundations")
		if town.get_child_count()!=2:continue
		var houses=town.get_child(0);var foundations=town.get_child(1)
		check(houses.multimesh.instance_count==foundations.multimesh.instance_count and houses.multimesh.instance_count>0,"Original eligible town renders supported houses")
		for i in houses.multimesh.instance_count:
			var h=houses.global_transform*houses.multimesh.get_instance_transform(i);var f=foundations.global_transform*foundations.multimesh.get_instance_transform(i);var expected=-INF;var low=INF
			for c in [Vector3.ZERO,Vector3(-.56,0,-.57),Vector3(.56,0,-.57),Vector3(-.56,0,.57),Vector3(.56,0,.57)]:
				var p=h*c;var g=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(g.lon,g.lat);check(sample.status=="ready" and sample.land_or_water=="land","Actual house footprint stays on shared native land");expected=maxf(expected,sample.elevation_metres);low=minf(low,sample.elevation_metres);footprint_samples+=1
			maximum=maxf(maximum,absf(h.origin.y-expected));check(absf(f.origin.y+f.basis.y.length()*.5-h.origin.y)<.002,"Actual foundation top meets house base");minimum_support=minf(minimum_support,low-(f.origin.y-f.basis.y.length()*.5));count+=1
	check(count>50 and maximum<.002 and minimum_support>=-.002,"All actual town bases and foundation supports conform to native terrain")
	return {"houses":count,"footprintSamples":footprint_samples,"maximumBaseHeightErrorMetres":maximum,"minimumFoundationBedClearanceMetres":minimum_support}
func run():
	out="res://evidence/terrain3d/native-tingitana/review-1/"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--review-dir="):out=arg.trim_prefix("--review-dir=")
	assert(out.begins_with("res://evidence/terrain3d/native-tingitana/") and out.ends_with("/") and not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_tingitana.tscn").instantiate();root.add_child(view)
	check(view.native_ready and view.detail_world!=null and view.detail_world.prepared,"Tingitana original shared-authority viewer initializes")
	if not view.native_ready:quit(1);return
	var audit=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/terrain3d/native-tingitana/data-audit-v1.json"));var canonical=audit.identities.map(func(r):return r.record)
	check(view.marker_records==canonical and view.detail_world.town_records==canonical,"All five complete original identities/statuses retained")
	check(view.detail_world.town_counts.size()==4 and not view.detail_world.town_counts.has("research:r16-ibe-carteia") and view.detail_world.catana_instances==0,"Original four eligible layouts; no Carteia houses")
	check(view.parent_terrain.data.get_regions_active().size()==16 and view.patches.size()==4,"Parent and four fine pockets retain explicit ownership")
	for i in 4:
		var t=view.patch_nodes[i];check(t.vertex_spacing==8. and t.transform==Transform3D.IDENTITY and t.data.get_regions_active().size()==(6 if i==0 else 4),"Actual complete fine native region count including partial Malaca edge")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"One private authority and no campaign publication")
	var coverage=native_checks(view);var controls=habitat_checks(view);var ocean=verify_ocean_land(view);var towns=town_contacts(view);town_counts_snapshot=view.detail_world.town_counts.duplicate(true);await settle(view);var scenery=contacts(view);var poses=[]
	check(view.detail_world.hydrology.rivers.is_empty() and not is_instance_valid(view.detail_world.regional_river),"Original zero-river census stays empty")
	for i in 3:
		view.inspect_coast(i);await settle(view);poses.append(pose(view));await capture(["tingitana-malaca-coast","tingitana-tingis-coast","tingitana-lixus-coast"][i]);var active=0
		for t in view.patch_nodes:
			if t.ocean_enabled:active+=1
		check(active==1 and view.patch_nodes[i].ocean_enabled and not view.parent_terrain.ocean_enabled and view.native_terrain_at(view.focus)==view.patch_nodes[i],"Original coast uses exactly its own native plugin ocean")
	for name in ["Malaca","Tingis","Lixus","Volubilis"]:
		view.visit_name(name);await settle(view);await capture("tingitana-"+name.to_lower()+"-town")
		var record=canonical.filter(func(r):return r.name==name)[0];var p=view.frame.geo_to_local(record.lon,record.lat);check(view.native_terrain_at(p) in view.patch_nodes and view.detail_world.town_counts[record.id]>0,"Original eligible town uses detailed native land")
		var c=view.detail_world.presentation.climate(record.lon,record.lat);climate_probes.append({"lon":record.lon,"lat":record.lat,"colour":[c.r,c.g,c.b,c.a]})
	view.visit_name("Carteia");await capture("tingitana-carteia-original-record");var record=canonical.filter(func(r):return r.name=="Carteia")[0];var sample=view.surface_authority.sample_surface(record.lon,record.lat);check(sample.status=="ready" and sample.land_or_water=="water" and not view.detail_world.town_counts.has(record.id),"Carteia remains canonical original water-rejected record")
	view.inspect_desert();await settle(view);await capture("tingitana-volubilis-interior");var trees=view.detail_world.native_trees.active_count;check(trees<=256,"Original native tree promotion bounded")
	for t in view.patch_nodes:check(not t.ocean_enabled,"Interior view disables every fine marine ocean")
	check(not view.parent_terrain.ocean_enabled,"Interior parent ocean disabled")
	view.inspect_island();await capture("tingitana-overview");var complete=true
	for rect in view.parent_terrain.material.get_shader_param("native_patch_rects"):complete=complete and rect==Vector4.ZERO
	for t in view.patch_nodes:check(not t.visible and not t.ocean_enabled,"Overview hides finite fine clipmaps and oceans")
	check(complete and view.parent_terrain.ocean_enabled,"Overview restores complete parent ground and original-land masked ocean")
	view.visit_name("Tingis");await settle(view);check(view.patch_nodes[1].visible and view.parent_terrain.material.get_shader_param("native_patch_rects")[1]!=Vector4.ZERO,"Close view restores fine ownership")
	await view.prepare_close();view.free();for i in 6:await process_frame
	var references={}
	for i in 3:
		var name=["malaca-coast","tingis-coast","lixus-coast"][i];comparison_pose=poses[i];await original_egypt_reference("original-"+name+"-reference");references[name]=FileAccess.get_sha256(out+"original-"+name+"-reference.png")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"coverage":coverage,"fineHabitatControls":controls,"regionalOceanLandMask":ocean,"townContacts":towns,"townCounts":town_counts_snapshot,"sceneryContacts":scenery,"nativeTreeInstances":trees,"originalSettlements":5,"originalPopulationEligible":4,"waterRejected":["research:r16-ibe-carteia"],"originalRivers":0,"originalLakes":0,"originalReferences":references,"referencePoses":poses,"climateProbes":climate_probes,"scope":"Actual private native Tingitana four original eligible town layouts, three coasts, shared-authority habitat/scenery and exact five-record identity census. Carteia remains original population-water-rejected. Actual original references and private plugin ocean exclusion; no campaign cutover."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_TINGITANA_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)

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
	check(world.settlements.stats.waterRejected.has("research:r16-ibe-carteia"),"Actual original campaign population rejects Carteia water record");await capture(name);world.free();for i in 6:await process_frame
