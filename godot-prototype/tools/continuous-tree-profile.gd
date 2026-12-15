extends "res://campaign_continuous_trees.gd"
var profile={}
func record_stage(key,began):
	if not profile.has(key):profile[key]={"calls":0,"totalMs":0.,"maxMs":0.}
	var ms=(Time.get_ticks_usec()-began)/1000.;var entry=profile[key]
	entry.calls+=1;entry.totalMs+=ms;entry.maxMs=maxf(entry.maxMs,ms)
func tree_height(species):
	var began=Time.get_ticks_usec();var result=super.tree_height(species);record_stage("height",began);return result
func asset_for(species):
	var began=Time.get_ticks_usec();var result=super.asset_for(species);record_stage("asset",began);profile["preparedLoads"]=prepared_loads;profile["sourceFallbacks"]=prepared_fallbacks;return result
func tick():
	var began=Time.get_ticks_usec();super.tick();record_stage("tick",began);profile["maxNewModelsPerTick"]=max_models_built_in_tick
