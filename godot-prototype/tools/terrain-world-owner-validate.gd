extends SceneTree
const Revision=preload("res://terrain_campaign_owner_revision.gd")
const RevisionSet=preload("res://terrain_campaign_revision_set.gd")
const Political=preload("res://political_map.gd")
class CampaignRevisionHost extends "res://world.gd":
	var coverage_accepted=false
	func native_campaign_actor_revision_status():return {"revision":17,"productionCoverageAccepted":coverage_accepted}
class Host extends Node3D:
	var distance=1800.
	var selected="a"
	var camera
	var vegetation_root
	var settlements={}
	var markers=[]
	func read_json(path):return JSON.parse_string(FileAccess.get_file_as_string("res://"+path))
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var campaign=CampaignRevisionHost.new()
	check(campaign.native_campaign_actor_revision()==-1,"Ready diagnostic revision cannot authorize production updates before coverage acceptance")
	campaign.coverage_accepted=true
	check(campaign.native_campaign_actor_revision()==17,"Accepted production coverage exposes the authoritative revision")
	campaign.free()
	var host=Host.new();root.add_child(host);host.camera=Camera3D.new();host.add_child(host.camera)
	host.vegetation_root=Node3D.new();host.add_child(host.vegetation_root)
	var population=Node3D.new();host.add_child(population);host.settlements={"root":population}
	for key in ["a","b"]:
		var label=Label3D.new();host.add_child(label);label.position=Vector3(1,2,3) if key=="a" else Vector3(4,5,6)
		host.markers.append({"site":{"key":key},"label":label})
	var political=Political.new(host);political.points=MultiMeshInstance3D.new();host.add_child(political.points)
	var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=QuadMesh.new();mm.instance_count=2;political.points.multimesh=mm
	political.point_material=ShaderMaterial.new();political.point_material.shader=load("res://political_marker.gdshader");political.points.material_override=political.point_material
	political.point_transforms.resize(2);political.point_custom.resize(2)
	var detail=MeshInstance3D.new();detail.mesh=BoxMesh.new();host.vegetation_root.add_child(detail);political.observe_detail(detail)
	political.update();var epoch=political.source_revision()
	check(epoch>0 and not population.visible and detail.transparency==1.,"Political geometry fade and parent visibility advance the owner")
	check(mm.get_instance_transform(0).origin==host.markers[0].label.position and mm.get_instance_custom_data(0).r==1.,"Political point transform and selection custom data publish")
	political.update();check(political.source_revision()==epoch,"Idle political updates retain the same owner revision")
	host.selected="b";political.update()
	check(political.source_revision()>epoch and mm.get_instance_custom_data(0).r==0. and mm.get_instance_custom_data(1).r==1.,"Selection changes version both actual custom-data edits")
	epoch=political.source_revision();host.markers[0].label.position.x+=1.;political.update()
	check(political.source_revision()>epoch and mm.get_instance_transform(0).origin==host.markers[0].label.position,"Marker motion versions the actual political point transform")
	var revisions=RevisionSet.new();var own=Revision.new()
	var selected={"points":political.points};var registered={"points":{"root":political.points,"producers":{"political":Callable(political,"source_revision"),"world":Callable(own,"revision")}}}
	var status=revisions.sample(selected,registered);var initial=status.revision
	check(status.ready and initial>=0,"Explicit roots and producer callbacks produce a valid diagnostic revision")
	check(revisions.sample(selected,registered).revision==initial,"Idle aggregate sampling does not advance the generation")
	own.changed();check(revisions.sample(selected,registered).revision>initial,"Any registered contributing owner advances the aggregate")
	own.begin();check(not revisions.sample(selected,registered).ready,"An in-flight owner lease fails the aggregate closed")
	own.end();check(revisions.sample(selected,registered).ready,"Completed owners restore diagnostic readiness")
	check(not revisions.sample({"unknown":population},registered).ready,"Unknown actor groups fail closed")
	check(not revisions.sample({"points":population},registered).ready,"Changed root identity requires explicit producer registration")
	check(not revisions.sample(selected,registered,["unreviewed writer"]).ready,"Explicit outstanding coverage obligations block readiness")
	own.generation=0;check(not revisions.sample(selected,registered).ready,"Regressing producer generation fails closed")
	host.free()
	var report={"checks":checks,"passed":failures.is_empty(),"failures":failures,"scope":"Political point/geometry writes and explicit root/producer revision aggregation. Diagnostic coverage only; no automatic native updates or region activation."}
	FileAccess.open("res://evidence/terrain3d/m0c-world-owner.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("WORLD_OWNER_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
