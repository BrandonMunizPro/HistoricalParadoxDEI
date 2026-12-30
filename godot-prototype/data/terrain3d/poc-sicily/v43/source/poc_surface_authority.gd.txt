extends "res://terrain_surface_authority.gd"
## Explicit local-development candidate, distinct from registry publication.
## Public region manifests/approval gates and published region records stay intact.
var candidate={}
var additional_candidates={}
var diagnostic_failures=0
func sample_surface(lon:float,lat:float,include_normal=false,expected_revision=-1)->Dictionary:
	var result=super.sample_surface(lon,lat,include_normal,expected_revision)
	if result.status!="ready" and diagnostic_failures<5:
		diagnostic_failures+=1;print("POC_QUERY_FAILURE ",lon,",",lat," ",JSON.stringify(result)," frame=",frame.frame_id())
	return result
func set_candidate(id,bounds,provider_id,source_sha,commit:Callable):
	if not valid_bounds(bounds) or not providers.has(provider_id) or not regions.is_empty():return reject("Candidate requires valid bounds/provider and an unpublished POC")
	var provider=providers[provider_id]
	if not provider.is_ready() or not provider.can_use_frame(frame) or not commit.is_valid():return reject("Candidate renderer/provider/frame not ready")
	if candidate.get("id","")==id or additional_candidates.has(id):return reject("Candidate IDs are immutable")
	for existing in ([candidate] if not candidate.is_empty() else [])+additional_candidates.values():
		if interiors_overlap(existing.bounds,bounds):return reject("Development candidates require nonoverlapping bounds")
	if commit.call()!=true:return reject("Candidate renderer did not commit")
	var record={"id":id,"bounds":bounds.duplicate(true),"provider_id":provider_id,"terrain_revision":1,"source_revision":source_sha,"priority":0,"development_candidate":true}
	if candidate.is_empty():candidate=record
	else:additional_candidates[id]=record
	publication_revision+=1;notify(bounds,"development_candidate",1);return true
func assignment(lon,lat):
	for record in additional_candidates.values():
		if contains(record.bounds,lon,lat) and providers[record.provider_id].owns(lon,lat):return record
	if not candidate.is_empty() and contains(candidate.bounds,lon,lat):
		var provider=providers[candidate.provider_id]
		if provider.owns(lon,lat):return candidate
	return super.assignment(lon,lat)
func snapshot():
	var result=super.snapshot();result["developmentCandidate"]=candidate.duplicate(true);result["additionalDevelopmentCandidates"]=additional_candidates.duplicate(true);result["regionalImplementationApproved"]=false;return result
