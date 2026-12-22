extends "res://tools/campaign-native-owner-validate.gd"
func run():
	out="res://evidence/terrain3d/review-locations/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var review=preload("res://campaign_terrain_review.gd")
	check(review.resolve([]).is_empty(),"Default launch has no camera override")
	check(review.resolve(["--review-area=unknown"]).has("error"),"Unknown review ID rejected")
	check(review.resolve(["--review-area="]).has("error"),"Empty review ID rejected")
	check(review.resolve(["--review-area=thrace","--review-area=crimea"]).has("error"),"Duplicate review arguments rejected")
	var data=JSON.parse_string(FileAccess.get_file_as_string(review.PATH));var ids=[];var locations=[]
	for record in data.records:
		check(not ids.has(record.id),"Unique review location");ids.append(record.id)
		check(review.resolve(["--review-area="+record.id])==record,"Named location resolves exact recorded camera pose")
		var selected=preload("res://campaign_continuous_terrain.gd").select_area(Vector2(record.pose[0],record.pose[1]))
		check(selected.get("id","")==record.area,"Review camera selects expected native region: "+record.id)
		locations.append({"id":record.id,"area":selected.get("id","basic"),"pose":record.pose,"verificationDate":record.date})
	check(locations.size()==16,"All dated review locations checked")
	finish({"locations":locations,"scope":"Review argument/default handling and fresh runtime routing for named camera locations; does not certify all-region gameplay or shore contacts."})
