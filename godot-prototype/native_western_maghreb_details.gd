extends "res://native_egypt_details_v3.gd"
func detail_manifest_path():return "res://data/terrain3d/native-regions/western-maghreb-presentation-v1/manifest.json"
func prepare(view):
	eastern_surfaces=preload("res://native_western_africa_habitat.gd").new().surfaces;super.prepare(view)
func _process(delta):
	super._process(delta)
	if prepared and is_instance_valid(native_view().detail_status):native_view().detail_status.text="Original western Maghreb landscape" if visible_detail_ready() else "Loading original landscape..."
