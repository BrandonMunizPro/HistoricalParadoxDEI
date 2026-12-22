extends SceneTree
const Controller=preload("res://campaign_continuous_terrain.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func old_route(geo):
	for area in Controller.AREAS+Controller.prepared_areas:
		if area.bounds.has_point(geo):return area.id
	return ""
func run():
	var out="res://evidence/terrain3d/coverage-audit/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var land=Image.load_from_file("res://data/global/land.png")
	var inventory=JSON.parse_string(FileAccess.get_file_as_string("res://../docs/terrain3d/migration-inventory.json"))
	var sections=[];var added=[]
	for section in inventory.physicalSections:
		var b=section.bounds;var counts={"landProbes":0,"basicOnly":0,"detailRouted":0,"newSouth":0};var routes={}
		for iy in range(ceil(b.south*2.),floor(b.north*2.)+1.):
			for ix in range(ceil(b.west*2.),floor(b.east*2.)+1.):
				var geo=Vector2(ix*.5,iy*.5)
				var x=clampi(roundi((geo.x+12.)/87.*(land.get_width()-1)),0,land.get_width()-1);var y=clampi(roundi((62.-geo.y)/50.*(land.get_height()-1)),0,land.get_height()-1)
				if land.get_pixel(x,y).r<=.5:continue
				counts.landProbes+=1
				var route=Controller.select_area(geo)
				if route.is_empty():counts.basicOnly+=1
				else:
					counts.detailRouted+=1;routes[route.id]=routes.get(route.id,0)+1
					if old_route(geo)=="" and route.id=="south":counts.newSouth+=1;added.append([geo.x,geo.y])
		sections.append({"section":section.section,"bounds":b,"counts":counts,"routes":routes})
	var identities=[];var records=JSON.parse_string(FileAccess.get_file_as_string("res://data/settlement-presentation.json")).records
	for record in records:
		var route=Controller.select_area(Vector2(record.lon,record.lat))
		if route.is_empty():identities.append({"id":record.id,"name":record.name,"lon":record.lon,"lat":record.lat,"approved":record.approved})
	var changed=0
	for iy in range(24,125):
		for ix in range(-24,151):
			var geo=Vector2(ix*.5,iy*.5);var old=old_route(geo);var selected=Controller.select_area(geo)
			if old!="" and not (old=="sicily" and Controller.AREAS[1].bounds.has_point(geo)):
				check(not selected.is_empty() and selected.id==old,"Existing fresh route preserved: "+str(geo))
			if old=="" and not selected.is_empty():changed+=1;check(selected.id=="south","Only southern existing parent fills unrouted points")
	# The half-degree census misses small islands. Probe the newly available
	# southern envelope at .02 degrees with the original Italy land mask.
	var italy=Image.load_from_file("res://data/regional/land.png")
	var island_land=[]
	for iy in range(1900,2000):
		for ix in range(680,765):
			var geo=Vector2(ix*.02,iy*.02)
			if old_route(geo)!="":continue
			var route=Controller.select_area(geo)
			if route.is_empty():continue
			var x=clampi(roundi((geo.x-6.)*512.),0,italy.get_width()-1);var y=clampi(roundi((49.-geo.y)*512.),0,italy.get_height()-1)
			if italy.get_pixel(x,y).r>.5:island_land.append([geo.x,geo.y])
	check(not island_land.is_empty(),"Original island land exists in the supplementary native window")
	for geo in [Vector2(14.95,38.47),Vector2(15.21,38.79)]:
		var route=Controller.select_area(geo)
		check(old_route(geo)=="" and not route.is_empty() and route.id=="south","Aeolian islands now select their prepared native parent "+str(geo))
	check(Controller.select_area(Vector2(-3.,40.)).is_empty(),"Unprepared Iberia remains basic terrain")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"sections":sections,"basicOnlyIdentities":identities,"addedSouthernLandProbes":added,"islandLandProbes":island_land,"changedGridProbes":changed,"scope":"Half-degree global-land-mask probes of fresh routing; supplementary .02 degree original Italy-mask island probes. Section bounds overlap; counts must not be summed. Detail envelopes are not full fine coverage, seam/contact certification or runtime GPU proof. Whole-map basic terrain already exists."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true))
	print("COVERAGE_AUDIT ",JSON.stringify({"passed":result.passed,"checks":checks,"failures":failures,"changedGridProbes":changed,"basicOnlyIdentities":identities.size(),"output":out}));quit(0 if failures.is_empty() else 1)
