extends RefCounted
## Reproduce the fixed catalog shader; its matrices encode shoreline attributes.
static func resolve(code,policy):
	if not policy is Dictionary or not policy.get("dependencies") is Dictionary or policy.dependencies.is_empty():return {}
	for path in policy.dependencies:
		if FileAccess.get_sha256(path)!=policy.dependencies[path]:return {}
	var expected=preload("res://coast_baseline.gd").decorate_beach(FileAccess.get_file_as_string("res://coastal_beach.gdshader"))
	var normalized=code.replace("\r\n","\n")
	if normalized!=expected.replace("\r\n","\n"):return {}
	return {"path":"reviewed-fixed-coast/"+normalized.sha256_text(),"mode":"coast_encoded","code":expected,"dependencies":policy.dependencies}
