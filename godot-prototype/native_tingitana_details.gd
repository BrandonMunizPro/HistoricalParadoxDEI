extends "res://native_egypt_details_v3.gd"
func detail_manifest_path():return "res://data/terrain3d/native-regions/tingitana-presentation-v1/manifest.json"
func prepare(view):
	eastern_surfaces=preload("res://native_western_africa_habitat.gd").new().surfaces;super.prepare(view)
	if not details_error.is_empty():prepared=false
func _process(delta):
	super._process(delta)
	if prepared and is_instance_valid(native_view().detail_status):native_view().detail_status.text="Original Tingitana landscape" if visible_detail_ready() else "Loading original landscape..."

func build_towns():
	# Retain all census records; render only original population-eligible layouts.
	var all_records=town_records
	var allowed=detail_manifest.originalPopulationEligibleIds
	town_records=all_records.filter(func(r):return r.id in allowed)
	super.build_towns()
	town_records=all_records
	conform_town_contacts()

func conform_town_contacts():
	for town in town_root.get_children():
		if town.get_child_count()==0:continue
		assert(town.get_child_count()==2)
		var houses=town.get_child(0);var supports=town.get_child(1)
		for i in houses.multimesh.instance_count:
			var pose=houses.multimesh.get_instance_transform(i);var world_pose=houses.global_transform*pose;var low=INF;var high=-INF
			for corner in [Vector3.ZERO,Vector3(-.56,0,-.57),Vector3(.56,0,-.57),Vector3(-.56,0,.57),Vector3(.56,0,.57)]:
				var p=world_pose*corner;var geo=native_view().frame.local_to_geo(p);var sample=terrain_surface_authority.sample_surface(geo.lon,geo.lat)
				if sample.status!="ready" or sample.land_or_water!="land":details_error="Original town footprint lacks native land: "+str(town.name);return
				low=minf(low,sample.elevation_metres);high=maxf(high,sample.elevation_metres)
			pose.origin.y=high*.001;houses.multimesh.set_instance_transform(i,pose)
			var depth=maxf(1.5,high-low+.8);var support=supports.multimesh.get_instance_transform(i);support.origin.y=(high-depth*.5)*.001;support.basis.y=Vector3.UP*depth*.001;supports.multimesh.set_instance_transform(i,support)
