extends SceneTree
const Validator=preload("res://terrain_migration_validator.gd")
func _initialize():
	var path="docs/terrain3d/01-tiber-pilot.manifest.json"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--manifest="):path=argument.trim_prefix("--manifest=")
	var report=Validator.new().validate_path(path)
	report.erase("manifest")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://evidence/terrain3d"))
	FileAccess.open("res://evidence/terrain3d/migration-preflight.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	var summary=report.duplicate();summary.erase("files")
	print("TERRAIN_MIGRATION_PREFLIGHT ",JSON.stringify(summary))
	quit(0 if report.valid else 1)
