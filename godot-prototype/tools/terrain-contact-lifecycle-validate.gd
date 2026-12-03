extends SceneTree
class Candidate:
	extends RefCounted
	var closed=false
	var frame
	var frame_id=""
	var epoch
	var version=0
	func current():return not closed and frame.frame_id()==frame_id and epoch.value==version
	func close():closed=true
	func sample_placement_surface(_lon,_lat):return {"status":"ready" if current() else "unavailable","height":.012,"land":current()}
class StaleBoundary:
	extends RefCounted
	func is_ready():return false
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func source_fixture():
	var source=Node3D.new();root.add_child(source)
	var buildings=MultiMeshInstance3D.new();source.add_child(buildings)
	var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=BoxMesh.new();mm.instance_count=1;buildings.multimesh=mm
	var center=Vector3(.02,.01,.04);mm.set_instance_transform(0,Transform3D(Basis.IDENTITY,center))
	var contacts=[{"center":center,"low":.008}]
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);var box=BoxMesh.new();box.size=Vector3(.02,.0023,.025);var arrays=box.get_mesh_arrays()
	for i in arrays[Mesh.ARRAY_INDEX]:
		st.set_normal(arrays[Mesh.ARRAY_NORMAL][i]);st.set_uv(arrays[Mesh.ARRAY_TEX_UV][i]);st.add_vertex(arrays[Mesh.ARRAY_VERTEX][i]+center-Vector3(0,.00115,0))
	var skirt=MeshInstance3D.new();skirt.mesh=st.commit();skirt.material_override=StandardMaterial3D.new();source.add_child(skirt)
	return {"root":source,"buildings":buildings,"mm":mm,"skirt":skirt,"contacts":contacts}
func build_contacts(compositor,fixture,frame,epoch,height=12.):
	var bridge=preload("res://terrain_campaign_actors.gd").new(frame)
	if not bridge.prepare({"fixture":fixture.root}):return {}
	compositor.view.add_child(bridge.root);compositor.actors=bridge
	var context=Candidate.new();context.frame=frame;context.frame_id=frame.frame_id();context.epoch=epoch;context.version=epoch.value
	var floors=preload("res://terrain_actor_grounding_stage.gd").new()
	if not floors.prepare(bridge,fixture.root,fixture.contacts,[height],context) or not floors.commit():return {}
	var support=preload("res://terrain_roma_skirt_stage.gd").new()
	if not support.prepare(floors,fixture.skirt,fixture.contacts,[height],[height-2.]) or not support.commit():return {}
	return {"bridge":bridge,"context":context,"floors":floors,"support":support}
func run():
	if DisplayServer.get_name()=="headless":quit(2);return
	var cases=[]
	for event in ["visibility","material","source-buffer","source-replacement","terrain-edit","origin-rebase","explicit-notification"]:
		var fixture=source_fixture();var frame=preload("res://terrain_coordinate_frame.gd").new(13.5,41.5,1);var epoch={"value":1}
		var compositor=preload("res://terrain_campaign_viewport.gd").new();root.add_child(compositor);compositor.view=Node3D.new();root.add_child(compositor.view)
		var staged=build_contacts(compositor,fixture,frame,epoch)
		check(not staged.is_empty(),"Prepare actual actor/grounding/support stages for "+event)
		if staged.is_empty():quit(1);return
		check(compositor.adopt_private_contacts(staged.floors,[staged.support]),"Compositor adopts current private ownership for "+event)
		var lifecycle=compositor.private_contacts
		if event=="visibility":
			var stale_boundary=StaleBoundary.new()
			check(compositor.enable_private_contact_requests(func():return {"boundary":stale_boundary}),"Compositor configures automatic polling request hook")
		check(not compositor.ready() and lifecycle.sample_placement_surface(0,0).status=="ready","Private current queries cannot authorize campaign publication")
		match event:
			"visibility":fixture.root.visible=false
			"material":fixture.skirt.material_override.albedo_color=Color.RED
			"source-buffer":
				var pose=fixture.mm.get_instance_transform(0);pose.origin.y+=.001;fixture.mm.set_instance_transform(0,pose)
			"source-replacement":fixture.root.get_parent().remove_child(fixture.root)
			"terrain-edit":epoch.value+=1
			"origin-rebase":
				frame=preload("res://terrain_coordinate_frame.gd").new(13.501,41.501,2);staged.bridge.frame=frame
			"explicit-notification":compositor.notify_actor_change("fixture","Authoritative source revision advanced")
		check(lifecycle.sample_placement_surface(0,0).status=="unavailable","Changed inputs refuse queries before polling for "+event)
		compositor._process(0.)
		if event=="visibility":check(compositor.private_contact_requests.serial==1 and compositor.private_contact_requests.attempts==0 and compositor.private_contact_requests.phase=="boundary_required","Poll-detected source staleness queues exactly one request and blocks stale boundary")
		check(lifecycle.phase=="rebuild_required" and staged.context.closed and not staged.bridge.root.visible,"Poll retires queries and hides old private snapshot for "+event)
		check(not staged.support.committed and not staged.floors.committed and staged.support.target_ref.get_ref().mesh==staged.support.before,"Support identity and floor buffers restore for "+event)
		var trace=lifecycle.trace
		check(trace.find("queries-retired")<trace.find("support-restored:0") and trace.find("support-restored:0")<trace.find("floors-restored"),"Queries retire before support meshes and floor buffers for "+event)
		check(not compositor.adopt_private_contacts(staged.floors,[staged.support]),"Retired stages cannot republish for "+event)
		staged.bridge.clear()
		if event=="source-replacement":fixture.root.free();fixture=source_fixture()
		var rebuilt=build_contacts(compositor,fixture,frame,epoch,13.)
		check(not rebuilt.is_empty() and compositor.adopt_private_contacts(rebuilt.floors,[rebuilt.support]),"Fresh actor and terrain generation rebuilds for "+event)
		check(lifecycle.generation==2 and lifecycle.current() and rebuilt.floors.maximum_height_error()<.001 and rebuilt.support.maximum_height_error()<.001,"Only fresh generation restores readiness for "+event)
		check(compositor.discard_stage() and compositor.private_contacts==null and rebuilt.context.closed,"Compositor discard restores before freeing actors for "+event)
		cases.append({"event":event,"generations":lifecycle.generation,"trace":lifecycle.trace.duplicate()});compositor.free();fixture.root.free()
	var fixture=source_fixture();var frame=preload("res://terrain_coordinate_frame.gd").new(13.5,41.5,1);var epoch={"value":1}
	var compositor=preload("res://terrain_campaign_viewport.gd").new();root.add_child(compositor);compositor.view=Node3D.new();root.add_child(compositor.view)
	var staged=build_contacts(compositor,fixture,frame,epoch);check(compositor.adopt_private_contacts(staged.floors,[staged.support]),"Foreign edit fixture adopts")
	var target=staged.support.target_ref.get_ref();var expected=target.mesh;var foreign=BoxMesh.new();target.mesh=foreign
	compositor.notify_actor_change()
	check(compositor.private_contacts.phase=="restore_failed" and staged.floors.committed and target.mesh==foreign,"Foreign support edit prevents floor restoration and preserves foreign mesh")
	check(not compositor.discard_stage() and is_instance_valid(compositor.view),"Failed restoration blocks destructive discard")
	target.mesh=expected
	check(compositor.discard_stage() and not staged.floors.committed,"Restored expected ownership permits recovery and teardown")
	compositor.free();fixture.root.free()
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"cases":cases,"scope":"Real compositor and actor bridge with synthetic source/terrain events; no live scheduler, moving focus, streaming or region acceptance"}
	FileAccess.open("res://evidence/terrain3d/m0c-contact-lifecycle.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "));print("CONTACT_LIFECYCLE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
