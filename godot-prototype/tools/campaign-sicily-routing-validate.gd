extends "res://tools/campaign-native-owner-validate.gd"
func run():
	out="res://evidence/terrain3d/sicily-routing/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var native=preload("res://campaign_native_owner.gd");var source=preload("res://campaign_continuous_terrain.gd")
	var rows=[]
	for current in ["","sicily","south"]:
		for record in [[15.644,38.024,"south"],[15.667,38.071,"south"],[15.556634,38.192251,"sicily"],[15.29,37.85,"sicily"],[15.088142,37.502959,"sicily"],[13.585475,37.290594,"sicily"],[12.06,37.97,"sicily"],[13.7,42.5,"central"]]:
			var geo=Vector2(record[0],record[1]);var actual=native.select_area(geo,current)
			check(actual.get("id","")==record[2],"Source-land routing from "+current+" at "+str(geo)+" = "+record[2])
			rows.append({"current":current,"geo":[geo.x,geo.y],"expected":record[2],"actual":actual.get("id","")})
	check(source.select_area(Vector2(15.644,38.024),"sicily").id=="sicily","Original retained-envelope negative control reproduces crossing error")
	finish({"rows":rows,"scope":"Source island mask decides both directions of the Sicily/mainland overlap. Persistent native GPU camera/world travel is tested separately."})
