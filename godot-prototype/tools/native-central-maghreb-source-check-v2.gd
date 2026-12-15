extends "res://tools/native-numidia-source-check.gd"
const OUT="res://evidence/terrain3d/native-central-maghreb/source-validation-v2.json"
func setup_iberian(owner):
	var sampler=original_sampler("res://eastern_surface.gd",["weight","land_at","sample_height","elevation","physical_rules","climate_override"],"var world\nvar manifest\nvar heights\nvar far_heights\nvar land_image\nvar settings\nvar resident={}\nvar region\nvar oases_image")
	sampler.world=owner;sampler.region="hispania";sampler.manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/hispania/manifest.json"));sampler.settings={"regions":{"hispania":{"kind":"hispania"}}};sampler.oases_image=Image.load_from_file("res://data/hispania/oases.png");return sampler
func run():
	assert(not FileAccess.file_exists(OUT),"Retain completed original-source evidence")
	var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/central-maghreb-parent-v1/manifest.json"));var frame=preload("res://terrain_coordinate_frame.gd").new(1.7,35.4);var t=native_terrain(m.nativeDirectory);var owner=OriginalOwner.new();var samplers=[]
	for region in m.auditedAfricaRegions:samplers.append(setup_original(region,owner))
	samplers.append(setup_iberian(owner))
	var global_mask=original_sampler("res://world.gd",["contains","is_land"],"var regional_manifest\nvar regional_land\nvar global_land");global_mask.regional_manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/regional/manifest.json"));global_mask.global_land=Image.load_from_file("res://data/global/land.png")
	var habitat=preload("res://native_western_africa_habitat.gd").new();var ecology=Image.load_from_file("res://data/global/ecology.png");var counts={};var land_counts={};var maximum={};var failures=[];var mask_errors=[];var samples=0;var threshold_skips=0;var unscoped_water=0;var habitat_samples=0;var climate_error=0.;var blend_error=0.;var scope_error=0.
	for sampler in samplers:counts[sampler.region]=0;land_counts[sampler.region]=0;maximum[sampler.region]=0.
	for path in m.sources:
		if FileAccess.get_sha256(path)!=m.sources[path]:failures.append("Bound original source changed: "+path)
	for name in m.nativeHashes:
		if FileAccess.get_sha256(m.nativeDirectory+"/"+name)!=m.nativeHashes[name]:failures.append("Cold native data changed: "+name)
	for z in range(-204800,204800,3700):
		for x in range(-204800,204800,3100):
			var p=Vector3(x,0,z);var g=frame.local_to_geo(p);var geo=Vector2(g.lon,g.lat);var selected=null;var threshold=false
			for i in samplers.size():
				var w=samplers[i].weight(geo);scope_error=maxf(scope_error,absf(w-habitat.surfaces[i].weight(geo)))
				if absf(w-.001)<.00001:threshold=true
				if selected==null and w>.001:selected=samplers[i]
			if threshold:threshold_skips+=1;continue
			var dry=false;var expected=-80.
			if selected!=null:
				load_original(selected);dry=selected.land_at({"x":g.lon,"y":g.lat});expected=maxf(1.,selected.elevation(geo,0.,true)*1000.) if dry else -80.;counts[selected.region]+=1
			else:
				if global_mask.is_land(g.lon,g.lat):failures.append("Unscoped original land is not certified by a source")
				unscoped_water+=1
			var actual=t.data.get_surface_height(p);samples+=1
			if dry!=(actual>=0.) and mask_errors.size()<20:mask_errors.append({"geo":g,"actual":actual,"originalLand":dry})
			if dry:
				land_counts[selected.region]+=1;maximum[selected.region]=maxf(maximum[selected.region],absf(expected-actual))
				var climate=preload("res://environment_rules.gd").sample_image(ecology,Vector2((geo.x+12.)/87.,(62.-geo.y)/50.))
				for sampler in samplers:climate=sampler.climate_override(climate,geo)
				var wet=habitat.wet(g);climate_error=maxf(climate_error,absf(wet-clampf((climate.g-.08)/.70,0.,1.)));blend_error=maxf(blend_error,absf(t.data.get_control_blend(p)-wet));habitat_samples+=1
				if t.data.get_control_auto(p) or t.data.get_control_overlay_id(p)!=2:failures.append("Native explicit original habitat controls differ")
	if samples<14000 or not mask_errors.is_empty() or land_counts.africa_maghreb_east<3000 or counts.hispania<100 or land_counts.africa_maghreb_west!=0 or land_counts.hispania!=0:failures.append("Original scoped terrain/mask census differs")
	for source in maximum:
		if maximum[source]>.75:failures.append("Original source relief differs: "+source)
	if habitat_samples<3000 or climate_error>.000001 or scope_error>.000001 or blend_error>1./255.+.0001:failures.append("Original ordered African/Iberian habitat differs")
	var census=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/terrain3d/native-central-maghreb/western-coverage-census-v1.json"));var central=census.candidates[0]
	if central.id!="central_maghreb" or not central.records.is_empty() or not central.sourceRivers.is_empty() or not central.lakes.is_empty():failures.append("Original empty central work-window census changed")
	var result={"passed":failures.is_empty(),"failures":failures,"maskSamples":samples,"maskMismatches":mask_errors,"selectionSamplesBySource":counts,"landReliefSamplesBySource":land_counts,"maximumOriginalFunctionDifferenceMetres":maximum,"originalGlobalMaskWaterOnlySamples":unscoped_water,"nearScopeThresholdSkipped":threshold_skips,"habitat":{"samples":habitat_samples,"maximumBlendDifference":blend_error,"maximumOriginalClimateDifference":climate_error,"maximumOriginalScopeDifference":scope_error},"originalSettlements":0,"originalRivers":0,"originalLakes":0,"regionCutover":false,"scope":"Unchanged original eastern_surface function bodies in original African order then Hispania; independent original global water mask outside active scopes. Exact source masks, triangular near/far relief, degree-edge placement and ordered oasis/Iberian climate. No uncertified source-land fallback or invented towns/water. Cold parent audit only, not a detailed viewer or campaign publication."}
	FileAccess.open(OUT,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("CENTRAL_MAGHREB_SOURCE_CHECK ",JSON.stringify(result));t.free()
	for sampler in samplers:sampler.world=null
	quit(0 if failures.is_empty() else 1)
