extends SceneTree
## Renderer transaction checks on a controlled surface; not real-map visual QA.
const Renderer=preload("res://settlement_visual_renderer.gd")
const Model=preload("res://settlement_visual_state.gd")
class FlatWorld extends Node3D:
	var sites=[]
	var eastern_surfaces=[]
	var tiles={}
	var coastal_focus=null
	func project(lon,lat):return Vector3(lon,0,lat)
	func unproject(point):return Vector2(point.x,point.z)
	func is_land(_lon,_lat):return true
	func elevation(_lon,_lat):return .002
var failures=[]
var checks=0
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var world=FlatWorld.new();root.add_child(world)
	world.sites=JSON.parse_string(FileAccess.get_file_as_string("res://data/sites.json"))
	var pipeline=Renderer.new(world);pipeline.active=true
	var input=pipeline.fixtures.cases[0].input.duplicate(true)
	check(pipeline.register_input(input).valid,"Initial state registered")
	var id=input.settlementId
	await pipeline.rebuild(id,3,true)
	var entry=pipeline.entries[id];var retained=entry.node
	# A LOD upload yields after staging. Mutate state during that yield.
	pipeline.rebuild(id,2)
	check(pipeline.busy,"LOD replacement is in flight")
	input.rank="town";input.fortificationLevel=0
	pipeline.register_input(input)
	while pipeline.busy:await process_frame
	check(entry.node==retained and is_instance_valid(retained),"Stale upload preserves prior render node")
	check(not entry.pendingLayers.is_empty(),"New revision retains dirty layers")
	check(not entry.baseline.get_meta("label").text.contains("⚑"),"Baseline immediately removes obsolete fortification")
	check(entry.baseline.get_meta("label").text.begins_with("⌂"),"Baseline immediately reflects new rank")
	await pipeline.rebuild(id,2)
	check(entry.pendingLayers.is_empty() and entry.node!=retained,"Latest revision commits successfully")
	input.architectureCulture="greek-hellenistic"
	pipeline.register_input(input);await pipeline.rebuild(id,1)
	check(entry.node==null and entry.baseline!=null and entry.lod==1,"Unavailable culture retains baseline and settles LOD")
	var model={"settlement":{"settlementId":id,"architectureCulture":"roman-italic","slots":[]},"levels":{}}
	input.portLevel=3;input.fortificationLevel=2
	var projected=Model.development_input(input,model)
	check(projected.portLevel==0 and projected.fortificationLevel==0,"Removed building chains clear native infrastructure state")
	print("SETTLEMENT_REFRESH_VALIDATION ","PASS" if failures.is_empty() else failures," checks=",checks)
	world.free();quit(0 if failures.is_empty() else 1)
