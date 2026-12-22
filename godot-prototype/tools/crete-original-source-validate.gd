extends SceneTree
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/crete-source/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	# Execute the unchanged original sampling functions, without constructing its
	# rendering scene. Compare the migration's separate source implementation.
	var original=FileAccess.get_file_as_string("res://eastern_surface.gd");var start=original.find("func land_at(geo):");var end=original.find("func elevation(geo,")
	var script=GDScript.new();script.source_code="extends RefCounted\nvar manifest\nvar heights\nvar far_heights\nvar land_image\n"+original.substr(start,end-start)
	var error=script.reload();assert(error==OK)
	var oracle=script.new();oracle.manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/mediterranean_islands/manifest.json"));oracle.heights=FileAccess.get_file_as_bytes("res://data/mediterranean_islands/source-metres.bin").to_float32_array();oracle.far_heights=FileAccess.get_file_as_bytes("res://data/mediterranean_islands/far-heights.bin").to_float32_array();oracle.land_image=Image.load_from_file("res://data/mediterranean_islands/land.png")
	var sampler=preload("res://crete_original_sources.gd").new();sampler.configure({})
	var maximum=0.;var checks=0;var failures=[];var land_checks=0
	for iy in 45:
		for ix in 129:
			var g=Vector2(23.3+ix*.025,34.7+iy*.025)
			var weight=preload("res://frontier_regions.gd").weight("mediterranean_islands",g,null)
			checks+=1
			if absf(weight-sampler.scope(g.x,g.y))>.000001:failures.append("Original coverage differs: "+str(g))
			if weight<=.001:continue
			var edge=smoothstep(0.,.08,minf(minf(fposmod(g.x,1.),1.-fposmod(g.x,1.)),minf(fposmod(g.y,1.),1.-fposmod(g.y,1.))))
			var height=lerpf(oracle.sample_height(g),oracle.sample_height(g,true),edge*weight)*1000.
			var delta=absf(height-sampler.height_metres(g.x,g.y));maximum=maxf(maximum,delta);checks+=1
			if delta>.000001:failures.append("Original near/far/degree morph differs: "+str(g))
			checks+=1;land_checks+=1
			if oracle.land_at(g)!=sampler.is_land(g.x,g.y):failures.append("Original regional land mask differs: "+str(g))
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"maximumOriginalHeightErrorMetres":maximum,"regionalLandChecks":land_checks,"originalCodeSha256":FileAccess.get_sha256("res://eastern_surface.gd"),"scope":"Independent execution of unchanged original land_at/sample_height functions and frontier coverage over Crete including degree-edge morphs. Source semantic parity, not native import/GPU/shore/contact certification."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("CRETE_SOURCE_VALIDATION ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
