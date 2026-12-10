extends "res://tools/native-aegean-source-check.gd"
func setup_original(region,owner):
	var sampler=original_sampler("res://eastern_surface.gd",["weight","land_at","sample_height","elevation","physical_rules","climate_override"],"var world\nvar manifest\nvar heights\nvar far_heights\nvar land_image\nvar settings\nvar resident={}\nvar region\nvar oases_image")
	sampler.world=owner;sampler.region=region;sampler.manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/"+region+"/manifest.json"));sampler.settings={"regions":{region:{"westFeatherDegrees":1.3} if region=="egypt" else ({} if region=="levant" else {"kind":"africa"} if region.begins_with("africa_") else {"kind":"frontier"})}};sampler.settings["extensions"]=preload("res://africa_regions.gd").settings().order
	if region.begins_with("africa_") or region=="mediterranean_islands":sampler.oases_image=Image.load_from_file("res://data/"+region+"/oases.png")
	return sampler
func load_original(sampler):
	if sampler.heights!=null:return
	sampler.heights=FileAccess.get_file_as_bytes("res://data/"+sampler.region+"/source-metres.bin").to_float32_array();sampler.far_heights=FileAccess.get_file_as_bytes("res://data/"+sampler.region+"/far-heights.bin").to_float32_array();sampler.land_image=Image.load_from_file("res://data/"+sampler.region+"/land.png")
func run():
	var out="res://evidence/terrain3d/native-punic-africa/source-validation-v2.json";assert(not FileAccess.file_exists(out));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	var frame=preload("res://terrain_coordinate_frame.gd").new(10.,36.);var owner=OriginalOwner.new();var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/punic-africa-parent-v2/manifest.json"));var t=native_terrain(m.nativeDirectory);var old=native_terrain("res://data/terrain3d/native-regions/punic_africa-v1/regions")
	var lakes=preload("res://native_region_topology_lakes.gd").new(m.lakeData);var samplers=[setup_original("levant",owner)];owner.eastern_surfaces=[samplers[0]];samplers.append(setup_original("egypt",owner))
	for region in m.auditedAfricaRegions:samplers.append(setup_original(region,owner))
	for region in m.auditedFrontierRegions:samplers.append(setup_original(region,owner))
	var anatolia=original_sampler("res://anatolia_surface.gd",["land_at","placement_height","sample_height"],"var world\nvar manifest\nvar heights\nvar far_heights\nvar land_image");anatolia.world=owner;anatolia.manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/anatolia/manifest.json"));anatolia.heights=FileAccess.get_file_as_bytes("res://data/anatolia/source-metres.bin").to_float32_array();anatolia.far_heights=FileAccess.get_file_as_bytes("res://data/anatolia/far-heights.bin").to_float32_array();anatolia.land_image=Image.load_from_file("res://data/anatolia/land.png")
	# Preserve the original mask function body, allowing scalar geographic
	# coordinates instead of forcing them through Vector2 before rounding texels.
	var mask_script=GDScript.new();mask_script.source_code="extends RefCounted\nvar land_image\n"+function_source("res://anatolia_surface.gd","land_at").replace("geo:Vector2","geo");assert(mask_script.reload()==OK);var scalar_mask=mask_script.new();scalar_mask.land_image=anatolia.land_image
	var counts={"anatolia":0,"original_parent":0};var land_counts={"anatolia":0,"original_parent":0};var maximum={"anatolia":0.,"original_parent":0.};var mask_errors=[];var precision_differences=[];var failures=[];var samples=0;var lake_skips=0;var ambiguous=0
	for sampler in samplers:counts[sampler.region]=0;land_counts[sampler.region]=0;maximum[sampler.region]=0.
	for z in range(-204800,204800,3700):
		for x in range(-204800,204800,3100):
			var point=Vector2(x,z);var near_lake=false
			for lake in lakes.records:
				var b=lake.boundsMetres
				if Rect2(b[0]-300.,b[1]-300.,b[2]-b[0]+600.,b[3]-b[1]+600.).has_point(point):near_lake=true;break
			if near_lake:lake_skips+=1;continue
			var p=Vector3(x,0,z);var g=frame.local_to_geo(p);var geo=Vector2(g.lon,g.lat);var selected=null;var threshold=false
			for sampler in samplers:
				var w=sampler.weight(geo)
				if absf(w-.001)<.00001:threshold=true
				if selected==null and w>.001:selected=sampler
			var aw=owner.cartographic_rollout.anatolia_weight(geo)
			if threshold or absf(aw-.001)<.00001:ambiguous+=1;continue
			var source="original_parent";var expected=old.data.get_surface_height(p) if old.data.has_regionp(p) else -80.;var dry=expected>=0.
			if selected!=null:source=selected.region;load_original(selected);dry=selected.land_at({"x":g.lon,"y":g.lat});expected=maxf(1.,selected.elevation(geo,0.,true)*1000.) if dry else -80.
			elif aw>.001:
				source="anatolia";dry=scalar_mask.land_at({"x":g.lon,"y":g.lat});expected=maxf(1.,anatolia.placement_height(geo)*1000.) if dry else -80.
				if dry!=anatolia.land_at(geo):precision_differences.append({"geo":g,"scalarLand":dry,"originalVectorLand":anatolia.land_at(geo),"vectorGeographicDisplacementMetres":frame.geo_to_local(geo.x,geo.y).distance_to(p)})
			counts[source]+=1;samples+=1;var actual=t.data.get_surface_height(p)
			if dry!=(actual>=0.) and mask_errors.size()<20:mask_errors.append({"geo":g,"source":source,"actual":actual})
			if dry:land_counts[source]+=1;maximum[source]=maxf(maximum[source],absf(expected-actual))
	# Original Egypt scope supplies this whole active window.
	if land_counts.egypt!=0 or land_counts.africa_maghreb_east<3000 or land_counts.mediterranean_islands<5 or counts.levant!=0 or not mask_errors.is_empty():failures.append("Original source census/land coverage differs")
	for key in maximum:
		if maximum[key]>.75:failures.append("Original source relief differs: "+key)
	var alluvium=Image.load_from_file("res://data/egypt/alluvium.png");var habitat=preload("res://native_punic_africa_habitat.gd").new();var ecology=Image.load_from_file("res://data/global/ecology.png");var independent_climate_error=0.;var scope_error=0.;var control_error=0.;var habitat_samples=0
	for z in range(-204800,204800,4100):
		for x in range(-204800,204800,3900):
			var p=Vector3(x,0,z);var g=frame.local_to_geo(p);var geo=Vector2(g.lon,g.lat);for sampler in samplers:
				if sampler.region=="africa_maghreb_east":scope_error=maxf(scope_error,absf(habitat.africa.weight(geo)-sampler.weight(geo)))
			var scoped=false
			for sampler in samplers:
				if sampler.weight(geo)>.001:scoped=true
			if not scoped:continue
			var near_lake=false
			for lake in lakes.records:
				var b=lake.boundsMetres
				if Rect2(b[0]-300.,b[1]-300.,b[2]-b[0]+600.,b[3]-b[1]+600.).has_point(Vector2(p.x,p.z)):near_lake=true;break
			if near_lake:continue
			if t.data.get_surface_height(p)<0.:continue
			var climate=preload("res://environment_rules.gd").sample_image(ecology,Vector2((geo.x+12.)/87.,(62.-geo.y)/50.))
			for sampler in samplers:
				if sampler.oases_image!=null:climate=sampler.climate_override(climate,geo)
			var wet=habitat.wet(g);independent_climate_error=maxf(independent_climate_error,absf(wet-clampf((climate.g-.08)/.70,0.,1.)));control_error=maxf(control_error,absf(t.data.get_control_blend(p)-wet));habitat_samples+=1
			if t.data.get_control_auto(p) or t.data.get_control_overlay_id(p)!=2:failures.append("Original alluvium native controls differ")
	if independent_climate_error>.000001 or scope_error>.000001 or control_error>1./255.+.0001 or habitat_samples<5000:failures.append("Original Egypt habitat/control authority differs")
	var originals=JSON.parse_string(FileAccess.get_file_as_string("res://data/lakes.json"));var levels=JSON.parse_string(FileAccess.get_file_as_string("res://data/regional/lake-levels.json"));var triangles=0;var holes=0
	for lake in lakes.records:
		var found=false
		for original in originals:
			if original.id!=lake.id:continue
			found=true
			if original.indices!=lake.render.indices or original.vertices.size()!=lake.render.vertices.size() or absf(lake.waterLevelMetres-1000.*levels.get(original.id,original.vertices[0][1]))>.0001:failures.append("Original water topology/level changed")
			for i in original.vertices.size():
				if original.vertices[i][0]!=lake.render.vertices[i][0] or original.vertices[i][2]!=lake.render.vertices[i][2]:failures.append("Original water XZ anchor changed")
			triangles+=int(original.indices.size()/3)
		if not found:failures.append("Missing original water identity")
		holes+=int(lake.topology.holeRings)
		for ring in lake.ringsMetres:
			for v in ring:
				if not t.data.has_regionp(Vector3(v[0],0,v[1])):failures.append("Incomplete original water native coverage")
	if triangles!=19 or holes!=0 or lakes.records.size()!=1:failures.append("Original inland-water census changed")
	var result={"passed":failures.is_empty(),"failures":failures,"maskSamples":samples,"maskMismatches":mask_errors,"originalVectorMaskPrecisionDifferences":precision_differences,"selectionSamplesBySource":counts,"landReliefSamplesBySource":land_counts,"maximumOriginalFunctionDifferenceMetres":maximum,"authoredLakeAreaSamplesSkipped":lake_skips,"nearScopeThresholdSkipped":ambiguous,"alluviumControls":{"samples":habitat_samples,"maximumBlendDifference":control_error,"maximumOriginalClimateDifference":independent_climate_error,"maximumOriginalScopeDifference":scope_error},"originalLakeRecords":lakes.records.size(),"originalWaterTriangles":triangles,"originalHoleRings":holes,"scope":"Original sampler function bodies/source precedence, including inactive scopes. Mask function uses scalar geographic coordinates without Vector2 conversion; disagreements with original Vector2 rounding are reported separately. Original height functions retain Vector2 precision. Exact original water vertices/indices/levels and coverage; authored bank bounds separate."}
	FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("PUNIC_AFRICA_SOURCE_CHECK ",JSON.stringify(result));t.free();old.free();owner.eastern_surfaces=[]
	for sampler in samplers:sampler.world=null
	anatolia.world=null;quit(0 if failures.is_empty() else 1)
