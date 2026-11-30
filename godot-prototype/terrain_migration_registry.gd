extends RefCounted
## Prepared campaign adapter calls this gate; previews do not publish here.
const Validator=preload("res://terrain_migration_validator.gd")
var authority
var validator
var staged={}
var active={}
var history={}
var high_water={}
var last_error=""
var last_report={}
var publishing=false
func _init(surface_authority,repository_root=""):
	authority=surface_authority;validator=Validator.new(repository_root)
func reject(message):last_error=message;return false
func unchanged(files):
	for path in files:
		var full=validator.safe_path(path)
		if full=="" or not FileAccess.file_exists(full) or FileAccess.get_sha256(full)!=files[path]:return false
	return true
func provider_matches(provider_id,manifest):
	if not authority.providers.has(provider_id):return false
	var provider=authority.providers[provider_id]
	if not provider.has_method("migration_binding") or not provider.is_ready() or not provider.can_use_frame(authority.frame):return false
	var binding=provider.migration_binding()
	if not binding is Dictionary or binding.get("backend")!="terrain3d" or binding.get("terrainRevision")!=manifest.terrainAuthority.publishedTerrainRevision or binding.get("originRevision")!=manifest.renderingFrame.originRevision:return false
	for asset in manifest.terrainAssets:
		if asset.role=="planned_campaign_surface" and asset.status=="validated" and asset.coversFullExtent and binding.get("surfaceSha256")==asset.sha256:return true
	return false
func frame_matches(manifest):
	var frame=authority.frame
	return abs(frame.origin_lon-manifest.renderingFrame.originLonLat[0])<=1e-10 and abs(frame.origin_lat-manifest.renderingFrame.originLonLat[1])<=1e-10 and frame.origin_revision==manifest.renderingFrame.originRevision
func stage(manifest_path,provider_id):
	if publishing:return reject("Migration publication in progress")
	last_report=validator.validate_path(manifest_path)
	if not last_report.eligible:return reject("Manifest has unresolved validation/eligibility gates")
	var manifest=last_report.manifest
	if manifest.revision<=high_water.get(manifest.regionId,0):return reject("Manifest revision must exceed the published high-water mark")
	if not provider_matches(provider_id,manifest):return reject("Prepared provider does not match the approved terrain bundle/frame/revision")
	if not frame_matches(manifest):return reject("Manifest and current render frame differ")
	staged[manifest.regionId]={"path":manifest_path,"provider":provider_id,"report":last_report.duplicate(true)}
	last_error="";return true
func publish(id,commit_renderer:Callable,consumers_ready=false):
	if publishing:return reject("Migration publication in progress")
	if not staged.has(id):return reject("No staged migration")
	var candidate=staged[id];var before=candidate.report
	if not unchanged(before.files):return reject("Staged migration inputs changed; validate and stage again")
	last_report=validator.validate_path(candidate.path)
	if not last_report.eligible or last_report.files!=before.files:return reject("Migration proof no longer matches the staged candidate")
	var manifest=last_report.manifest
	if not frame_matches(manifest):return reject("Render frame changed after migration staging")
	if not provider_matches(candidate.provider,manifest):return reject("Prepared terrain provider changed after staging")
	if not authority.stage_region(id,manifest.geographicExtent.bounds,candidate.provider,int(manifest.terrainAuthority.publishedTerrainRevision),before.files[candidate.path]):return reject(authority.last_error)
	if not commit_renderer.is_valid():return reject("No prepared renderer commit")
	publishing=true
	var committed=authority.publish_region(id,func():
		if commit_renderer.call()!=true:return false
		if not history.has(id):history[id]=[]
		history[id].append(active.get(id,{}).duplicate(true))
		active[id]=candidate.duplicate(true);high_water[id]=int(manifest.revision)
		return true,consumers_ready)
	publishing=false
	if not committed:
		authority.staged.erase(id)
		return reject(authority.last_error)
	staged.erase(id)
	last_error="";return true
func rollback(id,restore_renderer_and_state:Callable):
	if publishing:return reject("Migration publication in progress")
	if not active.has(id) or history.get(id,[]).is_empty():return reject("No retained migration state")
	var previous=history[id][-1]
	# Retained inputs/snapshots must remain available for restoration.
	if not unchanged(active[id].report.files) or (not previous.is_empty() and not unchanged(previous.report.files)):return reject("Retained migration inputs changed or disappeared")
	if not restore_renderer_and_state.is_valid():return reject("No prepared renderer/state restoration")
	publishing=true
	var restored=authority.rollback_region(id,func():
		if restore_renderer_and_state.call()!=true:return false
		history[id].pop_back()
		if previous.is_empty():active.erase(id)
		else:active[id]=previous
		return true)
	publishing=false
	if not restored:return reject(authority.last_error)
	last_error="";return true
func snapshot():
	var regions={}
	for id in active:
		var record=active[id];var manifest=record.report.manifest
		regions[id]={"manifestPath":record.path,"manifestHash":record.report.files[record.path],"manifestRevision":manifest.revision,"provider":record.provider,"terrainRevision":manifest.terrainAuthority.publishedTerrainRevision}
	return {"schemaVersion":1,"regions":regions,"highWater":high_water.duplicate(true),"surface":authority.snapshot()}
