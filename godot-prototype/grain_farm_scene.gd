extends Node3D
## Standalone scene preview. The live city adapter uses the same asset manifest.
func _ready():
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://assets/grain-farms/manifest.json"))
	var level=int(get_meta("grain_level",1))
	var environment=preload("res://grain_farm_environment.gd").new();environment.name="FarmFieldsAndYard";add_child(environment)
	environment.setup(null,Vector3.ZERO,0.,data.levels[level-1])
