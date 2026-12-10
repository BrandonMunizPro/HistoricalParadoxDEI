extends "res://tools/native-egypt-south-review.gd"
func habitat_checks(view):
	var habitat=preload("res://native_tripolitania_habitat.gd").new();var maximum=0.;var samples=0;var authored_coast=0
	for i in 3:
		var m=view.patches[i];var t=view.patch_nodes[i];var shore=load(m.shoreType).get_image()
		for y in range(100,3996,61):
			for x in range(100,3996,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var h=t.data.get_surface_height(p)
				if h<0.:continue
				if h<12. and t.data.get_control_base_id(p)==1 and shore.get_pixel(x,y).r>.5:authored_coast+=1;continue
				maximum=maxf(maximum,absf(t.data.get_control_blend(p)-habitat.wet(view.frame.local_to_geo(p))));samples+=1
				if t.data.get_control_auto(p) or t.data.get_control_overlay_id(p)!=2:check(false,"Original Tripolitania native habitat retains explicit controls")
	check(samples>3000 and maximum<1./255.,"Imported coastal habitat agrees with independent original GDScript climate")
	return {"samples":samples,"maximumBlendDifference":maximum,"authoredCoastalSamplesSeparate":authored_coast}
func verify_ocean_land(view):
	var samples=0;var mismatches=0;var land=0;var water=0
	for y in range(0,4096,37):
		for x in range(0,4096,31):
			var p=Vector3(-204800.+x*100.,0,-204800.+y*100.);var dry=view.parent_terrain.data.get_surface_height(p)>=0.;var masked=view.ocean_land_mask.get_pixel(x,y).r>.5
			if dry!=masked:mismatches+=1
			if dry:land+=1
			else:water+=1
			samples+=1
	check(samples==14763 and land==9294 and water==5469 and mismatches==0,"Regional plugin ocean exclusion agrees with independently sampled actual parent land")
	check(view.parent_terrain.ocean_material.shader.code.contains("if(tripolitania_parent_land(UV))discard;") and view.parent_terrain.ocean_material.get_shader_parameter("tripolitania_original_parent_land")!=null,"Actual private regional ocean applies source parent-land exclusion")
	return {"samples":samples,"land":land,"water":water,"mismatches":mismatches}
func run():
	out="res://evidence/terrain3d/native-tripolitania/review-2/";assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_tripolitania.tscn").instantiate();root.add_child(view)
	check(view.native_ready and view.detail_world.prepared,"Tripolitania original native presentation initializes")
	if not view.native_ready:quit(1);return
	check(view.marker_records.size()==3 and view.detail_world.catana_instances==0,"Oea, Sabratha and Leptis Magna retain complete identities without campaign state duplication")
	check(view.parent_terrain.data.get_regions_active().size()==16 and view.parent_terrain.transform==Transform3D.IDENTITY,"Tripolitania parent uses sixteen original native metre-space regions")
	check(view.patches.size()==3 and view.patches[0].id=="leptis_magna_coast" and view.patches[1].id=="oea_coast" and view.patches[2].id=="sabratha_coast","Three native fine pockets follow original settlement/coast ownership")
	for t in view.patch_nodes:check(t.vertex_spacing==8. and t.transform==Transform3D.IDENTITY and t.data.get_regions_active().size()==4,"Each original coast uses four native 8 m regions")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"All original detail clients share one private authority without publication")
	var coverage=native_checks(view);var controls=habitat_checks(view);var ocean_mask=verify_ocean_land(view);await settle(view);var source_contacts=contacts(view)
	var source_rivers=view.detail_world.hydrology.rivers.size();var triangles=0;var river=view.detail_world.regional_river
	if is_instance_valid(river):
		for surface in river.mesh.get_surface_count():triangles+=int(river.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX].size()/3)
	check(triangles==0 if source_rivers==0 else triangles>0,"Original source river census remains coherent with actual native ribbons")
	var coast_poses=[]
	for i in 3:
		var name=["Leptis Magna","Oea","Sabratha"][i];view.visit_name(name);await settle(view);await capture(name.to_lower().replace(" ","-")+"-native-original")
		var geo=view.frame.local_to_geo(view.focus);check(view.native_terrain_at(view.focus)==view.patch_nodes[i] and view.surface_authority.sample_surface(geo.lon,geo.lat).status=="ready","Original identity uses its native fine pocket: "+name)
		view.inspect_coast(i);await settle(view);coast_poses.append(pose(view));await capture(name.to_lower().replace(" ","-")+"-native-coast")
		var ocean_count=0
		for t in view.patch_nodes:
			if t.ocean_enabled:ocean_count+=1
		check(ocean_count==1 and view.patch_nodes[i].ocean_enabled and not view.parent_terrain.ocean_enabled and view.native_terrain_at(view.focus)==view.patch_nodes[i],"Each coastal bookmark activates exactly its own native plugin ocean")
	for g in [Vector2(14.2908,32.6328),Vector2(13.1776,32.8967),Vector2(12.4842,32.8067),Vector2(14.,31.)]:
		var c=view.detail_world.presentation.climate(g.x,g.y);climate_probes.append({"lon":g.x,"lat":g.y,"colour":[c.r,c.g,c.b,c.a]})
	view.inspect_desert();await settle(view);await capture("tripolitania-interior-habitat");var trees=view.detail_world.native_trees.active_count;check(trees<=256,"Original native tree promotion remains bounded")
	view.inspect_island();await capture("tripolitania-overview");var complete=true
	for rect in view.parent_terrain.material.get_shader_param("native_patch_rects"):complete=complete and rect==Vector4.ZERO
	for t in view.patch_nodes:check(not t.visible and not t.ocean_enabled,"Distant regional rendering hides finite fine clipmaps and their oceans")
	check(complete and view.parent_terrain.ocean_enabled,"Wide parent ground/ocean has no uncovered fine cutouts")
	view.visit_name("Leptis Magna");await settle(view);check(view.patch_nodes[0].visible and view.parent_terrain.material.get_shader_param("native_patch_rects")[0]!=Vector4.ZERO,"Close navigation restores native fine ground/ownership")
	await view.prepare_close();view.free();for i in 6:await process_frame
	var references={}
	for i in 3:
		var key=["leptis-magna","oea","sabratha"][i];comparison_pose=coast_poses[i];await original_egypt_reference("original-"+key+"-coast-reference");references[key]=FileAccess.get_sha256(out+"original-"+key+"-coast-reference.png")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"coverage":coverage,"fineHabitatControls":controls,"regionalOceanLandMask":ocean_mask,"sceneryContacts":source_contacts,"sourceRivers":source_rivers,"riverTriangles":triangles,"nativeTreeInstances":trees,"climateProbes":climate_probes,"coastPoses":coast_poses,"originalReferences":references,"scope":"Actual native original Tripolitania settlement detail, three original closed coasts and plugin oceans, original African oasis/global habitat and source hydrology. Original lake census zero. No campaign publication; remaining shore/harbor contacts, materials, zoom edges and gameplay parity remain cutover gates."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_TRIPOLITANIA_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)

func native_checks(view):
	var counts=[]
	for i in 3:
		var m=view.patches[i];var rings=JSON.parse_string(FileAccess.get_file_as_string(m.nativeDirectory.trim_suffix("regions")+"coast/rings.json")).rings;var samples=0;var errors=0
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
	var nodes=[view.parent_terrain];nodes.append_array(view.patch_nodes)
	for t in nodes:check(t.material.get_shader_param("south_nubia_oases")!=null and t.material.shader_override.code.contains("egypt_campaign_ground("),"Native PBR ground binds the original Egypt alluvium field")
	return counts
func contacts(view):
	var nodes=[];var count=0;var maximum=0.
	for group in [view.detail_world.scenery.roots,view.detail_world.scenery.local_roots]:
		for cell in group.values():
			if not cell.visible:continue
			for node in cell.get_children():
				if node.multimesh.instance_count>0:nodes.append(node)
	var per_node=maxi(1,mini(32,1024/maxi(1,nodes.size())))
	for node in nodes:
		var stride=maxi(1,ceili(float(node.multimesh.instance_count)/per_node))
		for i in range(0,node.multimesh.instance_count,stride):
			var p=node.global_transform*node.multimesh.get_instance_transform(i).origin;var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
			check(sample.status=="ready" and sample.land_or_water=="land","Original Tripolitania scenery remains on actual native land")
			maximum=maxf(maximum,absf(sample.elevation_metres-p.y));count+=1
	check(count>50 and maximum<.03,"Adaptive original scenery contact samples agree with actual native height")
	return {"samples":count,"maximumErrorMetres":maximum,"sampling":"Adaptive per visible original multimesh, up to 32 samples per node within a 1024-point target budget"}
