extends SceneTree
const Model=preload("res://settlement_building_model.gd")
const System=preload("res://settlement_building_system.gd")
const BuildingUI=preload("res://ui/settlement_buildings.gd")
const Placement=preload("res://settlement_visual_renderer.gd")
class GroundWorld extends Node3D:
	var sites=[]
	var coastal_focus=null
	var tiles={}
	var eastern_surfaces=[]
	var resident={}
	var distance=.2
	var ground_height=.02
	func read_json(path):return JSON.parse_string(FileAccess.get_file_as_string("res://"+path))
	func unproject(point):return Vector2(point.x,point.z)
	func project(lon,lat):return Vector3(lon,0,lat)
	func is_land(_lon,_lat):return true
	func elevation(lon,_lat):return ground_height+lon*.01
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-building-chains.json"))
	var model=Model.new(definition);var roma=definition.settlements[0].id;var ostia=definition.settlements[1].id
	var start=model.treasury
	check(model.construct(roma,1,"agriculture_1"),"Can choose a farm in an empty normal slot")
	check(model.treasury==start-200,"Construction reserves its cost")
	check(not model.construct(roma,1,"industry_1"),"Occupied construction queue cannot be overwritten")
	check(not model.construct(roma,2,"agriculture_1"),"Queued family prevents duplicate farming")
	check(model.cancel(roma,1) and model.treasury==start,"Cancel refunds reserved cost")
	check(model.construct(roma,1,"agriculture_1"),"Queue farm again")
	model.advance_turn()
	check(model.settlements[roma].slots[1].node=="agriculture_1","Completed farm occupies slot")
	check(model.construct(roma,1,"grain_2"),"Choose grain branch")
	check(model.effects(roma).food==3,"Queued upgrade retains predecessor effects")
	check(model.cancel(roma,1) and model.settlements[roma].slots[1].node=="agriculture_1","Cancel retains completed predecessor")
	check(model.construct(roma,1,"livestock_2"),"Choose livestock instead")
	model.advance_turn();model.advance_turn()
	check(model.settlements[roma].slots[1].node=="livestock_2","Branch completion changes building identity")
	check(not model.construct(roma,1,"grain_3"),"Cannot jump sideways between branches")
	check(not model.construct(roma,3,"industry_1"),"Locked capacity cannot be built")
	check(not model.construct(roma,2,"port_1"),"Inland site cannot build a port")
	check(not model.construct(roma,0,"religion_1"),"Settlement centre slot is reserved")
	model.provinces.latium.surplus=10
	check(model.expand(ostia),"Expansion spends shared provincial surplus")
	check(model.expand(ostia),"Second expansion unlocks reserved coastal slot")
	check(model.construct(ostia,3,"port_1"),"Coastal harbor context accepts a port")
	var saved=model.encode();var restored=Model.new(definition)
	check(restored.restore(saved),"Save restores completed and queued buildings")
	check(restored.encode()==saved,"Save round trip preserves counters/slots/queues")
	var corrupt=JSON.parse_string(saved);corrupt.settlements[ostia][3].queue.target="grain_3"
	check(not restored.restore(JSON.stringify(corrupt)),"Reject invalid saved queue atomically")
	check(restored.encode()==saved,"Failed load cannot partially mutate game state")
	model.advance_turn();model.advance_turn()
	check(not model.demolish(ostia,3),"Base port is protected from demolition")
	check(model.demolish(roma,1),"General building can be demolished")
	check(model.construct(roma,1,"industry_1"),"Demolition frees the slot for another chain")
	for i in 30:model.advance_turn()
	var late_save=model.encode();var late_copy=Model.new(definition)
	check(late_copy.restore(late_save) and late_copy.encode()==late_save,"Growth threshold crossings retain stable integer save values")
	var gated=definition.duplicate(true)
	for node in gated.nodes:
		if node.id=="commerce_1":node.requirements={"resources":["copper"],"technologies":["regional_markets"]}
	var restricted=Model.new(gated)
	check(not restricted.construct(roma,1,"commerce_1") and "resource" in restricted.last_error,"Resource gates do not invent local deposits")
	restricted.settlements[roma].definition.resources=["copper"]
	check(not restricted.construct(roma,1,"commerce_1") and "technology" in restricted.last_error,"Technology gates are separate from resources")
	restricted.settlements[roma].definition.technologies=["regional_markets"]
	check(restricted.construct(roma,1,"commerce_1"),"Evidenced requirements unlock matching construction")
	for node in definition.nodes:
		for predecessor in node.from:check(model.nodes.has(predecessor),"Every graph edge references a real predecessor")
		for part in node.display:
			var path="res://assets/settlement-buildings/"+part.mesh+".res"
			if part.mesh.begins_with("grain_"):path="res://assets/grain-farms/"+part.mesh.trim_prefix("grain_")+".res"
			if part.mesh.begins_with("roman_"):path="res://assets/roman-buildings/"+part.mesh.trim_prefix("roman_")+".res"
			check(ResourceLoader.exists(path),"Every display references an acquired authored asset")
	for key in ["farmstead","blacksmith","temple","storehouse","dock","corral","market","civic_centre"]:
		var mesh=load("res://assets/settlement-buildings/"+key+".res")
		check(mesh is ArrayMesh and mesh.get_surface_count()>0,"Imported authored mesh exists: "+key)
		check(mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV].size()>0,"UVs retained: "+key)
	var ground_world=GroundWorld.new();root.add_child(ground_world)
	var display=System.new(ground_world,null);display.autosave=false
	var footprint={"domain":"land","worldCenter":Vector3.ZERO,"footprint":Vector2(.02,.02),"angle":0.}
	check(abs(display.rendered_floor(footprint)-.0199)<.000001,"Visual foundations sample the rendered terrain footprint")
	ground_world.ground_height=.025
	check(abs(display.rendered_floor(footprint)-.0249)<.000001,"Foundations follow height changes after detail loads")
	ground_world.sites=ground_world.read_json("data/sites.json")
	var placement=Placement.new(ground_world);var transactional=System.new(ground_world,placement);transactional.autosave=false
	await transactional.prepare(self)
	for id in transactional.model.settlements:
		var settlement=transactional.model.settlements[id]
		for i in settlement.slots.size():
			if transactional.model.slot_context(settlement,i)=="shore":continue
			for j in range(i+1,settlement.slots.size()):
				if transactional.model.slot_context(settlement,j)=="shore":continue
				check(Geometry2D.intersect_polygons(PackedVector2Array(transactional.plot_corners(id,i)),PackedVector2Array(transactional.plot_corners(id,j))).is_empty(),"Allocated settlement plots do not overlap")
	var farm_reason=transactional.reason(roma,1,"agriculture_1")
	check(transactional.construct(roma,1,"agriculture_1"),"Display transaction can reserve a valid authored farm layout: "+farm_reason)
	transactional.model.advance_turn();transactional.refresh()
	var retained=transactional.displays[roma][1].node
	transactional.model.construct(roma,1,"grain_2");transactional.model.advance_turn();transactional.model.advance_turn()
	transactional.plans[roma+":1:grain_2"]={"valid":false,"reason":"controlled unavailable socket","parts":[]}
	transactional.refresh()
	check(transactional.displays[roma][1].node==retained and not retained.is_queued_for_deletion(),"Failed replacement retains the valid previous render node")
	transactional.plans.clear();transactional.refresh()
	check(transactional.displays[roma][1].building=="grain_2","A valid replacement commits after the old node is retained safely")
	check(not transactional.assets.has("roman_masonry"),"Unused Roman catalog does not load all meshes during campaign preparation")
	transactional.model.nodes.rome_masonry_1.historicalReview="isolated_integration_fixture"
	var masonry_reason=transactional.reason(roma,2,"rome_masonry_1")
	check(transactional.construct(roma,2,"rome_masonry_1"),"Admitted Roman node uses existing world display transaction: "+masonry_reason)
	transactional.model.advance_turn();transactional.refresh()
	check(transactional.displays.get(roma,{}).get(2,{}).get("building","")=="rome_masonry_1","Roman composition renders through the normal world owner")
	check(transactional.displays[roma][2].environment.statistics.surfaceDraws>0,"World Roman district uses draped authored surfaces")
	check(transactional.assets.has("roman_masonry") and not transactional.assets.has("roman_temple_jupiter"),"World loads only the required Roman module resources")
	ground_world.free()
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures}
	FileAccess.open("res://evidence/building-chain-validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("BUILDING_CHAIN_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
