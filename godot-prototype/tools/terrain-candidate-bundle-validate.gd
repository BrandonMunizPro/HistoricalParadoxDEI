extends SceneTree
const Bundle=preload("res://terrain_candidate_bundle.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var path=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d/region-candidates/roma-guard-v2/bundle-v1/bundle.json").simplify_path()
	var hash=FileAccess.get_sha256(path)
	check(not Bundle.new().load_private(path,"0".repeat(64)),"Wrong candidate descriptor fingerprint fails closed")
	check(not Bundle.new().load_private("res://data/terrain3d/roma/manifest.json",hash),"Versioned source fixture cannot masquerade as a private verified bundle")
	var bundle=Bundle.new();check(bundle.load_private(path,hash),"Verified cold bundle and archived generation inputs load: "+bundle.last_error)
	if bundle.frame!=null:
		check(bundle.current(),"Loaded bundle retains exact descriptor/region fingerprints")
		bundle.frame.origin_revision+=1;check(not bundle.current(),"Mutated in-memory candidate frame cannot retain a current binding");bundle.frame.origin_revision-=1
		var west=bundle.surface_bounds.west;bundle.surface_bounds.west-=.01
		check(not bundle.current(),"Mutated in-memory candidate coverage cannot retain a current binding");bundle.surface_bounds.west=west
		bundle.manifest.fullPilotCoverage=true;check(not bundle.current(),"Caller metadata edits cannot promote a verified private candidate");bundle.manifest.fullPilotCoverage=false
		check(not bundle.load_private(path,hash),"Bundle reader is single use")
		check(bundle.surface_bounds.west<bundle.frame.origin_lon and bundle.surface_bounds.east>bundle.frame.origin_lon,"Guard geographic bounds surround the shared Roma origin")
	if DisplayServer.get_name()!="headless" and bundle.frame!=null:
		var original=load("res://terrain3d_roma.tscn").instantiate();root.add_child(original);original.set_process(false)
		var original_mesh_count=original.terrain.assets.get_mesh_count();var original_auto=original.terrain.material.auto_shader_enabled
		var view=load("res://terrain3d_roma.tscn").instantiate()
		check(view.prepare_candidate_bundle(path,hash),"Detached native scene accepts the verified data directory before initialization")
		root.add_child(view);view.set_process(false)
		check(view.terrain.data.get_regions_active().size()==9,"Private view cold-loads the nine candidate regions rather than the four stock regions")
		check(view.terrain.material!=original.terrain.material and view.terrain.assets!=original.terrain.assets,"Private candidate has independent native material and asset managers")
		view.terrain.material.auto_shader_enabled=not original_auto
		var extra=ClassDB.instantiate("Terrain3DMeshAsset");extra.generated_type=1;view.terrain.assets.set_mesh_asset(view.terrain.assets.get_mesh_count(),extra)
		check(original.terrain.material.auto_shader_enabled==original_auto and original.terrain.assets.get_mesh_count()==original_mesh_count,"Candidate material/asset edits preserve the concurrently open stock preview")
		check(view.surface_authority.frame.frame_id()==bundle.frame.frame_id() and view.surface_bounds==bundle.surface_bounds,"Candidate native view shares the verified geographic frame and coverage declaration")
		check(not view.prepare_candidate_bundle(path,hash),"Active native terrain cannot hot-reload a candidate bundle")
		check(view.surface_authority.sample_surface(bundle.frame.origin_lon,bundle.frame.origin_lat).status=="ready","Candidate native view uses the shared native surface sampling service")
		view.free();await process_frame
		check(original.terrain.data.get_regions_active().size()==4 and is_finite(original.terrain.data.get_surface_height(Vector3.ZERO)),"Candidate teardown preserves the original preview's four-region data")
		original.free();await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"descriptorSha256":hash,"scope":"Immutable private bundle verification, archived source identity and pre-initialization nine-region scene mount. Not campaign publication, live contact parity or full pilot coverage."}
	FileAccess.open("res://evidence/terrain3d/m0c-candidate-bundle.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("CANDIDATE_BUNDLE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
