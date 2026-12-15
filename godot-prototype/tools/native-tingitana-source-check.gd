extends "res://tools/native-numidia-source-check.gd"
const OUT="res://evidence/terrain3d/native-tingitana/source-validation-v1.json"
func setup_iberian(owner):
	var sampler=original_sampler("res://eastern_surface.gd",["weight","land_at","sample_height","elevation","physical_rules","climate_override"],"var world\nvar manifest\nvar heights\nvar far_heights\nvar land_image\nvar settings\nvar resident={}\nvar region\nvar oases_image")
	sampler.world=owner;sampler.region="hispania";sampler.manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/hispania/manifest.json"));sampler.settings={"regions":{"hispania":{"kind":"hispania"}}};sampler.oases_image=Image.load_from_file("res://data/hispania/oases.png");return sampler
func run():
	assert(not FileAccess.file_exists(OUT),"Retain completed original-source evidence")
	var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/tingitana-parent-v1/manifest.json"));var frame=preload("res://terrain_coordinate_frame.gd").new(-5.8,34.7);var t=native_terrain(m.nativeDirectory);var owner=OriginalOwner.new();var samplers=[]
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
	if samples<14000 or not mask_errors.is_empty() or counts.africa_maghreb_east!=0 or land_counts.africa_maghreb_west<5000 or land_counts.hispania<100:failures.append("Original scoped terrain/mask census differs")
	for source in maximum:
		if maximum[source]>.75:failures.append("Original source relief differs: "+source)
	if habitat_samples<3000 or climate_error>.000001 or scope_error>.000001 or blend_error>1./255.+.0001:failures.append("Original ordered African/Iberian habitat differs")
	var census=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/terrain3d/native-tingitana/western-coverage-census-v1.json"));var candidate=census.candidates[2]
	for path in census.inputs:
		if FileAccess.get_sha256(path)!=census.inputs[path]:failures.append("Bound original census input changed: "+path)
	var records=JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-presentation.json")).records;var actual_records=[];var witnesses=[]
	for record in records:
		var p=frame.geo_to_local(record.lon,record.lat)
		if p.x>=-204800. and p.x<204800. and p.z>=-204800. and p.z<204800.:actual_records.append(record)
	if candidate.id!="tingitana" or actual_records!=candidate.records or actual_records.size()!=5 or not candidate.sourceRivers.is_empty() or not candidate.lakes.is_empty():failures.append("Original Tingitana five-record census changed")
	for record in actual_records:
		var p=frame.geo_to_local(record.lon,record.lat);var geo=Vector2(record.lon,record.lat);var selected=null
		for sampler in samplers:
			if selected==null and sampler.weight(geo)>.001:selected=sampler
		if selected==null:failures.append("Original settlement has no scoped source: "+record.id);continue
		load_original(selected);var dry=selected.land_at({"x":record.lon,"y":record.lat});var expected=maxf(1.,selected.elevation(geo,0.,true)*1000.) if dry else -80.
		var covered=t.data.has_regionp(p);var native_height=t.data.get_surface_height(p)
		if not covered or not is_finite(native_height):failures.append("Incomplete parent settlement coverage: "+record.id)
		var node=Vector3(roundf(p.x/100.)*100.,0.,roundf(p.z/100.)*100.);var ng=frame.local_to_geo(node);var ns=null
		for sampler in samplers:
			if ns==null and sampler.weight(Vector2(ng.lon,ng.lat))>.001:ns=sampler
		var node_error=0.
		if ns!=null:
			load_original(ns);var nd=ns.land_at({"x":ng.lon,"y":ng.lat});var nh=maxf(1.,ns.elevation(Vector2(ng.lon,ng.lat),0.,true)*1000.) if nd else -80.;node_error=absf(nh-t.data.get_surface_height(node))
			if node_error>.75:failures.append("Original nearest-node settlement relief differs: "+record.id)
		else:failures.append("Settlement nearest node has no scoped source: "+record.id)
		witnesses.append({"record":record,"localMetres":[p.x,p.z],"source":selected.region,"originalLand":dry,"originalPlacementHeightMetres":expected,"nativeParentInterpolatedHeightMetres":native_height,"anchorHeightDifferenceMetres":absf(expected-native_height),"nativeParentCovered":covered,"nearestNodeOriginalHeightDifferenceMetres":node_error,"detailPlacementVerified":false})
	var result={"passed":failures.is_empty(),"failures":failures,"maskSamples":samples,"maskMismatches":mask_errors,"selectionSamplesBySource":counts,"landReliefSamplesBySource":land_counts,"maximumOriginalFunctionDifferenceMetres":maximum,"originalGlobalMaskWaterOnlySamples":unscoped_water,"nearScopeThresholdSkipped":threshold_skips,"habitat":{"samples":habitat_samples,"maximumBlendDifference":blend_error,"maximumOriginalClimateDifference":climate_error,"maximumOriginalScopeDifference":scope_error},"originalSettlements":actual_records.size(),"settlementWitnesses":witnesses,"originalRivers":0,"originalLakes":0,"regionCutover":false,"scope":"Unchanged original eastern_surface function bodies in original African order then Hispania; independent original global water mask outside active scopes. Exact source masks, triangular near/far relief, degree-edge placement and ordered oasis/Iberian climate. No uncertified source-land fallback or invented towns/water. Cold parent audit only, not a detailed viewer or campaign publication."}
	FileAccess.open(OUT,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("TINGITANA_SOURCE_CHECK ",JSON.stringify(result));t.free()
	for sampler in samplers:sampler.world=null
	quit(0 if failures.is_empty() else 1)
