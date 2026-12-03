extends SceneTree
const Actors=preload("res://terrain_campaign_actors.gd")
const Job=preload("res://terrain_campaign_actor_job.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func build(mesh,material):
	for strip in [false,true]:
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP if strip else Mesh.PRIMITIVE_TRIANGLES,material)
		for point in [Vector3.ZERO,Vector3.RIGHT,Vector3.BACK,Vector3(1,0,1)] if strip else [Vector3.ZERO,Vector3.RIGHT,Vector3.BACK]:
			mesh.surface_set_normal(Vector3.UP);mesh.surface_set_color(Color(.2,.4,.6,.8));mesh.surface_set_uv(Vector2(point.x,point.z));mesh.surface_add_vertex(point*.001)
		mesh.surface_end()
func same_geometry(mesh,copy):
	if not copy is ArrayMesh or copy.get_surface_count()!=2:return false
	for index in 2:
		if copy.surface_get_arrays(index)!=mesh.surface_get_arrays(index):return false
		if copy.surface_get_primitive_type(index)!=RenderingServer.mesh_get_surface(mesh.get_rid(),index).primitive:return false
	return copy.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==3 and copy.surface_get_arrays(1)[Mesh.ARRAY_VERTEX].size()==4
func finish(job):
	for index in 500:
		if job.phase not in ["build","validate"]:break
		job.step(2,2000);await process_frame
	return job.phase=="ready"
func run():
	if DisplayServer.get_name()=="headless":printerr("Immediate mesh validation requires GPU");quit(2);return
	var host=Node3D.new();root.add_child(host);var node=MeshInstance3D.new();host.add_child(node)
	var mesh=ImmediateMesh.new();mesh.resource_name="Lake and river fixture";var material=StandardMaterial3D.new();material.albedo_color=Color(.1,.3,.4)
	build(mesh,material);node.mesh=mesh
	var frame=Frame.new(12.491258174555,41.889976986485)
	var sync=Actors.new(frame);check(sync.prepare({"water":host}),"Synchronous diagnostic can prepare immediate water meshes")
	var copy=sync.meshes.get(mesh.get_instance_id())
	check(copy!=null and same_geometry(mesh,copy),"Immediate triangle and strip vertices/normals/UVs/colours preserve exactly")
	check(copy!=null and copy.get_rid()!=mesh.get_rid() and copy.resource_name==mesh.resource_name,"Immediate conversion owns independent array geometry and preserves its name")
	check(copy!=null and copy.surface_get_material(0)!=material and copy.surface_get_material(0).albedo_color==material.albedo_color,"Immediate surface materials are independently adapted")
	check(sync.sources_current(),"Prepared immediate source is current")
	mesh.clear_surfaces()
	check(not sync.sources_current() and copy.get_surface_count()==2,"Clearing source immediate geometry invalidates freshness without changing the retained copy")
	sync.clear();build(mesh,material)
	var epoch={"value":1};var read=func():return epoch.value
	var job=Job.new();check(job.begin(frame,{"water":host},read),"Scheduled immediate capture starts")
	check(await finish(job),"Scheduled immediate worker capture and validation complete")
	var candidate=job.take();check(candidate!=null,"Validated immediate capture can be handed off")
	if candidate!=null:
		check(same_geometry(mesh,candidate.meshes[mesh.get_instance_id()]),"Worker immediate capture preserves exact topology and arrays")
		check(candidate.sources_current(),"Handed-off immediate source is current")
		mesh.clear_surfaces();build(mesh,material);epoch.value+=1
		check(not candidate.sources_current(),"Same-count immediate geometry rebuild invalidates the previous snapshot")
		candidate.clear()
	job=Job.new();job.begin(frame,{"water":host},read);job.step(1,2000)
	mesh.clear_surfaces();build(mesh,material);epoch.value+=1
	check(not job.step(1,2000) and job.phase=="failed","Changed source generation during immediate preparation rejects the candidate")
	job.cancel();host.free()
	for index in 4:await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"ImmediateMesh water geometry capture to independent ArrayMesh, exact mixed topology/attributes/materials, synchronous diagnostics and scheduled worker freshness. Not water shader/geography or native campaign parity."}
	FileAccess.open("res://evidence/terrain3d/m0c-immediate-mesh.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("IMMEDIATE_MESH_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
