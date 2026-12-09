extends "res://native_egypt_habitat.gd"
## Original scenery uses the physical source bounds to select cell neighbours.
var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/egypt/manifest.json"))
