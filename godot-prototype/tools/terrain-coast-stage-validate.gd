extends SceneTree
const Coast=preload("res://terrain_campaign_coast_stage.gd")
const Baseline=preload("res://coast_baseline.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func finish(coast):
	for index in 200:
		if coast.phase in ["ready","failed"]:break
		coast.step();await process_frame
	return coast.phase=="ready"
func run():
	if DisplayServer.get_name()=="headless":printerr("Coast stage validation requires GPU");quit(2);return
	var frame=Frame.new(12.491258174555,41.889976986485);var origin=frame.local_to_legacy(Vector3.ZERO)
	var original=Node3D.new();var native=Node3D.new();root.add_child(original);root.add_child(native)
	var baseline=Baseline.new(null,null);baseline.ready=true;baseline.detail_enabled=true
	var material=ShaderMaterial.new();material.shader=Shader.new();material.shader.code=Baseline.decorate_beach(FileAccess.get_file_as_string("res://coastal_beach.gdshader"));baseline.material=material
	var values=PackedFloat32Array([origin.x-.15,origin.z,origin.x+.15,origin.z,0,1,0,.3,1,0,0,0,.5,.75,.5,.75,1,0,1,0])
	var asset=MultiMesh.new();asset.transform_format=MultiMesh.TRANSFORM_3D;asset.use_colors=true;asset.use_custom_data=true;asset.mesh=baseline.strip();asset.instance_count=1;asset.buffer=values;asset.custom_aabb=AABB(origin+Vector3(-.3,-.05,-.2),Vector3(.6,.1,.4))
	var source=MultiMeshInstance3D.new();source.multimesh=asset;source.material_override=material;source.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;original.add_child(source);baseline.nodes=[source]
	var directory=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d/coast-fixtures").path_join(str(Time.get_ticks_usec()))
	check(DirAccess.make_dir_recursive_absolute(directory)==OK,"Private immutable coast fixture directory creates")
	FileAccess.open(directory.path_join("instances.bin"),FileAccess.WRITE).store_buffer(values.to_byte_array())
	baseline.manifest={"version":3,"strideFloats":20,"chunks":[{"file":"instances.bin","count":1}],"segments":1,"instances":1,"instanceBytes":80}
	FileAccess.open(directory.path_join("manifest.json"),FileAccess.WRITE).store_string(JSON.stringify(baseline.manifest))
	var coast=Coast.new();check(coast.begin(baseline,frame,native,directory),"Dedicated coast stage accepts initialized source and explicit native identity frame")
	check(await finish(coast),"Bounded worker capture verifies original GPU bytes against the immutable file")
	check(coast.current() and coast.instances==1 and coast.verified_bytes==80,"Complete coast layer retains verified descriptor/data binding")
	var copy=coast.root.get_child(0)
	check(copy.multimesh==asset and coast.snapshot().copiedInstanceBufferBytes==0,"Native coast reuses the original encoded instance asset without rewriting its buffer")
	check(copy.transform==Transform3D.IDENTITY and copy.custom_aabb==AABB(frame.legacy_to_local(asset.custom_aabb.position),asset.custom_aabb.size*1000.),"Identity matrix decoding uses explicitly converted native culling bounds")
	check(copy.material_override!=material and "migration_coast_identity_frame" in copy.material_override.shader.code,"Dedicated coast material has private reviewed coordinate conversion")
	material.set_shader_parameter("water_time",12.5)
	check(coast.sync_uniforms() and copy.material_override.get_shader_parameter("water_time")==12.5,"Coast source clock synchronizes without changing instance assets")
	baseline.detail_enabled=false
	check(coast.sync_uniforms() and not coast.root.visible,"Original global coast visibility rule carries into the native layer")
	baseline.detail_enabled=true
	check(coast.sync_uniforms() and coast.root.visible,"Original coast visibility can resume")
	var file=FileAccess.open(directory.path_join("instances.bin"),FileAccess.READ_WRITE);file.store_8(255);file.close()
	check(not coast.current(),"Changed immutable instance file invalidates handoff")
	coast.close()
	check(is_instance_valid(source) and source.multimesh==asset and asset.buffer==values,"Coast teardown preserves original source node and instance data")
	# Restore only this new disposable fixture, never a completed dataset record.
	FileAccess.open(directory.path_join("instances.bin"),FileAccess.WRITE).store_buffer(values.to_byte_array())
	coast=Coast.new();coast.begin(baseline,frame,native,directory);check(await finish(coast),"Fresh immutable coast stage can be prepared after disposal")
	frame.origin_revision+=1
	check(not coast.current() and not coast.sync_uniforms(),"Origin revision change invalidates dedicated coast placement")
	coast.close();frame.origin_revision-=1
	coast=Coast.new();coast.begin(baseline,frame,native,directory);coast.step();coast.close()
	check(coast.phase=="closed" and is_instance_valid(source),"Cancelling pending coast readback does not free source assets")
	for index in 5:await process_frame
	original.free();native.free();await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Dedicated identity-frame encoded coast staging, worker GPU/file identity, shared instance ownership/native bounds, clock/visibility, invalidation/cancellation/teardown. One disposable source chunk, not full campaign coastline or production immutability acceptance."}
	FileAccess.open("res://evidence/terrain3d/m0c-coast-stage.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("COAST_STAGE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
