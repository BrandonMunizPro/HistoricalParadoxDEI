extends SceneTree
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/istria-source/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var sampler=preload("res://istria_original_sources.gd").new();sampler.configure({})
	var code=FileAccess.get_file_as_string("res://alpine_surface.gd");var script=GDScript.new();script.source_code="extends RefCounted\nvar manifest\nvar heights\nvar regional_replacement=false\n"+code.substr(code.find("func weight(geo:Vector2):"));assert(script.reload()==OK)
	var alpine=script.new();alpine.manifest=sampler.alpine_manifest;alpine.heights=sampler.alpine_heights
	code=FileAccess.get_file_as_string("res://eastern_surface.gd");var a=code.find("func land_at(geo):");var b=code.find("func elevation(geo,");var surface_script=GDScript.new();surface_script.source_code="extends RefCounted\nvar manifest\nvar heights\nvar far_heights\nvar land_image\n"+code.substr(a,b-a);assert(surface_script.reload()==OK)
	var gaul=surface_script.new();gaul.manifest=sampler.gaul.manifest;gaul.heights=sampler.gaul.near;gaul.far_heights=sampler.gaul.far;gaul.land_image=sampler.gaul.land
	var central=surface_script.new();central.manifest=sampler.central.manifest;central.heights=sampler.central.near;central.far_heights=sampler.central.far;central.land_image=sampler.central.land
	code=FileAccess.get_file_as_string("res://balkans_surface.gd");a=code.find("func weight(geo:Vector2):");b=code.find("static func decorate_water(");var bscript=GDScript.new();bscript.source_code="extends RefCounted\nvar world\nvar manifest\nvar heights\n"+code.substr(a,b-a);assert(bscript.reload()==OK)
	var balkans=bscript.new();balkans.world={"cartographic_rollout":{"settings":sampler.rollout},"distance":2.};balkans.manifest=sampler.balkan_manifest;balkans.heights=sampler.balkan_heights
	var checks=0;var maximum=0.;var failures=[];var domains={"northernBuffer":0,"central":0,"fallback":0}
	for iy in 101:
		for ix in 157:
			var g=Vector2(13.1+ix*.025,44.5+iy*.025)
			for parent in [0.,3217.]:
				var delta=absf(alpine.elevation(g,parent*.001)*1000.-sampler.alpine_height(g,parent));checks+=1;maximum=maxf(maximum,delta)
				if delta>.000001:failures.append("Original Alpine triangle/blend differs")
			var edge=smoothstep(0.,.08,minf(minf(fposmod(g.x,1.),1.-fposmod(g.x,1.)),minf(fposmod(g.y,1.),1.-fposmod(g.y,1.))))
			var nw=preload("res://northern_regions.gd").weight("gaul",g);var cw=preload("res://frontier_regions.gd").weight("europe_central",g,null);var expected=0.;var land=false
			if nw>.001:expected=lerpf(gaul.sample_height(g),gaul.sample_height(g,true),edge*nw)*1000.;land=gaul.land_at(g);domains.northernBuffer+=1
			elif cw>.001:expected=lerpf(central.sample_height(g),central.sample_height(g,true),edge*cw)*1000.;land=central.land_at(g);domains.central+=1
			else:
				expected=balkans.elevation(g,alpine.elevation(g,sampler.base_height(g.x,g.y)*.001),true)*1000.;land=sampler.global_pixel(sampler.land,g.x,g.y).r>.5;domains.fallback+=1
			var delta=absf(expected-sampler.height_metres(g.x,g.y));checks+=2;maximum=maxf(maximum,delta)
			if delta>.000001:failures.append("Original northern/frontier/Alpine/Balkan precedence differs "+str(g))
			if land!=sampler.is_land(g.x,g.y):failures.append("Original selected regional land mask differs "+str(g))
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"maximumHeightErrorMetres":maximum,"domains":domains,"scope":"Executes unchanged original Alpine elevation and eastern near/far/land functions, original northern/frontier scopes and original Balkan fallback with supplied parent heights. Physical northern authoring buffer is not historical membership. No full original renderer, fine shore/contact or live-region certification."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("ISTRIA_SOURCE_VALIDATION ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
