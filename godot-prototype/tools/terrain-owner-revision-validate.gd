extends SceneTree
const Revision=preload("res://terrain_campaign_owner_revision.gd")
const Scenery=preload("res://regional_scenery.gd")
const Population=preload("res://settlement_population.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var owner=Revision.new();var node=Node3D.new();root.add_child(node)
	check(owner.revision()==0,"Owner begins with a ready nonnegative generation")
	check(not owner.set_property(node,"visible",true) and owner.revision()==0,"Idle assignments do not advance revisions")
	check(owner.set_property(node,"visible",false) and owner.revision()==1,"Actual visibility changes advance before mutation")
	owner.begin();var first=owner.generation
	check(owner.revision()==-1 and owner.pending==1,"Open asynchronous mutation fails closed")
	owner.begin();owner.changed();owner.end()
	check(owner.revision()==-1 and owner.pending==1 and owner.generation>first,"Nested uploads cannot expose the incomplete parent build")
	owner.end();var stable=owner.revision()
	check(stable>first and owner.pending==0,"Completed outer build exposes a newer generation")
	owner.begin();await process_frame
	check(owner.revision()==-1,"Mutation remains unavailable across a frame boundary")
	owner.end()
	check(owner.revision()>stable,"Cancellation cleanup can close the lease without losing invalidation")
	var other=Revision.new();other.changed()
	check(other.revision()==1 and owner.revision()>other.revision(),"Owner histories are independent")
	check(Scenery!=null and Population!=null,"Both wired producer scripts compile")
	var retiring=Node3D.new();node.add_child(retiring);var before=owner.revision()
	owner.retire(retiring)
	check(retiring.get_parent()==null and owner.revision()>before,"Retirement detaches hierarchy before exposing the stable generation")
	var after=owner.revision();await process_frame
	check(not is_instance_valid(retiring) and owner.revision()==after,"Deferred free introduces no later hierarchy mutation")
	node.free()
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Headless owner-generation lifecycle and producer parsing only; actual campaign mutation coverage and global authoritative revision remain incomplete."}
	FileAccess.open("res://evidence/terrain3d/m0c-owner-revisions.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("OWNER_REVISION_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
