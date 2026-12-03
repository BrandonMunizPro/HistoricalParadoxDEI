extends SceneTree
func _initialize():call_deferred("run")
func run():
	var Frame=preload("res://terrain_coordinate_frame.gd")
	var previous=Frame.new(12.4912581745549,41.8899769864849,1)
	var changed=Frame.new(12.5,41.9,2)
	var owner={"active":false,"authority":{"frame":changed},"staged_frame_id":previous.frame_id()}
	var facade={"surface":{"frame_id":previous.frame_id()}}
	var source=MeshInstance3D.new();var job=preload("res://terrain_campaign_boundary_restage.gd").new()
	var accepted=await job.run(owner,facade,source,func():return 1,func():return 1)
	var checks=[not accepted and job.phase=="failed" and "whole-viewport" in job.error,source.mesh==null and facade.surface.frame_id==previous.frame_id() and job.replacement_surface==null]
	var passed=checks.all(func(value):return value)
	var report={"passed":passed,"checks":checks.size(),"scope":"Changed coordinate origin is refused before native geometry/material preparation; not whole-viewport rebase acceptance"}
	FileAccess.open("res://evidence/terrain3d/m0c-boundary-restage-guards.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("BOUNDARY_RESTAGE_GUARDS ",JSON.stringify(report));source.free();quit(0 if passed else 1)
