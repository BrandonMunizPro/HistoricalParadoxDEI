extends RefCounted
const PATH="res://data/terrain3d/continuous-base/detail-catalog-v1.json"
static func areas():
	if not FileAccess.file_exists(PATH):return []
	var data=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	for path in data.sources:
		if FileAccess.get_sha256(path)!=data.sources[path]:push_warning("Prepared detail catalog input changed: "+path);return []
	var result=[]
	for record in data.records:
		# Existing three routing policies stay stable during the broader rollout.
		if record.id=="south":continue
		var entry=record.duplicate(true);var b=record.bounds;entry.bounds=Rect2(b[0],b[1],b[2],b[3]);result.append(entry)
	return result
