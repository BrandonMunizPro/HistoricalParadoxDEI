extends SceneTree
## Read-only reload of sealed native outputs; never rewrites their manifests.
func _initialize():call_deferred("run")
func run():
	var output="res://evidence/terrain3d/native-anatolia-central/cold-reload.json"
	assert(not FileAccess.file_exists(output));var results={}
	for id in ["anatolia-central-parent-v2","ancyra-interior-v1","anatolia_east-v1"]:
		var path="res://data/terrain3d/native-regions/"+id+"/";var m=JSON.parse_string(FileAccess.get_file_as_string(path+"manifest.json"));var stage=JSON.parse_string(FileAccess.get_file_as_string(path+"stage.json"))
		var terrain=Terrain3D.new();terrain.vertex_spacing=m.spacingMetres;terrain.collision_mode=0;terrain.free_editor_textures=false;terrain.data_directory=m.nativeDirectory;root.add_child(terrain)
		var maximum=0.
		for p in stage.verificationSamples:
			var h=terrain.data.get_surface_height(Vector3(p[0],0,p[1]));assert(is_finite(h));maximum=maxf(maximum,absf(h-p[2]))
		assert(maximum<.002 and stage.verificationSamples.size()==m.importChecks)
		for file in m.nativeHashes:assert(FileAccess.get_sha256(m.nativeDirectory+"/"+file)==m.nativeHashes[file])
		results[id]={"samples":m.importChecks,"maximumErrorMetres":maximum,"regions":terrain.data.get_regions_active().size()};terrain.free()
	FileAccess.open(output,FileAccess.WRITE).store_string(JSON.stringify({"passed":true,"results":results},"  ",true,true));print("CENTRAL_COLD_RELOAD ",JSON.stringify(results));quit()
