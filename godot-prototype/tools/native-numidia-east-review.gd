extends "res://tools/native-punic-africa-review.gd"
func habitat_checks(view):
	var habitat=preload("res://native_numidia_east_habitat.gd").new();var authoring=preload("res://tools/native-numidia-east-shore-controls.gd").new();var maximum=0.;var samples=0;var authored_coast=0;var authoring_error=0.;var witnesses=[]
	for i in 4:
		var m=view.patches[i];var t=view.patch_nodes[i];var shore=load(m.shoreType).get_image()
		for y in range(100,int(m.imageSize[1])-100,61):
			for x in range(100,int(m.imageSize[0])-100,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var h=t.data.get_surface_height(p)
				if h<0. or not authoring.source_land(m,x,y):continue
				if h<12.:
					var expected=authoring.expected(m,view.frame,x,y,h)
					if expected.authored:
						authored_coast+=1;authoring_error=maxf(authoring_error,absf(t.data.get_control_blend(p)-expected.blend))
						check(t.data.get_control_base_id(p)==1 and t.data.get_control_overlay_id(p)==2 and not t.data.get_control_auto(p),"Source-authored sandy transition retains explicit control IDs")
						if witnesses.size()<8:witnesses.append({"id":m.id,"x":x,"y":y,"distanceMetres":expected.distanceMetres,"rawSand":expected.rawSand,"smoothedShore":shore.get_pixel(x,y).r,"expectedBlend":expected.blend,"actualBlend":t.data.get_control_blend(p)})
						continue
				maximum=maxf(maximum,absf(t.data.get_control_blend(p)-habitat.wet(view.frame.local_to_geo(p))));samples+=1
				if t.data.get_control_auto(p) or t.data.get_control_overlay_id(p)!=2:check(false,"Original Punic Africa native habitat retains explicit controls")
	authoring.release()
	check(samples>3000 and maximum<1./255.,"Imported coastal habitat agrees with independent original GDScript climate")
	check(authored_coast>0 and authoring_error<.000001,"Authored shore controls match independent original coast/DEM predicate and exact quantized blend")
	return {"samples":samples,"maximumBlendDifference":maximum,"authoredCoastalSamplesSeparate":authored_coast,"maximumAuthoredControlDifference":authoring_error,"authoredControlWitnesses":witnesses,"predicate":"Original 32 m source coast/DEM field and exact near-shore distance; displayed shore texture is smoothed and is not a classification oracle."}
func verify_ocean_land(view):
	var samples=0;var mismatches=0;var land=0;var water=0
	for y in range(0,4096,37):
		for x in range(0,4096,31):
			var p=Vector3(-204800.+x*100.,0,-204800.+y*100.);var dry=view.parent_terrain.data.get_surface_height(p)>=0.;var masked=view.ocean_land_mask.get_pixel(x,y).r>.5
			if dry!=masked:mismatches+=1
			if dry:land+=1
			else:water+=1
			samples+=1
	check(samples==14763 and land>12000 and water>1000 and mismatches==0,"Regional plugin ocean exclusion agrees with independently sampled actual parent land")
	check(view.parent_terrain.ocean_material.shader.code.contains("if(numidia_east_parent_land(UV))discard;") and view.parent_terrain.ocean_material.get_shader_parameter("numidia_east_original_parent_land")!=null,"Actual private regional ocean applies source parent-land exclusion")
	var oceans=[view.parent_terrain];oceans.append_array(view.patch_nodes)
	for terrain in oceans:check(terrain.ocean_material.get_shader_parameter("original_lake_ring_count")==1 and terrain.ocean_material.shader.code.contains("if(original_inland_water(UV))discard;"),"Each private plugin ocean excludes the original inland lake polygon")
	return {"samples":samples,"land":land,"water":water,"mismatches":mismatches}

func native_checks(view):
	var counts=[]
	for i in 4:
		var m=view.patches[i];var rings=JSON.parse_string(FileAccess.get_file_as_string(m.nativeDirectory.trim_suffix("regions")+"coast/rings.json")).rings;var samples=0;var errors=0;var padding=0;var r=m.ownershipRectMetres;var owned=Rect2(r[0],r[1],r[2],r[3])
		for y in range(100,int(m.imageSize[1])-100,61):
			for x in range(100,int(m.imageSize[0])-100,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.)
				if not owned.has_point(Vector2(p.x,p.z)):padding+=1;continue
				var dry=false
				for ring in rings:
					if closed_contains(p.x,p.z,ring.points):dry=true;break
				if not view.original_lakes.at(Vector2(p.x,p.z)).is_empty():dry=false
				if absf(view.patch_nodes[i].data.get_surface_height(p))<.1:continue
				var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
				if sample.status!="ready" or (sample.land_or_water=="land")!=dry:errors+=1
				samples+=1
		check(samples>4000 and errors==0,"Owned native fine coverage agrees with independent original closed land rings and lake")
		counts.append({"id":m.id,"samples":samples,"mismatches":errors,"rings":rings.size(),"outsideOwnershipPaddingSamples":padding})
	var nodes=[view.parent_terrain];nodes.append_array(view.patch_nodes)
	for t in nodes:check(t.material.get_shader_param("south_nubia_oases")!=null and t.material.get_shader_param("east_tripolitania_oases")!=null and t.material.shader_override.code.contains("egypt_campaign_ground("),"Native PBR ground binds both ordered original African oasis layers")
	return counts

func inland_relief_checks(view):
	var result=[]
	for index in 2:
		var m=view.patches[index];var source=JSON.parse_string(FileAccess.get_file_as_string(m.nativeDirectory.trim_suffix("regions")+"source/manifest.json"));var layers=[]
		for meta in source.layers:
			check(FileAccess.get_sha256(meta.path)==meta.sha256,"Independent original inland DEM hash retained")
			layers.append({"meta":meta,"values":FileAccess.get_file_as_bytes(meta.path).to_float32_array()})
		var step=source.layers[0].pixelStepLonLat;var west=INF;var east=-INF;var north=-INF;var south=INF
		for layer in layers:
			var meta=layer.meta;west=minf(west,meta.firstSampleLonLat[0]);east=maxf(east,meta.firstSampleLonLat[0]+(meta.width-1)*step[0]);north=maxf(north,meta.firstSampleLonLat[1]);south=minf(south,meta.firstSampleLonLat[1]+(meta.height-1)*step[1])
		var w=roundi((east-west)/step[0])+1;var h=roundi((south-north)/step[1])+1;var values=PackedFloat32Array();values.resize(w*h);values.fill(NAN)
		for layer in layers:
			var meta=layer.meta;var row=roundi((meta.firstSampleLonLat[1]-north)/step[1]);var col=roundi((meta.firstSampleLonLat[0]-west)/step[0])
			for y in int(meta.height):
				for x in int(meta.width):values[(row+y)*w+col+x]=layer.values[y*int(meta.width)+x]
		var maximum=0.;var samples=0
		for y in range(100,int(m.imageSize[1])-100,61):
			for x in range(100,int(m.imageSize[0])-100,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var g=view.frame.local_to_geo(p);var px=(g.lon-west)/step[0];var py=(g.lat-north)/step[1];var col=int(px);var row=int(py);var u=px-col;var v=py-row
				check(col>=0 and row>=0 and col+1<w and row+1<h,"Independent relief probe lies inside original point lattice")
				var expected=maxf(5.5,1.5*lerpf(lerpf(values[row*w+col],values[row*w+col+1],u),lerpf(values[(row+1)*w+col],values[(row+1)*w+col+1],u),v));maximum=maxf(maximum,absf(expected-view.patch_nodes[index].data.get_surface_height(p)));samples+=1
		check(samples>4000 and maximum<.002,"Actual native inland relief matches independently sampled original DEM")
		result.append({"id":m.id,"samples":samples,"maximumDifferenceMetres":maximum,"sourceLayers":layers.size()})
	return result

func lake_boundary_distance(p,lake):
	var nearest=INF
	for ring in lake.ringsMetres:
		for i in ring.size():
			var a=Vector2(ring[i][0],ring[i][1]);var next=ring[(i+1)%ring.size()];var edge=Vector2(next[0],next[1])-a;var u=clampf((p-a).dot(edge)/maxf(.000001,edge.length_squared()),0.,1.)
			nearest=minf(nearest,p.distance_to(a+u*edge))
	return nearest

func run():
	out="res://evidence/terrain3d/native-numidia-east/review-1/"
	var reuse_original=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--review-dir="):out=arg.trim_prefix("--review-dir=")
		if arg.begins_with("--reuse-original-dir="):reuse_original=arg.trim_prefix("--reuse-original-dir=")
	assert(out.begins_with("res://evidence/terrain3d/native-numidia-east/") and out.ends_with("/"));assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_numidia_east.tscn").instantiate();root.add_child(view)
	check(view.native_ready and view.detail_world!=null and view.detail_world.prepared,"Eastern Numidia original native presentation initializes")
	if not view.native_ready:quit(1);return
	check(view.marker_records.size()==20 and view.detail_world.catana_instances==0,"All twenty original records retain complete identities and statuses")
	check(view.parent_terrain.data.get_regions_active().size()==16 and view.parent_terrain.transform==Transform3D.IDENTITY,"Original parent has sixteen metre-native regions")
	check(view.patches.size()==4 and view.patches[0].id=="calama_relief" and view.patches[1].id=="thubursicum_relief" and view.patches[2].id=="hippo_regius_coast" and view.patches[3].id=="numidia_east_lake","Four fine pockets have explicit ordered ownership")
	for i in 4:
		var t=view.patch_nodes[i];check(t.vertex_spacing==8. and t.transform==Transform3D.IDENTITY and t.data.get_regions_active().size()==(6 if i==3 else 4),"Fine terrain has the complete original bounded native region set")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"All original clients share one private authority without campaign publication")
	var coverage=native_checks(view);var relief=inland_relief_checks(view);var controls=habitat_checks(view);var ocean_mask=verify_ocean_land(view);var lakes=lake_checks(view)
	var fine_lake_beds=0;var fine_lake_error=0.;var lake=view.original_lakes.records[0];var b=lake.boundsMetres
	for y in range(1,51):
		for x in range(1,51):
			var p=Vector3(lerpf(b[0],b[2],x/51.),0,lerpf(b[1],b[3],y/51.));var g=view.frame.local_to_geo(p)
			if view.original_lakes.at(Vector2(p.x,p.z)).is_empty():continue
			check(view.native_terrain_at(p)==view.patch_nodes[3],"Whole original lake has detailed native ownership")
			if lake_boundary_distance(Vector2(p.x,p.z),lake)<300.:continue
			var sample=view.surface_authority.sample_surface(g.lon,g.lat,true)
			check(sample.status=="ready" and sample.land_or_water=="water" and sample.lake_id==lake.id,"Whole original lake deep-water queries retain original identity")
			fine_lake_error=maxf(fine_lake_error,absf(view.patch_nodes[3].data.get_surface_height(p)+23.));fine_lake_beds+=1
	check(fine_lake_beds>1000 and fine_lake_error<.002,"Original lake fine deep beds retain authored 25 m depth; near-bank samples separate")
	lakes.fineBedSamples=fine_lake_beds;lakes.maximumFineBedDifferenceFromDeepMetres=fine_lake_error
	await settle(view);var source_contacts=contacts(view)
	# Calama is farther than the original renderer's 80 km ribbon radius from
	# these eastern source lines. Inspect an actual retained original vertex.
	view.set_pose(9.220829,36.640284,8000.,48.,15.,"Original source rivers - retained centreline geometry");await settle(view);await capture("original-source-rivers-native")
	var river_pose=pose(view);var source_rivers=view.detail_world.hydrology.rivers.size();var triangles=0;var river=view.detail_world.regional_river
	if is_instance_valid(river):
		for surface in river.mesh.get_surface_count():triangles+=int(river.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX].size()/3)
	check(source_rivers==3 and triangles>0,"All three original source river records remain and produce covered ribbon geometry")
	var reference_poses=[]
	for index in 2:
		var name=["Calama","Thubursicum Numidarum"][index];view.visit_name(name);await settle(view);reference_poses.append(pose(view));await capture(["calama-native-relief","thubursicum-native-relief"][index])
		check(view.native_terrain_at(view.focus)==view.patch_nodes[index],"Original inland settlement uses its own fine relief")
		var oceans=0
		for t in view.patch_nodes:
			if t.ocean_enabled:oceans+=1
		check(oceans==0 and not view.parent_terrain.ocean_enabled,"Close inland view disables all marine oceans")
	for index in [2,3]:
		view.inspect_coast(index);await settle(view);reference_poses.append(pose(view));await capture(["hippo-regius-native-coast","northern-native-coast"][index-2])
		var oceans=0
		for t in view.patch_nodes:
			if t.ocean_enabled:oceans+=1
		check(oceans==1 and view.patch_nodes[index].ocean_enabled and not view.parent_terrain.ocean_enabled and view.native_terrain_at(view.focus)==view.patch_nodes[index],"Each coastal bookmark enables exactly its own plugin ocean")
	for g in [Vector2(7.4303,36.4644),Vector2(7.6581,36.1936),Vector2(7.7461,36.8858),Vector2(9.6,37.23),Vector2(9.7,33.95)]:
		var c=view.detail_world.presentation.climate(g.x,g.y);climate_probes.append({"lon":g.x,"lat":g.y,"colour":[c.r,c.g,c.b,c.a]})
	view.inspect_lake();await settle(view);await capture("original-northern-lake-native");var water=view.surface_authority.sample_surface(view.frame.local_to_geo(view.focus).lon,view.frame.local_to_geo(view.focus).lat,true)
	check(water.land_or_water=="water" and water.lake_id=="source-lake-116-0" and absf(water.elevation_metres-2.)<.0001,"Lake bookmark uses calm original water at 2 m")
	var oceans=0
	for t in view.patch_nodes:
		if t.ocean_enabled:oceans+=1
	check(oceans==0 and not view.parent_terrain.ocean_enabled,"Close original lake view disables every marine ocean")
	view.inspect_desert();await settle(view);await capture("eastern-numidia-interior-habitat");var trees=view.detail_world.native_trees.active_count;check(trees<=256,"Original native tree promotion remains within its cap")
	view.inspect_island();await capture("eastern-numidia-overview");var complete=true
	for rect in view.parent_terrain.material.get_shader_param("native_patch_rects"):complete=complete and rect==Vector4.ZERO
	for t in view.patch_nodes:check(not t.visible and not t.ocean_enabled,"Wide view restores full parent ground without finite fine oceans")
	check(complete and view.parent_terrain.ocean_enabled,"Wide parent ground and land-masked ocean are complete")
	view.visit_name("Calama");await settle(view);check(view.patch_nodes[0].visible and view.parent_terrain.material.get_shader_param("native_patch_rects")[0]!=Vector4.ZERO,"Returning to a close view restores detailed terrain")
	await view.prepare_close();view.free();for i in 6:await process_frame
	var references={}
	var reuse_proof={}
	if not reuse_original.is_empty():
		assert(reuse_original.begins_with("res://evidence/terrain3d/native-numidia-east/") and reuse_original.ends_with("/") and reuse_original!=out)
		var old=JSON.parse_string(FileAccess.get_file_as_string(reuse_original+"validation.json"))
		check(old.failures==["Imported coastal habitat agrees with independent original GDScript climate","All three original source river records remain and produce covered ribbon geometry"] and old.originalReferences.size()==4,"Reused original-renderer evidence has only the diagnosed smoothed-shore and out-of-range river test failures")
		# JSON's decimal representation need not round-trip the last binary-double
		# bit. Compare camera/geographic units explicitly, below 0.02 mm on ground.
		var geographic_error=0.;var angular_error=0.;var range_error=0.;var climate_error=0.
		check(old.referencePoses.size()==reference_poses.size() and old.climateProbes.size()==climate_probes.size(),"Original reference pose and climate probe counts unchanged")
		for i in reference_poses.size():
			for key in ["lon","lat"]:geographic_error=maxf(geographic_error,absf(old.referencePoses[i][key]-reference_poses[i][key]))
			for key in ["fov","pitch","yaw"]:angular_error=maxf(angular_error,absf(old.referencePoses[i][key]-reference_poses[i][key]))
			range_error=maxf(range_error,absf(old.referencePoses[i].distanceMetres-reference_poses[i].distanceMetres))
		for i in climate_probes.size():
			for key in ["lon","lat"]:geographic_error=maxf(geographic_error,absf(old.climateProbes[i][key]-climate_probes[i][key]))
			for c in 4:climate_error=maxf(climate_error,absf(old.climateProbes[i].colour[c]-climate_probes[i].colour[c]))
		check(geographic_error<1e-10 and angular_error<1e-10 and range_error<1e-6 and climate_error<1e-12,"Original source references retain matching geographic poses and original/native climate probes below decimal serialization precision")
		for name in old.originalReferences:
			var source=reuse_original+"original-"+name+"-reference.png";check(FileAccess.get_sha256(source)==old.originalReferences[name],"Original-renderer reference image unchanged: "+name);check(DirAccess.copy_absolute(source,out+"original-"+name+"-reference.png")==OK,"Retain bound original-renderer reference: "+name);references[name]=FileAccess.get_sha256(out+"original-"+name+"-reference.png")
		reuse_proof={"validation":reuse_original+"validation.json","sha256":FileAccess.get_sha256(reuse_original+"validation.json"),"scope":"Actual original renderer captured by prior GPU review; its two failures were the diagnosed shore-control test and river inspection outside the original draw radius. Poses, climate probes and all four image hashes reverified; native data/materials unchanged."}
		reuse_proof.maximumGeographicDifferenceDegrees=geographic_error;reuse_proof.maximumAngularDifferenceDegrees=angular_error;reuse_proof.maximumRangeDifferenceMetres=range_error;reuse_proof.maximumClimateChannelDifference=climate_error
	else:
		for i in 4:
			var name=["calama","thubursicum","hippo-regius","northern-coast"][i];comparison_pose=reference_poses[i];await original_egypt_reference("original-"+name+"-reference");references[name]=FileAccess.get_sha256(out+"original-"+name+"-reference.png")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"coverage":coverage,"inlandRelief":relief,"fineHabitatControls":controls,"regionalOceanLandMask":ocean_mask,"lakes":lakes,"sceneryContacts":source_contacts,"sourceRivers":source_rivers,"riverTriangles":triangles,"nativeTreeInstances":trees,"climateProbes":climate_probes,"referencePoses":reference_poses,"originalReferences":references,"scope":"Actual native eastern Numidia detail, original twenty identities, source relief/closed coasts and private plugin oceans, ordered African habitat and shared-authority scenery/rivers/lake water. Original full lake retains triangle topology and 2 m level. No gameplay publication or shore/bank/harbor certification; full parity/materials/zoom gates remain."}
	result.riverPose=river_pose;result.originalReferenceReuse=reuse_proof;FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_NUMIDIA_EAST_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
