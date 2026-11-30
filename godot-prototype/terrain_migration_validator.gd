extends RefCounted
## Development migration gate. Reads the repository's manifests and retained proof.
## Exported builds must package an equivalent repository root; absent files fail closed.
const Schema=preload("res://terrain_manifest_schema.gd")
const Surface=preload("res://terrain_surface_authority.gd")
const CHECKS=["source_identity","shared_surface_authority","terrain_contact","terrain_edit_invalidation","origin_rebase","neighbor_seams","water_and_harbors","settlement_coverage","menu_and_feature_parity","save_roundtrip","normal_campaign_route","cold_warm_loading","gpu_cpu_memory","visual_review","rollback"]
const DEPENDENCIES=["00-coordinate-origin-adapter","00-shared-surface-authority","00-campaign-feature-facade","00-region-streaming","00-save-baseline"]
const OWNER_MODULES=["terrain_campaign_owner_revision.gd","settlement_population.gd","terrain_campaign_origin.gd"]
const RUNTIME_MODULES=["world.gd","northern_italy_world.gd","terrain_coordinate_frame.gd","terrain_surface_authority.gd","terrain_legacy_provider.gd","terrain3d_surface_provider.gd","terrain_manifest_schema.gd","terrain_migration_validator.gd","terrain_migration_registry.gd","terrain_placement_bridge.gd","grain_farm_environment.gd","roman_district_environment.gd","terrain_coverage_guard.gd","terrain3d_foliage_adapter.gd","terrain3d_foliage_state.gd","terrain3d_mesh_baker.gd","terrain3d_foliage_regions.gd","terrain_campaign_camera.gd","terrain_campaign_materials.gd","terrain_campaign_actors.gd","terrain_campaign_viewport.gd","terrain_campaign_actor_job.gd","terrain_campaign_update_driver.gd","terrain_multimesh_readback.gd","terrain_instance_source.gd","regional_scenery.gd","scenery_buffers.gd"]
const RUNTIME_INPUTS=["data/terrain3d/actor-material-review.json","habitat.gdshaderinc","scenery_fade.gdshaderinc","grain_wheat.gdshader","grain_farm_ground.gdshader","roman_district_ground.gdshader","grain_plaster.gdshader","roma_stone.gdshader","roma_roof.gdshader","roma_ground.gdshader","settlement_identity_ground.gdshader","settlement_composition_ground.gdshader","foliage.gdshader","vegetation_quality.gdshader","vegetation_impostor.gdshader","political_marker.gdshader"]
var root_path:String
var errors=[]
var blockers=[]
var verified={}
func _init(repository_root=""):
	root_path=(ProjectSettings.globalize_path("res://..").simplify_path() if repository_root=="" else repository_root.simplify_path()).trim_suffix("/").trim_suffix("\\")
func safe_path(path,base=""):
	if not path is String or path=="" or path.is_absolute_path() or ":" in path or "\\" in path:return ""
	var relative=base.path_join(path).simplify_path()
	if relative==".." or relative.begins_with("../"):return ""
	var full=root_path.path_join(relative)
	# A link/junction must not redirect a declared migration input outside the repo.
	var cursor=root_path
	var directory=DirAccess.open(root_path)
	if directory==null:return ""
	for part in relative.split("/"):
		cursor=cursor.path_join(part)
		if directory.is_link(cursor):return ""
	return full
func file(path,base="",expected=null):
	var full=safe_path(path,base)
	if full=="" or not FileAccess.file_exists(full):errors.append("Missing or unsafe file: "+str(path));return ""
	var hash=FileAccess.get_sha256(full)
	if expected!=null and hash!=expected:errors.append("Hash mismatch: "+str(path));return ""
	verified[full.trim_prefix(root_path+"/")]=hash
	return full
func json_file(path,base="",expected=null):
	var full=file(path,base,expected)
	if full=="":return null
	var parser=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(full))!=OK:errors.append("Invalid JSON: "+str(path));return null
	return parser.data
func need(condition,message):
	if not condition:blockers.append(message)
func unique_ids(records,label):
	var ids=[]
	for record in records:
		if not record is Dictionary or not record.get("id") is String or record.id in ids:errors.append("Invalid/duplicate "+label+" ID");continue
		ids.append(record.id)
	return ids
func same_ids(a,b):
	var x=a.duplicate();var y=b.duplicate();x.sort();y.sort();return x==y
func census(manifest,inventory):
	var bounds=manifest.geographicExtent.bounds
	for pair in [["approvedIds",inventory.get("approvedSites",[])],["presentationIds",inventory.get("presentation",[])],["researchIds",inventory.get("referenceRecords",[])]]:
		var expected=[];var all_ids=unique_ids(pair[1],pair[0])
		for record in pair[1]:
			var geo=record.get("coordinates",{})
			var known=geo is Dictionary and Schema.matches_type(geo.get("lon"),"number") and Schema.matches_type(geo.get("lat"),"number")
			if known and Surface.contains(bounds,geo.lon,geo.lat):expected.append(record.id)
			elif not known and pair[0]=="approvedIds":errors.append("Approved anchor lacks coordinates: "+record.id)
		if not same_ids(manifest.settlements[pair[0]],expected):errors.append("Settlement census mismatch: "+pair[0])
		for id in manifest.settlements[pair[0]]:
			if not id in all_ids:errors.append("Unknown census ID: "+id)
	for id in manifest.settlements.focusIds:
		if not id in manifest.settlements.approvedIds:errors.append("Focus ID outside approved regional census: "+id)
func evidence(node,manifest,required_files,required_checks=[],required_features=[]):
	if node.get("status")!="pass":return false
	if node.get("evidence",[]).is_empty():errors.append("Passing check has no evidence");return false
	var found_checks=[];var found_features=[];var valid=true
	for path in node.evidence:
		var report=json_file(path)
		if not report is Dictionary:valid=false;continue
		if report.get("schemaVersion")!=1 or report.get("regionId")!=manifest.regionId or report.get("manifestRevision")!=manifest.revision or report.get("scope")!="campaign" or report.get("passed")!=true:
			errors.append("Evidence identity/scope/result mismatch: "+path);valid=false;continue
		if report.get("terrainRevision")!=manifest.terrainAuthority.publishedTerrainRevision or report.get("originRevision")!=manifest.renderingFrame.originRevision or report.get("coverageBounds")!=manifest.geographicExtent.bounds:
			errors.append("Evidence surface/frame/coverage mismatch: "+path);valid=false;continue
		var files=report.get("files",{})
		if not files is Dictionary:errors.append("Evidence files must bind input hashes: "+path);valid=false;continue
		for input in required_files:
			if files.get(input)!=required_files[input]:errors.append("Evidence missing/stale input binding: "+input);valid=false
		for input in files:
			if file(input,"",files[input])=="":valid=false
		if not report.get("checks",[]) is Array or not report.get("features",[]) is Array:errors.append("Malformed evidence coverage: "+path);valid=false;continue
		found_checks.append_array(report.get("checks",[]));found_features.append_array(report.get("features",[]))
	for id in required_checks:
		if not id in found_checks:errors.append("Evidence does not cover check: "+id);valid=false
	for id in required_features:
		if not id in found_features:errors.append("Evidence does not cover feature: "+id);valid=false
	return valid
func validate_path(manifest_path):
	errors=[];blockers=[];verified={}
	var schema=json_file("docs/terrain3d/region-migration.schema.json")
	var manifest=json_file(manifest_path)
	if not schema is Dictionary or not manifest is Dictionary:return result(manifest)
	errors.append_array(Schema.validate(manifest,schema))
	if not errors.is_empty():return result(manifest)
	var base=manifest_path.get_base_dir()
	var bounds=manifest.geographicExtent.bounds
	if not Surface.valid_bounds(bounds):errors.append("Invalid geographic extent");return result(manifest)
	if manifest.geographicExtent.coverageMask!=null:errors.append("Coverage masks are not implemented; use explicit rectangular manifests")
	var origin=manifest.renderingFrame.originLonLat
	if abs(origin[0])>180 or abs(origin[1])>90:errors.append("Invalid render origin")
	var inventory=json_file(manifest.inventory.path,base,manifest.inventory.sha256)
	var checklist=json_file(manifest.featureParity.checklist,base,manifest.featureParity.checklistSha256)
	if not inventory is Dictionary or not checklist is Dictionary:return result(manifest)
	for source in inventory.get("sources",[]):file(source.path,"",source.sha256)
	census(manifest,inventory)
	var feature_ids=[]
	for feature in checklist.get("features",[]):
		if feature.get("requiredForCutover",false):feature_ids.append(feature.id)
	if not same_ids(feature_ids,manifest.featureParity.requiredFeatureIds):errors.append("Required feature checklist is incomplete")
	if checklist.get("revision")!=manifest.featureParity.checklistRevision:errors.append("Feature checklist revision mismatch")
	# Bind current source modules; baseline hashes record history, not current parity.
	for feature in checklist.get("features",[]):
		for module in feature.get("sourceModules",[]):file(module)
	for module in RUNTIME_MODULES+OWNER_MODULES:file("godot-prototype/"+module)
	for input in RUNTIME_INPUTS:file("godot-prototype/"+input)
	file(manifest.terrainAuthority.contract,base)
	var dep_ids=unique_ids(manifest.dependencies,"dependency")
	for id in DEPENDENCIES:need(id in dep_ids,"Missing foundation dependency: "+id)
	for dependency in manifest.dependencies:
		need(dependency.required==true or not dependency.id in DEPENDENCIES,"Foundation dependency marked optional: "+dependency.id)
		if dependency.required:need(dependency.status=="ready","Dependency not ready: "+dependency.id)
	unique_ids(manifest.terrainAssets,"asset")
	var full_surface=false
	for asset in manifest.terrainAssets:
		if asset.path==null:
			if asset.status in ["available","validated"]:errors.append("Available asset has no path: "+asset.id)
			continue
		if asset.sha256==null:errors.append("Asset has no hash: "+asset.id);continue
		var descriptor=json_file(asset.path,"",asset.sha256)
		if asset.role!="planned_campaign_surface" or asset.status!="validated" or not asset.coversFullExtent:continue
		if not descriptor is Dictionary:continue
		var db=descriptor.get("bounds",{})
		var matching=descriptor.get("schemaVersion")==1 and descriptor.get("kind")=="terrain3d_campaign_surface" and Surface.valid_bounds(db)
		if matching:matching=Surface.contains(db,bounds.west,bounds.south) and Surface.contains(db,bounds.east,bounds.north)
		matching=matching and descriptor.get("originLonLat")==origin and descriptor.get("originRevision")==manifest.renderingFrame.originRevision and descriptor.get("terrainRevision")==manifest.terrainAuthority.publishedTerrainRevision and descriptor.get("heightPresentationScale")==manifest.renderingFrame.heightPresentationScale
		if not matching:errors.append("Campaign surface extent/frame/revision mismatch: "+asset.id);continue
		var roles=[]
		for payload in descriptor.get("files",[]):
			if not payload is Dictionary or not payload.has_all(["path","sha256","role"]):errors.append("Malformed surface payload");continue
			file(payload.path,"",payload.sha256);roles.append(payload.role)
		if not ("regions" in roles and "material" in roles and "assets" in roles):errors.append("Campaign surface lacks region/material/asset payloads");continue
		full_surface=true
	need(full_surface,"No validated full-extent campaign surface")
	need(manifest.terrainAuthority.status=="validated" and manifest.terrainAuthority.provider=="terrain3d" and manifest.terrainAuthority.publishedTerrainRevision!=null and manifest.terrainAuthority.publishedTerrainRevision>=1,"Shared authority not validated at a concrete terrain revision")
	need(manifest.settlements.censusStatus=="reconciled","Settlement census not reconciled")
	need(manifest.rollback.verified,"Rollback has not been verified")
	for key in ["previousManifestPath","saveSnapshotPath","uiStateSnapshotPath"]:
		if manifest.rollback[key]==null:need(false,"Rollback snapshot missing: "+key)
		else:file(manifest.rollback[key])
	var required_files=verified.duplicate(true)
	# The manifest is bound by the registry's exact hash; excluding it here avoids
	# evidence -> manifest -> evidence hash cycles.
	required_files.erase(manifest_path)
	var checks=unique_ids(manifest.validation.checks,"validation check")
	for id in CHECKS:need(id in checks,"Missing validation gate: "+id)
	for check in manifest.validation.checks:need(evidence(check,manifest,required_files,[check.id]),"Unpassed validation gate: "+check.id)
	need(evidence(manifest.featureParity.validation,manifest,required_files,[],feature_ids),"Feature parity not proven")
	need(evidence(manifest.validation.overall,manifest,required_files,["overall"]+DEPENDENCIES),"Overall/foundation evidence not proven")
	need(manifest.cutover.blockers.is_empty(),"Declared cutover blockers remain")
	need(manifest.migrationStatus in ["visually_reviewed","live"],"Region has not completed technical and visual review")
	if manifest.cutover.published!= (manifest.migrationStatus=="live") or (manifest.cutover.activeBackend=="terrain3d")!=manifest.cutover.published:errors.append("Inconsistent published state")
	if (manifest.cutover.eligible or manifest.cutover.published) and (not blockers.is_empty() or not errors.is_empty()):errors.append("Premature cutover claim")
	return result(manifest)
func result(manifest):
	return {"valid":errors.is_empty(),"eligible":errors.is_empty() and blockers.is_empty(),"errors":errors.duplicate(),"blockers":blockers.duplicate(),"files":verified.duplicate(true),"manifest":manifest}
