extends SceneTree
const Actors=preload("res://terrain_campaign_actors.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func node_for(bridge,source):
	for record in bridge.records.values():
		if record.source.get_ref()==source:return record.node
	return null
func run():
	var host=Node3D.new();root.add_child(host)
	var camera=Camera3D.new();host.add_child(camera);camera.position=Vector3(0,5,10);camera.look_at(Vector3.ZERO)
	var source=Node3D.new();host.add_child(source)
	var house=MeshInstance3D.new();house.mesh=BoxMesh.new();source.add_child(house)
	var standard=StandardMaterial3D.new();standard.albedo_color=Color.RED;house.material_override=standard
	var wheat=ShaderMaterial.new();wheat.shader=load("res://vegetation_impostor.gdshader")
	wheat.render_priority=12;wheat.resource_name="Preserved foliage material"
	wheat.set_shader_parameter("asset_center",Vector3(.001,.002,.003));wheat.set_shader_parameter("stand",true)
	var atlas=GradientTexture1D.new();atlas.gradient=Gradient.new();wheat.set_shader_parameter("atlas",atlas)
	var mesh=BoxMesh.new();mesh.size=Vector3.ONE*.001;mesh.material=wheat
	var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.use_custom_data=true;mm.mesh=mesh;mm.instance_count=2
	mm.set_instance_transform(0,Transform3D.IDENTITY);mm.set_instance_transform(1,Transform3D(Basis.IDENTITY,Vector3(.002,0,0)))
	var field=MultiMeshInstance3D.new();field.multimesh=mm;source.add_child(field)
	var label=Label3D.new();label.text="Roma";label.pixel_size=.00003;source.add_child(label)
	label.offset=Vector2(7,3);house.custom_aabb=AABB(Vector3(-.002,-.003,-.004),Vector3(.004,.006,.008))
	var frame=Frame.new(12.491258174555,41.889976986485)
	var bridge=Actors.new(frame);var groups={"town":source}
	check(bridge.prepare(groups),"Initial actor snapshot prepares")
	host.add_child(bridge.root)
	var native_house=node_for(bridge,house);var native_field=node_for(bridge,field);var native_label=node_for(bridge,label)
	var old_root=bridge.root;var old_mm=native_field.multimesh;var old_mesh=native_field.multimesh.mesh;var old_material=native_house.material_override
	check(native_label.offset==label.offset and native_house.custom_aabb==house.custom_aabb,"Initial snapshot preserves label pixel offset and local custom bounds")
	check(old_mesh.material.render_priority==12 and old_mesh.material.resource_name==wheat.resource_name,"Reflected shader clone preserves material priority and name")
	check(old_mesh.material.get_shader_parameter("asset_center")==Vector3(.001,.002,.003) and old_mesh.material.get_shader_parameter("stand")==true,"Shader clone preserves vector and boolean parameters")
	check(old_mesh.material.get_shader_parameter("atlas")==atlas,"Shader clone preserves the original texture resource")
	var plan=bridge.plan_incremental(groups)
	check(not plan.is_empty() and bridge.commit_incremental(plan),"Unchanged scene updates incrementally")
	check(bridge.last_update_stats.nodesUpdated==0 and bridge.last_update_stats.materialsUpdated==0,"No-op refresh creates no property work")
	check(not bridge.commit_incremental(plan),"Already-published incremental packet cannot replay")
	house.position=Vector3(.012,.004,.006);label.text="Roma expanded";field.visible=false
	label.offset=Vector2(13,5);house.custom_aabb=AABB(Vector3(-.003,-.004,-.005),Vector3(.006,.008,.010))
	var native_before=native_house.transform
	plan=bridge.plan_incremental(groups)
	check(not plan.is_empty() and native_house.transform==native_before and native_label.text=="Roma","Preparing updates preserves the visible snapshot")
	check(bridge.commit_incremental(plan),"Transform, visibility and label changes publish together")
	check(native_house.position.is_equal_approx(frame.legacy_to_local(house.position)),"Moved building follows the shared metre frame")
	check(native_label.text==label.text and not native_field.visible,"Label and visibility changes reach existing nodes")
	check(native_label.offset==label.offset and native_house.custom_aabb==house.custom_aabb,"Incremental properties preserve changed label offsets and local custom bounds")
	check(bridge.root==old_root and native_field.multimesh==old_mm and native_field.multimesh.mesh==old_mesh,"Property updates preserve actor, instance-buffer and mesh identities")
	check(bridge.sources_current(),"Published property snapshot is current")
	standard.albedo_color=Color.BLUE;standard.distance_fade_min_distance=.1;standard.distance_fade_max_distance=.3
	wheat.set_shader_parameter("foliage_time",.72)
	plan=bridge.plan_incremental(groups)
	check(not plan.is_empty() and native_house.material_override.albedo_color==Color.RED,"Material planning does not mutate visible materials")
	check(bridge.commit_incremental(plan),"Standard properties and reviewed shader uniforms update incrementally")
	check(native_house.material_override==old_material and old_material.albedo_color==Color.BLUE,"Shared adapted material identity is preserved")
	check(is_equal_approx(old_material.distance_fade_min_distance,100.) and is_equal_approx(old_material.distance_fade_max_distance,300.),"Updated material fade distances convert to metres")
	check(is_equal_approx(old_mesh.material.get_shader_parameter("foliage_time"),.72),"Wind uniform reaches retained instanced vegetation material")
	check(is_equal_approx(standard.distance_fade_min_distance,.1) and standard.albedo_color==Color.BLUE,"Native update leaves canonical source materials unchanged")
	plan=bridge.plan_incremental(groups);label.text="Changed after prepare"
	check(not bridge.commit_incremental(plan) and native_label.text=="Roma expanded","Stale actor packet rejects before any visible mutation")
	plan=bridge.plan_incremental(groups);standard.albedo_color=Color.GREEN
	check(not bridge.commit_incremental(plan) and old_material.albedo_color==Color.BLUE,"Stale material packet rejects before publication")
	plan=bridge.plan_incremental(groups)
	check(bridge.commit_incremental(plan),"Fresh packet recovers after stale changes")
	field.set_instance_shader_parameter("scenery_reveal",.4)
	plan=bridge.plan_incremental(groups)
	check(bridge.commit_incremental(plan) and is_equal_approx(native_field.get_instance_shader_parameter("scenery_reveal"),.4),"Per-instance scenery reveal follows the retained node")
	field.set_instance_shader_parameter("scenery_reveal",null)
	plan=bridge.plan_incremental(groups)
	check(bridge.commit_incremental(plan) and native_field.get_instance_shader_parameter("scenery_reveal")==null,"Cleared per-instance uniform resets the native override")
	mm.set_instance_transform(0,Transform3D(Basis.IDENTITY,Vector3(.004,0,0)))
	check(not bridge.sources_current(),"In-place MultiMesh transform edit invalidates the old snapshot")
	wheat.set_shader_parameter("foliage_time",1.2)
	check(bridge.sync_shader_uniforms() and is_equal_approx(old_mesh.material.get_shader_parameter("foliage_time"),1.2),"Animation-only update follows wind without rebuilding changed geometry")
	check(native_field.multimesh==old_mm and not bridge.sources_current(),"Animation-only refresh preserves the geometry buffer and does not certify stale geometry")
	check(bridge.plan_incremental(groups).is_empty() and native_field.multimesh==old_mm,"Geometry edit requests replacement without touching the retained buffer")
	var replacement=Actors.new(frame);check(replacement.prepare(groups),"Replacement snapshot accepts edited instance geometry")
	check(node_for(replacement,field).multimesh.get_instance_transform(0)==mm.get_instance_transform(0),"Replacement contains the edited instance transform")
	replacement.clear()
	mm.set_instance_transform(0,Transform3D.IDENTITY)
	# Resource notifications can conservatively require replacement even when data
	# returns to its earlier state; prepare a fresh baseline for structural cases.
	bridge.clear();check(bridge.prepare(groups),"Fresh baseline prepares after geometry edits");host.add_child(bridge.root)
	native_house=node_for(bridge,house);old_material=native_house.material_override
	standard.uv1_world_triplanar=true
	check(bridge.plan_incremental(groups).is_empty() and not old_material.uv1_world_triplanar,"Unreviewed world-triplanar change is rejected without mutation")
	standard.uv1_world_triplanar=false
	var unknown=Shader.new();unknown.code="shader_type spatial; void fragment(){ALBEDO=vec3(1.);}"
	var reviewed_shader=wheat.shader;wheat.shader=unknown
	check(bridge.plan_incremental(groups).is_empty(),"Changed shader structure cannot bypass review through the fast path")
	check(not bridge.sync_shader_uniforms(),"Animation path also rejects an unreviewed shader replacement")
	wheat.shader=reviewed_shader
	var added=MeshInstance3D.new();added.mesh=BoxMesh.new();source.add_child(added)
	check(bridge.plan_incremental(groups).is_empty(),"Added actor requires a topology replacement")
	added.free()
	check(bridge.plan_incremental({"renamed-group":source}).is_empty(),"Changed root identity cannot reuse stale actor IDs")
	var extra=Node3D.new();host.add_child(extra)
	check(bridge.plan_incremental({"town":source,"research":extra}).is_empty(),"Newly enabled actor group requires reconciliation")
	var foreign=Actors.new(frame)
	check(not foreign.commit_incremental(bridge.plan_incremental(groups)),"Packet cannot publish through another actor bridge")
	var old_name=label.name;label.name="RenamedLabel"
	check(bridge.plan_incremental(groups).is_empty() and not bridge.sources_current(),"Renamed source paths cannot retain stale actor IDs")
	label.name=old_name
	bridge.clear();wheat.next_pass=StandardMaterial3D.new()
	check(bridge.prepare(groups),"Baseline with material next-pass chain prepares");host.add_child(bridge.root)
	wheat.next_pass.albedo_color=Color.RED;wheat.set_shader_parameter("foliage_time",2.)
	check(bridge.sync_shader_uniforms() and not bridge.sources_current(),"Shader-only updates cannot mask a stale standard next-pass material")
	plan=bridge.plan_incremental(groups)
	check(bridge.commit_incremental(plan) and node_for(bridge,field).multimesh.mesh.material.next_pass.albedo_color==Color.RED,"Full property refresh reconciles material-chain changes")
	frame.origin_revision+=1
	check(bridge.plan_incremental(groups).is_empty() and not bridge.sources_current(),"Changed coordinate frame cannot reuse old actor transforms")
	check(not bridge.sync_shader_uniforms(),"Animation cannot update across a stale coordinate frame")
	bridge.clear();host.queue_free()
	for index in 5:await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"GPU component checks for in-place actor/material properties, source freshness, exact retained geometry identities and rejection/fallback boundaries. No live campaign publication or frame-budget acceptance."}
	FileAccess.open("res://evidence/terrain3d/m0c-actor-updates.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("ACTOR_UPDATES_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
