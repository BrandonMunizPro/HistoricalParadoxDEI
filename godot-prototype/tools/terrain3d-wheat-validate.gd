extends SceneTree
const Baker=preload("res://terrain3d_mesh_baker.gd")
const Farm=preload("res://grain_farm_environment.gd")
const Adapter=preload("res://terrain3d_foliage_adapter.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Authority=preload("res://terrain_surface_authority.gd")
const Native=preload("res://terrain3d_surface_provider.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://assets/terrain3d/foliage/grain-wheat.manifest.json"))
	for path in manifest.sourceHashes:check(FileAccess.get_sha256("res://"+path)==manifest.sourceHashes[path],"Native asset source identity: "+path)
	check(FileAccess.get_sha256("res://"+manifest.scene)==manifest.sceneSha256,"Cold-loaded native scene matches provenance")
	var farm=Farm.new();var source=farm.wheat_mesh();farm.free()
	var original=var_to_bytes(source.surface_get_arrays(0)).hex_encode().sha256_text()
	var baker=Baker.new();var baked=baker.bake(source,1000.,["res://grain_wheat.gdshader"])
	check(baked!=null and baked.get_surface_count()==source.get_surface_count(),"Unit conversion retains mesh surfaces")
	check(baker.bake(source,1000.,[])==null,"Unreviewed shaders cannot be silently converted")
	check(baker.bake(source,-1.,["res://grain_wheat.gdshader"])==null,"Negative unit conversion rejected")
	check(var_to_bytes(source.surface_get_arrays(0)).hex_encode().sha256_text()==original,"Baker never modifies legacy wheat geometry")
	var packed=load("res://"+manifest.scene);var cold=packed.instantiate();var node=cold.get_child(0)
	check(cold.transform==Transform3D.IDENTITY and node.transform==Transform3D.IDENTITY,"Native scene transforms are baked to neutral pivots")
	check(abs(node.mesh.get_aabb().size.y-1.1)<.00001,"Native wheat is 1.1 metres high")
	var src=source.surface_get_arrays(0);var dst=node.mesh.surface_get_arrays(0);var worst=0.
	for index in src[Mesh.ARRAY_VERTEX].size():worst=maxf(worst,(src[Mesh.ARRAY_VERTEX][index]*1000.).distance_to(dst[Mesh.ARRAY_VERTEX][index]))
	check(worst<.00001,"Cold-loaded native vertices preserve original shape at metre scale")
	check(src[Mesh.ARRAY_TEX_UV]==dst[Mesh.ARRAY_TEX_UV] and src[Mesh.ARRAY_INDEX]==dst[Mesh.ARRAY_INDEX],"Wheat UVs and triangle winding remain unchanged")
	check(node.mesh.surface_get_material(0).shader.resource_path=="res://grain_wheat.gdshader","Existing wheat material shader is preserved")
	check(node.mesh.surface_get_material(0).get_shader_parameter("wheat").resource_path=="res://assets/grain-farms/wheat-texture.res","Existing wheat texture is preserved")
	cold.free()
	var view=load("res://terrain3d_roma.tscn").instantiate();root.add_child(view);var terrain=view.terrain
	terrain.assets=terrain.assets.duplicate(true)
	var asset=ClassDB.instantiate("Terrain3DMeshAsset");asset.scene_file=packed;asset.height_offset=0.;asset.last_lod=0;asset.last_shadow_lod=0;asset.lod0_range=128.
	terrain.assets.set_mesh_asset(0,asset)
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/roma/manifest.json"))
	var frame=Frame.new(data.originLonLat[0],data.originLonLat[1]);var service=Authority.new(frame)
	# Disposable rendering fixture only: this callback does not assert real
	# agricultural land use at the test position. Campaign mask gates stay closed.
	service.register_provider("fixture",Native.new(terrain,frame,func(_lon,_lat):return true))
	var bounds={"west":frame.origin_lon-.01,"east":frame.origin_lon+.01,"south":frame.origin_lat-.01,"north":frame.origin_lat+.01}
	service.stage_region("fixture",bounds,"fixture",1,data.sourceSha256);service.publish_region("fixture",func():return true,true)
	var adapter=Adapter.new(terrain,service,"fixture");check(adapter.register_asset("grain-wheat",0),"Real wheat scene registers in the native mesh asset dock")
	var records=[]
	for x in 9:
		for z in 9:
			var geo=frame.local_to_geo(Vector3(16.+(x-4)*.95,0,16.+(z-4)*1.1))
			records.append({"id":"wheat-%d-%d"%[x,z],"asset_id":"grain-wheat","lon":geo.lon,"lat":geo.lat,"yaw":float((x*19+z*7)%31)*.20})
	check(adapter.replace_batch("asset-validation",records),"Existing wheat art uploads as 81 native crop clumps")
	view.focus=Vector3(16,terrain.data.get_height(Vector3(16,0,16)),16);view.distance=15.;view.pitch=35.;view.update_camera()
	root.size=Vector2i(960,540);root.msaa_3d=Viewport.MSAA_4X
	for index in 12:await process_frame;RenderingServer.force_draw()
	check(asset.get_instance_count()==81,"Real native renderer uploads all wheat clumps")
	check(root.get_texture().get_image().save_png("res://evidence/terrain3d/native-wheat.png")==OK,"Native crop rendering evidence captured")
	check(adapter.release(),"Native crop fixture removes its owned instances")
	view.free();await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"instances":81,"maximumVertexErrorMetres":worst,"scope":"Preserved existing wheat art converted from kilometres to metres and rendered through native Terrain3D; diagnostic placement is not campaign agriculture or the deferred Roman art redesign"}
	FileAccess.open("res://evidence/terrain3d/m0c-native-wheat.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("NATIVE_WHEAT_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
