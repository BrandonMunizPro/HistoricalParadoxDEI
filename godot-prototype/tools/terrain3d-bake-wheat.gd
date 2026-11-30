extends SceneTree
const Baker=preload("res://terrain3d_mesh_baker.gd")
const Farm=preload("res://grain_farm_environment.gd")
func _initialize():
	var farm=Farm.new();var source=farm.wheat_mesh();farm.free()
	var baker=Baker.new();var converted=baker.bake(source,1000.,["res://grain_wheat.gdshader"])
	if converted==null:push_error(baker.last_error);quit(1);return
	var scene=baker.packed_asset(converted,"GrainWheat")
	var directory="res://assets/terrain3d/foliage"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var target=directory+"/grain-wheat.tscn"
	if ResourceSaver.save(scene,target)!=OK:push_error("Cannot save native wheat asset");quit(1);return
	var sources={}
	for path in ["grain_farm_environment.gd","grain_wheat.gdshader","assets/grain-farms/wheat-texture.res","terrain3d_mesh_baker.gd"]:sources[path]=FileAccess.get_sha256("res://"+path)
	var manifest={"schemaVersion":1,"assetId":"grain-wheat","status":"unit-converted existing art; not a new art-direction asset","sourceUnits":"kilometres","outputUnits":"metres","metresPerSourceUnit":1000.,"sourceHashes":sources,"scene":target.trim_prefix("res://"),"sceneSha256":FileAccess.get_sha256(target),"boundsMetres":{"position":[converted.get_aabb().position.x,converted.get_aabb().position.y,converted.get_aabb().position.z],"size":[converted.get_aabb().size.x,converted.get_aabb().size.y,converted.get_aabb().size.z]},"notice":"Original grain-farm asset, shader and texture are unchanged. Existing unit-independent wheat shader is preserved; other foliage shaders require explicit review."}
	FileAccess.open(directory+"/grain-wheat.manifest.json",FileAccess.WRITE).store_string(JSON.stringify(manifest,"  ",true,true))
	print("NATIVE_WHEAT_BAKED ",JSON.stringify(manifest));quit()
