extends SceneTree
## New derivative only. Never saves into the accepted native source directories.
const OUT="res://data/terrain3d/sicily-native/island-coast-v2/"
const WORK="res://../.runtime/terrain3d/sicily-island-coast-v2/"
const ORIGINAL="res://data/terrain3d/sicily-native/sicily-v2/manifest.json"
func _initialize():call_deferred("run")
func read(path):return JSON.parse_string(FileAccess.get_file_as_string(path))
func node_for(directory,spacing,size=1024):
	var node=Terrain3D.new();node.vertex_spacing=spacing;node.region_size=size;node.collision_mode=0;node.free_editor_textures=false
	node.material=Terrain3DMaterial.new();node.material.world_background=0;node.data_directory=directory
	root.add_child(node);node.visible=false
	if node.data.get_region_count()==0:node.region_size=size
	return node
func run():
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	if "--export-detail" in OS.get_cmdline_user_args():
		for item in [["taormina","taormina-v7",8.,1024],["etna","etna-v2",25.,512]]:
			var manifest=read("res://data/terrain3d/sicily-native/"+item[1]+"/manifest.json")
			var source=node_for(manifest.nativeDirectory,item[2],item[3])
			for region in source.data.get_regions_active():
				var stem=item[0]+"-"+str(region.location.x)+"-"+str(region.location.y)
				if FileAccess.file_exists(WORK+stem+".height"):push_error("Detail export exists; retain it");quit(1);return
				FileAccess.open(WORK+stem+".height",FileAccess.WRITE).store_buffer(region.get_height_map().get_data())
				FileAccess.open(WORK+stem+".control",FileAccess.WRITE).store_buffer(region.get_control_map().get_data())
			source.free()
		print("SICILY_DETAIL_EXPORTED");quit();return
	if "--export-source" in OS.get_cmdline_user_args():
		if FileAccess.file_exists(WORK+"original-parent.rf"):push_error("Source export exists; retain it");quit(1);return
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(WORK))
		var manifest=read(ORIGINAL);var parent=node_for(manifest.nativeDirectory,100.)
		var image=Image.create(4096,3072,false,Image.FORMAT_RF)
		for region in parent.data.get_regions_active():image.blit_rect(region.get_height_map(),Rect2i(0,0,1024,1024),(region.location-Vector2i(-3,-1))*1024)
		FileAccess.open(WORK+"original-parent.rf",FileAccess.WRITE).store_buffer(image.get_data())
		print("SICILY_PARENT_EXPORTED regions=",parent.data.get_region_count());parent.free();quit();return
	var stage_path=OUT+"stage.json"
	if FileAccess.file_exists(OUT+"manifest.json"):push_error("Completed coast derivative retained");quit(1);return
	if not FileAccess.file_exists(stage_path):push_error("Prepare source coast rasters before native import");quit(1);return
	var stage=read(stage_path);var verify="--verify" in OS.get_cmdline_user_args()
	if verify:stage.sources[OUT+"water-shore-type.res"]=FileAccess.get_sha256(OUT+"water-shore-type.res")
	var checks=0;var maximum=0.;var hashes={}
	for group in stage.groups:
		var directory=OUT+group.id+"/regions";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
		var terrain=node_for(directory,group.spacingMetres,int(group.regionSize))
		if not verify:
			if terrain.data.get_region_count()>0:push_error("Staged native data already exist; cold verify instead");quit(1);return
			for tile in group.tiles:
				var size=int(group.regionSize)
				var height=Image.create_from_data(size,size,false,Image.FORMAT_RF,FileAccess.get_file_as_bytes(WORK+tile.height))
				var control=Image.create_from_data(size,size,false,Image.FORMAT_RF,FileAccess.get_file_as_bytes(WORK+tile.control))
				var region=Terrain3DRegion.new();region.region_size=size;region.location=Vector2i(tile.location[0],tile.location[1])
				var maps:Array[Image]=[height,control,null];region.set_maps(maps);terrain.data.add_region(region,false)
				await process_frame
			terrain.data.update_maps();terrain.data.save_directory(directory)
		else:
			if terrain.data.get_region_count()!=group.tiles.size():push_error("Cold coast native region census mismatch: "+group.id+" expected="+str(group.tiles.size())+" actual="+str(terrain.data.get_region_count()));quit(1);return
			var regions={}
			for region in terrain.data.get_regions_active():regions[region.location]=region
			for tile in group.tiles:
				var region=regions[Vector2i(tile.location[0],tile.location[1])]
				if region.get_height_map().get_data()!=FileAccess.get_file_as_bytes(WORK+tile.height) or region.get_control_map().get_data()!=FileAccess.get_file_as_bytes(WORK+tile.control):push_error("Cold native height/control bytes changed");quit(1);return
				checks+=2
				for sample in tile.samples:
					var actual=terrain.data.get_height(Vector3(sample[0],0,sample[1]))
					if not is_finite(actual):push_error("Cold coast height unavailable");quit(1);return
					maximum=maxf(maximum,absf(actual-sample[2]));checks+=1
			for name in DirAccess.get_files_at(directory):
				if name.ends_with(".res"):hashes[directory+"/"+name]=FileAccess.get_sha256(directory+"/"+name)
			var native_hashes={}
			for name in DirAccess.get_files_at(directory):
				if name.ends_with(".res"):native_hashes[name]=FileAccess.get_sha256(directory+"/"+name)
			var manifest={"schemaVersion":1,"id":group.terrainId,"frameOriginLonLat":[15.305,37.854],"metresPerRenderUnit":1.,"spacingMetres":group.spacingMetres,"nativeRegionSize":group.regionSize,"startMetres":group.startMetres,"imageSize":group.imageSize,"nativeDirectory":directory,"nativeHashes":native_hashes,"sources":stage.sources,"regionCutover":false,"scope":stage.scope}
			var destination=OUT+group.id+"/manifest.json"
			if FileAccess.file_exists(destination):
				if read(destination)!=JSON.parse_string(JSON.stringify(manifest,"",true,true)):push_error("Completed group manifest changed; new revision required");quit(1);return
			else:FileAccess.open(destination,FileAccess.WRITE).store_string(JSON.stringify(manifest,"  ",true,true))
		terrain.free();await process_frame
	if not verify:
		var shore=Image.create_from_data(4096,3072,false,Image.FORMAT_R8,FileAccess.get_file_as_bytes(OUT+"water-shore-type.r8"))
		if ResourceSaver.save(ImageTexture.create_from_image(shore),OUT+"water-shore-type.res")!=OK:push_error("Coastal water response field could not save");quit(1);return
	if verify:
		if maximum>.002:push_error("Native coast import error exceeds tolerance");quit(1);return
		stage["nativeHashesByPath"]=hashes;stage["coldChecks"]=checks;stage["maximumImportErrorMetres"]=maximum
		stage["regionCutover"]=false;stage["status"]="cold_verified_native_coast_candidate"
		FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true))
	print("SICILY_COAST_NATIVE ",JSON.stringify({"verify":verify,"checks":checks,"maximumErrorMetres":maximum,"nativeFiles":hashes.size()}));quit()
