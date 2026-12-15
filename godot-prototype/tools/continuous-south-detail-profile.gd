extends "res://native_south_details.gd"
var profile={}
func record_stage(key,began):
	if not profile.has(key):profile[key]={"calls":0,"totalMs":0.,"maxMs":0.}
	var ms=(Time.get_ticks_usec()-began)/1000.;var entry=profile[key]
	entry.calls+=1;entry.totalMs+=ms;entry.maxMs=maxf(entry.maxMs,ms)
func prepare(view):
	var began=Time.get_ticks_usec();super.prepare(view);record_stage("prepare",began)
func build_towns():
	var began=Time.get_ticks_usec();super.build_towns();record_stage("towns",began)
func build_catana():
	var began=Time.get_ticks_usec();super.build_catana();record_stage("catana",began)
func adapt_scenery():
	var began=Time.get_ticks_usec();super.adapt_scenery();record_stage("adapt_scenery",began)
func _process(delta):
	var began=Time.get_ticks_usec();super._process(delta);record_stage("process",began)
