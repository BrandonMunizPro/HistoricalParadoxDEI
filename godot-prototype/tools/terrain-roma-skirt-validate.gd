extends SceneTree
class Candidate:
	extends RefCounted
	var valid=true
	func current():return valid
	func unproject(point):return Vector2(point.x,point.z)
	func sample_placement_surface(_lon,_lat):return {"status":"ready" if valid else "unavailable","height":.02,"land":valid}
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	if DisplayServer.get_name()=="headless":quit(2);return
	var source_root=Node3D.new();root.add_child(source_root)
	var buildings=MultiMeshInstance3D.new();source_root.add_child(buildings)
	var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=BoxMesh.new();mm.instance_count=3;buildings.multimesh=mm
	var contacts=[];var floors=[12.,15.,9.];var lows=[8.,13.,7.]
	var stone=SurfaceTool.new();stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 3:
		var center=Vector3(.05*i,.01+.001*i,.04*i);var low=center.y-.002;var angle=i*.25
		contacts.append({"center":center,"low":low});mm.set_instance_transform(i,Transform3D(Basis.IDENTITY,center))
		var depth=center.y-low+.0003;var box=BoxMesh.new();box.size=Vector3(.02,depth,.025);var arrays=box.get_mesh_arrays()
		for index in arrays[Mesh.ARRAY_INDEX]:
			stone.set_normal(arrays[Mesh.ARRAY_NORMAL][index].rotated(Vector3.UP,angle));stone.set_uv(arrays[Mesh.ARRAY_TEX_UV][index]);stone.add_vertex(arrays[Mesh.ARRAY_VERTEX][index].rotated(Vector3.UP,angle)+center-Vector3(0,depth*.5,0))
	var source=MeshInstance3D.new();source.mesh=stone.commit();source.material_override=StandardMaterial3D.new();source_root.add_child(source)
	var source_arrays=source.mesh.surface_get_arrays(0).duplicate(true)
	var wall_tool=SurfaceTool.new();wall_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z=-.25;var x=.355+sin(z*5)*.004
	for point in [Vector3(x-.0016,.0096,z),Vector3(x+.0016,.0096,z),Vector3(x+.0012,.014,z),Vector3(x-.0016,.0096,z),Vector3(x+.0012,.014,z),Vector3(x-.0012,.014,z)]:
		wall_tool.set_normal(Vector3.BACK);wall_tool.set_uv(Vector2(point.x,point.y));wall_tool.add_vertex(point)
	var wall_source=MeshInstance3D.new();wall_source.mesh=wall_tool.commit();source_root.add_child(wall_source)
	var frame=preload("res://terrain_coordinate_frame.gd").new(13.5,41.5,1)
	var bridge=preload("res://terrain_campaign_actors.gd").new(frame)
	var prepared=bridge.prepare({"fixture":source_root});check(prepared,"Actual bridge clones source buildings and foundation geometry: "+str(bridge.errors))
	if not prepared:quit(1);return
	root.add_child(bridge.root)
	var context=Candidate.new();var owner=preload("res://terrain_actor_grounding_stage.gd").new()
	check(owner.prepare(bridge,source_root,contacts,floors,context) and owner.commit(),"Existing private building floors ground first")
	var Stage=preload("res://terrain_roma_skirt_stage.gd");var stage=Stage.new()
	check(not Stage.new().prepare(owner,source,contacts,floors,lows.slice(0,2)),"Incomplete skirt support records reject")
	check(stage.prepare(owner,source,contacts,floors,lows),"Original support boxes prepare with new top and low heights: "+stage.last_error)
	context.valid=false;check(not stage.commit(),"Stale terrain context prevents skirt commit");context.valid=true
	check(stage.commit() and stage.current(),"Current private skirt replacement commits")
	check(stage.maximum_height_error()<.001,"All upper and lower skirt vertices agree within 1 mm")
	var preserved=true
	for channel in Mesh.ARRAY_MAX:
		if channel!=Mesh.ARRAY_VERTEX:preserved=preserved and stage.after_arrays[channel]==source_arrays[channel]
	var old:PackedVector3Array=source_arrays[Mesh.ARRAY_VERTEX];var changed:PackedVector3Array=stage.after_arrays[Mesh.ARRAY_VERTEX]
	for i in old.size():
		preserved=preserved and old[i].x==changed[i].x and old[i].z==changed[i].z
	check(preserved and source.mesh.surface_get_arrays(0)==source_arrays,"Horizontal vertices, normals, UVs, topology and original geometry remain exact")
	var target=stage.target_ref.get_ref();var material=target.material_override
	check(material!=null and material!=source.material_override and target.material_override==material,"Private adapted material binding stays attached")
	var retained=target.mesh;target.mesh=BoxMesh.new()
	check(not stage.current() and not stage.rollback(),"Foreign mesh replacement prevents destructive rollback")
	target.mesh=retained;context.valid=false
	check(stage.rollback() and target.mesh==stage.before,"Original private mesh identity restores after context invalidation")
	context.valid=true
	var wall=Stage.new()
	check(wall.prepare_wall(owner,wall_source,Vector3.ZERO,func(_point):return .01,.004) and wall.commit(),"Authored wall base/top offsets follow composed terrain: "+wall.last_error)
	check(wall.maximum_height_error()<.001 and wall.expected.size()==6,"Wall vertices preserve original height offsets within 1 mm")
	check(wall.rollback(),"Original wall mesh identity restores exactly")
	check(owner.rollback() and bridge.sources_current(),"Building restoration releases actor ownership with source unchanged")
	bridge.clear();source_root.free()
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Actual actor bridge and synthetic authored-box lifecycle; no full campaign or live acceptance"}
	FileAccess.open("res://evidence/terrain3d/m0c-roma-skirt-stage.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "));print("ROMA_SKIRT_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
