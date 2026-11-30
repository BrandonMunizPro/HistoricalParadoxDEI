extends SceneTree
const Facade=preload("res://terrain_campaign_viewport.gd")
const Actors=preload("res://terrain_campaign_actors.gd")
const Materials=preload("res://terrain_campaign_materials.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Authority=preload("res://terrain_surface_authority.gd")
const Legacy=preload("res://terrain_legacy_provider.gd")
const Registry=preload("res://terrain_migration_registry.gd")
class Host extends "res://world.gd":
	var clicks=0
	func _ready():set_process(false)
	func _unhandled_input(event):
		if event is InputEventMouseButton and event.pressed:clicks+=1
class UI extends CanvasLayer:
	var menu
	func blocks_camera():return menu.visible
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func click(point):
	var event=InputEventMouseButton.new();event.position=point;event.button_index=MOUSE_BUTTON_LEFT;event.pressed=true
	root.push_input(event,true);event=event.duplicate();event.pressed=false;root.push_input(event,true)
func _initialize():call_deferred("run")
func run():
	root.size=Vector2i(1280,720)
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/roma/manifest.json"))
	var frame=Frame.new(data.originLonLat[0],data.originLonLat[1]);var service=Authority.new(frame)
	service.register_provider("legacy",Legacy.new(func(_lon,_lat):return .04),true)
	var host=Host.new();root.add_child(host);host.terrain_surface_authority=service;host.terrain_migration_registry=Registry.new(service)
	host.camera=Camera3D.new();host.add_child(host.camera);host.camera.current=true;host.camera.fov=42.;host.camera.near=.003;host.camera.far=500.
	var anchor=frame.local_to_legacy(Vector3(16,40,16));host.camera.position=anchor+Vector3(.03,.025,.045);host.camera.look_at(anchor)
	var source=Node3D.new();source.name="CanonicalTownActors";host.add_child(source)
	var house=MeshInstance3D.new();house.name="Building";house.mesh=BoxMesh.new();house.mesh.size=Vector3(.008,.008,.008);house.position=anchor+Vector3(0,.004,0)
	var material=StandardMaterial3D.new();material.albedo_color=Color("9e4e28");house.material_override=material;source.add_child(house)
	var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.use_custom_data=true;mm.mesh=house.mesh;mm.instance_count=1
	mm.set_instance_transform(0,Transform3D(Basis.IDENTITY,anchor+Vector3(.012,.004,0)));mm.set_instance_color(0,Color(.2,.4,.6,.8));mm.set_instance_custom_data(0,Color(.1,.3,.5,.7))
	var instances=MultiMeshInstance3D.new();instances.name="InstancedProps";instances.multimesh=mm;source.add_child(instances)
	var label=Label3D.new();label.name="SettlementLabel";label.text="Roma";label.font_size=24;label.pixel_size=.00004;label.position=anchor+Vector3(0,.012,0);label.billboard=BaseMaterial3D.BILLBOARD_ENABLED;source.add_child(label)
	var ui=UI.new();ui.layer=10;host.add_child(ui);host.campaign_ui=ui
	var button=Button.new();button.text="Existing campaign menu";button.position=Vector2(20,20);button.size=Vector2(240,44);ui.add_child(button)
	ui.menu=PanelContainer.new();ui.menu.position=Vector2(20,70);ui.menu.size=Vector2(240,80);ui.menu.visible=false;ui.add_child(ui.menu)
	var text=Label.new();text.text="Original UI and callbacks";ui.menu.add_child(text);button.pressed.connect(func():ui.menu.visible=not ui.menu.visible)
	var material_bridge=Materials.new(frame);var review=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/actor-material-review.json"))
	for path in review.shaders:
		var original=ShaderMaterial.new();original.shader=load(path);var before=original.shader.code
		var adapted=material_bridge.adapt(original)
		check(adapted!=null and adapted.shader!=original.shader and original.shader.code==before,"Reviewed shader adapts without modifying source: "+path)
		if adapted!=null:
			# Exercise actual renderer compilation, beyond accepting a code string.
			var probe=MeshInstance3D.new();probe.mesh=house.mesh;probe.material_override=adapted;probe.position=anchor;host.add_child(probe)
			await process_frame;RenderingServer.force_draw();probe.free()
	var impostor=ShaderMaterial.new();impostor.shader=load("res://vegetation_impostor.gdshader")
	var native_impostor=material_bridge.adapt(impostor)
	var origin=Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1])
	check(native_impostor!=null and native_impostor.get_shader_parameter("native_frame_origin_km")==origin,"Tree billboard wind retains the source geographic phase origin")
	# Compare legacy/native world-space wind at several positions and times.
	var wind_error=0.
	for local in [Vector3(16,40,16),Vector3(-1000,80,1700),Vector3(2047,0,-2047)]:
		var legacy=frame.local_to_legacy(local)
		for time in [0.,1.25,145.]:
			var old_wind=sin(time*.8+legacy.x*17.+legacy.z*13.)*.00012*1000.
			var new_wind=sin(time*.8+(local.x*.001+origin.x)*17.+(local.z*.001+origin.y)*13.)*.12
			wind_error=max(wind_error,abs(old_wind-new_wind))
	check(wind_error<.0001,"Tree wind displacement remains equivalent within 0.1mm after world-unit conversion")
	var unknown=ShaderMaterial.new();unknown.shader=Shader.new();unknown.shader.code="shader_type spatial;void fragment(){ALBEDO=vec3(1.);}";
	check(Materials.new(frame).adapt(unknown)==null,"Unreviewed actor shader is blocked")
	var triplanar=StandardMaterial3D.new();triplanar.uv1_world_triplanar=true
	check(Materials.new(frame).adapt(triplanar)==null,"Unreviewed world triplanar material is blocked")
	var pending={"ready":false};var facade=host.create_native_campaign_viewport()
	check(facade!=null and host.create_native_campaign_viewport()==facade,"Normal world entry creates one configured native compositor beneath existing UI")
	check(facade.stage("res://terrain3d_roma.tscn",{"canonical-town":source},"native-stage-v1",{"surfaceSha256":data.sourceSha256,"terrainRevision":1},func(_lon,_lat):return true,func():return pending.ready),"Native terrain and actor/material snapshot stage without publication")
	check(not root.disable_3d and not facade.layer.visible and not facade.active,"Staging keeps the legacy renderer visible")
	check(facade.actors.snapshot().actors==3 and facade.actors.snapshot().instances==1,"Mesh, label and instanced actor are all accounted for")
	check(not facade.publish("docs/terrain3d/01-tiber-pilot.manifest.json"),"Unready consumer gate blocks publication")
	pending.ready=true
	var ground=facade.view.terrain.data.get_height(Vector3(16,0,16));anchor=frame.local_to_legacy(Vector3(16,ground,16))
	house.position=anchor+Vector3(0,.004,0);label.position=anchor+Vector3(0,.012,0)
	mm.set_instance_transform(0,Transform3D(Basis.IDENTITY,anchor+Vector3(.012,.004,0)))
	host.camera.position=anchor+Vector3(.03,.025,.045);host.camera.look_at(anchor)
	check(not facade.publish("docs/terrain3d/01-tiber-pilot.manifest.json") and not root.disable_3d,"Real planned pilot is rejected by public registry-backed publication")
	check(not facade._commit_renderer("fixture"),"Renderer cannot switch outside an authority transaction")
	# Isolated renderer-callback fixture, not an eligible campaign manifest:
	# existing manifest-gate suite separately verifies accepted/rejected records.
	service.stage_region("render-fixture",facade.view.surface_bounds,"native-stage-v1",1,"fixture")
	check(service.publish_region("render-fixture",func():return facade._commit_renderer("render-fixture"),true),"Shared authority can publish the prepared renderer callback")
	check(root.disable_3d and facade.layer.visible and facade.active,"Native viewport replaces source 3D while preserving the source UI")
	check(facade.output.mouse_filter==Control.MOUSE_FILTER_IGNORE and facade.viewport.gui_disable_input,"Native texture cannot steal source UI input")
	var mirrored_label
	var mirrored_instances
	for record in facade.actors.records.values():
		if record.source.get_ref()==label:mirrored_label=record.node
		if record.source.get_ref()==instances:mirrored_instances=record.node
	check(mirrored_label!=null and mirrored_label.text==label.text and mirrored_label.font_size==label.font_size,"Existing settlement labels are mirrored")
	check(mirrored_instances.multimesh.get_instance_custom_data(0)==mm.get_instance_custom_data(0),"Legacy MultiMesh custom shader data survives the renderer boundary")
	check(mirrored_instances.multimesh.get_instance_color(0)==mm.get_instance_color(0),"Legacy instance tint survives the renderer boundary")
	check(abs(mirrored_label.global_transform.basis.x.length()-1000.)<.01,"Legacy actor-local geometry is scaled once into metre world space")
	var point=root.get_visible_rect().size*.5
	check(facade.picking_ray(point)!=null,"Native viewport exposes current picking through the source camera contract")
	var retained_root=facade.actors.root
	var retained_mm=mirrored_instances.multimesh
	host.camera.position.x+=.001
	check(facade.refresh_camera() and facade.actors.root==retained_root,"Camera motion synchronizes without rebuilding actor snapshots")
	check(facade.picking_ray(point)!=null,"Camera-only refresh restores current picking")
	check(facade.refresh_shader_uniforms() and facade.actors.root==retained_root,"Animation-only refresh retains geometry and actor roots")
	for index in 8:await process_frame;RenderingServer.force_draw()
	click(button.get_global_rect().get_center());await process_frame
	check(ui.menu.visible and host.clicks==0,"Original menu button still receives input above the native texture")
	check(facade.picking_ray(point)==null,"Original modal/panel camera blocking is honored")
	ui.menu.visible=false
	house.position.x+=.002;label.text="Roma updated"
	check(facade.picking_ray(point)==null,"Changed actor/label cannot be picked against a stale native snapshot")
	check(facade.refresh(),"Updated actor snapshot and camera can refresh together")
	check(facade.last_refresh_mode=="incremental" and facade.actors.root==retained_root and mirrored_instances.multimesh==retained_mm,"Transform and label refresh retain native actors and instance buffers")
	var found=false
	for record in facade.actors.records.values():
		if record.node is Label3D and record.node.text=="Roma updated":found=true
	check(found,"Live label changes reach the native actor snapshot")
	material.albedo_color=Color("b56637")
	check(facade.picking_ray(point)==null,"Changed source material invalidates snapshot input until refreshed")
	check(facade.refresh() and facade.picking_ray(point)!=null,"Current actor/material snapshot restores picking")
	check(facade.last_refresh_mode=="incremental" and facade.actors.root==retained_root,"Material edits use the in-place property path")
	house.set_surface_override_material(0,material)
	check(facade.picking_ray(point)==null,"Replacing a surface material invalidates the old snapshot")
	check(facade.refresh(),"Surface override replacement can refresh")
	house.visibility_range_end=.5
	check(facade.picking_ray(point)==null,"Changed visibility ranges invalidate the old snapshot")
	check(facade.refresh(),"Updated visibility settings can refresh")
	var invalid=MeshInstance3D.new();invalid.mesh=BoxMesh.new();invalid.material_override=unknown;source.add_child(invalid)
	var previous=facade.actors.root
	check(not facade.refresh() and facade.actors.root==previous and is_instance_valid(previous),"Unsupported material update retains prior native actor snapshot")
	invalid.free()
	check(facade.refresh(),"Actor refresh can recover after explicit unsupported-actor removal")
	var overlapping=Actors.new(frame)
	check(not overlapping.prepare({"whole":source,"duplicate":house}),"Overlapping roots cannot duplicate a source actor")
	var fixed=label.fixed_size;label.fixed_size=true
	var unsupported=Actors.new(frame)
	check(not unsupported.prepare({"labels":label}),"Unadapted fixed-size label fails instead of changing screen scale")
	label.fixed_size=fixed
	var decal=Decal.new();source.add_child(decal)
	var unsupported_decal=Actors.new(frame)
	check(not unsupported_decal.prepare({"town":source}),"Unadapted visual instances cannot be silently omitted")
	decal.free()
	var selection={"groups":{"canonical-town":source}}
	check(facade.use_source_selector(func():return selection.groups),"Dynamic campaign group selector can be installed")
	var research=Node3D.new();host.add_child(research)
	var research_label=Label3D.new();research_label.text="Research";research_label.pixel_size=.00003;research.add_child(research_label)
	selection.groups["research"]=research
	check(facade.picking_ray(point)==null,"Newly enabled group invalidates old group census before picking")
	check(facade.refresh() and facade.last_refresh_mode=="replacement" and facade.actors.snapshot().actors==4,"New actor group reconciles through replacement")
	selection.groups.erase("research")
	check(facade.refresh() and facade.actors.snapshot().actors==3,"Disabled optional group is removed without duplicate actors")
	selection.groups=null
	var current_root=facade.actors.root
	check(not facade.refresh() and facade.actors.root==current_root and facade.picking_ray(point)==null,"Missing required groups preserve the previous rendering and block stale input")
	selection.groups={"canonical-town":source}
	check(facade.refresh(),"Dynamic group selection can recover")
	check(not facade.start_updates(Callable()),"Automatic scheduling requires an authoritative source revision")
	var source_epoch={"value":1}
	check(facade.start_updates(func():return source_epoch.value,2,2000),"Published native compositor starts opt-in scheduled updates")
	check(not facade.refresh(),"Manual actor replacement cannot race the scheduled driver")
	facade.update_driver.tick()
	check(facade.update_driver.job!=null and facade.update_driver.job.candidate.root.get_parent()==facade.view and not facade.update_driver.job.candidate.root.visible,"Native scheduled candidate stages invisibly in the target tree")
	var waited=0
	while facade.update_driver.publications<1 and waited<300:await process_frame;waited+=1
	check(facade.update_driver.publications==1 and facade.last_refresh_mode=="scheduled","Automatic process ticks publish a complete staged actor snapshot")
	house.position.x+=.001;host.camera.position.z+=.001;source_epoch.value+=1
	facade.notify_actor_change("canonical-town","building position")
	check(facade.picking_ray(point)==null,"Scheduled dirty generation blocks stale input")
	while facade.update_driver.publications<2 and waited<600:await process_frame;waited+=1
	check(facade.update_driver.publications==2 and facade.picking_ray(point)!=null,"Scheduled reconciliation restores coherent camera and actor picking")
	click(button.get_global_rect().get_center());await process_frame
	check(ui.menu.visible and facade.picking_ray(point)==null,"Original UI remains interactive during automatic native updates")
	ui.menu.visible=false
	check(not facade.close(),"Active renderer cannot be closed before rollback")
	for index in 4:await process_frame;RenderingServer.force_draw()
	check(root.get_texture().get_image().save_png("res://evidence/terrain3d/native-viewport.png")==OK,"Native compositor and preserved UI evidence captured")
	var surface_revision=facade.view.surface_authority.publication_revision
	var control=facade.view.terrain.data.get_control(Vector3(16,0,16))
	facade.view.terrain.data.set_control(Vector3(16,0,16),control ^ (1 << 2));facade.view.terrain.data.update_maps(1)
	check(facade.view.surface_authority.publication_revision>surface_revision and not facade.ready() and facade.picking_ray(point)==null,"Native control-map edit invalidates staged consumers and blocks active stale picking")
	facade.view.terrain.data.set_control(Vector3(16,0,16),control);facade.view.terrain.data.update_maps(1)
	check(not facade.ready(),"Restoring map pixels cannot revive an old coherent surface revision")
	check(service.rollback_region("render-fixture",func():return facade._restore_renderer()),"Authority rollback restores the previous renderer callback")
	check(not root.disable_3d and not facade.layer.visible and not facade.active,"Rollback restores exact legacy viewport rendering state")
	check(facade.update_driver==null and not facade.is_processing(),"Authority rollback stops automatic actor jobs before restoring the legacy view")
	check(facade.close(),"Inactive staged compositor closes cleanly")
	var replacement=host.create_native_campaign_viewport()
	check(replacement!=facade,"Normal world does not reuse a compositor already queued for deletion")
	var bundle_path=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d/region-candidates/roma-guard-v2/bundle-v1/bundle.json").simplify_path()
	var binding={"surfaceSha256":data.sourceSha256,"terrainRevision":1,"candidateBundlePath":bundle_path,"candidateBundleSha256":FileAccess.get_sha256(bundle_path)}
	check(replacement.stage("res://terrain3d_roma.tscn",{"canonical-town":source},"native-stage-v2",binding,func(_lon,_lat):return true,func():return true),"Fresh coherent candidate can stage after stale surface rollback")
	check(replacement.publication_resources_current(),"Unchanged candidate fingerprints pass publication handoff")
	replacement.view.candidate_bundle.manifest.fullPilotCoverage=true
	check(replacement.ready() and not replacement.publication_resources_current(),"Bundle metadata mutation rejects at handoff without per-frame file hashing")
	service.stage_region("changed-bundle-fixture",replacement.view.surface_bounds,"native-stage-v2",1,"fixture")
	var authority_revision=service.publication_revision
	check(not service.publish_region("changed-bundle-fixture",func():return replacement._commit_renderer("changed-bundle-fixture"),true) and service.publication_revision==authority_revision and not root.disable_3d and not replacement.active,"Changed bundle rejects inside atomic callback and preserves authority and legacy renderer")
	replacement.view.candidate_bundle.manifest.fullPilotCoverage=false
	check(replacement.publication_resources_current(),"Restored immutable bundle metadata passes only with unchanged staged surface")
	var height=replacement.view.terrain.data.get_height(Vector3(16,0,16))
	replacement.view.terrain.data.set_height(Vector3(16,0,16),height+1.);replacement.view.terrain.data.update_maps(0)
	check(not replacement.ready() and not replacement.publication_resources_current() and not replacement.publish("docs/terrain3d/01-tiber-pilot.manifest.json") and not root.disable_3d,"Native height edit between stage and publication requires coherent restaging")
	check(replacement.close(),"Stale inactive candidate closes cleanly")
	# Allow the restored source viewport and queued compositor deletion to drain
	# before destroying the source world's renderer resources.
	for index in 3:await process_frame;RenderingServer.force_draw()
	host.queue_free()
	for index in 3:await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Staged native viewport, reviewed actor/material snapshots, source UI layering/input and authority renderer callbacks using a small host scene plus cold-loaded Roma terrain. Public real pilot remains blocked; not full campaign feature parity or an accepted live manifest."}
	FileAccess.open("res://evidence/terrain3d/m0c-viewport.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("NATIVE_VIEWPORT_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
