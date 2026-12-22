extends SceneTree
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/macedonia-source/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var original=FileAccess.get_file_as_string("res://balkans_surface.gd");var start=original.find("func weight(geo:Vector2):");var end=original.find("static func decorate_water(")
	var script=GDScript.new();script.source_code="extends RefCounted\nvar world\nvar manifest\nvar heights\n"+original.substr(start,end-start);assert(script.reload()==OK)
	var oracle=script.new();oracle.manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/balkans/manifest.json"));oracle.heights=FileAccess.get_file_as_bytes("res://data/balkans/source-metres.bin").to_float32_array();oracle.world={"cartographic_rollout":{"settings":JSON.parse_string(FileAccess.get_file_as_string("res://data/cartographic-rollout.json"))},"distance":2.}
	var sampler=preload("res://macedonia_original_sources.gd").new();sampler.configure({});var islands=preload("res://crete_original_sources.gd").new();islands.configure({})
	var maximum=0.;var checks=0;var failures=[];var island_points=0;var balkan_points=0
	for iy in 93:
		for ix in 167:
			var g=Vector2(20.8+ix*.025,40.25+iy*.025);checks+=1
			if absf(oracle.weight(g)-sampler.balkan_weight(g))>.000001:failures.append("Original Balkan scope differs: "+str(g))
			for parent in [0.,3217.]:
				var delta=absf(oracle.elevation(g,parent*.001,true)*1000.-sampler.balkan_height(g.x,g.y,parent));checks+=1;maximum=maxf(maximum,delta)
				if delta>.000001:failures.append("Original Balkan triangle/blend differs: "+str(g))
			var expected=0.
			if islands.scope(g.x,g.y)>.001:expected=islands.height_metres(g.x,g.y);island_points+=1
			else:expected=oracle.elevation(g,sampler.base_height(g.x,g.y)*.001,true)*1000.;balkan_points+=1
			var delta=absf(expected-sampler.height_metres(g.x,g.y));checks+=1;maximum=maxf(maximum,delta)
			if delta>.000001:failures.append("Original island/Balkan precedence differs: "+str(g))
	checks+=1
	if island_points==0 or balkan_points==0:failures.append("Both original source domains must be exercised")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"maximumHeightErrorMetres":maximum,"islandSourcePoints":island_points,"balkanSourcePoints":balkan_points,"originalBalkanCodeSha256":FileAccess.get_sha256("res://balkans_surface.gd"),"scope":"Executes unchanged original Balkan weight/elevation methods with supplied parent heights, checks near triangles/scope blending and accepted Mediterranean-island adapter precedence. Parent substrate is existing source regrid; not a full original renderer/contact certificate."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("MACEDONIA_SOURCE_VALIDATION ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
