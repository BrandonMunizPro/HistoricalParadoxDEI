extends Node
## Staged native compositor underneath the existing campaign UI.
## Public publication goes through the campaign migration registry.
const CameraBridge=preload("res://terrain_campaign_camera.gd")
const ActorBridge=preload("res://terrain_campaign_actors.gd")
const NativeProvider=preload("res://terrain3d_surface_provider.gd")
const UpdateDriver=preload("res://terrain_campaign_update_driver.gd")
var origin_preparation
func prepare_legacy_origin(lon,lat):
	var prepared=preload("res://terrain_campaign_origin.gd").new()
	if not prepared.prepare(self,lon,lat) or not prepared.commit():return reject(prepared.last_error)
	origin_preparation=prepared;last_error="";return true
func restore_legacy_origin():
	if origin_preparation==null:return reject("No prepared legacy origin")
	if not origin_preparation.restore():return reject(origin_preparation.last_error)
	origin_preparation=null;last_error="";return true
var world
var authority
var registry
var viewport:SubViewport
var layer:CanvasLayer
var output:TextureRect
var view
var actors
var camera_bridge
var sources={}
var readiness:Callable
var provider_id=""
var active=false
var region_id=""
var previous_disable_3d=false
var last_error=""
var staged_frame_id=""
var staged_surface_revision=-1
var source_viewport_ref:WeakRef
var last_refresh_mode=""
var source_selector:Callable
var source_selector_required=false
var update_driver
func start_updates(source_revision:Callable,max_items=16,max_usec=2000):
	if update_driver!=null:return reject("Campaign update driver already exists")
	var driver=UpdateDriver.new()
	if not driver.configure(self,source_revision,max_items,max_usec):return reject(driver.last_error)
	update_driver=driver;set_process(true);return true
func notify_actor_change(group_id="*",reason="source changed"):
	if update_driver!=null:update_driver.mark_dirty(group_id,reason)
func stop_updates():
	set_process(false)
	if update_driver!=null:update_driver.stop();update_driver=null
func _process(_delta):
	if update_driver!=null:update_driver.tick()
func _stage_scheduled_actors(candidate):
	if not active or not ready() or candidate.prepared_frame_id!=authority.frame.frame_id():return reject("Scheduled staging frame/renderer is unavailable")
	if candidate.root.get_parent()!=null or candidate.root.get_child_count()!=0:return reject("Scheduled staging requires an empty detached actor root")
	# Attach only an empty invisible root. Individual nodes enter the native tree
	# as cooperative preparation advances, spreading tree-entry work across ticks.
	candidate.root.visible=false;view.add_child(candidate.root);return true
func _adopt_scheduled_actors(candidate,selected):
	if not active or not ready() or candidate.prepared_frame_id!=authority.frame.frame_id():reject("Scheduled actor frame/renderer is unavailable");return null
	if not refresh_camera():return null
	var previous=actors
	if candidate.root.get_parent()==null:view.add_child(candidate.root)
	elif candidate.root.get_parent()!=view or candidate.root.visible:reject("Scheduled candidate escaped hidden staging");return null
	actors=candidate;sources=selected.duplicate()
	previous.root.visible=false
	candidate.root.visible=true
	if previous.root.get_parent()!=null:previous.root.get_parent().remove_child(previous.root)
	last_refresh_mode="scheduled";return previous
func use_source_selector(selector:Callable):
	if not selector.is_valid():return reject("Actor source selector is unavailable")
	source_selector=selector;source_selector_required=true;return true
func selected_sources():
	if source_selector_required and not source_selector.is_valid():reject("Actor source selector was lost");return null
	var selected=source_selector.call() if source_selector.is_valid() else sources
	if not selected is Dictionary or selected.is_empty():reject("Required campaign actor groups are unavailable");return null
	for source in selected.values():
		if not is_instance_valid(source) or not source is Node3D or source.get_viewport()!=world.camera.get_viewport():reject("Selected actor group is outside the campaign viewport");return null
	return selected
func refresh_camera():
	if not active or not ready():return reject("Active native renderer is not ready")
	var previous_size=viewport.size
	viewport.size=Vector2i(world.camera.get_viewport().get_visible_rect().size)
	if not camera_bridge.sync(world.camera,view.camera):viewport.size=previous_size;return reject(camera_bridge.last_error)
	last_error="";return true
func refresh_shader_uniforms():
	if not active or not ready():return reject("Active native renderer is not ready")
	if not actors.sync_shader_uniforms():return reject("Animated shader structure needs a reviewed actor refresh")
	last_error="";return true
func reject(message):last_error=message;return false
func configure(owner):
	if world!=null:return reject("Native compositor is already configured")
	world=owner;authority=world.terrain_surface_authority;registry=world.terrain_migration_registry
	if authority==null or registry==null or registry.authority!=authority or not is_instance_valid(world.camera):return reject("Campaign authority/registry/camera unavailable")
	source_viewport_ref=weakref(world.camera.get_viewport())
	viewport=SubViewport.new();viewport.own_world_3d=true;viewport.gui_disable_input=true;viewport.handle_input_locally=false
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED;add_child(viewport)
	layer=CanvasLayer.new();layer.layer=-10;layer.visible=false;add_child(layer)
	output=TextureRect.new();output.texture=viewport.get_texture();output.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(output);output.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	camera_bridge=CameraBridge.new(authority);return true
func stage(scene_path,actor_sources:Dictionary,native_provider_id:String,surface_binding:Dictionary,land_mask:Callable,consumers_ready:Callable):
	if world==null or active or is_instance_valid(view):return reject("Compositor is unconfigured, active or already staged")
	for source in actor_sources.values():
		if not is_instance_valid(source) or not source is Node3D or source.get_viewport()!=world.camera.get_viewport():return reject("Actors must belong to the source campaign viewport")
	if authority.providers.has(native_provider_id):return reject("Native provider ID must be a new immutable version")
	var scene=load(scene_path)
	if not scene is PackedScene:return reject("Native scene cannot be loaded")
	viewport.size=Vector2i(world.camera.get_viewport().get_visible_rect().size)
	view=scene.instantiate()
	if surface_binding.has("candidateBundlePath"):
		if not view.has_method("prepare_candidate_bundle") or not view.prepare_candidate_bundle(surface_binding.candidateBundlePath,surface_binding.get("candidateBundleSha256","")):
			discard_stage();return reject("Private native candidate bundle configuration failed")
	viewport.add_child(view)
	if view.get("reference_mode")!=false or view.get("terrain")==null or view.get("camera")==null or view.get("surface_authority")==null:
		discard_stage();return reject("Native scene is not a geographic terrain view")
	var frame=view.surface_authority.frame
	if abs(frame.origin_lon-authority.frame.origin_lon)>1e-10 or abs(frame.origin_lat-authority.frame.origin_lat)>1e-10:
		discard_stage();return reject("Native data needs a coherent campaign origin transaction before staging")
	view.set_process(false);view.set_process_unhandled_input(false);view.set_process_input(false)
	for child in view.get_children():
		if child is CanvasLayer or child is Label3D:child.visible=false
	actors=ActorBridge.new(authority.frame)
	if not actors.prepare(actor_sources):
		var error="; ".join(actors.errors);discard_stage();return reject(error)
	view.add_child(actors.root)
	if not camera_bridge.sync(world.camera,view.camera):
		var error=camera_bridge.last_error;discard_stage();return reject(error)
	var provider=NativeProvider.new(view.terrain,authority.frame,land_mask,Callable(),surface_binding)
	if not authority.register_provider(native_provider_id,provider):
		var error=authority.last_error;discard_stage();return reject(error)
	provider_id=native_provider_id;sources=actor_sources.duplicate();readiness=consumers_ready;staged_frame_id=authority.frame.frame_id()
	staged_surface_revision=view.surface_authority.publication_revision
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	last_error="";return true
func ready():
	return is_instance_valid(view) and view.surface_authority.publication_revision==staged_surface_revision and staged_frame_id==authority.frame.frame_id() and actors!=null and actors.snapshot().ready and authority.providers.has(provider_id) and authority.providers[provider_id].is_ready() and authority.providers[provider_id].can_use_frame(authority.frame) and readiness.is_valid() and readiness.call()==true
func publication_resources_current():
	if not ready():return reject("Staged surface changed or consumer readiness is incomplete; restage the coherent candidate")
	# File hashing belongs at the handoff, never in the per-frame ready/picking path.
	if view.candidate_bundle!=null and not view.candidate_bundle.current():return reject("Private candidate bundle changed before renderer publication")
	return true
func publish(manifest_path):
	if active or not publication_resources_current():return reject("Staged renderer/actor/material/contact readiness is incomplete")
	if not registry.stage(manifest_path,provider_id):return reject(registry.last_error)
	var id=registry.last_report.manifest.regionId
	if not registry.publish(id,Callable(self,"_commit_renderer").bind(id),true):return reject(registry.last_error)
	return true
func _commit_renderer(id):
	if not authority.publishing or active:return reject("Renderer commit must run inside a prepared authority publication")
	if not publication_resources_current():return false
	var selected=selected_sources()
	if selected==null:return false
	var source_viewport=world.camera.get_viewport()
	if source_viewport.disable_3d:return reject("Another renderer already owns campaign 3D suppression")
	var candidate=ActorBridge.new(authority.frame)
	if not candidate.prepare(selected):return reject("; ".join(candidate.errors))
	view.add_child(candidate.root)
	viewport.size=Vector2i(source_viewport.get_visible_rect().size)
	if not camera_bridge.sync(world.camera,view.camera):candidate.clear();return reject(camera_bridge.last_error)
	var previous=actors;actors=candidate;previous.clear();sources=selected.duplicate()
	previous_disable_3d=source_viewport.disable_3d
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;layer.visible=true;source_viewport.disable_3d=true
	active=true;region_id=id;last_error="";return true
func refresh():
	if update_driver!=null:return reject("Stop scheduled updates before manual actor refresh")
	if not active or not ready():return reject("Active native renderer is not ready")
	var selected=selected_sources()
	if selected==null:return false
	var plan=actors.plan_incremental(selected)
	if not plan.is_empty():
		if not refresh_camera():return false
		if not actors.commit_incremental(plan):return reject("Actor properties changed before incremental publication")
		sources=selected.duplicate();last_refresh_mode="incremental";last_error="";return true
	# Prepare replacement actors off to the side. Invalid materials or lost source
	# nodes retain the prior snapshot. This baseline is not yet frame-budget tuned.
	var candidate=ActorBridge.new(authority.frame)
	if not candidate.prepare(selected):return reject("; ".join(candidate.errors))
	view.add_child(candidate.root)
	if not refresh_camera():candidate.clear();return false
	var previous=actors;actors=candidate;previous.clear();sources=selected.duplicate();last_refresh_mode="replacement";last_error="";return true
func picking_ray(point):
	if update_driver!=null and update_driver.blocks_picking():return null
	if not active or not ready() or not actors.sources_current():return null
	var selected=selected_sources()
	if selected==null or not actors.topology_current(selected):return null
	var ui=world.get("campaign_ui")
	if ui!=null and ui.has_method("blocks_camera") and ui.blocks_camera():return null
	return camera_bridge.legacy_ray(point)
func rollback():
	if not active:return reject("No active native campaign renderer")
	if not registry.rollback(region_id,Callable(self,"_restore_renderer")):return reject(registry.last_error)
	return true
func _restore_renderer():
	if not authority.publishing or not active:return reject("Renderer restoration must run inside authority rollback")
	stop_updates()
	world.camera.get_viewport().disable_3d=previous_disable_3d;layer.visible=false
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED;active=false;region_id="";last_error="";return true
func discard_stage():
	if active:return reject("Rollback must complete before discarding native terrain")
	stop_updates()
	if actors!=null:actors.clear();actors=null
	if is_instance_valid(view):view.free()
	view=null;provider_id="";staged_surface_revision=-1;sources.clear();return true
func close():
	if active:return reject("Rollback must complete before closing native renderer")
	discard_stage();queue_free();return true
func _exit_tree():
	stop_updates()
	# Teardown emergency only; normal operation must use registry rollback first.
	if active and source_viewport_ref!=null:
		var source=source_viewport_ref.get_ref()
		if source!=null:source.disable_3d=previous_disable_3d
