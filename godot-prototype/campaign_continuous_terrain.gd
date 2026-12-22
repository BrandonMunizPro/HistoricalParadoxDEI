extends Node
## First campaign integration stage: camera-driven native presentation, with
## original rendering outside bounded coverage. No public terrain cutover.
const Frame=preload("res://terrain_coordinate_frame.gd")
const CameraBridge=preload("res://terrain_campaign_camera.gd")
const AREAS=[
	{"id":"sicily","scene":"res://sicily_native.tscn","bounds":Rect2(12.,36.4,3.8,1.95)},
	{"id":"south","scene":"res://native_south.tscn","bounds":Rect2(15.3,37.9,3.2,3.2)},
	{"id":"central","scene":"res://native_region.tscn","bounds":Rect2(10.8,40.,4.5,3.2)}
]
static var prepared_areas=preload("res://campaign_continuous_catalog.gd").areas()
static var southern_supplement=preload("res://campaign_continuous_catalog.gd").southern_supplement()
static var sicily_land:Image
var world
var viewport:SubViewport
var layer:CanvasLayer
var output:TextureRect
var view
var bridge
var area_id=""
var pending_id=""
var failed_areas={}
var enabled=true
var busy=false
var closing=false
var presented=false
var last_error=""
var transitions=[]
var generation=0
var baseline_publication=-1
var baseline_camera_id=0
var previous_auto_quit=true
var ocean_was_processing=false
var ocean_paused=false
var adapted_modal_id=0
var coast_cache_guard
var base_view
var base_viewport:SubViewport
var base_layer:CanvasLayer
var base_output:TextureRect
var base_presented=false
var render_lease
var pending_detail_frames=0

func adapt_campaign_menu():
	var ui=world.campaign_ui
	if ui==null or not is_instance_valid(ui.modal):adapted_modal_id=0;return
	if ui.modal.get_instance_id()==adapted_modal_id:return
	adapted_modal_id=ui.modal.get_instance_id()
	# The integrated campaign navigates geographically. Keep standalone regional
	# launchers in the diagnostic/default branch, out of this campaign's menus.
	for child in ui.modal_box.get_children():
		if child is Button and "terrain3d" in child.text.to_lower():child.hide()
	var settings=false
	for child in ui.modal_box.get_children():
		if child is Label and child.text=="Campaign settings":settings=true
	if settings and world.political_map!=null:
		var mode=ui.button(ui.modal_box,"",toggle_map_mode,"Political shading appears at strategic zoom.")
		mode.name="ContinuousMapMode";refresh_map_mode_button(mode)
		ui.modal_box.move_child(mode,4)

func refresh_map_mode_button(button):
	button.text="Map view: Political" if world.political_map.enabled else "Map view: Terrain"

func toggle_map_mode():
	world.political_map.enabled=not world.political_map.enabled
	var ui=world.campaign_ui
	if ui!=null and is_instance_valid(ui.modal):
		var button=ui.modal_box.get_node_or_null("ContinuousMapMode")
		if button!=null:refresh_map_mode_button(button)

func pause_original_ocean():
	if ocean_paused or world.ocean_renderer==null:return
	ocean_was_processing=world.ocean_renderer.is_processing()
	world.ocean_renderer.set_process(false);ocean_paused=true

func resume_original_ocean():
	if not ocean_paused:return
	if is_instance_valid(world.ocean_renderer):world.ocean_renderer.set_process(ocean_was_processing)
	ocean_paused=false

func configure(owner):
	world=owner
	preload("res://campaign_continuous_trees.gd").request_prepared()
	render_lease=preload("res://campaign_continuous_render_lease.gd").new(world)
	baseline_publication=world.terrain_publication_revision()
	baseline_camera_id=world.camera.get_instance_id()
	coast_cache_guard=preload("res://campaign_coast_cache_guard.gd").new()
	add_child(coast_cache_guard)
	coast_cache_guard.configure(world.get("coastal_focus"))
	previous_auto_quit=get_tree().auto_accept_quit
	get_tree().auto_accept_quit=false
	get_tree().root.close_requested.connect(close_application)
	process_priority=100 # Follow the original camera's frame update.
	viewport=SubViewport.new();viewport.name="NativeCampaignPresentation"
	viewport.own_world_3d=true;viewport.gui_disable_input=true
	viewport.handle_input_locally=false;viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	viewport.msaa_3d=Viewport.MSAA_4X;add_child(viewport)
	layer=CanvasLayer.new();layer.layer=2;layer.visible=false;add_child(layer)
	output=TextureRect.new();output.mouse_filter=Control.MOUSE_FILTER_IGNORE
	output.texture=viewport.get_texture();layer.add_child(output)
	base_viewport=SubViewport.new();base_viewport.name="ContinuousCampaignBase"
	base_viewport.own_world_3d=true;base_viewport.gui_disable_input=true;base_viewport.handle_input_locally=false
	base_viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED;base_viewport.msaa_3d=Viewport.MSAA_4X
	base_viewport.size=Vector2i(world.camera.get_viewport().get_visible_rect().size);add_child(base_viewport)
	base_view=preload("res://campaign_continuous_base.gd").new();base_viewport.add_child(base_view)
	base_layer=CanvasLayer.new();base_layer.layer=1;base_layer.visible=false;add_child(base_layer)
	base_output=TextureRect.new();base_output.mouse_filter=Control.MOUSE_FILTER_IGNORE;base_output.texture=base_viewport.get_texture();base_layer.add_child(base_output)
	set_process(true)

static func select_area(geo:Vector2,current=""):
	# Keep a loaded area through overlaps; a boundary must not oscillate loaders.
	for area in AREAS+prepared_areas:
		if area.id==current and area.bounds.has_point(geo):return area
	# A fresh mainland/Strait start must not select Sicily's island-only mask
	# merely because the two parent envelopes overlap. Existing owners remain
	# stable above; the original island mask decides initial overlap ownership.
	if AREAS[0].bounds.has_point(geo) and AREAS[1].bounds.has_point(geo):
		if sicily_land==null:sicily_land=Image.load_from_file("res://data/terrain3d/sicily-native/sicily-original-land.png")
		var x=roundi((geo.x-11.8)*512.);var y=roundi((38.6-geo.y)*512.);var island=false
		for dy in range(-2,3):
			for dx in range(-2,3):
				var px=x+dx;var py=y+dy
				if px>=0 and py>=0 and px<sicily_land.get_width() and py<sicily_land.get_height() and sicily_land.get_pixel(px,py).r>.5:island=true
		if not island:return AREAS[1]
	for area in AREAS+prepared_areas:
		if area.bounds.has_point(geo):return area
	# Fill only previously unrouted geography. Existing overlap priorities stay
	# intact; the original southern parent already contains these native samples.
	if not southern_supplement.is_empty() and southern_supplement.bounds.has_point(geo):
		var point=southern_supplement.frame.geo_to_local(geo.x,geo.y)
		if southern_supplement.localRect.has_point(Vector2(point.x,point.z)):return southern_supplement
	return {}

func campaign_requires_original():
	if not enabled or closing:return true
	# Keep implemented marker/static-water controls effective until their native
	# equivalents are integrated; do not silently cover the original features.
	if world.research_enabled or not world.water_animation_enabled:return true
	if world.detail_loading!=null and world.detail_loading.covering:return true
	var ui=world.campaign_ui
	if ui!=null and (ui.blocks_camera() or ui.panel.visible):return true
	if world.has_meta("settlement_inspection"):return true
	if world.political_map!=null and world.political_map.weight_at(world.distance)>.001:return true
	# Existing building state has not yet been transferred to native contacts.
	# Keep functional settlements on their real campaign renderer in this stage.
	if world.distance<=120. and world.settlements!=null and world.settlements.building_system!=null:
		for site in world.settlements.building_system.sites.values():
			var p=world.project(site.lon,site.lat)
			if Vector2(p.x-world.target.x,p.z-world.target.z).length()<maxf(20.,world.distance*2.):return true
	return false

func show_original():
	presented=false
	base_presented=false
	if render_lease!=null:render_lease.release()
	resume_original_ocean()
	if is_instance_valid(layer):layer.visible=false
	if is_instance_valid(viewport):viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	if is_instance_valid(base_layer):base_layer.visible=false
	if is_instance_valid(base_viewport):base_viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED

func show_base():
	if not is_instance_valid(base_view) or not base_view.base_ready:show_original();return
	var size=world.camera.get_viewport().get_visible_rect().size
	base_viewport.size=Vector2i(size);base_output.size=size
	if not base_view.synchronize(world.camera,world.focus.x,world.focus.y,world.distance):show_original();return
	presented=false;layer.visible=false;viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	base_viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	pause_original_ocean();render_lease.acquire();base_layer.visible=true;base_presented=true

func _process(_delta):
	if world==null or not is_instance_valid(world.camera):return
	adapt_campaign_menu()
	if campaign_requires_original():show_original();return
	var area=select_area(world.focus,area_id) if world.distance<=120. else {}
	if area.is_empty():
		show_base()
		if is_instance_valid(view) and not busy:unload_area()
		return
	if failed_areas.has(area.id):show_base();return
	if area.id!=area_id:
		show_base()
		if not busy:load_area(area)
		return
	if busy or not is_instance_valid(view) or not view.native_ready:show_base();return
	if not synchronize_camera():show_base();return
	# Ground readiness/coverage above owns the renderer. Scenery and rivers stream
	# incrementally; pending cells must not cover every ready forest with bare base.
	if not view.detail_world.visible_detail_ready():pending_detail_frames+=1
	base_layer.visible=false;base_presented=false;base_viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	pause_original_ocean()
	render_lease.acquire()
	layer.visible=true;presented=true

func synchronize_camera():
	var size=world.camera.get_viewport().get_visible_rect().size
	if size.x<=0 or size.y<=0:return false
	viewport.size=Vector2i(size);output.size=size
	view.focus=view.frame.geo_to_local(world.focus.x,world.focus.y)
	view.focus.y=world.target.y*1000.
	view.distance=world.distance*1000.;view.pitch=world.view_pitch;view.yaw=world.view_yaw
	# Updates fine/coarse ground ownership and coast ocean selection only. The
	# resulting private camera is immediately replaced by the actual campaign one.
	view.update_camera()
	if not bridge.sync(world.camera,view.camera):last_error=bridge.last_error;return false
	return camera_coverage_ready()

func camera_coverage_ready():
	# Never show the edge of a finite regional grid. Check the screen rays on
	# sea level and a conservative 6 km relief plane, not only the focus point.
	var size=Vector2(viewport.size)
	for height in [0.,6000.]:
		for uv in [Vector2.ZERO,Vector2(.5,0),Vector2(1,0),Vector2(1,.5),Vector2.ONE,Vector2(.5,1),Vector2(0,1),Vector2(0,.5),Vector2(.5,.5)]:
			var origin=view.camera.project_ray_origin(uv*size)
			var direction=view.camera.project_ray_normal(uv*size)
			if direction.y>=-.001:return false
			var along=(height-origin.y)/direction.y
			if along<0.:continue
			var point=origin+direction*along
			if not view.parent_terrain.data.has_regionp(point):return false
	return true

func load_area(area):
	busy=true;pending_id=area.id;generation+=1
	var request=generation;var started=Time.get_ticks_msec()
	await release_area()
	if closing or request!=generation:busy=false;return
	var scene=load(area.scene)
	if not scene is PackedScene:
		last_error="Native campaign area could not be loaded";failed_areas[area.id]=last_error;busy=false;return
	view=scene.instantiate()
	if area.id=="south" and "--profile-load" in OS.get_cmdline_user_args():view.set_script(preload("res://tools/continuous-south-load-profile.gd"))
	pause_original_ocean()
	viewport.size=Vector2i(world.camera.get_viewport().get_visible_rect().size)
	viewport.add_child(view)
	# SubViewport.get_window() still returns the campaign's root Window. Undo
	# the standalone viewer's window ownership before attaching navigation.
	if view.standalone_window:
		var window=get_tree().root
		if window.close_requested.is_connected(view.close_application):window.close_requested.disconnect(view.close_application)
		window.title=view.previous_window_title
		view.standalone_window=false
		get_tree().auto_accept_quit=false
	view.set_process(false);view.set_process_input(false);view.set_process_unhandled_input(false)
	for child in view.get_children():
		if child is CanvasLayer:child.visible=false
	if not view.native_ready:
		last_error=view.last_error;failed_areas[area.id]=last_error
		await release_area();busy=false;return
	# Additive campaign detail policy; sealed regional viewers retain their art
	# and placement code. No source proxy is removed unless a native model owns it.
	if not "--scenery-adaptation-baseline" in OS.get_cmdline_user_args():view.detail_world.scenery=preload("res://campaign_continuous_scenery.gd").new(view.detail_world.scenery,view.detail_world)
	view.detail_world.native_trees.shutdown()
	view.detail_world.native_trees=preload("res://campaign_continuous_trees.gd").new(view.detail_world)
	if "--profile-load" in OS.get_cmdline_user_args():view.detail_world.native_trees=preload("res://tools/continuous-tree-profile.gd").new(view.detail_world)
	bridge=CameraBridge.new(view.surface_authority)
	area_id=area.id;pending_id=""
	synchronize_camera()
	# Warm the target before exposing it under the campaign UI.
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	# Render signals can stop when the OS window is minimized. Keep producer
	# cancellation/close drain independent of drawing a desktop frame.
	await get_tree().process_frame
	await get_tree().process_frame
	show_original()
	transitions.append({"area":area_id,"loadMs":Time.get_ticks_msec()-started,"generation":request})
	busy=false

func release_area():
	show_original()
	if is_instance_valid(view):
		if view.detail_world!=null and view.detail_world.scenery!=null and view.detail_world.scenery.has_method("prepare_campaign_close"):view.detail_world.scenery.prepare_campaign_close()
		await view.prepare_close()
		view.free()
	view=null;bridge=null;area_id=""

func unload_area():
	busy=true
	await release_area()
	busy=false

func shutdown():
	closing=true;enabled=false;generation+=1;show_original();set_process(false)
	if is_instance_valid(base_view):await base_view.prepare_close()
	while busy:await get_tree().process_frame
	await release_area()
	if is_instance_valid(base_view):base_view.free();base_view=null
	while preload("res://campaign_continuous_trees.gd").collect_prepared()>0:await get_tree().process_frame

func snapshot():
	var result={"area":area_id,"pending":pending_id,"busy":busy,"presented":presented,"error":last_error,"failedAreas":failed_areas.duplicate(),"transitions":transitions.duplicate(true),"campaignCameraUnchanged":world.camera.get_instance_id()==baseline_camera_id,"campaignPublicationUnchanged":world.terrain_publication_revision()==baseline_publication,"originalRequired":campaign_requires_original(),"detailReady":view.detail_world.visible_detail_ready() if is_instance_valid(view) and is_instance_valid(view.detail_world) else false,"coastCacheDetached":coast_cache_guard.detached,"coastCacheRejected":coast_cache_guard.rejected,"campaignCutover":false}
	result.merge({"basePresented":base_presented,"baseReady":is_instance_valid(base_view) and base_view.base_ready,"baseError":base_view.last_error if is_instance_valid(base_view) else "","preparedAreas":AREAS.size()+prepared_areas.size()})
	result.merge({"pendingDetailFrames":pending_detail_frames,"renderLease":render_lease.snapshot() if render_lease!=null else {}})
	return result

func close_application():
	if closing:return
	await shutdown()
	await drain_original_producers_for_close()
	get_tree().quit()

func drain_original_producers_for_close():
	# Returning to the original map must resume its producers. Quitting the app
	# instead stops new jobs and lets existing original workers join before free.
	world.set_process(false)
	if is_instance_valid(world.ocean_renderer):world.ocean_renderer.set_process(false)
	while (world.scenery!=null and world.scenery.busy) or world.river_building:
		await get_tree().process_frame

func _exit_tree():
	if render_lease!=null:render_lease.release()
	if get_tree()!=null:
		get_tree().auto_accept_quit=previous_auto_quit
		if get_tree().root.close_requested.is_connected(close_application):get_tree().root.close_requested.disconnect(close_application)
