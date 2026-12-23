extends SceneTree
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():
	var stream=preload("res://campaign_fine_stream.gd").new()
	var small={"size":512,"spacing":25.,"maps":{Vector2i(-3,0):{},Vector2i(-2,0):{},Vector2i(-3,1):{},Vector2i(-2,1):{}}}
	for x in [-38350.,-32000.,-25600.,-17000.,-12851.]:
		for z in [50.,6400.,12800.,19200.,25549.]:
			var origin=stream.window_origin(small,Vector3(x,0,z))
			check(origin==Vector2i(-3,0),"Complete preblended Etna source retained across patch "+str([x,z]))
	var large={"size":2048,"spacing":2.,"maps":{}}
	for y in range(-4,4):
		for x in range(-4,4):large.maps[Vector2i(x,y)]={}
	for point in [Vector3(-16000,0,-16000),Vector3(-2000,0,2000),Vector3(16000,0,16000),Vector3(-16000,0,16000)]:
		var origin=stream.window_origin(large,point);var resident=0
		for key in large.maps:
			if Rect2i(origin,Vector2i(2,2)).has_point(key):resident+=1
		check(resident==4,"Larger source still uses exactly a resident 2x2 window: "+str(point))
	check(stream.window_origin(large,Vector3(0,0,0))==Vector2i(-1,-1),"Interior streaming remains centred across the origin")
	var narrow={"size":512,"spacing":25.,"maps":{Vector2i(-3,0):{}}}
	check(stream.window_origin(narrow,Vector3(-33000,0,10000))==Vector2i(-3,0),"Single tile source remains addressable without phantom centring")
	stream.free()
	var out="res://evidence/terrain3d/fine-window/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Bounded source window selection at negative indices, all Etna quadrants and larger-source interiors/edges. GPU ownership and seam appearance are separate checks."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("FINE_WINDOW_VALIDATION ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
