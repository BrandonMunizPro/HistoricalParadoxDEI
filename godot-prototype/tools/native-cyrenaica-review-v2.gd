extends "res://tools/native-egypt-south-review.gd"
func habitat_checks(view):
	var habitat=preload("res://native_cyrenaica_habitat.gd").new();var maximum=0.;var samples=0;var coastal_skips=0
	for i in 2:
		var m=view.patches[i];var t=view.patch_nodes[i]
		for y in range(100,3996,61):
			for x in range(100,3996,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var h=t.data.get_surface_height(p)
				if h<0.:continue
				if h<12. and t.data.get_control_base_id(p)==1:coastal_skips+=1;continue
				maximum=maxf(maximum,absf(t.data.get_control_blend(p)-habitat.wet(view.frame.local_to_geo(p))));samples+=1
				if t.data.get_control_auto(p) or t.data.get_control_overlay_id(p)!=2:check(false,"Original Cyrenaica native habitat uses explicit rock/sand/grass controls")
	check(samples>3000 and maximum<1./255.,"Imported Cyrenaica batch habitat agrees with original GDScript away from authored beach controls")
	return {"samples":samples,"maximumBlendDifference":maximum,"authoredCoastalSamplesSeparate":coastal_skips}
func run():
	out="res://evidence/terrain3d/native-cyrenaica/review-2/";assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_cyrenaica.tscn").instantiate();root.add_child(view)
	check(view.native_ready and view.detail_world.prepared,"Cyrenaica original native presentation initializes")
	if not view.native_ready:quit(1);return
	check(view.marker_records.size()==7 and view.detail_world.catana_instances==0,"Seven complete original settlement identities retained without campaign duplication")
	check(view.parent_terrain.data.get_regions_active().size()==16 and view.parent_terrain.transform==Transform3D.IDENTITY,"Original Cyrenaica parent uses sixteen native metre-space regions")
	check(view.patches[0].id=="apollonia_cyrene" and view.patches[1].id=="ptolemais_cyrenaica","Fine coastal ownership follows the original Cyrenaica anchors")
	for t in view.patch_nodes:check(t.vertex_spacing==8. and t.transform==Transform3D.IDENTITY and t.data.get_regions_active().size()==4,"Fine original coasts use four native regions each at eight metres")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"All Cyrenaica consumers share one private native terrain authority")
	var coverage=native_checks(view);var controls=habitat_checks(view);await settle(view);var source_contacts=contacts(view);var cyrene_pose=pose(view);await capture("cyrene-native-original")
	var source_rivers=view.detail_world.hydrology.rivers.size();var triangles=0;var river=view.detail_world.regional_river
	if is_instance_valid(river):
		for surface in river.mesh.get_surface_count():triangles+=int(river.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX].size()/3)
	view.inspect_rocky();await settle(view);var rocky_pose=pose(view);await capture("ptolemais-native-rocky-coast")
	check(view.native_terrain_at(view.focus)==view.patch_nodes[1] and view.patch_nodes[1].ocean_enabled and not view.patch_nodes[0].ocean_enabled and not view.parent_terrain.ocean_enabled,"Ptolemais rocky coast uses its actual native plugin ocean")
	check(view.focus.y>=16. and view.focus.y<=120. and view.patch_nodes[1].data.get_control_base_id(view.focus)!=1,"Original rocky coast keeps readable native relief and rock controls")
	view.inspect_beach();await settle(view);var beach_pose=pose(view);await capture("apollonia-native-sandy-coast")
	check(view.native_terrain_at(view.focus)==view.patch_nodes[0] and view.patch_nodes[0].ocean_enabled and not view.patch_nodes[1].ocean_enabled and not view.parent_terrain.ocean_enabled,"Apollonia sandy coast switches to its own native plugin ocean")
	check(view.focus.y>0. and view.focus.y<12. and view.patch_nodes[0].data.get_control_base_id(view.focus)==1 and not view.patch_nodes[0].data.get_control_auto(view.focus),"Original sandy coast retains graded native sand controls")
	for g in [Vector2(21.8575,32.8242),Vector2(21.4089,32.6397),Vector2(22.,31.4)]:
		var c=view.detail_world.presentation.climate(g.x,g.y);climate_probes.append({"lon":g.x,"lat":g.y,"colour":[c.r,c.g,c.b,c.a]})
	var native_trees=view.detail_world.native_trees.active_count;check(native_trees<=256,"Original native tree promotion remains bounded")
	for name in ["Apollonia","Ptolemais","Berenice","Balagrae","Darnis","Antipyrgos"]:
		view.visit_name(name);await settle(view);await capture(name.to_lower()+"-native-original")
		var geo=view.frame.local_to_geo(view.focus);check(view.surface_authority.sample_surface(geo.lon,geo.lat).status=="ready","Original identity remains on supported native terrain: "+name)
	view.inspect_desert();await settle(view);await capture("cyrenaican-desert")
	view.inspect_island();await capture("cyrenaica-overview");var whole=true
	for rect in view.parent_terrain.material.get_shader_param("native_patch_rects"):whole=whole and rect==Vector4.ZERO
	check(whole and not view.patch_nodes[0].visible and not view.patch_nodes[1].visible and view.parent_terrain.ocean_enabled,"Distant coast uses complete parent rendering and one plugin ocean without fine cutouts")
	view.visit_name("Cyrene");await settle(view);check(view.patch_nodes[0].visible and view.parent_terrain.material.get_shader_param("native_patch_rects")[0]!=Vector4.ZERO,"Close navigation restores fine coastal ownership clipping")
	await view.prepare_close();view.free();for i in 6:await process_frame
	comparison_pose=rocky_pose;await original_egypt_reference("original-ptolemais-coast-reference");comparison_pose=cyrene_pose;await original_egypt_reference("original-cyrene-reference")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"coverage":coverage,"fineHabitatControls":controls,"sceneryContacts":source_contacts,"sourceRivers":source_rivers,"riverTriangles":triangles,"nativeTreeInstances":native_trees,"climateProbes":climate_probes,"rockyPose":rocky_pose,"beachPose":beach_pose,"cyrenePose":cyrene_pose,"originalReferences":{"ptolemais-coast":FileAccess.get_sha256(out+"original-ptolemais-coast-reference.png"),"cyrene":FileAccess.get_sha256(out+"original-cyrene-reference.png")},"scope":"Actual native Cyrenaica original detail, closed rocky/sandy coasts, plugin ocean and original oasis/global habitat. Seven original identities, original lake census zero; no campaign publication. Shores elsewhere, bank/harbor contacts, zoom edges and gameplay parity remain cutover gates."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_CYRENAICA_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)

func native_checks(view):
	var counts=[]
	for i in 2:
		var m=view.patches[i];var rings=JSON.parse_string(FileAccess.get_file_as_string(m.get("originalFineDirectory",m.nativeDirectory.trim_suffix("regions"))+"coast/rings.json")).rings;var samples=0;var errors=0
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
	for t in [view.parent_terrain,view.patch_nodes[0],view.patch_nodes[1]]:check(t.material.get_shader_param("south_nubia_oases")!=null and t.material.shader_override.code.contains("egypt_campaign_ground("),"Native PBR ground binds the original Egypt alluvium field")
	return counts