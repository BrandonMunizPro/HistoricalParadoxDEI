extends SceneTree
var failures=[]
var checks=0
var out="res://evidence/terrain3d/sicily-native/details-v1/review-1/"
var original_reference=""
func _initialize():call_deferred("run")
func check(ok,message):
	checks+=1
	if not ok:failures.append(message);push_error(message)
func draw(viewport=root):
	for i in 12:await process_frame
	RenderingServer.force_draw();return viewport.get_texture().get_image()
func settle(view):
	var detail=view.detail_world;detail.set_process(true)
	var deadline=Time.get_ticks_msec()+90000;var stable=0
	while Time.get_ticks_msec()<deadline:
		await process_frame
		stable=stable+1 if detail.visible_detail_ready() else 0
		if stable>=6:break
	check(stable>=6,"Original detail producers settle at "+view.review_title)
	detail.set_process(false)
	while detail.scenery.busy or detail.river_building:await process_frame
	detail.adapt_scenery()
func changed(a,b):
	var result=0
	for y in range(0,a.get_height(),5):
		for x in range(360,a.get_width(),5):
			var p=a.get_pixel(x,y);var q=b.get_pixel(x,y)
			if absf(p.r-q.r)+absf(p.g-q.g)+absf(p.b-q.b)>.05:result+=1
	return result
func tree_contacts(view):
	var d=view.detail_world;var maximum=0.;var samples=0
	for group in [d.scenery.roots,d.scenery.local_roots]:
		for root in group.values():
			if not root.visible:continue
			for node in root.get_children():
				check(node.has_meta("native_sicily_adapted"),"Visible source batch has native material/visibility conversion")
				for i in range(0,node.multimesh.instance_count,31):
					var point=node.global_transform*node.multimesh.get_instance_transform(i).origin
					var geo=view.frame.local_to_geo(point);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
					check(sample.status=="ready" and sample.land_or_water=="land","Source scenery stays on native Sicily land")
					maximum=maxf(maximum,absf(point.y-sample.elevation_metres));samples+=1
	check(samples>50 and maximum<.02,"Source scenery roots agree with rendered native height")
	return {"samples":samples,"maximumHeightErrorMetres":maximum}
func town_layouts(view):
	var d=view.detail_world;var maximum=0.;var count=0
	var tuning=d.read_json("data/foundation-settings.json").settlements
	for town in d.town_root.get_children():
		var record=town.get_meta("source_record");var source=d.town_records.filter(func(r):return r.id==record.id)
		check(source.size()==1 and record==source[0],"Original Sicily settlement identity and approval unchanged")
		var layout=preload("res://neutral_settlement.gd").layout(record.id.hash(),int(tuning.close_houses));var center=d.project(record.lon,record.lat)
		if town.get_child_count()==0:continue
		var houses=town.get_child(0).multimesh
		check(town.get_child_count()==2 and town.get_child(1).multimesh.instance_count==houses.instance_count,"Native-supported source houses have one foundation each")
		for i in houses.instance_count:
			var pose=houses.get_instance_transform(i);var best=INF
			for item in layout:best=minf(best,Vector2(pose.origin.x-center.x-item.offset.x,pose.origin.z-center.z-item.offset.z).length()*1000.)
			maximum=maxf(maximum,best);count+=1
	check(count>400 and maximum<.05,"Original neutral house XZ layouts retained within source float precision")
	return {"houses":count,"maximumSourceLayoutErrorMetres":maximum,"rejectedUnsupportedSourceHouses":d.rejected_houses}
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):out=arg.trim_prefix("--output=").trim_suffix("/")+"/"
		if arg.begins_with("--reference="):original_reference=arg.trim_prefix("--reference=")
	if FileAccess.file_exists(out+"validation.json"):push_error("Retain completed detail evidence; choose a new output");quit(1);return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var view=load("res://sicily_native.tscn").instantiate();root.add_child(view);view.set_process(false)
	check(view.native_ready and view.detail_world.prepared,"Native Sicily and original detail systems initialize")
	check(view.marker_records.size()==15 and view.settlement_selector.item_count==16,"Selector keeps exactly the original 15 Sicily identities")
	check(view.detail_world.catana_instances>700,"Original Catana city generator is rendered")
	view.ocean_material.set_shader_parameter("time_scale",0.);view.parent_ocean_material.set_shader_parameter("time_scale",0.)
	var captures=[];var contacts={};var layouts={};var rock_geo=view.rock_lon_lat.duplicate();var rock_yaw=view.rock_yaw
	for kind in ["rock","beach","catana","etna","island"]:
		if kind=="rock":view.inspect_rock()
		elif kind=="beach":view.inspect_beach()
		elif kind=="catana":view.inspect_catana()
		elif kind=="etna":view.inspect_etna()
		else:view.inspect_island()
		await settle(view)
		var detail=view.detail_world
		var im=await draw();check(im.save_png(out+kind+".png")==OK,"Actual native Sicily detail capture: "+kind)
		var contribution=0
		if kind in ["rock","catana"]:
			detail.visible=false;var bare=await draw();detail.visible=true;contribution=changed(im,bare)
			check(contribution>200,"Transferred actors visibly contribute to "+kind)
		if kind=="rock":contacts=tree_contacts(view);layouts=town_layouts(view)
		if kind=="etna":
			check(view.parent_terrain.material.get_shader_param("sicily_volcanic_area")==Vector4(15.,37.75,.43,.55),"Etna uses original geology field")
			check(view.etna_terrain.vertex_spacing==25. and view.etna_terrain.data.get_regions_active().size()==4 and view.focus.y>4000.,"Existing original GLO-30 Etna relief renders natively at 25 m spacing")
			var error=0.
			for z in range(-2500,2501,250):
				for x in range(-2500,2501,250):
					var point=view.focus+Vector3(x,0,z);var geo=view.frame.local_to_geo(point);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat,true)
					check(sample.status=="ready" and sample.land_or_water=="land","Shared authority serves Etna native land")
					error=maxf(error,absf(sample.elevation_metres-view.etna_terrain.data.get_surface_height(point)))
			check(error<.01,"Shared Etna elevation agrees with actual native terrain")
			var geo=view.frame.local_to_geo(view.focus)
			view.set_pose(geo.lon,geo.lat,160000.,48.,75.,"Etna parent transition")
			check(not view.etna_active and not view.etna_terrain.visible and view.native_terrain_at(view.focus)==view.parent_terrain,"Island zoom returns Etna ownership to parent")
			view.inspect_etna()
			check(view.etna_active and view.native_terrain_at(view.focus)==view.etna_terrain,"Closer view restores native Etna surface authority")
		if kind=="catana":check(detail.regional_river!=null and detail.hydrology.rivers.size()==7,"Original Sicily river features transferred")
		captures.append({"name":kind,"sourceHouses":detail.house_count,"catanaParts":detail.catana_instances,"vegetation":detail.scenery.resident_composition(),"actorChangedSamplePixels":contribution,"distanceMetres":view.distance})
	await view.prepare_close();view.free()
	for i in 6:await process_frame
	# Compare against the real regular Sicily map at the same geographic coast.
	var original=null
	if not original_reference.is_empty():
		check(FileAccess.file_exists(original_reference),"Existing actual original Sicily comparison is available")
		check(DirAccess.copy_absolute(original_reference,out+"original-sicily-rock.png")==OK,"Retain unchanged-source original comparison bytes")
	else:
		original=load("res://world.tscn").instantiate();original.automation_input_locked=true;root.add_child(original);original.capture_done=true
		original.focus=Vector2(rock_geo[0],rock_geo[1]);original.goal_focus=original.focus;original.distance=1.4;original.goal_distance=1.4;original.yaw=rock_yaw;original.view_yaw=rock_yaw;original.pitch=45.;original.view_pitch=45.;original.queue_tiles()
		var deadline=Time.get_ticks_msec()+180000;var stable=0
		while Time.get_ticks_msec()<deadline:
			await process_frame
			stable=stable+1 if original.is_settled() else 0
			if stable>=6:break
		check(stable>=6,"Actual regular Sicily comparison settles")
		original.set_process(false)
		while original.scenery.busy or original.river_building or original.settlements.busy:await process_frame
		var baseline=await draw();check(baseline.save_png(out+"original-sicily-rock.png")==OK,"Actual original Sicily detail comparison captured")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"captures":captures,"sceneryContacts":contacts,"settlementLayouts":layouts,"scope":"Original Sicily procedural vegetation/assets, source settlement identities/layouts, Catana generator, hydrology and ground geology on actual native Terrain3D. Actor presentation detail and lifecycle, not full gameplay, river-bank contacts or regional cutover certification."}
	report["originalComparisonReference"]=original_reference
	report["originalComparisonSha256"]=FileAccess.get_sha256(out+"original-sicily-rock.png")
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("SICILY_DETAIL_REVIEW ",JSON.stringify(report))
	if is_instance_valid(original):original.free()
	for i in 6:await process_frame
	quit(0 if failures.is_empty() else 1)
