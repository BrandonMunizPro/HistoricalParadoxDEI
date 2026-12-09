extends "res://tools/native-central-anatolia-review.gd"
var climate_probes=[]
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
	await capture(name);world.free();for i in 6:await process_frame
func lake_checks(view):
	var vertices=view.original_lakes.node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var offset=0;var samples=0;var holes=0;var mismatches=0;var exposed=0;var shore_samples=0;var minimum_bed=INF;var maximum=0.;var rendered_error=0.
	for lake in view.original_lakes.records:
		var count=lake.render.indices.size();var triangles=[]
		for i in range(offset,offset+count,3):
			var t=[]
			for j in 3:
				var p=view.original_lakes.node.global_transform*vertices[i+j];t.append(Vector2(p.x,p.z));rendered_error=maxf(rendered_error,absf(p.y-lake.waterLevelMetres))
			triangles.append(t)
		offset+=count
		var b=lake.boundsMetres;var wet_count=0
		for y in range(1,51):
			for x in range(1,51):
				var p=Vector2(lerpf(b[0],b[2],x/51.),lerpf(b[1],b[3],y/51.));var rendered=false
				for t in triangles:
					if triangle_contains(p,t[0],t[1],t[2]):rendered=true;break
				var queried=view.original_lakes.at(p).get("id","")==lake.id
				if queried!=rendered:mismatches+=1
				samples+=1
				if not rendered:continue
				var geo=view.frame.local_to_geo(Vector3(p.x,0,p.y));var sample=view.surface_authority.sample_surface(geo.lon,geo.lat,true)
				if sample.status!="ready" or sample.land_or_water!="water" or sample.lake_id!=lake.id:mismatches+=1
				maximum=maxf(maximum,absf(sample.elevation_metres-lake.waterLevelMetres))
				var near_bank=false
				for ring in lake.ringsMetres:
					for k in ring.size():
						var a=Vector2(ring[k][0],ring[k][1]);var c=ring[(k+1)%ring.size()];var edge=Vector2(c[0],c[1])-a;var u=clampf((p-a).dot(edge)/maxf(.000001,edge.length_squared()),0.,1.)
						if p.distance_to(a+u*edge)<300.:near_bank=true;break
					if near_bank:break
				if near_bank:shore_samples+=1
				else:
					var bed=view.parent_terrain.data.get_surface_height(Vector3(p.x,0,p.y));minimum_bed=minf(minimum_bed,bed)
					if bed>lake.waterLevelMetres+.5:exposed+=1
				wet_count+=1
		check(wet_count>0,"Original lake has actual native surface contacts: "+lake.id)
		for r in range(1,lake.ringsMetres.size()):
			var ring=lake.ringsMetres[r];var center=Vector2.ZERO
			for p in ring:center+=Vector2(p[0],p[1])
			center/=ring.size()
			if not view.original_lakes.contains_scalar(center,ring):
				var minp=Vector2(INF,INF);var maxp=Vector2(-INF,-INF)
				for p in ring:minp=minp.min(Vector2(p[0],p[1]));maxp=maxp.max(Vector2(p[0],p[1]))
				var found=false
				for y in range(1,40):
					for x in range(1,40):
						var p=minp+(maxp-minp)*Vector2(x/40.,y/40.)
						if view.original_lakes.contains_scalar(p,ring):center=p;found=true;break
					if found:break
			check(view.original_lakes.contains_scalar(center,ring),"Original island interior probe lies inside its boundary")
			check(view.original_lakes.at(center).is_empty(),"Original lake island remains dry in shared classification")
			var rendered=false
			for t in triangles:
				if triangle_contains(center,t[0],t[1],t[2]):rendered=true;break
			check(not rendered,"Actual original water mesh preserves island hole");holes+=1
	check(view.original_lakes.records.size()==1 and vertices.size()==2838 and offset==2838,"Actual water mesh retains original lake and all 946 triangles")
	check(samples==2500 and mismatches==0,"Independent actual water triangle coverage equals shared lake classification")
	check(holes==4 and exposed==0 and minimum_bed>240. and maximum<.0001 and rendered_error<.001,"Original islands, rendered lake levels and covered native beds agree")
	return {"lakes":1,"renderedTriangles":946,"topologySamples":samples,"mismatches":mismatches,"holeSamples":holes,"deepBedExposedSamples":exposed,"shoreSamplesNotCertified":shore_samples,"minimumDeepBedMetres":minimum_bed,"maximumLevelErrorMetres":maximum,"maximumRenderedLevelErrorMetres":rendered_error}
func native_checks(view):
	var counts=[]
	for i in 2:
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
	for t in [view.parent_terrain,view.patch_nodes[0],view.patch_nodes[1]]:check(t.material.get_shader_param("south_nubia_oases")!=null and t.material.shader_override.code.contains("egypt_campaign_ground("),"Native PBR ground binds the original Egypt alluvium field")
	return counts
func pose(view):
	var g=view.frame.local_to_geo(view.focus);return {"lon":g.lon,"lat":g.lat,"distanceMetres":view.distance,"pitch":view.pitch,"yaw":view.yaw,"fov":42.}
func run():
	out="res://evidence/terrain3d/native-egypt-south/review-2/";assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_egypt_south.tscn").instantiate();root.add_child(view)
	check(view.native_ready and view.detail_world.prepared,"Southern Egypt original native presentation initializes")
	if not view.native_ready:quit(1);return
	check(view.marker_records.size()==13 and view.detail_world.catana_instances==0,"Thirteen complete original identities retained without campaign duplication")
	check(view.parent_terrain.data.get_regions_active().size()==28 and view.parent_terrain.transform==Transform3D.IDENTITY,"Sourced native southern guard retains full original lake")
	check(view.patch_nodes.size()==2 and view.patches[0].id=="thebes_nile" and view.patches[1].id=="aswan_philae","Thebes and Aswan original fine ownership is correct")
	for t in view.patch_nodes:check(t.vertex_spacing==8. and t.transform==Transform3D.IDENTITY and t.data.get_regions_active().size()==4,"Actual native fine ground uses four metre-space regions")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"All southern Egypt clients share one private visible-water/ground authority")
	var coverage=native_checks(view);var lakes=lake_checks(view);await settle(view);var source_contacts=contacts(view);var thebes_pose=pose(view)
	check(not view.parent_terrain.ocean_enabled and not view.patch_nodes[0].ocean_enabled and not view.patch_nodes[1].ocean_enabled,"No coastal plugin ocean is drawn over the close Nile")
	await capture("thebes-native-original")
	var river_sources=view.detail_world.hydrology.rivers.size();var triangles=0;var river=view.detail_world.regional_river
	if is_instance_valid(river):
		for surface in river.mesh.get_surface_count():triangles+=int(river.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX].size()/3)
	check(river_sources>0 and triangles>0 and view.detail_world.nile_material!=null,"Original source Nile client renders native-adapted river triangles")
	for entry in [Vector2(32.65,25.7167),Vector2(32.8997,24.0889),Vector2(30.55,25.44),Vector2(32.5,22.5)]:
		var c=view.detail_world.presentation.climate(entry.x,entry.y);climate_probes.append({"lon":entry.x,"lat":entry.y,"colour":[c.r,c.g,c.b,c.a]})
	for name in ["Syene","Elephantine","Philae","Abydos","Dendera","Lykopolis","Kharga"]:
		view.visit_name(name);await settle(view);await capture(name.to_lower()+"-native-original")
		if name=="Syene":check(view.native_terrain_at(view.focus)==view.patch_nodes[1] and not view.parent_terrain.ocean_enabled,"Canonical Syene uses fine inland terrain without ocean")
	view.visit_name("Syene");await settle(view);var aswan_pose=pose(view)
	view.inspect_lake();await settle(view)
	check(not view.patch_nodes[0].visible and not view.patch_nodes[1].visible,"Distant lake view hides finite fine draw rings")
	var clip_rects=view.parent_terrain.material.get_shader_param("native_patch_rects");var whole=true
	for rect in clip_rects:whole=whole and rect==Vector4.ZERO
	check(whole,"Distant parent terrain has no uncovered fine cutouts")
	await capture("original-southern-lake-and-islands")
	check(view.focus.z>204800. and view.original_lakes.at(Vector2(view.focus.x,view.focus.z)).get("id","")=="source-lake-15-0" and absf(view.focus.y-269.)<.001,"Whole-lake bookmark reaches the sourced guard and original visible water level")
	check(view.marker_records.size()==13 and view.area_rect==Rect2(-204800,-204800,409600,409600),"Lake navigation preserves the original active settlement census")
	view.inspect_desert();await settle(view)
	check(view.patch_nodes[0].visible and view.patch_nodes[1].visible and view.parent_terrain.material.get_shader_param("native_patch_rects")[0]!=Vector4.ZERO,"Close navigation restores fine terrain and bounded parent clipping")
	await capture("southern-egypt-desert")
	view.inspect_island();await capture("southern-egypt-overview");check(view.parent_terrain.ocean_enabled and not view.patch_nodes[0].ocean_enabled and not view.patch_nodes[1].ocean_enabled,"Wide regional view retains parent ocean at its original nominal datum")
	await view.prepare_close();view.free();for i in 6:await process_frame
	comparison_pose=thebes_pose;await original_egypt_reference("original-thebes-reference");comparison_pose=aswan_pose;await original_egypt_reference("original-aswan-reference")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"coverage":coverage,"lakes":lakes,"sceneryContacts":source_contacts,"sourceRivers":river_sources,"riverTriangles":triangles,"climateProbes":climate_probes,"thebesPose":thebes_pose,"aswanPose":aswan_pose,"originalReferences":{"thebes":FileAccess.get_sha256(out+"original-thebes-reference.png"),"aswan":FileAccess.get_sha256(out+"original-aswan-reference.png")},"scope":"Actual native southern Egypt original detail, Egypt/Nubia habitat, whole original lake/four island holes and source Nile ribbons. Guard does not publish settlements or gameplay; bank/harbor contacts and zoom edges remain cutover gates."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_EGYPT_SOUTH_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
