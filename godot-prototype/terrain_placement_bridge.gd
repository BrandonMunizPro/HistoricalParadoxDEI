extends RefCounted
## Kilometre-space consumer boundary. Native provider selection stays in authority.
static func revision(world):
	return world.terrain_publication_revision() if world!=null and world.has_method("terrain_publication_revision") else 0
static func sample(world,lon,lat,legacy_policy:Callable):
	if world!=null and world.has_method("sample_placement_surface"):return world.sample_placement_surface(lon,lat,legacy_policy)
	# Standalone assets and pre-existing tooling doubles have no campaign authority.
	var result=legacy_policy.call()
	result["status"]="ready";return result
static func height(world,lon,lat,legacy_policy:Callable):
	var result=sample(world,lon,lat,legacy_policy)
	return result.height if result.status=="ready" else NAN
static func land(world,lon,lat,legacy_policy:Callable):
	return world.sample_placement_land(lon,lat,legacy_policy) if world!=null and world.has_method("sample_placement_land") else legacy_policy.call()
