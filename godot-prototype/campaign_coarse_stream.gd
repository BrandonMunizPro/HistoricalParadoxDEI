extends "res://campaign_fine_stream.gd"
## Shared coarse ground. Source-native raster regions stay unchanged; only the
## active source owns GPU maps. Inactive source images live in the bounded cache.
func configure(owner):
	super.configure(owner);terrain.name="SharedNativeCoarseGround"
func install_mask(_material,_discard_owned):pass
func adopt(view):
	var source=view.parent_terrain;var maps={};var parameters={}
	for key in source.material.get("_shader_parameters"):
		var value=source.material.get_shader_param(key)
		if value!=null:parameters[key]=value
	for region in source.data.get_regions_active():
		var color=region.get_color_map()
		if color==null or color.is_empty():color=region.get_active_color_map()
		if color!=null and color.is_compressed():color=color.duplicate();color.decompress()
		maps[region.location]={"height":region.get_height_map(),"control":region.get_control_map(),"color":color}
	var dataset={"manifest":view.parent_manifest,"maps":maps,"parameters":parameters,"size":int(source.region_size),"spacing":float(source.vertex_spacing),"material":source.material.duplicate(false),"assets":source.assets.duplicate(false),"ocean":source.ocean_material,"meshSize":source.mesh_size,"lods":source.mesh_lods,"tessellation":source.tessellation_level,"oceanSpacing":source.ocean_vertex_spacing,"oceanSize":source.ocean_mesh_size,"oceanLods":source.ocean_mesh_lods,"texels":maps.size()*int(source.region_size)*int(source.region_size)}
	view.parent_terrain=terrain
	if view.terrain==source:view.terrain=terrain
	source.free();profile.retiredSourceTerrains+=1
	activate(dataset);return dataset
func activate(dataset):
	datasets=[dataset];select_dataset(0)
	var began=Time.get_ticks_msec()
	for location in dataset.maps:
		var source=dataset.maps[location];var region=Terrain3DRegion.new();region.region_size=tile_size;region.location=location
		var maps:Array[Image]=[source.height,source.control,source.color];region.set_maps(maps);terrain.data.add_region(region,false)
	terrain.data.update_maps()
	profile.publications+=1;profile.publicationMs.append(Time.get_ticks_msec()-began);profile.maxResidentTiles=maxi(profile.maxResidentTiles,dataset.maps.size());profile.maxResidentTexels=maxi(profile.maxResidentTexels,dataset.texels)
func snapshot():return {"terrainId":terrain.get_instance_id(),"residentTiles":terrain.data.get_region_count() if terrain.is_inside_tree() else 0,"profile":profile.duplicate(true),"scope":"Persistent coarse terrain with one active native source. CPU source images are retained only by the bounded regional cache; cold scene loading remains."}
