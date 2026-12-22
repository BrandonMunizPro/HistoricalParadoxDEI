extends SceneTree
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/pontus-source/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var sampler=preload("res://pontus_original_sources.gd").new();sampler.configure({});var islands=preload("res://crete_original_sources.gd").new();islands.configure({})
	var original=FileAccess.get_file_as_string("res://anatolia_surface.gd");var start=original.find("func land_at(geo:Vector2)");var end=original.find("func owner_at(");var sample_start=original.find("func sample_height(geo:Vector2,");var sample_end=original.find("static func decorate_water(")
	var script=GDScript.new();script.source_code="extends RefCounted\nvar world\nvar manifest\nvar heights\nvar far_heights\nvar land_image\n"+original.substr(start,end-start)+original.substr(sample_start,sample_end-sample_start);assert(script.reload()==OK)
	var oracle=script.new();oracle.world={"cartographic_rollout":preload("res://cartography_rollout.gd").new()};oracle.manifest=sampler.anatolian.manifest;oracle.heights=sampler.anatolian.near;oracle.far_heights=sampler.anatolian.far;oracle.land_image=sampler.anatolian.land
	var eastern=FileAccess.get_file_as_string("res://eastern_surface.gd");start=eastern.find("func land_at(geo):");end=eastern.find("func elevation(geo,")
	var eastern_script=GDScript.new();eastern_script.source_code="extends RefCounted\nvar manifest\nvar heights\nvar far_heights\nvar land_image\n"+eastern.substr(start,end-start);assert(eastern_script.reload()==OK)
	var central=eastern_script.new();central.manifest=sampler.central.manifest;central.heights=sampler.central.near;central.far_heights=sampler.central.far;central.land_image=sampler.central.land
	var pontic=eastern_script.new();pontic.manifest=sampler.pontic.manifest;pontic.heights=sampler.pontic.near;pontic.far_heights=sampler.pontic.far;pontic.land_image=sampler.pontic.land
	var checks=0;var failures=[];var maximum=0.;var domains={"island":0,"central":0,"pontic":0,"anatolia":0,"context":0}
	# Geographic probes extend beyond the runtime route.
	for iy in 151:
		for ix in 301:
			var g=Vector2(30.3+ix*.025,39.35+iy*.025);var aw=sampler.rollout.anatolia_weight(g);var cw=preload("res://frontier_regions.gd").weight("europe_central",g,null);var pw=preload("res://frontier_regions.gd").weight("pontic_caucasus",g,null);checks+=2
			if absf(cw-sampler.central_scope(g.x,g.y))>.000001 or absf(pw-sampler.pontic_scope(g.x,g.y))>.000001:failures.append("Original frontier scope differs")
			var delta=absf(oracle.placement_height(g)*1000.-sampler.anatolia_height(g));checks+=1;maximum=maxf(maximum,delta)
			if delta>.000001:failures.append("Original Anatolia placement arithmetic differs "+str(g))
			var expected=0.;var land=false
			if islands.scope(g.x,g.y)>.001:expected=islands.height_metres(g.x,g.y);land=islands.is_land(g.x,g.y);domains.island+=1
			elif cw>.001 or pw>.001:
				var source=central if cw>.001 else pontic;var weight=cw if cw>.001 else pw
				var edge=smoothstep(0.,.08,minf(minf(fposmod(g.x,1.),1.-fposmod(g.x,1.)),minf(fposmod(g.y,1.),1.-fposmod(g.y,1.))))
				expected=lerpf(source.sample_height(g),source.sample_height(g,true),edge*weight)*1000.;land=source.land_at(g);domains["central" if cw>.001 else "pontic"]+=1
			elif aw>.001:expected=oracle.placement_height(g)*1000.;land=oracle.land_at(g);domains.anatolia+=1
			else:expected=sampler.base_height(g.x,g.y);land=sampler.global_pixel(sampler.land,g.x,g.y).r>.5;domains.context+=1
			delta=absf(expected-sampler.height_metres(g.x,g.y));checks+=2;maximum=maxf(maximum,delta)
			if delta>.000001:failures.append("Original hierarchy height differs "+str(g))
			if land!=sampler.is_land(g.x,g.y):failures.append("Original hierarchy land differs "+str(g))
	checks+=1
	if domains.pontic==0 or domains.anatolia==0:failures.append("Pontic frontier and Anatolian placement must both be exercised")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"maximumHeightErrorMetres":maximum,"domains":domains,"scope":"Unchanged original Anatolian placement/land and eastern triangle/land routines, original central/Pontic frontier scope and accepted island precedence. Geographic probes include outside runtime route. Context is the existing source regrid, not full original rendering, fine shores, seams or gameplay/contact certification."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("PONTUS_SOURCE_VALIDATION ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
