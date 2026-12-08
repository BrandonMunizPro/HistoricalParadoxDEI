extends SceneTree
var out="res://evidence/terrain3d/native-anatolia-west/review-1/"
var reference=""
var failures=[]
var checks=0
var comparison_pose={}
func _initialize():call_deferred("run")
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func settle(view):
	var deadline=Time.get_ticks_msec()+120000;var stable=0
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if view.detail_world.visible_detail_ready() else 0
		if stable>=6:break
	check(stable>=6,"Original Western Anatolian scenery producers settle: "+view.review_title)
func capture(name):
	for i in 12:await process_frame
	RenderingServer.force_draw();check(root.get_texture().get_image().save_png(out+name+".png")==OK,"Actual GPU capture "+name)
func closed_coast(view):
	var m=view.patches[0];var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/ephesus-kusadasi-v1/coast/rings.json"))
	var count=0;var mismatches=0
	for y in range(100,int(m.imageSize[1])-100,61):
		for x in range(100,int(m.imageSize[0])-100,53):
			var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var expected=false
			for ring in data.rings:
				if closed_contains(p.x,p.z,ring.points):expected=true;break
			var h=view.patch_nodes[0].data.get_surface_height(p)
			if absf(h)<.1:continue
			var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
			if sample.status!="ready" or (sample.land_or_water=="land")!=expected:mismatches+=1
			count+=1
	check(count>6000 and mismatches==0,"Original closed Ephesus/Kusadasi rings match actual native coast queries")
	return {"samples":count,"mismatches":mismatches,"predicate":"Independent scalar float64 even-odd original JSON rings"}
func contacts(view):
	var count=0;var maximum=0.
	for group in [view.detail_world.scenery.roots,view.detail_world.scenery.local_roots]:
		for cell in group.values():
			if not cell.visible:continue
			for node in cell.get_children():
				for i in range(0,node.multimesh.instance_count,37):
					var p=node.global_transform*node.multimesh.get_instance_transform(i).origin;var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
					check(sample.status=="ready" and sample.land_or_water=="land","Original Western Anatolian scenery stays on native land")
					maximum=maxf(maximum,absf(sample.elevation_metres-p.y));count+=1
	check(count>50 and maximum<.03,"Original Western Anatolian scenery agrees with actual native height")
	return {"samples":count,"maximumErrorMetres":maximum}
func original_reference():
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
	await capture("original-ephesus-reference");world.free();for i in 6:await process_frame
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.trim_prefix("--out=")
		if arg.begins_with("--reference="):reference=arg.trim_prefix("--reference=")
	assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_anatolia_west.tscn").instantiate();root.add_child(view);check(view.native_ready and view.detail_world.prepared,"Western Anatolian original presentation initializes")
	if not view.native_ready:await view.prepare_close();view.free();quit(1);return
	check(view.marker_records.size()==49 and view.detail_world.catana_instances==0,"Exactly 49 original Western Anatolian identities retained without an out-of-area city")
	check(view.patch_nodes[0].vertex_spacing==8. and view.patch_nodes[0].data.get_regions_active().size()==6 and view.patch_nodes[0].transform==Transform3D.IDENTITY,"Actual native 8 m Ephesus/Kusadasi geometry uses identity metre transform")
	check(view.patch_nodes[0].ocean_enabled,"Native close ocean is enabled on Ephesus/Kusadasi coast")
	check(view.surface_authority==view.detail_world.terrain_surface_authority and view.surface_authority.providers.size()==1,"All Western Anatolian presentation clients share exactly one private authority")
	check(view.review_title.contains("rocky") and view.focus.y>=16. and view.focus.y<=120. and view.patch_nodes[0].data.get_control_base_id(view.focus)!=1,"Opening bookmark is an actual raised original rocky coast")
	var compatibility=parent_compatibility(view)
	var geo=view.frame.local_to_geo(view.focus);comparison_pose={"lon":geo.lon,"lat":geo.lat,"distanceMetres":view.distance,"pitch":view.pitch,"yaw":view.yaw,"fov":42.}
	check(view.patch_nodes[0].ocean_material.get_shader_parameter("regional_shore_type")!=null,"Derived ocean retains original rocky/sandy field")
	check(view.parent_terrain.data.get_regions_active().size()==24 and view.parent_terrain.transform==Transform3D.IDENTITY,"Bounded original Greek parent uses actual native metre geometry")
	var lakes=lake_checks(view);check(view.parent_terrain.ocean_material.get_shader_parameter("original_lake_ring_count")==1,"Plugin sea excludes the exact original inland-water polygon");var coast=closed_coast(view);await settle(view);var source_contacts=contacts(view);await capture("ephesus-native-coast")
	check(view.detail_world.native_trees.active_count>0 and view.detail_world.native_trees.active_count<=256,"Western Anatolian original tree anchors use bounded real native instances")
	view.inspect_beach();await settle(view)
	check(view.patch_nodes[0].data.get_control_base_id(view.focus)==1 and not view.patch_nodes[0].data.get_control_auto(view.focus) and view.patch_nodes[0].data.get_control_blend(view.focus)<.5,"Ephesus beach bookmark uses actual visible native sand controls")
	check(view.focus.y>0. and view.focus.y<12.,"Ephesus beach bookmark is a low original sandy shore")
	var beach_geo=view.frame.local_to_geo(view.focus);var beach_pose={"lon":beach_geo.lon,"lat":beach_geo.lat,"distanceMetres":view.distance,"pitch":view.pitch,"yaw":view.yaw,"fov":42.}
	await capture("ephesus-native-sand")
	for entry in [["ephesus-native-original",func():view.visit_name("Ephesus")],["priene-native-original",func():view.visit_name("Priene")],["miletus-native-original",func():view.visit_name("Miletus")],["sardis-native-original",func():view.visit_name("Sardis")],["original-inland-water",view.inspect_lake]]:
		entry[1].call();await settle(view);await capture(entry[0])
		if entry[0]=="original-inland-water":check(view.review_title.contains("source-lake-46-0") and not view.original_lakes.at(Vector2(view.focus.x,view.focus.z)).is_empty(),"Original inland-water bookmark targets the actual visible lake")
	view.inspect_island();await capture("aegean-native-overview");check(view.parent_terrain.ocean_enabled and not view.patch_nodes[0].ocean_enabled,"Western Anatolian regional view uses parent ocean")
	await view.prepare_close();view.free();for i in 6:await process_frame
	await original_reference()
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"closedCoast":coast,"lakes":lakes,"parentCompatibility":compatibility,"beachPose":beach_pose,"comparisonPose":comparison_pose,"sceneryContacts":source_contacts,"originalComparisonSha256":FileAccess.get_sha256(out+"original-ephesus-reference.png"),"scope":"Actual native Western Anatolian coast, original island/Anatolian/mainland source precedence, rocky/sandy controls, original identities/scenery and shared visible surface authority. Private visual consumer, not gameplay or bank-contact cutover."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_WEST_ANATOLIA_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)

func closed_contains(x,z,points):
	# Retain original JSON scalar precision, as verified after the packed
	# polygon predicate discrepancy in the earlier western-Greek review.
	var inside=false;var j=points.size()-1
	for i in points.size():
		var a=points[j];var b=points[i]
		if (a[1]>z)!=(b[1]>z) and x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0]:inside=not inside
		j=i
	return inside

func parent_compatibility(view):
	var old=Terrain3D.new();old.vertex_spacing=100.;old.collision_mode=0;old.free_editor_textures=false;old.data_directory="res://data/terrain3d/native-regions/anatolia-west-parent-v2/regions";root.add_child(old);old.visible=false
	var m=view.patches[0];var maximum=0.;var samples=0
	for z in range(int(m.startMetres[1]),int(m.startMetres[1]+m.imageSize[1]*8.),900):
		for x in range(int(m.startMetres[0]),int(m.startMetres[0]+m.imageSize[0]*8.),900):
			var p=Vector3(x,0,z);maximum=maxf(maximum,absf(old.data.get_surface_height(p)-view.parent_terrain.data.get_surface_height(p)));samples+=1
	check(samples>2000 and maximum<.002,"Eastern guard preserves the fine coast's recorded parent heights");old.free();return {"samples":samples,"maximumDifferenceMetres":maximum}

func lake_checks(view):
	var lake_count=0;var water_samples=0;var hole_samples=0;var maximum=0.;var exposed=0
	for lake in view.original_lakes.records:
		var b=lake.boundsMetres;var found=false
		for y in range(1,20):
			for x in range(1,20):
				var point=Vector2(lerpf(b[0],b[2],x/20.),lerpf(b[1],b[3],y/20.));var selected=view.original_lakes.at(point)
				if selected.get("id","")!=lake.id:continue
				var p=Vector3(point.x,0,point.y);var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat,true);var water=view.surface_authority.providers[view.surface_authority.default_provider].sample_water_surface(geo.lon,geo.lat)
				check(sample.status=="ready" and sample.land_or_water=="water" and sample.lake_id==lake.id,"Original lake identity/water classification retained")
				maximum=maxf(maximum,absf(sample.elevation_metres-lake.waterLevelMetres));check(water.status=="ready" and absf(water.elevation_metres-lake.waterLevelMetres)<.0001,"Original regional lake water level retained")
				if view.parent_terrain.data.get_surface_height(p)>lake.waterLevelMetres+.5:exposed+=1
				water_samples+=1;found=true
				if water_samples%8==0:break
			if found:break
		check(found,"Original lake has a real authority contact sample")
		lake_count+=1
		var rings=view.original_lakes.polygons[lake.id]
		for i in range(1,rings.size()):
			var polygon=rings[i];var center=Vector2.ZERO
			for p in polygon:center+=p
			center/=polygon.size()
			if Geometry2D.is_point_in_polygon(center,polygon):
				check(view.original_lakes.at(center).is_empty(),"Original lake island hole stays dry")
				var rendered=false;var a=view.original_lakes.node.mesh.surface_get_arrays(0);var vertices=a[Mesh.ARRAY_VERTEX]
				for tri in range(0,vertices.size(),3):
					var points=[]
					for j in 3:
						var p=view.original_lakes.node.global_transform*vertices[tri+j];points.append(Vector2(p.x,p.z))
					var denominator=(points[1]-points[0]).cross(points[2]-points[0])
					if absf(denominator)<.0001:continue
					var u=(center-points[0]).cross(points[2]-points[0])/denominator;var v=(points[1]-points[0]).cross(center-points[0])/denominator
					if u>0. and v>0. and u+v<1.:rendered=true;break
				check(not rendered,"Actual original lake water triangles preserve the island hole");hole_samples+=1
	check(lake_count==1 and water_samples>=1 and maximum<.0001,"Original western-Anatolian lake shares one visible surface authority")
	check(exposed==0,"Original lake surfaces cover the native bed at sampled contacts")
	var vertices=view.original_lakes.node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX];var rendered_error=0.
	for vertex in vertices:rendered_error=maxf(rendered_error,absf((view.original_lakes.node.global_transform*vertex).y-view.original_lakes.records[0].waterLevelMetres))
	check(vertices.size()==213 and rendered_error<.001,"Actual original lake mesh retains 71 triangles at the original rendered level")
	return {"lakes":lake_count,"waterSamples":water_samples,"holeSamples":hole_samples,"maximumLevelErrorMetres":maximum,"exposedBedSamples":exposed,"renderedTriangles":int(vertices.size()/3),"maximumRenderedLevelErrorMetres":rendered_error}
