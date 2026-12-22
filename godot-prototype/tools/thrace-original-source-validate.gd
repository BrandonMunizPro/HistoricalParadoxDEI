extends SceneTree
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/thrace-source/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var sampler=preload("res://thrace_original_sources.gd").new();sampler.configure({});var islands=preload("res://crete_original_sources.gd").new();islands.configure({})
	var original=FileAccess.get_file_as_string("res://anatolia_surface.gd");var start=original.find("func land_at(geo:Vector2)");var end=original.find("func owner_at(");var sample_start=original.find("func sample_height(geo:Vector2,");var sample_end=original.find("static func decorate_water(")
	var script=GDScript.new();script.source_code="extends RefCounted\nvar world\nvar manifest\nvar heights\nvar far_heights\nvar land_image\n"+original.substr(start,end-start)+original.substr(sample_start,sample_end-sample_start);assert(script.reload()==OK)
	var oracle=script.new();oracle.world={"cartographic_rollout":preload("res://cartography_rollout.gd").new()};oracle.manifest=sampler.anatolian.manifest;oracle.heights=sampler.anatolian.near;oracle.far_heights=sampler.anatolian.far;oracle.land_image=sampler.anatolian.land
	var eastern=FileAccess.get_file_as_string("res://eastern_surface.gd");start=eastern.find("func land_at(geo):");end=eastern.find("func elevation(geo,")
	var central_script=GDScript.new();central_script.source_code="extends RefCounted\nvar manifest\nvar heights\nvar far_heights\nvar land_image\n"+eastern.substr(start,end-start);assert(central_script.reload()==OK)
	var central=central_script.new();central.manifest=sampler.central.manifest;central.heights=sampler.central.near;central.far_heights=sampler.central.far;central.land_image=sampler.central.land
	var checks=0;var failures=[];var maximum=0.;var domains={"island":0,"central":0,"anatolia":0,"context":0}
	for iy in 135:
		for ix in 177:
			var g=Vector2(25.7+ix*.025,39.9+iy*.025);var aw=sampler.rollout.anatolia_weight(g);var cw=preload("res://frontier_regions.gd").weight("europe_central",g,null);checks+=1
			if absf(cw-sampler.central_scope(g.x,g.y))>.000001:failures.append("Central frontier scope differs")
			var delta=absf(oracle.placement_height(g)*1000.-sampler.anatolia_height(g));checks+=1;maximum=maxf(maximum,delta)
			if delta>.000001:failures.append("Original Anatolia placement arithmetic differs "+str(g))
			var expected=0.;var land=false
			if islands.scope(g.x,g.y)>.001:expected=islands.height_metres(g.x,g.y);land=islands.is_land(g.x,g.y);domains.island+=1
			elif cw>.001:
				var edge=smoothstep(0.,.08,minf(minf(fposmod(g.x,1.),1.-fposmod(g.x,1.)),minf(fposmod(g.y,1.),1.-fposmod(g.y,1.))))
				expected=lerpf(central.sample_height(g),central.sample_height(g,true),edge*cw)*1000.;land=central.land_at(g);domains.central+=1
			elif aw>.001:expected=oracle.placement_height(g)*1000.;land=oracle.land_at(g);domains.anatolia+=1
			else:expected=sampler.base_height(g.x,g.y);land=sampler.global_pixel(sampler.land,g.x,g.y).r>.5;domains.context+=1
			delta=absf(expected-sampler.height_metres(g.x,g.y));checks+=2;maximum=maxf(maximum,delta)
			if delta>.000001:failures.append("Original hierarchy height differs "+str(g))
			if land!=sampler.is_land(g.x,g.y):failures.append("Original hierarchy land differs "+str(g))
	# Original island coverage takes precedence throughout the northern part of
	# this window. Probe the central-source handoff separately, outside the route.
	var central_checks=0
	for iy in 20:
		for ix in 20:
			var g=Vector2(26.+ix*.1,44.1+iy*.02);var cw=preload("res://frontier_regions.gd").weight("europe_central",g,null)
			if cw<=.001:continue
			var edge=smoothstep(0.,.08,minf(minf(fposmod(g.x,1.),1.-fposmod(g.x,1.)),minf(fposmod(g.y,1.),1.-fposmod(g.y,1.))))
			var expected=lerpf(central.sample_height(g),central.sample_height(g,true),edge*cw)*1000.;var delta=absf(expected-sampler.height_metres(g.x,g.y));maximum=maxf(maximum,delta);checks+=1;central_checks+=1
			if delta>.000001:failures.append("Central-source handoff differs")
	checks+=1
	if domains.anatolia==0 or domains.island==0 or central_checks==0:failures.append("Active source domains and separate central handoff must be exercised")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"maximumHeightErrorMetres":maximum,"domains":domains,"outsideRuntimeCentralChecks":central_checks,"scope":"Executes unchanged original Anatolian placement/land and eastern triangle/land routines, frontier coverage and accepted island hierarchy. Central handoff probes are outside runtime route, not new terrain coverage. Context is existing source regrid; not full original rendering, shore/strait, seam or gameplay/contact certification."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("THRACE_SOURCE_VALIDATION ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
