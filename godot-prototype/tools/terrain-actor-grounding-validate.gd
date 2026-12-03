extends SceneTree
class Candidate:
	extends RefCounted
	var valid=true
	func current():return valid
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	if DisplayServer.get_name()=="headless":printerr("Grounding validation requires real GPU MultiMesh buffers");quit(2);return
	var source_root=Node3D.new();root.add_child(source_root)
	var source=MultiMeshInstance3D.new();source_root.add_child(source)
	source.position=Vector3(.002,0,.003)
	var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.use_custom_data=true;mm.mesh=BoxMesh.new();mm.instance_count=3
	var contacts=[];var floors=[10.25,12.5,9.125]
	for i in 3:
		var pose=Transform3D(Basis(Vector3.UP,i*.3).scaled(Vector3.ONE*.001),Vector3(.01*i,.001*i,.02*i))
		mm.set_instance_transform(i,pose);mm.set_instance_color(i,Color(.1*i,.3,.4,1));mm.set_instance_custom_data(i,Color(.2,.1*i,.6,1))
		contacts.append({"center":source.global_transform*pose.origin})
	source.multimesh=mm
	var frame=preload("res://terrain_coordinate_frame.gd").new(13.5,41.5,1)
	var bridge=preload("res://terrain_campaign_actors.gd").new(frame)
	var prepared=bridge.prepare({"fixture":source_root})
	check(prepared,"Actual actor bridge prepares independent private buffers: "+str(bridge.errors))
	if not prepared:quit(1);return
	root.add_child(bridge.root)
	var context=Candidate.new();var Stage=preload("res://terrain_actor_grounding_stage.gd")
	var duplicate=contacts.duplicate(true);duplicate[1]=duplicate[0]
	check(not Stage.new().prepare(bridge,source_root,duplicate,floors,context),"Duplicate authored support positions reject")
	check(not Stage.new().prepare(bridge,source_root,contacts.slice(0,2),floors.slice(0,2),context),"Partial building banks reject before any writes")
	var target=bridge.records.values()[0].node;target.custom_aabb=AABB(Vector3.ZERO,Vector3.ONE)
	check(not Stage.new().prepare(bridge,source_root,contacts,floors,context),"Explicit culling bounds reject until separately adapted")
	target.custom_aabb=AABB()
	var stage=Stage.new();var source_buffer=mm.buffer.duplicate()
	check(stage.prepare(bridge,source_root,contacts,floors,context),"Complete transformed source supports match private actors")
	context.valid=false
	check(not stage.commit() and mm.buffer==source_buffer,"Stale contact context prevents commit")
	context.valid=true
	var plan=bridge.plan_incremental({"fixture":source_root})
	check(stage.commit() and stage.current() and stage.instance_count==3,"Current private floor plan commits")
	check(stage.maximum_height_error()<.001,"Private floor heights agree within 1 mm")
	check(not bridge.commit_incremental(plan) and bridge.plan_incremental({"fixture":source_root}).is_empty(),"Both prepared and new incremental publication block while grounded")
	var preserved=true
	for row in stage.rows:
		for edit in row.edits:
			var i=edit.index;var before=mm.get_instance_transform(i);var after=row.mm.get_instance_transform(i)
			preserved=preserved and after.basis==before.basis and after.origin.x==before.origin.x and after.origin.z==before.origin.z and row.mm.get_instance_color(i)==mm.get_instance_color(i) and row.mm.get_instance_custom_data(i)==mm.get_instance_custom_data(i)
	check(preserved and mm.buffer==source_buffer,"Basis, horizontal coordinates, colors, custom channels and original buffers remain exact")
	context.valid=false
	check(not stage.current() and stage.rollback(),"Rollback restores exact buffers even after query context invalidation")
	check(bridge.sources_current() and not bridge.plan_incremental({"fixture":source_root}).is_empty(),"Restoration releases incremental actor publication")
	context.valid=true
	var other=Stage.new();check(other.prepare(bridge,source_root,contacts,floors,context) and other.commit(),"Restored private actors can stage again")
	var row=other.rows[0];var retained=row.mm.buffer.duplicate();var pose=row.mm.get_instance_transform(0);pose.origin.y+=.001;row.mm.set_instance_transform(0,pose)
	check(not other.current() and not other.rollback(),"Foreign private buffer edits invalidate stage and prevent destructive rollback")
	row.mm.buffer=retained
	check(other.rollback(),"Expected private state permits exact recovery")
	var stale=Stage.new();check(stale.prepare(bridge,source_root,contacts,floors,context),"Source mutation fixture prepares")
	var changed=mm.get_instance_transform(0);changed.origin.y+=.001;mm.set_instance_transform(0,changed)
	check(not stale.commit(),"Original source buffer mutation prevents stale floor publication")
	mm.buffer=source_buffer
	bridge.clear();source_root.free()
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Synthetic lifecycle checks through actual actor bridge; no live region acceptance"}
	FileAccess.open("res://evidence/terrain3d/m0c-actor-grounding.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("ACTOR_GROUNDING_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
