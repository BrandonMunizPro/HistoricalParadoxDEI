extends "res://tools/native-western-maghreb-source-check.gd"
const COVERAGE_OUT="res://evidence/terrain3d/western-coverage-v1/original-scopes-v1.json"
var scope_samplers=[]
const TARGETS=["africa_maghreb_east","africa_maghreb_west","africa_sahara_west","hispania"]
func selected_source(lon,lat):
	for sampler in scope_samplers:
		if sampler.weight(Vector2(lon,lat))>.001:return sampler
	return null
func run():
	assert(not FileAccess.file_exists(COVERAGE_OUT),"Retain completed scope evidence")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(COVERAGE_OUT.get_base_dir()))
	var owner=OriginalOwner.new();var africa=JSON.parse_string(FileAccess.get_file_as_string("res://data/africa-regions.json"))
	for region in africa.order:scope_samplers.append(setup_original(region,owner))
	scope_samplers.append(setup_iberian(owner))
	var records=[];var rivers=[];var lakes=[];var counts={};var frame=preload("res://terrain_coordinate_frame.gd").new()
	for record in JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-presentation.json")).records:
		var source=selected_source(record.lon,record.lat)
		if source==null or not source.region in TARGETS:continue
		if source.land_image==null:source.land_image=Image.load_from_file("res://data/"+source.region+"/land.png")
		var dry=source.land_at(Vector2(record.lon,record.lat));records.append({"record":record,"source":source.region,"originalLand":dry,"originalPopulationEligible":dry or record.approved});counts[source.region]=counts.get(source.region,0)+1
	var all_rivers=JSON.parse_string(FileAccess.get_file_as_string("res://data/hydrology.json")).rivers
	for index in all_rivers.size():
		var feature=all_rivers[index];var lines=feature.geometry.coordinates if feature.geometry.type=="MultiLineString" else [feature.geometry.coordinates];var selected={}
		for line in lines:
			for point in line:
				var source=selected_source(point[0],point[1])
				if source!=null and source.region in TARGETS:selected[source.region]=true
		if not selected.is_empty():rivers.append({"sourceIndex":index,"feature":feature,"originalScopes":selected.keys()})
	var history=JSON.parse_string(FileAccess.get_file_as_string("res://data/hispania/historical-water.json"));var suppressed=history.suppressedReservoirs.map(func(r):return r.id);var mask=Image.load_from_file("res://data/hispania/reservoir-mask.png");var bounds=history.bounds
	for lake in JSON.parse_string(FileAccess.get_file_as_string("res://data/lakes.json")):
		var selected={};var probes=0;var hidden=0
		for vertex in lake.vertices:
			var geo=frame.unproject_precise(vertex[0],vertex[2]);var source=selected_source(geo.lon,geo.lat)
			if source!=null and source.region in TARGETS:selected[source.region]=true
		if selected.is_empty():continue
		# Match the existing filter_nearest shader texel-centre convention.
		for i in range(0,lake.indices.size(),3):
			var a=lake.vertices[lake.indices[i]];var b=lake.vertices[lake.indices[i+1]];var c=lake.vertices[lake.indices[i+2]]
			for p in [a,b,c,[(a[0]+b[0]+c[0])/3.,0.,(a[2]+b[2]+c[2])/3.]]:
				var geo=frame.unproject_precise(p[0],p[2]);var u=(geo.lon-bounds.west)/(bounds.east-bounds.west);var v=(bounds.north-geo.lat)/(bounds.north-bounds.south);probes+=1
				if u>=0. and u<=1. and v>=0. and v<=1. and mask.get_pixel(clampi(roundi(u*(mask.get_width()-1)),0,mask.get_width()-1),clampi(roundi(v*(mask.get_height()-1)),0,mask.get_height()-1)).r>.5:hidden+=1
		lakes.append({"record":lake,"originalScopes":selected.keys(),"listedOriginalSuppressedReservoir":lake.id in suppressed,"originalSuppressionMaskProbes":probes,"originalSuppressionMaskHidden":hidden,"visibilityCertified":false})
	var inputs={}
	for p in ["res://data/settlement-presentation.json","res://data/hydrology.json","res://data/lakes.json","res://data/africa-regions.json","res://data/hispania-region.json","res://data/hispania/historical-water.json","res://data/hispania/reservoir-mask.png","res://terrain_inland_water_shader.gd","res://eastern_surface.gd","res://northern_italy_world.gd","res://africa_regions.gd","res://hispania_regions.gd","res://terrain_coordinate_frame.gd","res://tools/native-western-africa-coverage-sources.gd"]:inputs[p]=FileAccess.get_sha256(p)
	for sampler in scope_samplers:
		inputs["res://data/"+sampler.region+"/manifest.json"]=FileAccess.get_sha256("res://data/"+sampler.region+"/manifest.json")
		if sampler.land_image!=null:inputs["res://data/"+sampler.region+"/land.png"]=FileAccess.get_sha256("res://data/"+sampler.region+"/land.png")
	var result={"schemaVersion":1,"status":"original_scope_and_identity_census_only","targetScopes":TARGETS,"sourceOrder":africa.order+["hispania"],"records":records,"recordCounts":counts,"sourceRivers":rivers,"sourceLakes":lakes,"inputs":inputs,"regionCutovers":[],"scope":"Original ordered African scopes followed by Hispania. Complete original records/water retained, including existing reservoir suppression metadata and sampled shader mask. Scope membership and sampled suppression do not establish rendered visibility, native placement or campaign-live coverage."}
	FileAccess.open(COVERAGE_OUT,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("WESTERN_ORIGINAL_SCOPE_CENSUS records=",records.size()," counts=",JSON.stringify(counts)," rivers=",rivers.size()," lakes=",lakes.size())
	for sampler in scope_samplers:sampler.world=null
	quit()
