extends SceneTree
const Frame=preload("res://terrain_coordinate_frame.gd")
const Authority=preload("res://terrain_surface_authority.gd")
const Legacy=preload("res://terrain_legacy_provider.gd")
const Registry=preload("res://terrain_migration_registry.gd")
class Host extends "res://world.gd":
	func _ready():set_process(false)
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func clipped(facade,source):
	var material=facade.actors.materials.cache.get(source.material_override.get_instance_id())
	return material!=null and "migration_native_owns" in material.shader.code and material.get_shader_parameter("migration_ground_ownership")==facade.ground_stage.ownership.texture and facade.actors.root.get_meta("terrain_ground_stage",-1)==facade.ground_stage.get_instance_id()
func run():
	if DisplayServer.get_name()=="headless":printerr("Ground stage validation requires GPU");quit(2);return
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/roma/manifest.json"))
	var frame=Frame.new(data.originLonLat[0],data.originLonLat[1]);var service=Authority.new(frame)
	service.register_provider("legacy",Legacy.new(func(_lon,_lat):return .04),true)
	var host=Host.new();root.add_child(host);host.terrain_surface_authority=service;host.terrain_migration_registry=Registry.new(service)
	host.camera=Camera3D.new();host.add_child(host.camera);host.camera.current=true;host.camera.near=.001;host.camera.far=500.
	var origin=frame.local_to_legacy(Vector3.ZERO);host.camera.position=origin+Vector3(0,.5,.5);host.camera.look_at(origin)
	var source=MeshInstance3D.new();host.add_child(source)
	var arrays=[];arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=PackedVector3Array([origin+Vector3(-.6,0,-.6),origin+Vector3(.6,0,-.6),origin+Vector3(-.6,0,.6),origin+Vector3(.6,0,.6)])
	arrays[Mesh.ARRAY_NORMAL]=PackedVector3Array([Vector3.UP,Vector3.UP,Vector3.UP,Vector3.UP])
	arrays[Mesh.ARRAY_TANGENT]=PackedFloat32Array([1,0,0,1,1,0,0,1,1,0,0,1,1,0,0,1])
	arrays[Mesh.ARRAY_TEX_UV]=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.ONE])
	arrays[Mesh.ARRAY_INDEX]=PackedInt32Array([0,1,2,1,3,2]);source.mesh=ArrayMesh.new();source.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var material=ShaderMaterial.new();material.shader=Shader.new();material.shader.code=preload("res://terrain_campaign_ground_shader.gd").decorate(FileAccess.get_file_as_string("res://terrain.gdshader"),preload("res://cartography_rollout.gd").new());source.material_override=material
	var source_code=material.shader.code;var props=Node3D.new();host.add_child(props)
	var selected={"groups":{"ground":source,"props":props}}
	var preview=load("res://terrain3d_roma.tscn").instantiate();root.add_child(preview);preview.set_process(false)
	var preview_override=preview.terrain.material.shader_override_enabled
	var facade=host.create_native_campaign_viewport()
	check(facade.stage("res://terrain3d_roma.tscn",selected.groups,"ground-stage-v1",{},func(_lon,_lat):return true,func():return true),"Private ground candidate stages with explicit source groups")
	var mask=Image.create(4,4,false,Image.FORMAT_R8);mask.fill(Color.WHITE)
	check(not facade.stage_ground_ownership(Rect2(-100000,-100000,200000,200000),mask,["ground"]) and is_instance_valid(facade.view),"Out-of-native-coverage ground declaration rejects without replacing the stage")
	check(facade.stage_ground_ownership(Rect2(-64,-64,128,128),mask,["ground"]),"Compositor configures shared native and actual derived legacy ground clipping")
	check(facade.view.terrain.material!=preview.terrain.material and facade.view.terrain.assets!=preview.terrain.assets and preview.terrain.material.shader_override_enabled==preview_override,"Ground staging preserves independently open stock preview material and asset managers")
	check(facade.ready() and clipped(facade,source),"Prepared actor census retains ground ownership binding")
	check(facade.stage_surface_skin(material),"Native surface compatibility binds after complementary ground ownership")
	check(facade.ready() and facade.surface_skin.current() and facade.view.terrain.material.get_shader_param("migration_ground_ownership")==facade.ground_stage.ownership.texture,"Surface compatibility retains native ownership and stage readiness")
	check(not facade.stage_surface_skin(material),"Native surface compatibility cannot be replaced in place")
	check(facade.stage_material_transition(32.) and facade.ready() and facade.view.terrain.material.get_shader_param("migration_material_width_m")==32.,"Geographic material transition stages with the same ownership and ready native view")
	check(not facade.stage_ground_ownership(Rect2(-64,-64,128,128),mask,["ground"]),"Ground ownership cannot reconfigure the staged view")
	check(material.shader.code==source_code and not root.disable_3d,"Private clipping preserves source shader and original renderer")
	check(facade.use_source_selector(func():return selected.groups),"Dynamic source selector is available for reviewed ground census")
	service.stage_region("ground-fixture",facade.view.surface_bounds,"ground-stage-v1",1,"fixture")
	check(service.publish_region("ground-fixture",func():return facade._commit_renderer("ground-fixture"),true),"Isolated authority callback retains ground clipping across its actor rebuild")
	check(facade.active and clipped(facade,source),"Published callback fixture contains the clipped replacement actors")
	check(not facade.stage_material_transition(16.) and facade.surface_skin.current(),"Active material transition cannot be reconfigured")
	check(not facade.stage_ground_ownership(Rect2(-64,-64,128,128),mask,["ground"]),"Active ground cannot be reconfigured in place")
	material.set_shader_parameter("camera_distance",2.)
	check(facade.refresh_shader_uniforms() and clipped(facade,source),"Animation update preserves ownership shader and sampler")
	var previous=facade.actors.root
	var prop=MeshInstance3D.new();prop.mesh=BoxMesh.new();prop.mesh.size=Vector3.ONE*.002;prop.material_override=StandardMaterial3D.new();prop.position=origin;props.add_child(prop)
	check(facade.refresh() and facade.last_refresh_mode=="replacement" and facade.actors.root!=previous and clipped(facade,source),"Manual topology replacement retains complementary ground clipping")
	check(facade.surface_skin.current() and facade.view.terrain.material.get_shader_param("migration_material_width_m")==32. and facade.view.terrain.material.get_shader_param("migration_ground_ownership")==facade.ground_stage.ownership.texture,"Manual actor replacement preserves material transition and native ownership")
	var epoch={"value":1};check(facade.start_updates(func():return epoch.value,16,2000),"Ground candidate starts an isolated authoritative update scheduler")
	var waited=0
	while facade.update_driver.publications<1 and waited<300:await process_frame;waited+=1
	check(facade.update_driver.publications==1 and clipped(facade,source),"Scheduled actor replacement retains the ground ownership binding")
	check(facade.surface_skin.current() and facade.view.terrain.material.get_shader_param("migration_material_width_m")==32.,"Scheduled actor replacement preserves native material transition")
	facade.stop_updates();previous=facade.actors.root;selected.groups={"props":props}
	check(not facade.refresh() and facade.actors.root==previous and facade.active and clipped(facade,source),"Missing required ground group rejects replacement and preserves the prior renderer")
	selected.groups={"ground":source,"props":props}
	check(facade.refresh() and clipped(facade,source),"Restored complete ground census reconciles without dropping ownership")
	source.position.x=.001;previous=facade.actors.root
	check(not facade.refresh() and facade.actors.root==previous,"Moved global-kilometre ground mesh cannot silently move its ownership mask")
	source.position=Vector3.ZERO
	check(facade.refresh() and clipped(facade,source),"Restored source ground frame reconciles coherently")
	check(service.rollback_region("ground-fixture",func():return facade._restore_renderer()) and not root.disable_3d,"Ground callback fixture rolls back to original campaign rendering")
	check(facade.close(),"Inactive ground stage tears down with its private terrain")
	for index in 3:await process_frame
	check(preview.terrain.data.get_regions_active().size()==4 and preview.terrain.material.shader_override_enabled==preview_override,"Ground-stage teardown preserves stock preview data and original shader mode")
	preview.free()
	host.free();await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Reusable private compositor ground stage, full derived source shader, callback/manual/scheduled replacement, missing-group rejection and rollback. Isolated host and stock terrain; no accepted regional manifest or live campaign parity."}
	FileAccess.open("res://evidence/terrain3d/m0c-ground-stage.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("GROUND_STAGE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
