extends "res://tools/campaign-native-owner-validate.gd"
func _initialize():call_deferred("run")
func run():
	out="res://evidence/terrain3d/poc-italy-tiber-residency/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var policy=preload("res://poc_sicily_detail_policy.gd");var atlas=preload("res://poc_italy_tiber_atlas.gd").dataset()
	for rect in atlas.selectionRects:
		var center=rect.get_center();var point=Vector3(center.x,0.,center.y);var choice=policy.choose([atlas],point)
		check(choice.index==0 and choice.window==Vector2i(-9,-14),"Either original source footprint selects the fixed shared atlas")
		check(policy.cells(atlas,choice.window)==[Vector2i(-9,-14),Vector2i(-8,-14)],"Either footprint retains the exact same two native cell identities")
		check(policy.focus_position(atlas,point).distance_to(point)<.01,"Clipmap target stays on the selected source rather than clamping Roma to Ostia")
		point.x=rect.end.x-1.;var target=policy.focus_position(atlas,point)
		check(absf(target.x-(rect.end.x-64.))<.01 and target.z==point.z,"Retained clipmap target respects the original source inset")
	var gap=Vector3(-250000.,0.,-443000.)
	check(atlas.rect.has_point(Vector2(gap.x,gap.z)) and not policy.contains(atlas,gap),"Atlas bounding rectangle does not assign the unmigrated source gap")
	check(policy.choose([atlas],gap).index==-1,"Unmigrated gap alone cannot become a focus owner")
	var other={"rect":Rect2(-250100,-443100,200,200),"size":2048,"spacing":16.,"maps":{Vector2i(-8,-14):{}}}
	check(policy.choose([atlas,other],gap).index==1,"An actual owner in the gap retains precedence over the atlas bounds")
	var camera=Camera3D.new();camera.fov=10.;camera.near=1.;camera.far=1000.;root.add_child(camera);camera.current=true;camera.position=gap+Vector3(0,500,0);camera.look_at(gap,Vector3.FORWARD);camera.force_update_transform()
	check(not policy.intersects_view(atlas,camera),"A close view of only the gap cannot retain either offscreen native footprint")
	check(policy.choose_in_view([atlas],gap,0,Vector2i(-9,-14),camera).index==-1,"Offscreen atlas evicts even when its union bounds remain visible")
	var roma=atlas.selectionRects[1];var point=Vector3(roma.end.x+1.,0.,roma.get_center().y);camera.fov=42.;camera.far=500000.;camera.position=point+Vector3(0,3000,3000);camera.look_at(point);camera.force_update_transform()
	check(policy.intersects_view(atlas,camera),"Roma remains visible just beyond its real focus edge")
	check(policy.choose_in_view([atlas],point,0,Vector2i(-9,-14),camera).index==0,"Visible Roma retains the same native atlas beyond its focus edge")
	var sicily={"rect":Rect2(0,0,2000,2000),"size":1024,"spacing":8.,"maps":{Vector2i.ZERO:{},Vector2i(1,0):{},Vector2i(0,1):{},Vector2i(1,1):{}}}
	check(policy.window_shape(sicily)==Vector2i(2,2) and policy.cells(sicily,Vector2i.ZERO).size()==4,"Unmodified Sicily datasets retain the original four-cell window")
	check(not sicily.get("retainInView",false),"Atlas policy does not opt Sicily into view retention")
	var hashes={}
	for file in ["res://tools/poc-italy-tiber-residency-validate.gd","res://tools/campaign-native-owner-validate.gd","res://poc_sicily_detail_policy.gd","res://poc_italy_tiber_atlas.gd","res://data/terrain3d/poc-italy/tiber-shared-v1/manifest.json"]:hashes[file]=FileAccess.get_sha256(file)
	camera.free();finish({"entry":"resource-only-shared-tiber-window-policy","sourceHashes":hashes,"scope":"Resource-only fixed two-cell window, separate Ostia/Roma focus footprints, gap ownership, visible retention/offscreen eviction, real-owner precedence and unchanged default Sicily window. Not original-boot atlas activation, geometry, features, whole Italy or approval."})
