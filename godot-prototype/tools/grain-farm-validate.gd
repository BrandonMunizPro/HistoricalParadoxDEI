extends SceneTree
const Model=preload("res://settlement_building_model.gd")
const System=preload("res://settlement_building_system.gd")
const EnvironmentView=preload("res://grain_farm_environment.gd")
var failures=[]
var checks=0
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-building-chains.json"));var model=Model.new(data)
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://assets/grain-farms/manifest.json"))
	for record in data.settlements:check(record.capacity==(8 if record.major else 4),"City eight / minor four slot capacity")
	var roma=data.settlements[0].id;var start=model.treasury
	for id in ["agriculture_1","grain_2","grain_3","grain_4"]:
		check(model.construct(roma,1,id),"Valid grain progression "+id)
		for i in int(model.nodes[id].turns):model.advance_turn()
		check(model.settlements[roma].slots[1].node==id,"Grain stage completes "+id)
	check(model.treasury<start,"All four stages charge real prototype costs")
	var saved=model.encode();var loaded=Model.new(data)
	check(loaded.restore(saved) and loaded.encode()==saved,"Four-level grain state saves exactly")
	var old=JSON.parse_string(saved)
	for id in model.settlements:
		if model.settlements[id].definition.major:old.settlements[id]=old.settlements[id].slice(0,6)
	var migrated=Model.new(data)
	check(migrated.restore(JSON.stringify(old)),"Earlier six-slot city saves migrate")
	check(migrated.settlements[roma].slots.size()==8 and migrated.settlements[roma].slots[1].node=="grain_4","Migration preserves buildings and adds two locked slots")
	check(migrated.settlements[roma].slots[6].locked and migrated.settlements[roma].slots[7].locked,"Migration does not invent unlocked capacity")
	var signatures={};var previous=0
	for level in manifest.levels:
		var key=JSON.stringify(level.buildings);check(not signatures.has(key),"Each stage has a different composition");signatures[key]=true
		check(level.buildings.size()>previous,"Stage adds asymmetric facilities rather than scaling the same mesh");previous=level.buildings.size()
		check(ResourceLoader.exists("res://assets/grain-farms/level-"+str(int(level.level))+".tscn"),"Standalone farm scene exists")
		for building in level.buildings:
			var module=manifest.modules.filter(func(m):return m.name==building.mesh)[0]
			check(ResourceLoader.exists(module.near) and ResourceLoader.exists(module.far),"Near/far authored modules available")
			check(abs(building.offsetM[0])<50 and abs(building.offsetM[1])<50,"Module anchor lies inside the assigned 100m plot")
	check(ResourceLoader.exists("res://assets/grain-farms/wheat-texture.res"),"Generated alpha wheat is baked for engine/export loading")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures}
	FileAccess.open("res://evidence/grain-farm-validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("GRAIN_FARM_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
