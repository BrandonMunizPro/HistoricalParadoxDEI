extends SceneTree
const Validator=preload("res://terrain_migration_validator.gd")
const Registry=preload("res://terrain_migration_registry.gd")
const Authority=preload("res://terrain_surface_authority.gd")
const Legacy=preload("res://terrain_legacy_provider.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Schema=preload("res://terrain_manifest_schema.gd")
class PreparedTestSurface extends RefCounted:
	var binding={}
	func is_ready():return true
	func can_use_frame(_frame):return true
	func migration_binding():return binding.duplicate(true)
	func sample_surface(_lon,_lat,_normal=false):return {"status":"ready","elevation_metres":50.,"normal_local":Vector3.UP,"land_or_water":"land"}
var checks=0
var failures=[]
var fixture_root:String
var manifest
var proof
var validator
var manifest_path="docs/terrain3d/test.manifest.json"
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func write_text(path,value):
	var target=fixture_root.path_join(path)
	DirAccess.make_dir_recursive_absolute(target.get_base_dir())
	FileAccess.open(target,FileAccess.WRITE).store_string(value)
func write_json(path,value):write_text(path,JSON.stringify(value,"  "))
func hash_file(path):return FileAccess.get_sha256(fixture_root.path_join(path))
func save_manifest():write_json(manifest_path,manifest)
func preflight():save_manifest();return validator.validate_path(manifest_path)
func _initialize():call_deferred("run")
func run():
	fixture_root=ProjectSettings.globalize_path("res://../.runtime/terrain3d/m0b-gate-fixture").simplify_path()
	validator=Validator.new(fixture_root)
	var real=Validator.new().validate_path("docs/terrain3d/01-tiber-pilot.manifest.json")
	check(real.valid and not real.eligible,"Real pilot is valid planning data and cannot cut over")
	check(not real.blockers.is_empty(),"Pilot preflight names unresolved gates")
	# Synthetic repository exercises gate behavior; it is never campaign proof.
	write_text("docs/terrain3d/region-migration.schema.json",FileAccess.get_file_as_string("res://../docs/terrain3d/region-migration.schema.json"))
	write_text("game.gd","synthetic campaign source v1")
	for module in Validator.RUNTIME_MODULES+Validator.OWNER_MODULES:write_text("godot-prototype/"+module,"synthetic runtime module: "+module)
	for input in Validator.RUNTIME_INPUTS:write_text("godot-prototype/"+input,"synthetic runtime input: "+input)
	write_text("terrain.region","synthetic region bytes")
	write_text("terrain.material","synthetic material bytes")
	write_text("terrain.assets","synthetic texture asset bytes")
	for path in ["previous.json","save.json","ui.json"]:write_json(path,{"synthetic":true,"revision":1})
	write_text("docs/terrain3d/TERRAIN-AUTHORITY.md","synthetic contract")
	manifest=JSON.parse_string(FileAccess.get_file_as_string("res://../docs/terrain3d/01-tiber-pilot.manifest.json"))
	manifest.regionId="synthetic-test";manifest.migrationStatus="visually_reviewed"
	manifest.cutover={"eligible":false,"published":false,"activeBackend":"legacy","blockers":[]}
	manifest.terrainAuthority.status="validated";manifest.terrainAuthority.provider="terrain3d";manifest.terrainAuthority.publishedTerrainRevision=1
	manifest.settlements={"focusIds":["town"],"approvedIds":["town"],"presentationIds":["town","neighbor"],"researchIds":["reference"],"censusStatus":"reconciled","policy":"synthetic test only"}
	var geo={"lon":12.5,"lat":41.8}
	var inventory={"sources":[{"path":"game.gd","sha256":hash_file("game.gd")}],"approvedSites":[{"id":"town","coordinates":geo}],"presentation":[{"id":"town","coordinates":geo},{"id":"neighbor","coordinates":geo}],"referenceRecords":[{"id":"reference","coordinates":geo},{"id":"unresolved","coordinates":{"lon":null,"lat":null}}]}
	write_json("docs/terrain3d/migration-inventory.json",inventory);manifest.inventory.sha256=hash_file("docs/terrain3d/migration-inventory.json")
	var checklist=JSON.parse_string(FileAccess.get_file_as_string("res://../docs/terrain3d/feature-parity.json"))
	for feature in checklist.features:feature.sourceModules=["game.gd"]
	write_json("docs/terrain3d/feature-parity.json",checklist);manifest.featureParity.checklistSha256=hash_file("docs/terrain3d/feature-parity.json")
	for dep in manifest.dependencies:dep.status="ready"
	var descriptor={"schemaVersion":1,"kind":"terrain3d_campaign_surface","bounds":manifest.geographicExtent.bounds,"originLonLat":manifest.renderingFrame.originLonLat,"originRevision":0,"terrainRevision":1,"heightPresentationScale":1.5,"files":[]}
	for pair in [["regions","terrain.region"],["material","terrain.material"],["assets","terrain.assets"]]:descriptor.files.append({"role":pair[0],"path":pair[1],"sha256":hash_file(pair[1])})
	write_json("surface.json",descriptor)
	manifest.terrainAssets=[{"id":"surface","role":"planned_campaign_surface","path":"surface.json","sha256":hash_file("surface.json"),"status":"validated","coversFullExtent":true}]
	manifest.rollback.previousManifestPath="previous.json";manifest.rollback.saveSnapshotPath="save.json";manifest.rollback.uiStateSnapshotPath="ui.json";manifest.rollback.verified=true
	# First collect all bound inputs with evidence still not_run, then author a
	# synthetic passing report against those exact hashes.
	var initial=preflight();var inputs=initial.files.duplicate(true);inputs.erase(manifest_path)
	proof={"schemaVersion":1,"regionId":manifest.regionId,"manifestRevision":1,"scope":"campaign","passed":true,"terrainRevision":1,"originRevision":0,"coverageBounds":manifest.geographicExtent.bounds,"files":inputs,"checks":Validator.CHECKS+["overall"]+Validator.DEPENDENCIES,"features":manifest.featureParity.requiredFeatureIds}
	write_json("proof.json",proof)
	for gate in manifest.validation.checks:gate.status="pass";gate.evidence=["proof.json"]
	manifest.validation.overall.status="pass";manifest.validation.overall.evidence=["proof.json"]
	manifest.featureParity.validation.status="pass";manifest.featureParity.validation.evidence=["proof.json"]
	var good=preflight()
	check(good.valid and good.eligible,"Complete synthetic evidence reaches eligibility")
	if not good.valid:print("SYNTHETIC_ERRORS ",JSON.stringify(good.errors))
	var original=manifest.duplicate(true)
	manifest.settlements.presentationIds.pop_back();check(not preflight().valid,"A neighboring settlement cannot be dropped from coverage");manifest=original.duplicate(true)
	manifest.settlements.researchIds.append("invented");check(not preflight().valid,"Unknown research identity rejected");manifest=original.duplicate(true)
	manifest.validation.checks.pop_back();check(not preflight().eligible,"Missing rollback gate blocks cutover");manifest=original.duplicate(true)
	manifest.validation.checks[1].status="not_applicable";manifest.validation.checks[1].reason="skip";check(not preflight().eligible,"Critical authority gate cannot be waived");manifest=original.duplicate(true)
	manifest.dependencies.pop_back();check(not preflight().eligible,"Required foundation dependency cannot be omitted");manifest=original.duplicate(true)
	manifest.dependencies[0].required=false;check(not preflight().eligible,"Foundation dependencies cannot become optional");manifest=original.duplicate(true)
	manifest.featureParity.requiredFeatureIds.pop_back();check(not preflight().valid,"Required menu feature cannot be omitted");manifest=original.duplicate(true)
	manifest.terrainAssets[0].coversFullExtent=false;check(not preflight().eligible,"Local preview cannot substitute for full campaign surface");manifest=original.duplicate(true)
	manifest.geographicExtent.bounds.east=manifest.geographicExtent.bounds.west;check(not preflight().valid,"Inverted bounds fail before surface queries");manifest=original.duplicate(true)
	manifest.rollback.saveSnapshotPath="missing.json";check(not preflight().valid,"Missing rollback snapshot rejected");manifest=original.duplicate(true)
	manifest.inventory.path="../../../../outside.json";check(not preflight().valid,"Repository path escape rejected");manifest=original.duplicate(true)
	manifest.inventory.sha256="0".repeat(64);check(not preflight().valid,"Inventory hash mismatch rejected");manifest=original.duplicate(true)
	var saved_proof=proof.duplicate(true)
	for pair in [["passed",false],["regionId","other-region"],["manifestRevision",2],["scope","preview"],["terrainRevision",2],["originRevision",2],["features",[]],["checks",[]],["files",{}]]:
		proof=saved_proof.duplicate(true);proof[pair[0]]=pair[1];write_json("proof.json",proof)
		check(not preflight().eligible,"Evidence mismatch rejected: "+pair[0])
	proof=saved_proof.duplicate(true);write_json("proof.json",proof)
	write_text("proof.json","not JSON");check(not preflight().eligible,"Malformed evidence JSON rejected");write_json("proof.json",proof)
	manifest=original.duplicate(true);manifest.migrationStatus="live";manifest.cutover.eligible=true;manifest.cutover.published=false
	check(not preflight().valid,"Fake live declaration rejected");manifest=original.duplicate(true)
	check(not Schema.validate({"x":1},{"type":"object","unsupportedAssertion":true}).is_empty(),"Unsupported schema assertions fail closed")
	# Registry must preserve the old surface on every failed commit.
	save_manifest()
	var coordinates=Frame.new(manifest.renderingFrame.originLonLat[0],manifest.renderingFrame.originLonLat[1])
	var surface=Authority.new(coordinates)
	surface.register_provider("legacy",Legacy.new(func(_lon,_lat):return .012),true)
	var prepared=PreparedTestSurface.new()
	prepared.binding={"backend":"terrain3d","surfaceSha256":manifest.terrainAssets[0].sha256,"terrainRevision":1,"originRevision":0}
	surface.register_provider("replacement",prepared)
	var registry=Registry.new(surface,fixture_root)
	check(not registry.stage(manifest_path,"legacy"),"Legacy provider cannot impersonate the approved Terrain3D bundle")
	check(registry.stage(manifest_path,"replacement"),"Registry stages a proven candidate")
	if registry.staged.is_empty():print("STAGE_FAILURE ",registry.last_error)
	write_text("terrain.region","changed after staging")
	check(not registry.publish(manifest.regionId,func():return true,true),"Changed staged asset blocks publication")
	check(surface.sample_surface(geo.lon,geo.lat).elevation_metres==12.,"Stale staged proof leaves legacy surface active")
	write_text("terrain.region","synthetic region bytes")
	check(registry.stage(manifest_path,"replacement"),"Restored exact inputs can be staged again")
	write_text("godot-prototype/northern_italy_world.gd","changed regional overlay code")
	check(not registry.publish(manifest.regionId,func():return true,true),"Changed derived campaign code invalidates staged proof")
	write_text("godot-prototype/northern_italy_world.gd","synthetic runtime module: northern_italy_world.gd")
	prepared.binding.terrainRevision=2
	check(not registry.publish(manifest.regionId,func():return true,true),"Provider revision changes after staging block publication")
	prepared.binding.terrainRevision=1
	surface.frame=coordinates.rebased(coordinates.origin_lon,coordinates.origin_lat)
	check(not registry.publish(manifest.regionId,func():return true,true),"Render-origin revision changes after staging block publication")
	surface.frame=coordinates
	check(not registry.publish(manifest.regionId,func():return true,false),"Unprepared consumers block registry publication")
	check(not registry.publish(manifest.regionId,func():return false,true),"Failed renderer commit blocks registry publication")
	check(registry.active.is_empty() and surface.regions.is_empty(),"Failed commits retain both prior registry and surface")
	var notifications=[]
	surface.surface_changed.connect(func(_change):notifications.append({"active":registry.active.has(manifest.regionId),"height":surface.sample_surface(geo.lon,geo.lat).elevation_metres}))
	check(registry.publish(manifest.regionId,func():return true,true),"Prepared publication commits registry and authority")
	check(notifications[-1].active and notifications[-1].height==50.,"Publication subscribers see consistent registry and surface state")
	check(surface.sample_surface(geo.lon,geo.lat).elevation_metres==50. and registry.active.has(manifest.regionId),"Published surface and region agree")
	check(not registry.rollback(manifest.regionId,func():return false),"Failed rollback retains published region")
	check(registry.active.has(manifest.regionId),"Rollback failure keeps registry active")
	check(registry.rollback(manifest.regionId,func():return true),"Verified rollback restores retained state")
	check(not notifications[-1].active and notifications[-1].height==12.,"Rollback subscribers see consistent restored state")
	check(surface.sample_surface(geo.lon,geo.lat).elevation_metres==12. and registry.active.is_empty(),"Rollback restores legacy and removes published region")
	check(not registry.stage(manifest_path,"replacement"),"Published manifest revision cannot be replayed after rollback")
	check(registry.snapshot().highWater.get(manifest.regionId)==1,"Recovery snapshot retains manifest high-water revision")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"realPilotValid":real.valid,"realPilotEligible":real.eligible,"realPilotBlockers":real.blockers,"scope":"M0B validator and registry gates; synthetic publication fixtures are not campaign migration evidence"}
	FileAccess.open("res://evidence/terrain3d/m0b-migration-gates.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("MIGRATION_GATE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
