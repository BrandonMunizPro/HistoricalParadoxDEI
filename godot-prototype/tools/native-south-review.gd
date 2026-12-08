extends SceneTree
var out="res://evidence/terrain3d/native-south/review-1/"
var failures=[]
var checks=0
var captures=[]
var original_comparison=""
func _initialize():call_deferred("run")
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func settle(view):
	var deadline=Time.get_ticks_msec()+120000;var stable=0
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if view.detail_world.visible_detail_ready() else 0
		if stable>=6:break
	check(stable>=6,"Original southern detail producers settle: "+view.review_title)
func capture(name):
	for i in 12:await process_frame
	RenderingServer.force_draw();check(root.get_texture().get_image().save_png(out+name+".png")==OK,"GPU capture "+name)
func source_contacts(view):
	var count=0;var maximum=0.
	for group in [view.detail_world.scenery.roots,view.detail_world.scenery.local_roots]:
		for cell in group.values():
			if not cell.visible:continue
			for node in cell.get_children():
				check(node.has_meta("native_sicily_adapted"),"Visible original scenery has native material/visibility conversion")
				for i in range(0,node.multimesh.instance_count,37):
					var p=node.global_transform*node.multimesh.get_instance_transform(i).origin;var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
					check(sample.status=="ready" and sample.land_or_water=="land","Original scenery retains native land contact")
					if sample.status=="ready":maximum=maxf(maximum,absf(p.y-sample.elevation_metres))
					count+=1
	check(count>50 and maximum<.03,"Original scenery heights agree with the shared native authority")
	return {"samples":count,"maximumErrorMetres":maximum}
func closed_coast(view):
	var m=view.patches[0];var rings=[];var scope=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/calabria-strait-v2/coast/rings.json"))
	for ring in scope.rings:
		var polygon=PackedVector2Array()
		for p in ring.points:polygon.append(Vector2(p[0],p[1]))
		rings.append(polygon)
	var config=JSON.parse_string(FileAccess.get_file_as_string("res://data/coastal-focus/pellaro.json"));var b=config.bounds;var samples=0;var mismatches=0
	for y in range(100,int(m.imageSize[1])-100,61):
		for x in range(100,int(m.imageSize[0])-100,53):
			var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var legacy=view.frame.local_to_legacy(p)
			# Pellaro has an original higher-resolution local shoreline override;
			# check it separately rather than compare it to the global simplified ring.
			if legacy.x>b[0] and legacy.x<b[2] and legacy.z>b[1] and legacy.z<b[3]:continue
			var expected=false
			for ring in rings:
				if Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),ring):expected=true;break
			var h=view.patch_nodes[0].data.get_surface_height(p)
			if absf(h)<.1:continue
			var geo=view.frame.local_to_geo(p);var actual=view.surface_authority.sample_surface(geo.lon,geo.lat)
			if actual.status!="ready" or (actual.land_or_water=="land")!=expected:mismatches+=1
			samples+=1
	check(samples>5000 and mismatches==0,"Independent original closed-ring containment matches native coast queries")
	return {"samples":samples,"mismatches":mismatches}
func local_beach(view):
	var c=JSON.parse_string(FileAccess.get_file_as_string("res://data/coastal-focus/pellaro.json"));var b=c.bounds;var images={}
	for name in ["distance","coverage"]:images[name]=Image.create_from_data(int(c.size),int(c.size),false,Image.FORMAT_RF,FileAccess.get_file_as_bytes("res://data/coastal-focus/"+name+".bin"))
	var counts=0;var failures_count=0
	for y in range(80,int(c.size)-80,11):
		for x in range(80,int(c.size)-80,13):
			var uv=Vector2(float(x)/(c.size-1),float(y)/(c.size-1))
			if preload("res://environment_rules.gd").sample_image(images.coverage,uv).r<.999:continue
			var d=preload("res://environment_rules.gd").sample_image(images.distance,uv).r*1000.
			if absf(d)<16. or absf(d)>100.:continue
			var edge=minf(minf(uv.x,1.-uv.x)*(b[2]-b[0]),minf(uv.y,1.-uv.y)*(b[3]-b[1]))*1000.
			if edge<250.:continue
			var legacy=Vector3(lerpf(b[0],b[2],uv.x),0,lerpf(b[1],b[3],uv.y));var p=view.frame.legacy_to_local(legacy);var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
			if sample.status!="ready" or (sample.land_or_water=="land")!=bool(d>=0.):failures_count+=1
			counts+=1
	check(counts>30 and failures_count==0,"Original dedicated Pellaro shoreline sides retained in native beach")
	check(view.patch_nodes[0].data.get_control_base_id(view.focus)==1 and not view.patch_nodes[0].data.get_control_auto(view.focus),"Pellaro starts on actual native sand controls")
	return {"samples":counts,"mismatches":failures_count}
func original_reference():
	if not original_comparison.is_empty():
		check(FileAccess.file_exists(original_comparison),"Actual unchanged original Pellaro comparison exists")
		check(DirAccess.copy_absolute(original_comparison,out+"original-pellaro-reference.png")==OK,"Retain original Pellaro comparison bytes")
		return
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world);world.capture_done=true
	world.focus=Vector2(15.644,38.024);world.goal_focus=world.focus;world.distance=1.1;world.goal_distance=1.1;world.yaw=120.;world.view_yaw=120.;world.pitch=37.;world.view_pitch=37.;world.queue_tiles()
	var deadline=Time.get_ticks_msec()+180000;var stable=0
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if world.is_settled() else 0
		if stable>=6:break
	check(stable>=6,"Actual original Pellaro comparison settles")
	world.set_process(false)
	while world.scenery.busy or world.river_building or world.settlements.busy:await process_frame
	await capture("original-pellaro-reference");world.free();for i in 6:await process_frame
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.trim_prefix("--out=")
		if arg.begins_with("--reference="):original_comparison=arg.trim_prefix("--reference=")
	assert(not FileAccess.file_exists(out+"validation.json"));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var view=load("res://native_south.tscn").instantiate();root.add_child(view)
	check(view.native_ready and view.detail_world.prepared,"Southern native presentation loads with bound original details")
	if not view.native_ready:await view.prepare_close();view.free();quit(1);return
	check(view.marker_records.size()==18 and view.detail_world.town_counts.size()==17,"All 18 original southern identities retained, with original Catana generator")
	check(view.detail_world.catana_instances==747,"Original Catana parts preserved in overlapping southern coverage")
	check(view.parent_terrain.transform==Transform3D.IDENTITY and view.patch_nodes[0].transform==Transform3D.IDENTITY,"Parent and fine native terrain retain identity metre transforms")
	check(view.patch_nodes[0].vertex_spacing==8. and view.patch_nodes[0].data.get_regions_active().size()==6,"Six actual native fine regions at 8 m interpolation")
	check(view.patch_nodes[0].ocean_enabled and not view.parent_terrain.ocean_enabled,"Close view uses native fine ocean geometry")
	var coast=closed_coast(view);await settle(view);var beach=local_beach(view);var contacts=source_contacts(view);await capture("pellaro-native-beach")
	var tree_count=view.detail_world.native_trees.active_count;check(tree_count>0 and tree_count<=256,"Southern original tree anchors use bounded native instancing")
	for entry in [["scilla-native-rock",view.inspect_scilla],["rhegion-native-strait",view.inspect_rhegion],["messana-native-original",func():view.visit_name("Messana")],["croton-native-original",func():view.visit_name("Croton")],["locri-native-original",func():view.visit_name("Locri Epizephyrii")]]:
		entry[1].call();await settle(view);await capture(entry[0]);captures.append({"name":entry[0],"nativeTrees":view.detail_world.native_trees.active_count,"houses":view.detail_world.house_count})
	view.inspect_island();await capture("southern-native-overview");check(not view.patch_nodes[0].ocean_enabled and view.parent_terrain.ocean_enabled,"Regional zoom restores parent ocean")
	check(view.detail_world.native_trees.active_count==0,"Regional zoom restores original distant woodland")
	await view.prepare_close();view.free();for i in 6:await process_frame
	await original_reference()
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"closedCoast":coast,"originalPellaroBeach":beach,"sceneryContacts":contacts,"nativeTreesAtBeach":tree_count,"captures":captures,"originalComparisonSha256":FileAccess.get_sha256(out+"original-pellaro-reference.png"),"scope":"Actual native southern coast/actor GPU views, closed original coast and dedicated Pellaro shoreline parity, original scenery/trees and contact/lifecycle checks. Private presentation only; not a campaign/gameplay or bank/harbor cutover certificate."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_SOUTH_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
