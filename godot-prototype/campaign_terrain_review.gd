extends RefCounted
## Optional camera-only review locations in the existing continuous campaign.
const PATH="res://data/terrain3d/review/coverage-2026-12-21-22-v1.json"
static func resolve(args):
	var selected=""
	for arg in args:
		if arg.begins_with("--review-area="):
			if not selected.is_empty():return {"error":"Use one --review-area argument"}
			selected=arg.trim_prefix("--review-area=")
			if selected.is_empty():return {"error":"Choose a named --review-area"}
	if selected.is_empty():return {}
	var data=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	for record in data.records:
		if record.id!=selected:continue
		var p=record.pose
		if p.size()!=5 or not p.all(func(v):return (v is float or v is int) and is_finite(v)):return {"error":"Invalid review camera pose"}
		if p[0]<-12. or p[0]>75. or p[1]<12. or p[1]>62. or p[2]<.5 or p[2]>120. or p[3]<5. or p[3]>89.:return {"error":"Review camera pose outside campaign range"}
		return record.duplicate(true)
	return {"error":"Unknown --review-area: "+selected}
static func apply(world,record):
	if record.is_empty():return false
	if record.has("error"):push_warning(record.error);return false
	var p=record.pose
	world.focus=Vector2(p[0],p[1]);world.goal_focus=world.focus
	world.distance=p[2];world.goal_distance=p[2];world.pitch=p[3];world.view_pitch=p[3];world.yaw=p[4];world.view_yaw=p[4]
	world.target=world.project(p[0],p[1]);world.target.y=world.elevation(p[0],p[1])
	world.camera.position=world.target+Vector3(0,sin(deg_to_rad(p[3])),cos(deg_to_rad(p[3]))).rotated(Vector3.UP,deg_to_rad(p[4]))*p[2]
	world.camera.far=maxf(500.,p[2]*4.);world.camera.look_at(world.target);world.queue_tiles()
	print("CAMPAIGN_REVIEW_START ",record.id," lon=",p[0]," lat=",p[1]," camera_km=",p[2]);return true
