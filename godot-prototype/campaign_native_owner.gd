extends "res://campaign_continuous_terrain.gd"
## Native visual owner. The original campaign supplies state/navigation/reference
## data only: its camera is never current and its ground never becomes visible.
var native_camera:Camera3D
var background
var base_environment:Environment
var regional_environment:Environment
var adopted_view=0
var private_authority
var owner_frame
var staged_owner_frame
var owner_revision=0
var owner_mode="base"
var owner_transitions=[]
var reference_camera_was_current=false
var features
var fine_stream
var coarse_stream
var region_cache
var sicily_lighting=preload("res://campaign_sicily_lighting.gd").new()
var sicily_ground=preload("res://campaign_sicily_ground.gd").new()
var sicily_contacts
var reference_close={"waitMs":0,"settlementWasBusy":false}
static func select_area(geo:Vector2,current=""):
	# A retained Sicily envelope also covers the opposite Strait coast. Resolve
	# that overlap from the original island mask on travel as well as cold start;
	# otherwise Sicily can retain the mainland focus indefinitely after crossing.
	if AREAS[0].bounds.has_point(geo) and AREAS[1].bounds.has_point(geo):current=""
	return preload("res://campaign_continuous_terrain.gd").select_area(geo,current)
func configure(owner):
	super.configure(owner)
	# Collapse the former two native worlds into one viewport and persistent camera.
	var old_viewport=base_viewport;var old_layer=base_layer
	base_view.reparent(viewport)
	for child in base_view.get_children():
		if child is WorldEnvironment:base_environment=child.environment;child.free()
	var old_camera=base_view.camera
	native_camera=Camera3D.new();native_camera.name="NativeCampaignCamera";viewport.add_child(native_camera);native_camera.current=true
	base_view.camera=native_camera;base_view.terrain.set_camera(native_camera);old_camera.free()
	old_viewport.free();old_layer.free();base_viewport=viewport;base_layer=layer;base_output=output
	background=preload("res://campaign_native_background.gd").new(base_view);viewport.add_child(background);background.visible=false
	owner_frame=Frame.new(base_view.frame.origin_lon,base_view.frame.origin_lat,0,"native-campaign-owner")
	private_authority=preload("res://terrain_surface_authority.gd").new(owner_frame);private_authority.register_provider("native-campaign-visual-owner-v1",self,true)
	reference_camera_was_current=world.camera.current
	world.camera.clear_current(false);render_lease.acquire();pause_original_ocean()
	features=preload("res://campaign_native_features.gd").new(self)
	features.bind_mesh(base_view.overview_material);features.bind_mesh(background.ground);features.bind_terrain(base_view.terrain)
	fine_stream=preload("res://campaign_fine_stream.gd").new();fine_stream.name="SharedFineTileStream";viewport.add_child(fine_stream);fine_stream.configure(self)
	coarse_stream=preload("res://campaign_coarse_stream.gd").new();coarse_stream.name="SharedCoarseTerrain";viewport.add_child(coarse_stream);coarse_stream.configure(self)
	region_cache=preload("res://campaign_region_cache.gd").new(self)
	sicily_contacts=preload("res://campaign_sicily_contacts.gd").new(self)
	show_base()
func campaign_requires_original():return false
func is_ready():return base_view!=null and base_view.base_ready and not closing
func can_use_frame(candidate):return candidate==owner_frame or candidate==staged_owner_frame
func publish_owner_frame(frame,mode):
	if owner_frame.origin_lon==frame.origin_lon and owner_frame.origin_lat==frame.origin_lat and owner_mode==mode:return
	owner_revision+=1;staged_owner_frame=Frame.new(frame.origin_lon,frame.origin_lat,owner_revision,"native-campaign-owner")
	private_authority.publish_frame(staged_owner_frame,func():owner_frame=staged_owner_frame;owner_mode=mode;return true)
	staged_owner_frame=null
func sample_surface(lon,lat,include_normal=false):
	if not is_ready():return {"status":"unavailable"}
	if owner_mode=="regional" and is_instance_valid(view) and view.native_ready:
		var point=view.frame.geo_to_local(lon,lat)
		var ground=fine_stream.terrain if fine_stream.owns(point) else view.parent_terrain
		if ground.data.has_regionp(point):
			var height=ground.data.get_surface_height(point)
			if not is_finite(height) and ground!=view.parent_terrain:
				# Sparse coastal tile guard vertices are stitched to this same parent.
				ground=view.parent_terrain;height=ground.data.get_surface_height(point)
			if is_finite(height):return {"status":"ready","elevation_metres":height,"land_or_water":"land" if height>=0. else "water","normal_local":ground.data.get_normal(point) if include_normal else null}
	var point=Frame.project_precise(lon,lat);var height=base_view.overview_height(point[0]*1000.,point[1]*1000.)
	if not is_finite(height):return {"status":"out_of_coverage"}
	return {"status":"ready","elevation_metres":height,"land_or_water":"land" if height>=0. else "water"}
func adopt_region():
	if adopted_view==view.get_instance_id():return
	var old=view.camera;view.camera=native_camera
	for node in view.find_children("*","Terrain3D",true,false):node.set_camera(native_camera)
	old.free()
	for child in view.get_children():
		if child is WorldEnvironment:regional_environment=child.environment;child.free()
	features.bind_region(view)
	var coarse=coarse_stream.adopt(view)
	fine_stream.bind_view(view)
	background.bind_region(view);adopted_view=view.get_instance_id()
	region_cache.remember(area_id,view,regional_environment,coarse)
func synchronize_camera():
	adopt_region()
	publish_owner_frame(view.frame,"regional")
	bridge=CameraBridge.new(private_authority)
	view.detail_world.terrain_surface_authority=private_authority
	var result=super.synchronize_camera();fine_stream.tick()
	if not sicily_lighting.sync(area_id,world,view):last_error=sicily_lighting.last_error
	var etna=fine_stream.active>=0 and fine_stream.datasets[fine_stream.active].manifest.id=="etna"
	if not sicily_ground.sync(area_id,view.parent_terrain,fine_stream.terrain,etna):last_error=sicily_ground.last_error
	if sicily_contacts!=null:sicily_contacts.tick()
	if area_id=="sicily" and world.comparison_camera.is_empty():
		var surface=sample_surface(world.focus.x,world.focus.y)
		if surface.status=="ready":
			var target_height=maxf(0.,surface.elevation_metres)*.001
			var delta=target_height-world.target.y
			world.target.y=target_height;world.camera.position.y+=delta;view.focus.y=target_height*1000.
			if not bridge.sync(world.camera,native_camera):last_error=bridge.last_error;return false
	return result
func _unhandled_input(event):
	if closing or world==null or world.automation_input_locked or world.capture_name!="":return
	if world.detail_loading!=null and world.detail_loading.covering:return
	if world.campaign_ui!=null and is_instance_valid(world.campaign_ui.modal):return
	if area_id=="sicily" and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		features.pick_site_at(event.position)
		get_viewport().set_input_as_handled()
func camera_coverage_ready():
	# Upward screen rays are sky, not a failed map. Distant geography shares the
	# same world/camera and fills outside actual resident regional tiles.
	return true
func show_original():
	# Parent loading code used this as a renderer handoff. There is no legacy
	# handoff in this owner, including menus, pitch changes or pending scenery.
	if closing:return
	if is_instance_valid(view) and view.native_ready and area_id!="":show_native()
	else:show_base()
func show_native():
	if not synchronize_camera():last_error=bridge.last_error;return
	base_view.visible=false;view.visible=true;background.visible=true
	coarse_stream.terrain.visible=true
	viewport.find_world_3d().environment=regional_environment
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;layer.visible=true
	presented=true;base_presented=false;native_camera.current=true
func show_base():
	if not is_instance_valid(base_view) or not base_view.base_ready:return
	if is_instance_valid(view):view.visible=false
	if fine_stream!=null:fine_stream.terrain.visible=false;fine_stream.terrain.ocean_enabled=false
	if coarse_stream!=null:coarse_stream.terrain.visible=false;coarse_stream.terrain.ocean_enabled=false
	base_view.visible=true;background.visible=false
	var size=world.camera.get_viewport().get_visible_rect().size;viewport.size=Vector2i(size);output.size=size
	base_view.synchronize(world.camera,world.focus.x,world.focus.y,world.distance)
	publish_owner_frame(base_view.frame,"base")
	bridge=CameraBridge.new(private_authority);bridge.sync(world.camera,native_camera)
	viewport.find_world_3d().environment=base_environment
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;layer.visible=true
	presented=false;base_presented=true;native_camera.current=true
func _process(delta):
	update_presentation()
	if features!=null and not closing:features.tick(delta)
func update_presentation():
	if world==null or closing:return
	# A reference scene may continue updating UI/state, but cannot draw terrain.
	world.visible=false;world.camera.clear_current(false);render_lease.acquire();pause_original_ocean()
	adapt_campaign_menu()
	var area=select_area(world.focus,area_id) if world.distance<=120. else {}
	if busy:return # Drain the prior scenery against its still-visible native frame.
	if area.is_empty():
		if is_instance_valid(view):unload_area()
		else:show_base()
		return
	if failed_areas.has(area.id):show_base();return
	if area.id!=area_id:load_area(area);return
	if not is_instance_valid(view) or not view.native_ready:show_base();return
	show_native()
	if not view.detail_world.visible_detail_ready():pending_detail_frames+=1
func load_area(area):
	if area.id=="sicily":
		area=area.duplicate();area.scene="res://sicily_coastal.tscn"
	busy=true;pending_id=area.id
	await region_cache.park_active()
	if closing:busy=false;return
	if region_cache.entries.has(area.id):
		var began=Time.get_ticks_msec();region_cache.activate(area.id);pending_id="";busy=false
		transitions.append({"area":area.id,"loadMs":Time.get_ticks_msec()-began,"retained":true});return
	await region_cache.make_room()
	if closing:busy=false;return
	show_base();await super.load_area(area)
func unload_area():
	busy=true;await region_cache.park_active();show_base();busy=false
func release_area():
	if region_cache==null:return
	if closing:
		await region_cache.close();await fine_stream.prepare_close();await coarse_stream.prepare_close()
	else:await region_cache.park_active()
	viewport.find_world_3d().environment=null
func snapshot():
	var quality={"sicilyGround":sicily_ground.snapshot(),"sicilyContacts":sicily_contacts.snapshot() if sicily_contacts!=null else {}}
	var result=super.snapshot();result.merge({"visualOwner":"native-only","nativeCamera":native_camera.get_instance_id(),"nativeWorld":viewport.find_world_3d().get_instance_id(),"referenceCameraCurrent":world.camera.current,"referenceWorldVisible":world.visible,"sharedVisualAuthority":private_authority.snapshot(),"fineStream":fine_stream.snapshot(),"coarseStream":coarse_stream.snapshot(),"regionCache":region_cache.snapshot(),"sicilyLighting":sicily_lighting.snapshot(),"nativeFeatures":features.snapshot() if features!=null else {},"scope":"Persistent native camera/world, coarse terrain and bounded fine tiles; two retained regional scenery sources. Cold initialization, seams and gameplay contact certification remain."});result.merge(quality);return result
func shutdown():
	world.set_process(false)
	if features!=null:features.close()
	await super.shutdown()
	# Release shared instancer assets and the process-wide prepared geometry
	# before the rendering device exits, after all cached source jobs are drained.
	if fine_stream.terrain.is_inside_tree():fine_stream.terrain.assets.mesh_list=[]
	if coarse_stream.terrain.is_inside_tree():coarse_stream.terrain.assets.mesh_list=[]
	var trees=preload("res://campaign_continuous_trees.gd")
	trees.prepared_geometry.clear();trees.preparation_requested=false
	# Producer retirement detaches nodes immediately but queue_free is deferred.
	# Give the SceneTree deletion queue and render commands a frame to flush.
	await get_tree().process_frame
	await get_tree().process_frame
func _exit_tree():
	# This branch never resumes the old renderer, even during teardown.
	if is_instance_valid(world):world.visible=false
	if get_tree()!=null:
		get_tree().auto_accept_quit=previous_auto_quit
		if get_tree().root.close_requested.is_connected(close_application):get_tree().root.close_requested.disconnect(close_application)
func drain_original_producers_for_close():
	await super.drain_original_producers_for_close()
	# Original settlement coroutines can hold not-yet-attached MultiMeshes while
	# awaiting Roma/Neapolis assets. They must finish before the source world is
	# freed, even though its renderer has remained hidden throughout the session.
	var began=Time.get_ticks_msec();var settlements=world.settlements
	reference_close.settlementWasBusy=settlements.busy
	while settlements.busy or (settlements.visual_pipeline!=null and (settlements.visual_pipeline.busy or settlements.visual_pipeline.preparing)) or (settlements.building_system!=null and settlements.building_system.preparing):await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	reference_close.waitMs=Time.get_ticks_msec()-began
