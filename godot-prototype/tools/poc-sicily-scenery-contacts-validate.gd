extends SceneTree
class Surface extends RefCounted:
	var height=300.
	var land=true
	func sample_surface(_lon,_lat):return {"status":"ready","elevation_metres":height,"land_or_water":"land" if land else "water"}
class World extends RefCounted:
	var scenery
	var terrain_surface_authority=Surface.new()
	func unproject(point):return Vector2(point.x,point.z)
	func elevation(_lon,_lat):return terrain_surface_authority.height*.001
	func terrain_publication_revision():return 5
	func owns(lon,_lat):return lon<10.
func _initialize():call_deferred("run")
func run():
	var source=preload("res://terrain_instance_source.gd");var contacts=preload("res://poc_sicily_scenery_contacts.gd")
	var cell=Node3D.new();cell.set_meta("ready",true);cell.set_meta("reveal",1.);root.add_child(cell)
	var node=MultiMeshInstance3D.new();var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.use_custom_data=true;mm.instance_count=2;node.multimesh=mm;cell.add_child(node)
	var data=PackedFloat32Array([1,0,0,2,0,1,0,.1,0,0,1,3,1,1,1,1,0,1,0,0,1,0,0,20,0,1,0,2,0,0,1,3,1,1,1,1,0,1,0,0]);assert(source.publish(mm,data))
	var world=World.new();world.scenery={"roots":{},"local_roots":{"cell":cell},"startup_pins":{"cell":true},"surface_revision":0,"actor_revision":preload("res://terrain_campaign_owner_revision.gd").new()}
	var result=contacts.recontact(world,Callable(world,"owns"));assert(result.ok and result.contacts==1 and world.scenery.surface_revision==5)
	var uploaded=source.snapshot(mm).data
	assert(abs(uploaded[7]-.3)<.000001 and uploaded[27]==2.)
	assert(uploaded[3]==2. and cell.get_meta("reveal")==1. and world.scenery.local_roots.cell==cell)
	uploaded[27]=4.;assert(source.publish(mm,uploaded))
	world.terrain_surface_authority.land=false;result=contacts.recontact(world,Callable(world,"owns"));assert(result.ok and source.snapshot(mm).data[0]==0.)
	world.terrain_surface_authority.land=true;world.terrain_surface_authority.height=500.;result=contacts.recontact(world,Callable(world,"owns"));uploaded=source.snapshot(mm).data;assert(result.ok and abs(uploaded[7]-.5)<.000001 and uploaded[0]==1. and uploaded[27]==4.)
	cell.free();print("POC_SCENERY_CONTACTS PASS ready cell identity/reveal, native heights, exact X/Z, outside scope, water hide and land restoration")
	quit()
