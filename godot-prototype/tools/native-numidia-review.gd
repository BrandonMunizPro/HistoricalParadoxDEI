extends "res://tools/native-tripolitania-review-v2.gd"
func habitat_checks(view):
	var habitat=preload("res://native_numidia_habitat.gd").new();var maximum=0.;var samples=0;var authored_coast=0
	for i in 3:
		var m=view.patches[i];var t=view.patch_nodes[i];var shore=load(m.shoreType).get_image()
		for y in range(100,3996,61):
			for x in range(100,3996,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var h=t.data.get_surface_height(p)
				if h<0.:continue
				if h<12. and t.data.get_control_base_id(p)==1 and shore.get_pixel(x,y).r>.5:authored_coast+=1;continue
				maximum=maxf(maximum,absf(t.data.get_control_blend(p)-habitat.wet(view.frame.local_to_geo(p))));samples+=1
				if t.data.get_control_auto(p) or t.data.get_control_overlay_id(p)!=2:check(false,"Original Numidia native habitat retains explicit controls")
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
	check(samples==14763 and land==10762 and water==4001 and mismatches==0,"Regional plugin ocean exclusion agrees with independently sampled actual parent land")
	check(view.parent_terrain.ocean_material.shader.code.contains("if(numidia_parent_land(UV))discard;") and view.parent_terrain.ocean_material.get_shader_parameter("numidia_original_parent_land")!=null,"Actual private regional ocean applies source parent-land exclusion")
	return {"samples":samples,"land":land,"water":water,"mismatches":mismatches}
func inland_relief_checks(view):
	var counts=[]
	for index in 2:
		var m=view.patches[index];var source=JSON.parse_string(FileAccess.get_file_as_string(m.nativeDirectory.trim_suffix("regions")+"source/manifest.json"));check(source.layers.size()==1,"Original inland DEM has one complete source tile")
		var layer=source.layers[0];var values=FileAccess.get_file_as_bytes(layer.path).to_float32_array();var maximum=0.;var samples=0
		check(FileAccess.get_sha256(layer.path)==layer.sha256,"Original inland elevation samples retain their source hash")
		for y in range(100,3996,61):
			for x in range(100,3996,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var g=view.frame.local_to_geo(p);var px=(g.lon-layer.firstSampleLonLat[0])/layer.pixelStepLonLat[0];var py=(g.lat-layer.firstSampleLonLat[1])/layer.pixelStepLonLat[1];var u=px-floor(px);var v=py-floor(py);var col=int(px);var row=int(py);var w=int(layer.width)
				check(col>=0 and row>=0 and col+1<w and row+1<int(layer.height),"Independent relief probe remains inside original source lattice")
				var expected=maxf(5.5,1.5*lerpf(lerpf(values[row*w+col],values[row*w+col+1],u),lerpf(values[(row+1)*w+col],values[(row+1)*w+col+1],u),v));maximum=maxf(maximum,absf(expected-view.patch_nodes[index].data.get_surface_height(p)));samples+=1
		check(samples>4000 and maximum<.002,"Actual native inland relief agrees with independent direct original DEM interpolation")
		counts.append({"id":m.id,"samples":samples,"maximumDifferenceMetres":maximum})
	return counts
func run():
	out="res://evidence/terrain3d/native-numidia/review-1/";assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_numidia.tscn").instantiate();root.add_child(view)
	check(view.native_ready and view.detail_world.prepared,"Numidian original native presentation initializes")
	if not view.native_ready:quit(1);return
	check(view.marker_records.size()==2 and view.detail_world.catana_instances==0,"Both complete original Cirta/Milev records remain unchanged")
	check(view.parent_terrain.data.get_regions_active().size()==16 and view.parent_terrain.transform==Transform3D.IDENTITY,"Numidian parent uses sixteen original native metre-space regions")
	check(view.patches.size()==3 and view.patches[0].id=="cirta_relief" and view.patches[1].id=="milev_relief" and view.patches[2].id=="numidian_coast","Two inland relief pockets and separate original coast have explicit ownership")
	for t in view.patch_nodes:check(t.vertex_spacing==8. and t.transform==Transform3D.IDENTITY and t.data.get_regions_active().size()==4,"Each detailed area uses four actual native 8 m regions")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"All original clients share one private authority without publication")
	var coverage=native_checks(view);var relief=inland_relief_checks(view);var controls=habitat_checks(view);var ocean_mask=verify_ocean_land(view);await settle(view);var source_contacts=contacts(view)
	var source_rivers=view.detail_world.hydrology.rivers.size();var triangles=0;var river=view.detail_world.regional_river
	if is_instance_valid(river):
		for surface in river.mesh.get_surface_count():triangles+=int(river.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX].size()/3)
	var lakes=JSON.parse_string(FileAccess.get_file_as_string(view.area_manifest_path().get_base_dir()+"/lakes.json"));check(source_rivers==0 and triangles==0 and lakes.lakes.is_empty(),"Original Numidian census has no invented river or lake")
	var reference_poses=[]
	for index in 2:
		var name=["Cirta","Milev"][index];view.visit_name(name);await settle(view);reference_poses.append(pose(view));await capture(name.to_lower()+"-native-original-relief")
		var g=view.frame.local_to_geo(view.focus);check(view.native_terrain_at(view.focus)==view.patch_nodes[index] and view.surface_authority.sample_surface(g.lon,g.lat).status=="ready","Original settlement uses its own source relief pocket: "+name)
		var ocean_count=0
		for t in view.patch_nodes:
			if t.ocean_enabled:ocean_count+=1
		check(ocean_count==0 and not view.parent_terrain.ocean_enabled,"Close inland settlement disables all marine oceans: "+name)
	view.inspect_coast();await settle(view);reference_poses.append(pose(view));await capture("numidian-native-coast")
	check(view.native_terrain_at(view.focus)==view.patch_nodes[2] and view.patch_nodes[2].ocean_enabled and not view.patch_nodes[0].ocean_enabled and not view.patch_nodes[1].ocean_enabled and not view.parent_terrain.ocean_enabled,"Original coast activates exactly its own native plugin ocean")
	for g in [Vector2(6.6114,36.3692),Vector2(6.2667,36.45),Vector2(6.,36.82),Vector2(5.5,35.5)]:
		var c=view.detail_world.presentation.climate(g.x,g.y);climate_probes.append({"lon":g.x,"lat":g.y,"colour":[c.r,c.g,c.b,c.a]})
	view.inspect_desert();await settle(view);await capture("numidia-interior-habitat");var trees=view.detail_world.native_trees.active_count;check(trees<=256,"Original tree promotion stays within its native cap")
	view.inspect_island();await capture("numidia-overview");var complete=true
	for rect in view.parent_terrain.material.get_shader_param("native_patch_rects"):complete=complete and rect==Vector4.ZERO
	for t in view.patch_nodes:check(not t.visible and not t.ocean_enabled,"Distant rendering hides finite detailed clipmaps and oceans")
	check(complete and view.parent_terrain.ocean_enabled,"Wide parent has complete ground and its land-masked plugin ocean")
	view.visit_name("Cirta");await settle(view);check(view.patch_nodes[0].visible and view.parent_terrain.material.get_shader_param("native_patch_rects")[0]!=Vector4.ZERO,"Close navigation restores fine terrain ownership")
	await view.prepare_close();view.free();for i in 6:await process_frame
	var references={}
	for i in 3:
		var name=["cirta","milev","numidian-coast"][i];comparison_pose=reference_poses[i];await original_egypt_reference("original-"+name+"-reference");references[name]=FileAccess.get_sha256(out+"original-"+name+"-reference.png")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"coverage":coverage,"inlandRelief":relief,"fineHabitatControls":controls,"regionalOceanLandMask":ocean_mask,"sceneryContacts":source_contacts,"sourceRivers":source_rivers,"riverTriangles":triangles,"originalLakes":lakes.lakes.size(),"nativeTreeInstances":trees,"climateProbes":climate_probes,"referencePoses":reference_poses,"originalReferences":references,"scope":"Actual native original Cirta/Milev relief and identities, one original Numidian coast and private plugin ocean, original African habitat and scenery on one surface authority. Original river/lake census remains zero. No gameplay publication or measured 8 m detail; remaining coast/bank/harbor contacts, materials, zoom edges and gameplay parity remain cutover gates."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_NUMIDIA_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
