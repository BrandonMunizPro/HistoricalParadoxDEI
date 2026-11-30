extends RefCounted
## Reproduce the existing regional ocean decorators; never certify caller code.
static func variants():
	var base=FileAccess.get_file_as_string("res://ocean/ocean_surface.gdshader")
	var result=[base]
	var rollout=preload("res://cartography_rollout.gd").new()
	for balkans in [false,true]:
		for anatolia in [false,true]:
			var code=base
			if balkans:code=preload("res://balkans_surface.gd").decorate_water(code,rollout)
			if anatolia:code=preload("res://anatolia_surface.gd").decorate_water(code)
			result.append(code)
			# Existing eastern helpers call anatolia_scope; this ordering is required
			# by the regular campaign and cannot form a standalone eastern shader.
			if anatolia:result.append(preload("res://eastern_surface.gd").decorate_water(code))
	return result
static func resolve(code,policy):
	if not policy is Dictionary or not policy.get("dependencies") is Dictionary or policy.dependencies.is_empty():return {}
	for path in policy.dependencies:
		if FileAccess.get_sha256(path)!=policy.dependencies[path]:return {}
	var normalized=code.replace("\r\n","\n")
	for expected in variants():
		if normalized==expected.replace("\r\n","\n"):
			return {"path":"reviewed-regional-ocean/"+normalized.sha256_text(),"mode":"ocean_world","code":expected,"dependencies":policy.dependencies}
	return {}
