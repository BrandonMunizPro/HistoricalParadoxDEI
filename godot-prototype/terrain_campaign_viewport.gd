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
var ground_stage
var surface_skin
func stage_material_transition(width_metres:float):
	if active or surface_skin==null or ground_stage==null:return reject("Material transition requires inactive surface/ground staging")
	if not surface_skin.enable_material_transition(ground_stage.ownership,width_metres):return reject(surface_skin.last_error)
	if not ground_stage.ownership.bind(view.terrain.material):return reject(ground_stage.ownership.last_error)
	last_error="";return true
var lighting
func stage_lighting(source_environment:Environment,source_sun:DirectionalLight3D):
	if active or not is_instance_valid(view) or lighting!=null:return reject("Campaign lighting requires an inactive staged view")
	var candidate=preload("res://terrain_campaign_lighting.gd").new()
	var previous=view.get_children()
	if not candidate.configure(authority.frame,source_environment,source_sun,view):return reject(candidate.last_error)
	for child in previous:
		if child is WorldEnvironment:child.environment=null
		if child is DirectionalLight3D:child.visible=false
	lighting=candidate;set_process(true);last_error="";return true
func stage_surface_skin(source:ShaderMaterial):
	if active or not is_instance_valid(view) or ground_stage==null or surface_skin!=null:return reject("Surface compatibility requires inactive ground ownership staging")
	var bounds=ground_stage.ownership.rect
	for point in [bounds.position,bounds.end,Vector2(bounds.end.x,bounds.position.y),Vector2(bounds.position.x,bounds.end.y)]:
		var geo=authority.frame.local_to_geo(Vector3(point.x,0,point.y))
		if geo.lon<12.1 or geo.lon>12.85 or geo.lat<41.55 or geo.lat>42.1:return reject("Native surface compatibility is bounded to the Tiber pilot")
	var candidate=preload("res://terrain_native_surface_skin.gd").new()
	var policy=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/actor-material-review.json")).derivedGround
	if not candidate.configure(authority.frame,source,view.terrain.material,policy):return reject(candidate.last_error)
	if not ground_stage.ownership.bind(view.terrain.material):
		var error=ground_stage.ownership.last_error;discard_stage();return reject(error)
	surface_skin=candidate;set_process(true);last_error="";return true
var coast_stage
func stage_coast_baseline(source_baseline,source_root="res://data/world-coast-baseline"):
	if active or not is_instance_valid(view) or coast_stage!=null:return reject("Coast ownership requires an inactive staged view")
	var candidate=preload("res://terrain_campaign_coast_stage.gd").new()
	if not candidate.begin(source_baseline,authority.frame,view,source_root):
		var error=candidate.last_error;candidate.close();return reject(error)
	coast_stage=candidate;set_process(true);last_error="";return true
func advance_coast_staging():
	if coast_stage==null:return reject("No dedicated coast stage")
	if not coast_stage.step():return reject(coast_stage.last_error)
	return true
func stage_ground_ownership(local_rect:Rect2,coverage:Image,ground_groups:Array):
	if active or not is_instance_valid(view) or actors==null or ground_stage!=null:return reject("Ground ownership requires an inactive staged view")
	var candidate=preload("res://terrain_campaign_ground_stage.gd").new()
	if not candidate.configure(view,authority.frame,local_rect,coverage,ground_groups):return reject(candidate.last_error)
	if not candidate.apply_actors(actors,sources) or not candidate.apply_native():
		var error=candidate.last_error;discard_stage();return reject(error)
	ground_stage=candidate;last_error="";return true
func _bind_ground_actors(candidate,selected):
	if ground_stage==null:return true
	if not ground_stage.frame_current(authority.frame):return reject("Ground ownership frame is stale")
	if not ground_stage.apply_actors(candidate,selected):return reject(ground_stage.last_error)
	return true
var source_viewport_ref:WeakRef
var last_refresh_mode=""
var source_selector:Callable
var source_selector_required=false
var update_driver
var private_contacts
var private_restager
var private_contact_requests
var private_boundary_restager
func regenerate_private_boundary(stage,source:MeshInstance3D,native_version:Callable,source_version:Callable,keep_request_loop=false):
	if private_boundary_restager!=null and private_boundary_restager.busy:return reject("Drain previous boundary regeneration first")
	private_boundary_restager=preload("res://terrain_campaign_boundary_restage.gd").new()
	return await private_boundary_restager.run(self,stage,source,native_version,source_version,keep_request_loop)
func enable_private_contact_requests(specification:Callable):
	if active or private_contacts==null or private_contact_requests!=null or (private_restager!=null and private_restager.busy):return reject("Private requests require inactive ownership and no running request loop")
	var requests=preload("res://terrain_campaign_contact_requests.gd").new()
	if not requests.configure(self,specification):return reject("Private restage specification unavailable")
	private_contact_requests=requests;set_process(true);return true
func advance_private_contact_requests():
	if private_contact_requests!=null:private_contact_requests.tick()
func restage_private_contacts(boundary,blueprint:Callable,source_version:Callable,native_version:Callable,land:Callable,hidden:Array,output_dir:String,policy="focus-window-48"):
	if active:return reject("Restaging is private until live migration gates pass")
	if private_restager!=null:
		if not private_restager.close():return reject(private_restager.error)
	private_restager=preload("res://terrain_campaign_contact_restage.gd").new()
	return await private_restager.run(self,boundary,blueprint,source_version,native_version,land,hidden,output_dir,policy)
func cancel_private_restage(reason="Restaging superseded"):
	if private_restager!=null:private_restager.cancel(reason)
func adopt_private_contacts(floors,supports:Array):
	if active or actors!=floors.actors:return reject("Private contacts require the inactive matching actor snapshot")
	if private_contacts==null:private_contacts=preload("res://terrain_campaign_contact_lifecycle.gd").new()
	if not private_contacts.publish(floors,supports):return reject(private_contacts.reason)
	set_process(true);return true
func detach_private_contacts():
	if private_contact_requests!=null:private_contact_requests.stop()
	if private_boundary_restager!=null and private_boundary_restager.busy:
		private_boundary_restager.cancel("Drain boundary preparation before teardown");return reject("Boundary preparation must drain before teardown")
	if private_contact_requests!=null:
		private_contact_requests.stop()
		if private_contact_requests.running:return reject("Drain contact requests before teardown")
		private_contact_requests=null
	if private_restager!=null:
		if not private_restager.close():return reject(private_restager.error)
		private_restager=null
	if private_contacts==null:return true
	if not private_contacts.detach():return reject(private_contacts.reason)
	private_contacts=null;return true
func start_updates(source_revision:Callable,max_items=16,max_usec=2000):
	if update_driver!=null:return reject("Campaign update driver already exists")
	var driver=UpdateDriver.new()
	if not driver.configure(self,source_revision,max_items,max_usec):return reject(driver.last_error)
	update_driver=driver;set_process(true);return true
func notify_actor_change(group_id="*",reason="source changed"):
	if private_boundary_restager!=null and private_boundary_restager.busy:private_boundary_restager.cancel(reason)
	if private_contact_requests!=null:private_contact_requests.request(reason)
	if private_restager!=null and private_restager.busy:private_restager.cancel(reason)
	if private_contacts!=null and not private_contacts.retire(reason):last_error=private_contacts.reason
	if update_driver!=null:update_driver.mark_dirty(group_id,reason)
func stop_updates():
	set_process(false)
	if private_contact_requests!=null:private_contact_requests.stop()
	if update_driver!=null:update_driver.stop();update_driver=null
func _process(_delta):
	if private_contacts!=null:
		var previous_phase=private_contacts.phase
		private_contacts.poll()
		if previous_phase=="active" and private_contacts.phase=="rebuild_required" and private_contact_requests!=null:private_contact_requests.request(private_contacts.reason)
	advance_private_contact_requests()
	if lighting!=null and not lighting.sync():last_error=lighting.last_error
	if surface_skin!=null and not surface_skin.sync_uniforms():last_error=surface_skin.last_error
	if coast_stage!=null and coast_stage.phase=="ready" and not coast_stage.sync_uniforms():
		last_error=coast_stage.last_error;coast_stage.phase="failed"
	if update_driver!=null:update_driver.tick()
func _stage_scheduled_actors(candidate):
	if not active or not ready() or candidate.prepared_frame_id!=authority.frame.frame_id():return reject("Scheduled staging frame/renderer is unavailable")
	if candidate.root.get_parent()!=null or candidate.root.get_child_count()!=0:return reject("Scheduled staging requires an empty detached actor root")
	# Attach only an empty invisible root. Individual nodes enter the native tree
	# as cooperative preparation advances, spreading tree-entry work across ticks.
	candidate.root.visible=false;view.add_child(candidate.root);return true
func _adopt_scheduled_actors(candidate,selected):
	if not active or not ready() or candidate.prepared_frame_id!=authority.frame.frame_id():reject("Scheduled actor frame/renderer is unavailable");return null
	if not _bind_ground_actors(candidate,selected):return null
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
	if ground_stage!=null and not ground_stage.validate_sources(selected):reject(ground_stage.last_error);return null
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
	if surface_skin!=null and not surface_skin.sync_uniforms():return reject(surface_skin.last_error)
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
	else:
		# Even stock diagnostic scenes need independent per-terrain managers.
		# Configure them while detached, as the cold-bundle path already does.
		var native=view.get_node_or_null("Terrain3D")
		if native!=null:
			native.material=native.material.duplicate(true);native.assets=native.assets.duplicate(true)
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
	if private_contacts!=null:return false # Private contact proof cannot authorize publication.
	if lighting!=null and not lighting.current():return false
	if surface_skin!=null and not surface_skin.current():return false
	if coast_stage!=null and (coast_stage.phase!="ready" or not coast_stage.fast_current() or coast_stage.frame!=authority.frame):return false
	if ground_stage!=null and (not ground_stage.frame_current(authority.frame) or actors==null or actors.root.get_meta("terrain_ground_stage",-1)!=ground_stage.get_instance_id()):return false
	return is_instance_valid(view) and view.surface_authority.publication_revision==staged_surface_revision and staged_frame_id==authority.frame.frame_id() and actors!=null and actors.snapshot().ready and authority.providers.has(provider_id) and authority.providers[provider_id].is_ready() and authority.providers[provider_id].can_use_frame(authority.frame) and readiness.is_valid() and readiness.call()==true
func publication_resources_current():
	if not ready():return reject("Staged surface changed or consumer readiness is incomplete; restage the coherent candidate")
	if ground_stage!=null and not ground_stage.ownership.current():return reject("Ground ownership image/frame changed before publication")
	if coast_stage!=null and not coast_stage.current():return reject("Immutable coast source binding changed before publication")
	if surface_skin!=null and not surface_skin.source_files_current():return reject("Native surface source dependencies changed before publication")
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
	if not _bind_ground_actors(candidate,selected):candidate.clear();return false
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
	if not _bind_ground_actors(candidate,selected):candidate.clear();return false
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
	if not detach_private_contacts():return false
	stop_updates()
	if coast_stage!=null:coast_stage.close();coast_stage=null
	if actors!=null:actors.clear();actors=null
	if is_instance_valid(view):view.free()
	view=null;ground_stage=null;surface_skin=null;lighting=null;provider_id="";staged_surface_revision=-1;sources.clear();return true
func close():
	if active:return reject("Rollback must complete before closing native renderer")
	discard_stage();queue_free();return true
func _exit_tree():
	detach_private_contacts()
	stop_updates()
	# Teardown emergency only; normal operation must use registry rollback first.
	if active and source_viewport_ref!=null:
		var source=source_viewport_ref.get_ref()
		if source!=null:source.disable_3d=previous_disable_3d
