extends SceneTree
const Revision=preload("res://terrain_campaign_owner_revision.gd")
const Farm=preload("res://grain_farm_environment.gd")
const District=preload("res://roman_district_environment.gd")
const Pipeline=preload("res://settlement_visual_renderer.gd")
const Buildings=preload("res://settlement_building_system.gd")
class Host extends Node3D:
	var distance=.5
	var resident={}
	var generation=0
	var height=.05
	var sites=[]
	func read_json(path):return JSON.parse_string(FileAccess.get_file_as_string("res://"+path))
	func unproject(point):return Vector2(point.x,point.z)
	func elevation(_lon,_lat):return height
	func terrain_publication_revision():return generation
	func guard_native_footprint(_point,_size,_yaw):return {"status":"legacy"}
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var host=Host.new();root.add_child(host);var owner=Revision.new()
	var farm=Farm.new();host.add_child(farm)
	farm.setup(host,Vector3.ZERO,0.,{"yard":{"centerM":[0,0],"sizeM":[4,4]},"fields":[{"centerM":[8,0],"sizeM":[4,4]}],"threshing":{"centerM":[0,8],"radiusM":1}},owner)
	var district=District.new();host.add_child(district)
	district.setup(host,Vector3.ZERO,0.,{"surfaces":[{"centerM":[0,0],"sizeM":[4,4]}]},owner)
	check(owner.revision()>0 and owner.pending==0 and farm.actor_revision==owner and district.actor_revision==owner,"Both nested environments publish through their building owner")
	var baseline=owner.revision();farm.update_surface();district.update_surface()
	check(owner.revision()==baseline,"Idle nested surface ticks do not invalidate actor staging")
	host.distance=2.;farm.update_surface();district.update_surface()
	check(owner.revision()>baseline and not farm.crops.visible,"Crop visibility changes advance the shared revision")
	baseline=owner.revision();farm.update_surface();district.update_surface()
	check(owner.revision()==baseline,"Stable crop visibility does not repeat invalidation")
	host.distance=30.;farm.update_surface();district.update_surface()
	check(not farm.visible and not district.visible and owner.revision()>baseline,"Far environments hide with a revision")
	baseline=owner.revision();farm.update_surface();district.update_surface()
	check(owner.revision()==baseline,"Hidden environment ticks remain revision-stable")
	host.distance=.5;host.height=NAN;farm.update_surface();district.update_surface()
	baseline=owner.revision();farm.update_surface();district.update_surface()
	check(not farm.visible and not district.visible and owner.revision()==baseline,"Unavailable terrain stays hidden without idle revision churn")
	var old_farm=farm.surfaces[0].node.mesh;var old_district=district.surfaces[0].node.mesh
	host.height=.08;host.generation+=1;farm.update_surface();district.update_surface()
	check(farm.visible and district.visible and owner.revision()>baseline,"Terrain recovery republishes visibility and geometry")
	check(farm.surfaces[0].node.mesh!=old_farm and district.surfaces[0].node.mesh!=old_district,"Terrain revision replaces actual farm/district meshes")
	check(abs(farm.crops.multimesh.get_instance_transform(0).origin.y-(.08-.00006))<.000001,"Crop transforms follow recovered terrain through the shared owner")
	check(Pipeline!=null and Buildings!=null,"Both newly wired production scripts compile")
	var buildings=Buildings.new(host,null);buildings.ready=true;buildings.active=true;buildings.dirty=false
	var near_mesh=BoxMesh.new();var far_mesh=BoxMesh.new()
	buildings.assets["fixture"]=near_mesh;buildings.far_assets["fixture"]=far_mesh
	buildings.model.nodes["fixture"]={"context":"land","name":"Fixture"}
	var container=Node3D.new();buildings.root.add_child(container)
	var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=near_mesh;mm.instance_count=1;mm.set_instance_transform(0,Transform3D.IDENTITY)
	var child=MultiMeshInstance3D.new();child.multimesh=mm;container.add_child(child)
	var label=Label3D.new();container.add_child(label)
	var part={"domain":"water","baseOffset":.001,"transform":Transform3D.IDENTITY,"mesh":"fixture"}
	buildings.displays["fixture"]={0:{"building":"fixture","environment":null,"node":container,"groups":[{"node":child,"parts":[part],"publishedTransforms":[Transform3D.IDENTITY]}],"parts":[part],"label":label}}
	buildings.tick();var building_generation=buildings.source_revision()
	check(building_generation>0 and abs(mm.get_instance_transform(0).origin.y+.003)<.000001,"Actual building tick versions its in-place contact transform")
	buildings.tick()
	check(buildings.source_revision()==building_generation,"Actual idle building ticks avoid transform and property invalidation")
	host.distance=4.;buildings.tick()
	check(mm.mesh==far_mesh and buildings.source_revision()>building_generation,"Actual building LOD replacement advances its owner")
	building_generation=buildings.source_revision();buildings.tick()
	check(buildings.source_revision()==building_generation,"Stable far building ticks remain revision-stable")
	host.free()
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Shared building-owner revisions for actual farm/district setup, idle/hidden/unavailable stability, visibility, recovered geometry and producer parsing. Not full campaign owner coverage or native activation."}
	FileAccess.open("res://evidence/terrain3d/m0c-building-owner.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("BUILDING_OWNER_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
