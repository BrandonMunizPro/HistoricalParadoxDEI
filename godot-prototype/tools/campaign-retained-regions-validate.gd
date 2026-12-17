extends "res://tools/campaign-fine-stream-validate.gd"
func wait_region(controller,id,details=true):
	var deadline=Time.get_ticks_msec()+150000
	while Time.get_ticks_msec()<deadline:
		await process_frame
		if not controller.busy and controller.presented and controller.area_id==id and (not details or controller.view.detail_world.visible_detail_ready()) and controller.fine_stream.worker==null:return true
	return false
func coarse_rasters(controller):
	var stream=controller.coarse_stream;var source=stream.datasets[0]
	check(stream.terrain.region_size==source.size,"Coarse native region dimensions preserved")
	check(stream.terrain.data.get_regions_active().size()==source.maps.size(),"Actual coarse regions match active source allocation")
	for region in stream.terrain.data.get_regions_active():
		var expected=source.maps[region.location]
		check(region.get_height_map().get_data()==expected.height.get_data(),"Coarse source height bytes: "+str(region.location))
		check(region.get_control_map().get_data()==expected.control.get_data(),"Coarse source control bytes: "+str(region.location))
	for key in ["sicily_detail_origin_km","auto_overlay_texture"]:
		check(stream.terrain.material.get_shader_param(key)==source.parameters[key],"Coarse live source shader uniform: "+key)
func cell_ids(view):
	var result={}
	for id in view.detail_world.scenery.local_roots:result[id]=view.detail_world.scenery.local_roots[id].get_instance_id()
	return result
func retains(view,ids):
	var now=cell_ids(view)
	for id in ids:
		if not now.has(id) or now[id]!=ids[id]:return false
	return true
func boundary_samples(controller):
	var stream=controller.fine_stream;var d=stream.datasets[stream.active];var count=0;var maximum=0.;var worst={}
	for region in stream.terrain.data.get_regions_active():
		var span=stream.tile_size*d.spacing;var origin=Vector2(region.location)*span
		var rect=Rect2(origin,Vector2.ONE*span).intersection(d.rect)
		if not rect.has_area():continue
		var low=Vector2i(ceili((rect.position.x-origin.x)/d.spacing),ceili((rect.position.y-origin.y)/d.spacing))
		var high=Vector2i(floori((rect.end.x-origin.x)/d.spacing-.001),floori((rect.end.y-origin.y)/d.spacing-.001))
		for side in 4:
			for step in range(0,stream.tile_size,128):
				var pixel=Vector2i(clampi(step,low.x,high.x),low.y);var normal=Vector2(0,-1)
				if side==1:pixel=Vector2i(clampi(step,low.x,high.x),high.y);normal=Vector2(0,1)
				if side==2:pixel=Vector2i(low.x,clampi(step,low.y,high.y));normal=Vector2(-1,0)
				if side==3:pixel=Vector2i(high.x,clampi(step,low.y,high.y));normal=Vector2(1,0)
				var p=origin+Vector2(pixel)*d.spacing;var outside=p+normal*d.spacing*2.
				if stream.owns(Vector3(outside.x,0,outside.y)):continue
				var fine=region.get_height_map().get_pixelv(pixel).r;var parent=controller.view.parent_terrain.data.get_surface_height(Vector3(p.x,0,p.y))
				if not is_finite(fine) or not is_finite(parent):continue
				var delta=absf(fine-parent);count+=1
				if delta>maximum:maximum=delta;worst={"geo":controller.view.frame.local_to_geo(Vector3(p.x,0,p.y)),"fine":fine,"coarse":parent}
	check(count>0,"Actual fine ownership perimeter has finite source/coarse samples")
	return {"samples":count,"maximumHeightDifferenceMetres":maximum,"worst":worst,"scope":"Native vertices within two source spacings of an actual owned/unowned boundary; source/coarse delta, not a certified seam or rendered crack width."}
func run():
	out="res://evidence/terrain3d/retained-regions/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1280,800);root.gui_disable_input=true
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world);world.set_process_input(false);world.set_process_unhandled_input(false);world.campaign_ui.set_process_input(false);world.settlements.building_system.autosave=false
	if world.detail_loading!=null:world.detail_loading.queue_free();world.detail_loading=null
	pose(world,Vector2(15.644,38.024));var owner=preload("res://campaign_native_owner.gd").new();root.add_child(owner);owner.configure(world)
	check(await wait_region(owner,"south"),"Initial South coarse/fine/scenery ready")
	if not owner.presented:await owner.shutdown();await owner.drain_original_producers_for_close();finish({"initializationFailed":true});return
	var south=owner.view;var south_id=south.get_instance_id();var cells=cell_ids(south)
	var coarse_id=owner.coarse_stream.terrain.get_instance_id();var fine_id=owner.fine_stream.terrain.get_instance_id();var camera_id=owner.native_camera.get_instance_id();var world_id=owner.viewport.find_world_3d().get_instance_id()
	coarse_rasters(owner);compare_rasters(owner.fine_stream);var boundary=boundary_samples(owner)
	RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"south-before.png")
	pose(world,Vector2(15.305,37.854));check(await wait_region(owner,"sicily"),"Cold Sicily visit reaches native scenery readiness")
	coarse_rasters(owner);compare_rasters(owner.fine_stream)
	check(owner.coarse_stream.terrain.get_instance_id()==coarse_id and owner.fine_stream.terrain.get_instance_id()==fine_id,"Both native ground owners survive source change")
	check(owner.region_cache.entries.size()==2 and owner.region_cache.profile.coldLoads==2,"Two source/scenery entries are retained")
	check(not south.is_visible_in_tree() and not south.detail_world.is_processing() and south.detail_world.scenery.source_paused,"Inactive South scenery is hidden with new scheduling stopped")
	var revision=south.detail_world.scenery.source_revision()
	for i in 20:await process_frame
	check(south.detail_world.scenery.source_revision()==revision and south.detail_world.scenery.source.actor_revision.pending==0 and not south.detail_world.scenery.busy,"Parked source has drained and does not mutate while inactive")
	check(retains(south,cells),"Inactive source keeps its original scenery cell identities")
	RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"sicily.png")
	# Exit Sicily's hysteresis envelope, then revisit the original ready cells.
	pose(world,Vector2(15.8,38.4));check(await wait_region(owner,"south",false),"Warm South owner restored across regional envelope")
	pose(world,Vector2(15.644,38.024));check(await wait_region(owner,"south"),"Original ready South cells are revisitable")
	check(owner.view.get_instance_id()==south_id and retains(owner.view,cells),"Revisit reuses original view and scenery nodes")
	check(owner.region_cache.profile.coldLoads==2 and owner.region_cache.profile.reuses==1,"Revisit does not initialize another regional scene")
	check(visible_instances(owner)>0,"Retained scenery is visible after reactivation")
	coarse_rasters(owner)
	RenderingServer.force_draw();root.get_texture().get_image().save_png(out+"south-return.png")
	world.distance=600.;world.goal_distance=600.
	while owner.busy or not owner.base_presented:await process_frame
	check(owner.region_cache.entries.size()==2 and owner.coarse_stream.terrain.data.get_region_count()==0,"Strategic zoom retains bounded CPU sources and releases hidden coarse GPU regions")
	pose(world,Vector2(15.644,38.024));check(await wait_region(owner,"south"),"Strategic return restores cached source")
	check(owner.view.get_instance_id()==south_id and retains(owner.view,cells),"Strategic zoom retains original scenery identities")
	check(owner.region_cache.profile.coldLoads==2 and owner.region_cache.profile.reuses==2,"Strategic zoom does not trigger another cold regional load")
	pose(world,Vector2(13.7,42.5));check(await wait_region(owner,"central",false),"Third source initializes with bounded cache eviction")
	check(owner.region_cache.entries.size()==2 and owner.region_cache.profile.peakEntries==2 and owner.region_cache.profile.evictions==1 and not owner.region_cache.entries.has("sicily"),"LRU evicts inactive Sicily without growing cache")
	check(owner.coarse_stream.terrain.get_instance_id()==coarse_id and owner.fine_stream.terrain.get_instance_id()==fine_id and owner.native_camera.get_instance_id()==camera_id and owner.viewport.find_world_3d().get_instance_id()==world_id,"Core source changes retain both terrain owners, camera and native world")
	check(not world.visible and not world.camera.current and world.terrain_surface_authority.regions.is_empty(),"Reference renderer and uncertified gameplay registry remain inactive")
	var report={"controller":owner.snapshot(),"southCellsRetained":cells.size(),"boundary":boundary,"gpu":RenderingServer.get_video_adapter_name(),"scope":"Shared coarse ownership, exact native source data, two-entry retained scenery cache, strategic revisit, LRU eviction and close. Cold initialization, seams, performance and gameplay contacts remain."}
	await owner.shutdown();await owner.drain_original_producers_for_close()
	check(owner.region_cache.entries.is_empty() and not is_instance_valid(south) and owner.fine_stream.terrain.data.get_region_count()==0 and owner.coarse_stream.terrain.data.get_region_count()==0,"Close drains and frees retained scenery/source entries and both native data sets")
	var orphan_batches=0
	for id in Node.get_orphan_node_ids():
		if instance_from_id(id) is MultiMeshInstance3D:orphan_batches+=1
	check(not world.settlements.busy and orphan_batches==0,"Close drains reference settlement coroutines and leaves no detached MultiMesh batches")
	report["close"]={"reference":owner.reference_close.duplicate(),"orphanMultiMeshes":orphan_batches,"cacheEntries":owner.region_cache.entries.size()}
	finish(report)
func finish(extra):
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"details":extra};FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("RETAINED_REGION_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
