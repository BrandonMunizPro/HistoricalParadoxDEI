extends SceneTree
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/blacksea_west-source/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var sampler=preload("res://blacksea_west_original_sources.gd").new();sampler.configure({})
	# Execute the unchanged original eastern triangle and land routines.
	var original=FileAccess.get_file_as_string("res://eastern_surface.gd");var start=original.find("func land_at(geo):");var end=original.find("func elevation(geo,")
	var script=GDScript.new();script.source_code="extends RefCounted\nvar manifest\nvar heights\nvar far_heights\nvar land_image\n"+original.substr(start,end-start);assert(script.reload()==OK)
	var central=script.new();central.manifest=sampler.central.manifest;central.heights=sampler.central.near;central.far_heights=sampler.central.far;central.land_image=sampler.central.land
	var islands=script.new();islands.manifest=sampler.island_manifest;islands.heights=sampler.layers.back().values;islands.far_heights=sampler.far_heights;islands.land_image=sampler.island_land
	var checks=0;var failures=[];var maximum=0.;var domains={"island":0,"central":0,"context":0}
	# Wider geographic probes than the runtime envelope; no full streamed-parent claim.
	for iy in 191:
		for ix in 241:
			var g=Vector2(25.5+ix*.025,42.25+iy*.025);var iw=preload("res://frontier_regions.gd").weight("mediterranean_islands",g,null);var cw=preload("res://frontier_regions.gd").weight("europe_central",g,null);checks+=3
			if absf(iw-sampler.scope(g.x,g.y))>.000001 or absf(cw-sampler.central_scope(g.x,g.y))>.000001:failures.append("Original frontier scope differs")
			if sampler.rollout.anatolia_weight(g)>.001:failures.append("Unexpected unchecked Anatolian source domain")
			var expected=0.;var land=false
			if iw>.001 or cw>.001:
				var source=islands if iw>.001 else central;var weight=iw if iw>.001 else cw
				var edge=smoothstep(0.,.08,minf(minf(fposmod(g.x,1.),1.-fposmod(g.x,1.)),minf(fposmod(g.y,1.),1.-fposmod(g.y,1.))))
				expected=lerpf(source.sample_height(g),source.sample_height(g,true),edge*weight)*1000.;land=source.land_at(g);domains["island" if iw>.001 else "central"]+=1
			else:expected=sampler.base_height(g.x,g.y);land=sampler.global_pixel(sampler.land,g.x,g.y).r>.5;domains.context+=1
			var delta=absf(expected-sampler.height_metres(g.x,g.y));checks+=2;maximum=maxf(maximum,delta)
			if delta>.000001:failures.append("Original hierarchy height differs "+str(g))
			if land!=sampler.is_land(g.x,g.y):failures.append("Original hierarchy land differs "+str(g))
	checks+=1
	if domains.central==0:failures.append("Central-frontier domain must be exercised")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"maximumHeightErrorMetres":maximum,"domains":domains,"scope":"Unchanged original eastern near/far triangle and land arithmetic for both island and central sources, original frontier scope and precedence. Wider geographic probes than runtime envelope. Context is existing source regrid, not full original streamed rendering, fine shores, lake/river contact, seams or gameplay certification."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("BLACKSEA_WEST_SOURCE_VALIDATION ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
