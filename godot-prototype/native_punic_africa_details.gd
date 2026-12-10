extends "res://native_egypt_details_v3.gd"
func detail_manifest_path():return "res://data/terrain3d/native-regions/punic-africa-presentation-v1/manifest.json"
func prepare(view):
	eastern_surfaces=[preload("res://native_africa_habitat.gd").new("africa_maghreb_east"),preload("res://native_punic_africa_frontier_habitat.gd").new()];super.prepare(view)
	if prepared:view.original_lakes.open(self)
func _process(delta):
	super._process(delta)
	if prepared and is_instance_valid(native_view().detail_status):native_view().detail_status.text="Original Punic Africa landscape" if visible_detail_ready() else "Loading original landscape..."
func make_regional_rivers(signature):
	# Keep the source ledger unchanged. Render only contiguous source segments
	# whose endpoints and 75 m bank offsets have native terrain coverage.
	var originals=hydrology.rivers;var visible_sources=[];var coverage=Rect2(-204800,-204800,409600,409600).grow(-500.)
	for feature in originals:
		var lines=feature.geometry.coordinates if feature.geometry.type=="MultiLineString" else [feature.geometry.coordinates];var runs=[]
		for line in lines:
			var run=[]
			for point in line:
				var p=native_view().frame.geo_to_local(point[0],point[1])
				if coverage.has_point(Vector2(p.x,p.z)):run.append(point)
				else:
					if run.size()>1:runs.append(run)
					run=[]
			if run.size()>1:runs.append(run)
		if not runs.is_empty():
			var source=feature.duplicate(true);source.geometry={"type":"MultiLineString","coordinates":runs};visible_sources.append(source)
	hydrology.rivers=visible_sources;await super.make_regional_rivers(signature);hydrology.rivers=originals
