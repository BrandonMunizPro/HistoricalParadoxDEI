extends "res://tools/campaign-native-owner-validate.gd"
func selection(policy,datasets,point,active,camera):
	return policy.call("choose_in_view",datasets,point,active,Vector2i(99999,99999),camera) if policy.has_method("choose_in_view") else policy.call("choose",datasets,point,active)
func run():
	out="res://evidence/terrain3d/poc-italy-view-residency/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.size=Vector2i(1600,900)
	var policy=preload("res://poc_sicily_detail_policy.gd").new();var dataset={"id":"italy-view-fixture","size":1024,"spacing":8.,"maps":{Vector2i.ZERO:{}},"rect":Rect2(-1000,-1000,2000,2000),"retainInView":true}
	var camera=Camera3D.new();camera.fov=42.;camera.near=1.;camera.far=500000.;root.add_child(camera);camera.current=true
	var records=[]
	for focus in [Vector3(1001,0,0),Vector3(-1001,0,0),Vector3(0,0,1001),Vector3(0,0,-1001)]:
		camera.position=focus+Vector3(0,3000,3000);camera.look_at(focus);camera.force_update_transform()
		var bounds=AABB(Vector3(-1000,-512,-1000),Vector3(2000,1024,2000));var visible=true
		for plane in camera.get_frustum():
			if plane.is_point_over(bounds.get_support(-plane.normal)):visible=false
		check(visible,"Fixture terrain remains visible after the focus crosses its edge")
		var choice=selection(policy,[dataset],focus,0,camera)
		check(choice.index==0,"Visible Italy terrain remains resident beyond focus-only bounds")
		if choice.index>=0:check(policy.cells(dataset,choice.window).size()<=4,"Retained view respects four-region budget")
		records.append({"focus":focus,"visible":visible,"selected":choice.index})
	var focus=Vector3(1001,0,0);camera.position=focus+Vector3(0,3000,3000);camera.look_at(camera.position+Vector3.RIGHT)
	check(selection(policy,[dataset],focus,0,camera).index==-1,"Offscreen terrain can be evicted")
	camera.look_at(focus)
	var other=dataset.duplicate(true);other.id="other-focus-owner";other.rect=Rect2(1000,-100,100,200);other.retainInView=false
	check(selection(policy,[dataset,other],focus,0,camera).index==1,"Actual focus owner keeps priority over a retained neighboring patch")
	var unchanged=dataset.duplicate(true);unchanged.retainInView=false
	check(selection(policy,[unchanged],focus,0,camera).index==-1,"Unopted Sicily policy stays unchanged")
	var hashes={}
	for file in ["res://poc_sicily_detail_policy.gd","res://tools/poc-italy-view-residency-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	camera.free();finish({"entry":"resource-only-visible-native-residency-policy-regression","sourceHashes":hashes,"records":records,"scope":"Camera/frustum and actual geographic policy fixtures for visible Italy retention across each focus boundary, bounded native cells, offscreen eviction and focus-owner/Sicily precedence. Not actual original-boot pan pixels, Italy implementation or approval."})
