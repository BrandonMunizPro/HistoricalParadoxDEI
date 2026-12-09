extends "res://native_south_details.gd"
func detail_manifest_path():return "res://data/terrain3d/native-regions/anatolia-central-presentation-v1/manifest.json"
func build_catana():pass
func prepare(view):
	super.prepare(view)
	if prepared:view.original_lakes.open(self)
func _process(delta):
	super._process(delta)
	if prepared and is_instance_valid(native_view().detail_status):native_view().detail_status.text="Original central Anatolian landscape" if visible_detail_ready() else "Loading original landscape..."
