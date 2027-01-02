extends RefCounted
## Exact original frustum tests for static encoded coast chunks, reused only
## while the actual source camera transform AND projection remain identical.
var initialized=false
var pose=Transform3D.IDENTITY
var projection=Projection()
var planes=[]
var results={}
var revisions=0
var tests=0
var hits=0
var enabled=true
func begin(camera):
	var next_pose=camera.get_camera_transform();var next_projection=camera.get_camera_projection()
	if enabled and initialized and next_pose==pose and next_projection==projection:return
	pose=next_pose;projection=next_projection;planes=camera.get_frustum();results.clear();initialized=true;revisions+=1
func includes(id,bounds):
	if enabled and results.has(id):hits+=1;return results[id]
	tests+=1;var visible=true
	for plane in planes:
		if plane.is_point_over(bounds.get_support(-plane.normal)):visible=false;break
	if enabled:results[id]=visible
	return visible
