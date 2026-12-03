extends SceneTree
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var Materials=preload("res://terrain_campaign_materials.gd");var frame=preload("res://terrain_coordinate_frame.gd").new()
	var directory=ProjectSettings.globalize_path("res://../.runtime/terrain3d/shader-identity-cache").simplify_path();DirAccess.make_dir_recursive_absolute(directory)
	var dependency=directory.path_join("dependency-"+str(OS.get_process_id())+".txt")
	FileAccess.open(dependency,FileAccess.WRITE).store_string("reviewed")
	var source=load("res://roma_roof.gdshader").duplicate(false);var original_code=source.code
	var adapter=Materials.new(frame);adapter.review.dependencies[dependency]=FileAccess.get_sha256(dependency)
	var converted=adapter.shader_for(source)
	check(converted!=null and source.resource_path.is_empty(),"Exact pathless source resolves through original reviewed file")
	check(adapter.shader_for(source)==converted and adapter.shader_identity_hits==1,"Same exact source reuses reviewed identity without deriving again")
	FileAccess.open(dependency,FileAccess.WRITE).store_string("changed")
	check(adapter.shader_for(source)==null and "dependency changed" in adapter.last_error,"Cached identity still rejects changed dependency contents")
	FileAccess.open(dependency,FileAccess.WRITE).store_string("reviewed")
	source.code=original_code+"\n// changed source"
	check(adapter.shader_for(source)==null,"Changed source code cannot reuse identity")
	source.code=original_code
	check(adapter.shader_for(source)==converted,"Exact restored source and fingerprints are accepted")
	var prepared_code=converted.code;converted.code=prepared_code+"\n// foreign private edit"
	check(adapter.shader_for(source)==null and "modified" in adapter.last_error,"Foreign converted-shader edit rejects cached identity")
	converted.code=prepared_code
	var derived=Shader.new();derived.code=preload("res://terrain_campaign_ground_shader.gd").decorate(FileAccess.get_file_as_string("res://terrain.gdshader"),preload("res://cartography_rollout.gd").new())
	var ground_adapter=Materials.new(frame);var ground=ground_adapter.shader_for(derived)
	check(ground!=null,"Real decorated campaign ground resolves normally before caching: "+ground_adapter.last_error)
	check(ground_adapter.shader_for(derived)==ground and ground_adapter.shader_identity_hits==1,"Real derived ground identity reuses exact reviewed source")
	ground_adapter.shader_preparation_cancelled=true
	check(ground_adapter.shader_for(derived)==null,"Cancellation still blocks cache reuse")
	DirAccess.remove_absolute(dependency)
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Exact source identity cache retains source, dependency, converted-code and cancellation guards; full campaign performance measured separately"}
	FileAccess.open("res://evidence/terrain3d/m0c-shader-identity-cache.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "));print("SHADER_IDENTITY_CACHE ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
