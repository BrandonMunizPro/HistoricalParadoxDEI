extends "res://native_south_map.gd"
## Diagnostic subclass: original terrain/art/data code remains immutable.
var load_profile={}
func record_stage(key,began):
	if not load_profile.has(key):load_profile[key]={"calls":0,"totalMs":0.,"maxMs":0.}
	var ms=(Time.get_ticks_usec()-began)/1000.;var entry=load_profile[key]
	entry.calls+=1;entry.totalMs+=ms;entry.maxMs=maxf(entry.maxMs,ms)
func _ready():
	var began=Time.get_ticks_usec();super._ready();record_stage("ready",began)
func load_manifest(path):
	var began=Time.get_ticks_usec();var result=super.load_manifest(path);record_stage("manifest_and_hashes",began);return result
func make_assets():
	var began=Time.get_ticks_usec();var result=super.make_assets();record_stage("assets",began);return result
func make_terrain(manifest,fine):
	var began=Time.get_ticks_usec();var result=super.make_terrain(manifest,fine);record_stage("terrain_total",began);return result
func load_markers():
	var began=Time.get_ticks_usec();super.load_markers();record_stage("markers",began)
func initial_view():
	var began=Time.get_ticks_usec();super.initial_view();record_stage("initial_view",began)
func create_original_details():return preload("res://tools/continuous-south-detail-profile.gd").new()
func get_load_profile():
	var result=load_profile.duplicate(true)
	if detail_world!=null:result["details"]=detail_world.profile.duplicate(true)
	if detail_world!=null:result["trees"]=detail_world.native_trees.profile.duplicate(true)
	return result
