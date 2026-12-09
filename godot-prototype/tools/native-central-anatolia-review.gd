extends "res://tools/native-west-anatolia-review.gd"
## Reuse actual GPU capture, scenery-contact and original-renderer harness.
func triangle_contains(p,a,b,c):
	var den=(b-a).cross(c-a)
	if absf(den)<.000001:return false
	var u=(p-a).cross(c-a)/den;var v=(b-a).cross(p-a)/den
	return u>=0. and v>=0. and u+v<=1.
func lake_checks(view):
	var vertices=view.original_lakes.node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var offset=0;var samples=0;var holes=0;var mismatches=0;var exposed=0;var maximum=0.;var rendered_error=0.
	for lake in view.original_lakes.records:
		var count=lake.render.indices.size();var triangles=[]
		for i in range(offset,offset+count,3):
			var t=[]
			for j in 3:
				var p=view.original_lakes.node.global_transform*vertices[i+j];t.append(Vector2(p.x,p.z));rendered_error=maxf(rendered_error,absf(p.y-lake.waterLevelMetres))
			triangles.append(t)
		offset+=count
		var b=lake.boundsMetres;var wet_count=0
		for y in range(1,26):
			for x in range(1,26):
				var p=Vector2(lerpf(b[0],b[2],x/26.),lerpf(b[1],b[3],y/26.));var rendered=false
				for t in triangles:
					if triangle_contains(p,t[0],t[1],t[2]):rendered=true;break
				var queried=view.original_lakes.at(p).get("id","")==lake.id
				if queried!=rendered:mismatches+=1
				samples+=1
				if not rendered:continue
				var geo=view.frame.local_to_geo(Vector3(p.x,0,p.y));var sample=view.surface_authority.sample_surface(geo.lon,geo.lat,true)
				if sample.status!="ready" or sample.land_or_water!="water" or sample.lake_id!=lake.id:mismatches+=1
				maximum=maxf(maximum,absf(sample.elevation_metres-lake.waterLevelMetres))
				if view.parent_terrain.data.get_surface_height(Vector3(p.x,0,p.y))>lake.waterLevelMetres+.5:exposed+=1
				wet_count+=1
		check(wet_count>0,"Original lake has actual native surface contacts: "+lake.id)
		for r in range(1,lake.ringsMetres.size()):
			var ring=lake.ringsMetres[r];var center=Vector2.ZERO
			for p in ring:center+=Vector2(p[0],p[1])
			center/=ring.size()
			check(view.original_lakes.contains_scalar(center,ring),"Original island interior probe lies inside its boundary")
			check(view.original_lakes.at(center).is_empty(),"Original lake island remains dry in shared classification")
			var rendered=false
			for t in triangles:
				if triangle_contains(center,t[0],t[1],t[2]):rendered=true;break
			check(not rendered,"Actual original water mesh preserves island hole");holes+=1
	check(view.original_lakes.records.size()==4 and vertices.size()==912 and offset==912,"Actual water mesh retains four original lakes and 304 triangles")
	check(samples==2500 and mismatches==0,"Independent actual water triangle coverage equals shared lake classification")
	check(holes==2 and exposed==0 and maximum<.0001 and rendered_error<.001,"Original islands, rendered lake levels and covered native beds agree")
	return {"lakes":4,"renderedTriangles":304,"topologySamples":samples,"mismatches":mismatches,"holeSamples":holes,"exposedBedSamples":exposed,"maximumLevelErrorMetres":maximum,"maximumRenderedLevelErrorMetres":rendered_error}
func interior_checks(view):
	var m=view.patches[0];var samples=0;var errors=0
	var rings=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/ancyra-interior-v1/coast/rings.json")).rings
	for z in range(100,3996,61):
		for x in range(100,3996,53):
			var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+z*8.);var land=false
			for ring in rings:
				if closed_contains(p.x,p.z,ring.points):land=true;break
			var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
			if not land or sample.status!="ready" or sample.land_or_water!="land" or view.patch_nodes[0].data.get_surface_height(p)<1.:errors+=1
			samples+=1
	check(samples>4000 and errors==0,"Actual fine Ancyra ground agrees with original closed continental coverage")
	return {"samples":samples,"mismatches":errors}
func run():
	out="res://evidence/terrain3d/native-anatolia-central/review-1/"
	assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_anatolia_central.tscn").instantiate();root.add_child(view)
	check(view.native_ready and view.detail_world.prepared,"Central Anatolian original presentation initializes")
	if not view.native_ready:quit(1);return
	check(view.marker_records.size()==7 and view.detail_world.catana_instances==0,"Seven complete original identities retained without out-of-area city")
	check(view.patch_nodes[0].vertex_spacing==8. and view.patch_nodes[0].data.get_regions_active().size()==4 and view.patch_nodes[0].transform==Transform3D.IDENTITY,"Actual fine ground uses four native 8 m metre-space regions")
	check(view.parent_terrain.data.get_regions_active().size()==16 and view.parent_terrain.transform==Transform3D.IDENTITY,"Original central parent uses 16 native metre-space regions")
	check(not view.patch_nodes[0].ocean_enabled and not view.parent_terrain.ocean_enabled,"Inland Ancyra does not display coastal ocean")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"All detail consumers share one private authority without region publication")
	check(view.parent_terrain.ocean_material.get_shader_parameter("original_lake_ring_count")==6,"Private plugin ocean exclusion binds all six original lake loops")
	var interior=interior_checks(view);var lakes=lake_checks(view)
	await settle(view);var source_contacts=contacts(view)
	var tree_count=view.detail_world.native_trees.active_count;check(tree_count<=256,"Original tree promotion remains bounded")
	var geo=view.frame.local_to_geo(view.focus);comparison_pose={"lon":geo.lon,"lat":geo.lat,"distanceMetres":view.distance,"pitch":view.pitch,"yaw":view.yaw,"fov":42.}
	await capture("ancyra-native-original")
	view.inspect_relief();await settle(view);await capture("ancyra-native-relief")
	for name in ["Gordion","Pessinus","Tyana"]:
		view.visit_name(name);await settle(view);await capture(name.to_lower()+"-native-original")
	for lake in view.original_lakes.records:
		view.inspect_lake(lake.id);await settle(view);await capture(lake.id+"-original-water")
		check(view.original_lakes.at(Vector2(view.focus.x,view.focus.z)).get("id","")==lake.id,"Original lake bookmark selects actual visible water")
	view.inspect_island();await capture("central-anatolia-overview")
	await view.prepare_close();view.free();for i in 6:await process_frame
	await original_reference()
	check(DirAccess.rename_absolute(out+"original-ephesus-reference.png",out+"original-ancyra-reference.png")==OK,"Original comparison retained at exact Ancyra pose")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"interior":interior,"lakes":lakes,"sceneryContacts":source_contacts,"nativeTreeInstances":tree_count,"comparisonPose":comparison_pose,"originalComparisonSha256":FileAccess.get_sha256(out+"original-ancyra-reference.png"),"scope":"Actual native central Anatolian terrain and original detail, seven identities, four original lakes/two island holes. Private rendering consumer; not gameplay cutover."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_CENTRAL_ANATOLIA_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
