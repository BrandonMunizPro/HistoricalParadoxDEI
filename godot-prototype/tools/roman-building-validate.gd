extends SceneTree
const Model=preload("res://settlement_building_model.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://assets/roman-buildings/manifest.json"))
	var definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-building-chains.json"))
	var model=Model.new(definition);var roma=definition.settlements[0].id;var minor=definition.settlements[1].id
	var meshes={};var signatures={};var totals={"nearTriangles":0,"farTriangles":0}
	for module in manifest.modules:
		var near=load(module.near);var far=load(module.far);meshes[module.name]=near
		check(near is ArrayMesh and far is ArrayMesh,"Near/far resources: "+module.name)
		check(near.get_aabb().size.length()>0.,"Nonempty geometry: "+module.name)
		var triangle_counts=[]
		for mesh in [near,far]:
			var count=0
			for i in mesh.get_surface_count():
				var arrays=mesh.surface_get_arrays(i)
				check(mesh.surface_get_material(i)!=null,"Material present: "+module.name)
				check(arrays[Mesh.ARRAY_TEX_UV].size()==arrays[Mesh.ARRAY_VERTEX].size(),"UVs retained: "+module.name)
				check(arrays[Mesh.ARRAY_TANGENT].size()==arrays[Mesh.ARRAY_VERTEX].size()*4,"Tangents retained: "+module.name)
				for point in arrays[Mesh.ARRAY_VERTEX]:
					if not point.is_finite():check(false,"Nonfinite vertex in "+module.name);break
				count+=arrays[Mesh.ARRAY_INDEX].size()/3
			triangle_counts.append(count)
		check(triangle_counts[1]<=triangle_counts[0],"Far resource does not exceed near detail: "+module.name)
		totals.nearTriangles+=triangle_counts[0];totals.farTriangles+=triangle_counts[1]
	for node in definition.nodes:
		if node.get("catalog","")!="rome":continue
		var signature=JSON.stringify(node.display)
		check(not signatures.has(signature),"Distinct composition: "+node.id+" / "+str(signatures.get(signature,"")));signatures[signature]=node.id
		for part in node.display:
			var size=meshes[part.mesh].get_aabb().size*1000.;var angle=deg_to_rad(part.yawDegrees)
			var extents=Vector2(abs(cos(angle))*size.x+abs(sin(angle))*size.z,abs(sin(angle))*size.x+abs(cos(angle))*size.z)*.5
			check(abs(part.offsetM[0])+extents.x<=50.01 and abs(part.offsetM[1])+extents.y<=50.01,"Architecture fits 100m slot: "+node.id+" / "+part.mesh)
			if node.get("coreProfile","")=="fortified" and not part.mesh in ["roman_wall","roman_wall_short","roman_tower","roman_gate"]:
				check(abs(part.offsetM[0])+extents.x<37. and abs(part.offsetM[1])+extents.y<37.,"Fortified core buildings clear the enclosure: "+node.id+" / "+part.mesh)
		var scene=load(node.scene).instantiate();root.add_child(scene)
		check(scene.get_node("DistrictGround").statistics.surfaceDraws>0,"Standalone ground present: "+node.id)
		scene.free()
	check(signatures.size()==definition.nodes.filter(func(node):return node.get("catalog","")=="rome").size(),"All proposed Roman nodes have compositions")
	check("major" in model.availability(minor,0,"rome_core_metropolis_2"),"City core cannot be constructed in minor settlement")
	check("relationship" in model.availability(roma,0,"rome_core_friend_2"),"Friend of Rome requires political status")
	check("resource" in model.availability(roma,1,"rome_bronze_1"),"Bronze requires real input resources")
	check("allied" in model.availability(roma,1,"rome_allied_1"),"Allied muster requires allied sources")
	check("review" in model.availability(roma,1,"rome_masonry_1"),"Unreviewed historical availability is explicit")
	# Exercise the graph on isolated test data, never the user's campaign/save.
	for node in model.nodes.values():
		if node.get("catalog","")=="rome":node.historicalReview="test_fixture_only"
	check(model.construct(roma,1,"rome_temple_jupiter_1"),"Deity chain can be constructed when admitted")
	model.advance_turn()
	check(not model.construct(roma,2,"rome_temple_jupiter_1"),"Duplicate deity is rejected")
	check(model.construct(roma,2,"rome_temple_ceres_1"),"Different deity can coexist in another slot")
	var restored=Model.new(model.definition)
	check(restored.restore(model.encode()),"Distinct deity plus queued work round-trips through saves")
	model.cancel(roma,2)
	check(model.construct(roma,2,"rome_aqueduct_1"),"Aqueduct starts sanitation chain")
	model.advance_turn();check(model.construct(roma,2,"rome_latrine_2"),"Aqueduct branches to latrines")
	model.advance_turn();model.advance_turn()
	check(not model.construct(roma,2,"rome_fountain_3"),"Cannot jump sideways between sanitation branches")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"geometry":totals,"compositions":signatures.size(),"modules":manifest.modules.size()}
	FileAccess.open("res://evidence/roman-buildings-validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("ROMAN_BUILDING_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
