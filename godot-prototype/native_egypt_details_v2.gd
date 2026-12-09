extends "res://native_south_details.gd"
func detail_manifest_path():return "res://data/terrain3d/native-regions/egypt-delta-presentation-v2/manifest.json"
var eastern_surfaces=[preload("res://native_egypt_habitat_v2.gd").new()]
func build_catana():pass
func prepare(view):
	super.prepare(view)
	if prepared:
		scenery.cache_signature=(scenery.cache_signature+"native-egypt-alluvium-v1"+FileAccess.get_sha256(detail_manifest_path())).sha256_text().substr(0,20)
		# Original arid river branch expects an inland material. Supply the same
		# native-adapted ripple shader without booting the campaign ocean owner.
		nile_material=inland_water_material.duplicate(true)
func _process(delta):
	super._process(delta)
	if prepared:nile_material.set_shader_parameter("water_time",water_time)
	if prepared and is_instance_valid(native_view().detail_status):native_view().detail_status.text="Original Egypt delta and Nile landscape" if visible_detail_ready() else "Loading original landscape..."
