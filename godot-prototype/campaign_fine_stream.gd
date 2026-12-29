extends Node3D
## A host-owned fine Terrain3D, retained across regional scenery changes. Native
## source regions are selected in memory; no terrain assets are rebuilt on disk.
const WINDOW=2
var tile_size=2048
var renderer
var terrain:Terrain3D
var view_ref:WeakRef
var datasets=[]
var active=-1
var worker:Thread
var requested_center=Vector2i(100000,100000)
var published_center=Vector2i(100000,100000)
var pending={}
var revision=0
var mask:ImageTexture
var grid=Vector4.ZERO
var closing=false
var cancelled=false
var mutex=Mutex.new()
var support_binding=[]
var profile={"publications":0,"maxResidentTiles":0,"sourceTexels":0,"maxResidentTexels":0,"workerMs":[],"publicationMs":[],"retiredSourceTerrains":0}
func configure(owner):
	renderer=owner;terrain=Terrain3D.new();terrain.name="SharedNativeFineGround";terrain.region_size=tile_size;terrain.collision_mode=0;terrain.free_editor_textures=false;terrain.visible=false;terrain.ocean_enabled=false
func install_mask(material,discard_owned):
	var code=material.shader_override.code
	if "bool shared_fine_owns" in code:return
	if not discard_owned:code=preload("res://campaign_fine_support.gd").decorate(code)
	var function="\nuniform sampler2D shared_fine_mask:filter_nearest,repeat_disable;uniform vec4 shared_fine_grid;uniform vec4 shared_fine_rect;uniform float shared_fine_span=2048.;bool shared_fine_owns(vec2 p){if(any(lessThan(p,shared_fine_rect.xy))||any(greaterThanEqual(p,shared_fine_rect.xy+shared_fine_rect.zw)))return false;vec2 q=(floor(p/shared_fine_span)-shared_fine_grid.xy+.5)/shared_fine_grid.zw;return all(greaterThanEqual(q,vec2(0.)))&&all(lessThan(q,vec2(1.)))&&texture(shared_fine_mask,q).r>.5;}\n"
	code=code.replace("shader_type spatial;","shader_type spatial;"+function)
	var pattern=RegEx.new();pattern.compile("void fragment\\(\\)\\s*\\{")
	var found=pattern.search(code)
	assert(found!=null,"Native fragment entry changed")
	code=code.replace(found.get_string(),found.get_string()+"if("+("" if discard_owned else "!")+"shared_fine_owns(v_vertex.xz))discard;")
	var shader=Shader.new();shader.code=code;material.shader_override=shader
func bind_view(view):
	view_ref=weakref(view);datasets.clear();active=-1;closing=false;cancelled=false
	var nodes=[];var manifests=[]
	if view.get("patch_nodes")!=null:
		nodes=view.patch_nodes.duplicate();manifests=view.patches.duplicate(true)
	else:
		if view.terrain!=view.parent_terrain:nodes.append(view.terrain);manifests.append(view.fine_manifest)
		if is_instance_valid(view.etna_terrain):nodes.append(view.etna_terrain);manifests.append(view.etna_manifest)
	for i in nodes.size():
		var node=nodes[i];var m=manifests[i];var maps={};var texels=0;var parameters={}
		# This plugin's detached Resource.duplicate() loses live shader uniform
		# values. Capture them while the accepted source still owns its RID.
		for key in node.material.get("_shader_parameters"):
			var value=node.material.get_shader_param(key)
			if value!=null:parameters[key]=value
		for region in node.data.get_regions_active():
			var color=region.get_color_map()
			if color==null or color.is_empty():color=region.get_active_color_map()
			if color!=null and color.is_compressed():color=color.duplicate();color.decompress()
			maps[region.location]={"height":region.get_height_map(),"control":region.get_control_map(),"color":color};texels+=region.region_size*region.region_size
		var rect=m.get("ownershipRectMetres",[m.startMetres[0]+m.spacingMetres*2.,m.startMetres[1]+m.spacingMetres*2.,m.imageSize[0]*m.spacingMetres-4.*m.spacingMetres,m.imageSize[1]*m.spacingMetres-4.*m.spacingMetres])
		if view.get("patch_nodes")==null:
			var actual=view.fine_rect if i==0 else view.etna_rect;rect=[actual.position.x,actual.position.y,actual.size.x,actual.size.y]
		datasets.append({"manifest":m,"rect":Rect2(rect[0],rect[1],rect[2],rect[3]),"maps":maps,"parameters":parameters,"size":int(node.region_size),"spacing":float(node.vertex_spacing),"material":node.material.duplicate(false),"assets":node.assets.duplicate(false),"ocean":node.ocean_material,"meshSize":node.mesh_size,"lods":node.mesh_lods,"tessellation":node.tessellation_level,"oceanSpacing":node.ocean_vertex_spacing,"oceanSize":node.ocean_mesh_size,"oceanLods":node.ocean_mesh_lods,"texels":texels})
	# Only the shared fine node survives. Source actors retain their identity and
	# refer through a facade to resident fine tiles or the actual coarse parent.
	if view.get("patch_nodes")!=null:
		for i in view.patch_nodes.size():view.patch_nodes[i]=terrain
	else:
		if view.terrain!=view.parent_terrain:view.terrain=terrain
		if is_instance_valid(view.etna_terrain):view.etna_terrain=terrain
	for node in nodes:node.free();profile.retiredSourceTerrains+=1
	var coast=view.get("campaign_coastal_dataset")
	if coast is Dictionary and not coast.is_empty():datasets.append(coast)
	install_mask(view.parent_terrain.material,true)
	view.detail_world.native_trees.shutdown()
	view.detail_world.sicily_view_ref=weakref(make_facade(view))
	view.detail_world.native_trees=preload("res://campaign_fine_trees.gd").new(view.detail_world)
	if not datasets.is_empty():
		var point=view.frame.geo_to_local(renderer.world.focus.x,renderer.world.focus.y)
		var selected=pick_dataset(point,renderer.world.distance*1000.)
		select_dataset(maxi(0,selected))
		if selected<0:active=-1
var facade
func make_facade(view):facade=preload("res://campaign_fine_view.gd").new(view,self);return facade
func pick_dataset(point,distance):
	for i in datasets.size():
		var limit=120000. if "etna" in str(datasets[i].manifest.id) else 12000.
		if distance>=limit or not datasets[i].rect.has_point(Vector2(point.x,point.z)):continue
		if datasets[i].get("sparseCoast",false):
			var origin=window_origin(datasets[i],point);var found=false
			for y in WINDOW:
				for x in WINDOW:
					if datasets[i].maps.has(origin+Vector2i(x,y)):found=true
			if not found:continue
		return i
	return -1
func clear_tiles():
	if terrain.is_inside_tree():
		for region in terrain.data.get_regions_active():retire_region(region)
		terrain.data.update_maps()
	mask=null;grid=Vector4.ZERO;published_center=Vector2i(100000,100000);requested_center=published_center
func retire_region(region):
	# Retire native instance batches while their region and mesh assets still
	# exist. Removing the raster first leaves clipmap instance RIDs stranded.
	for mesh_id in terrain.assets.get_mesh_count():terrain.instancer.clear_by_region(region,mesh_id)
	terrain.data.remove_regionl(region.location,false)
	# Terrain3D keeps deleted region records. Release their maps/instances so
	# travelling does not retain a second CPU copy of every retired tile.
	region.clear();region.set_deleted(true)
func select_dataset(index):
	clear_tiles();active=index;revision+=1;support_binding=[]
	if index<0:return
	terrain.ocean_enabled=false
	var d=datasets[index];tile_size=d.size;terrain.region_size=tile_size;terrain.vertex_spacing=d.spacing
	if not terrain.is_inside_tree():terrain.assets=d.assets.duplicate(false);terrain.material=d.material.duplicate(false)
	else:
		# Keep plugin-owned render resource containers alive. Replacing them on
		# a live node invalidates material RIDs used by existing clipmap meshes;
		# re-entering the tree is also unsupported by this plugin build.
		terrain.assets.texture_list=d.assets.texture_list;terrain.assets.mesh_list=d.assets.mesh_list
		for property in ClassDB.class_get_property_list("Terrain3DMaterial",true):
			if property.usage&PROPERTY_USAGE_STORAGE and property.name!="_shader_parameters":terrain.material.set(property.name,d.material.get(property.name))
	terrain.mesh_size=d.meshSize;terrain.mesh_lods=d.lods;terrain.tessellation_level=d.tessellation
	# Landmark datasets intentionally have no ocean. Keep the valid existing
	# ocean resource detached and let their native parent retain water ownership.
	if d.ocean!=null:
		terrain.ocean_material=d.ocean;terrain.ocean_vertex_spacing=d.oceanSpacing;terrain.ocean_mesh_size=d.oceanSize;terrain.ocean_mesh_lods=d.oceanLods
	if not terrain.is_inside_tree():add_child(terrain);terrain.set_camera(renderer.native_camera)
	# region_size is an editor-facing property; the runtime data grid must be
	# changed with the plugin API before adding native source regions.
	if terrain.region_size!=tile_size:terrain.change_region_size(tile_size)
	terrain.set_meta("native_modes_bound",true);install_mask(terrain.material,false);profile.sourceTexels=d.texels
	if renderer.features!=null:
		if not "native_mode_adapter" in terrain.material.shader_override.code:
			var shader=Shader.new();shader.code=renderer.features.shader_code(terrain.material.shader_override.code,"v_vertex");terrain.material.shader_override=shader
		renderer.features.bind_terrain(terrain)
	for key in d.parameters:terrain.material.set_shader_param(key,d.parameters[key])
func tick():
	var view=view_ref.get_ref() if view_ref!=null else null
	if view==null or closing:return
	poll_worker()
	if worker==null:
		var selected=pick_dataset(view.focus,view.distance)
		if selected!=active:select_dataset(selected)
		if active>=0:
			var center=window_origin(datasets[active],view.focus)
			if center!=requested_center:
				requested_center=center;worker=Thread.new();cancelled=false
				if worker.start(build_window.bind(datasets[active],center))!=OK:worker=null
	apply_ownership()
func window_origin(dataset,point):
	var span=dataset.size*dataset.spacing
	var wanted=Vector2i(floori(point.x/span-.5),floori(point.z/span-.5))
	var low=Vector2i(100000,100000);var high=-low
	for location in dataset.maps:low=low.min(location);high=high.max(location)
	if dataset.maps.is_empty():return wanted
	# Keep the bounded window inside the available raster. In particular Etna's
	# entire 2x2 source fits: dropping its outer column cuts through unblended
	# interior relief instead of using the source's authored parent transition.
	return Vector2i(clampi(wanted.x,low.x,maxi(low.x,high.x-WINDOW+1)),clampi(wanted.y,low.y,maxi(low.y,high.y-WINDOW+1)))
func is_cancelled():mutex.lock();var value=cancelled;mutex.unlock();return value
func build_window(dataset,center):
	var began=Time.get_ticks_msec();var tiles=[]
	for y in range(center.y,center.y+WINDOW):
		for x in range(center.x,center.x+WINDOW):
			if is_cancelled():return {"cancelled":true}
			var location=Vector2i(x,y);var key=location
			if not dataset.maps.has(key):continue
			var source=dataset.maps[key];var height=source.height;var control=source.control;var color=source.color
			if color==null or color.is_empty():color=Image.create(dataset.size,dataset.size,false,Image.FORMAT_RGBA8);color.fill(Color(1,1,1,.5))
			tiles.append({"location":location,"height":height,"control":control,"color":color})
	return {"center":center,"tiles":tiles,"elapsedMs":Time.get_ticks_msec()-began}
func poll_worker():
	if worker==null or worker.is_alive():return
	var packet=worker.wait_to_finish();worker=null
	if closing or packet.get("cancelled",false):return
	var began=Time.get_ticks_msec();var wanted={}
	var view=view_ref.get_ref();view.detail_world.native_trees.restore()
	for tile in packet.tiles:wanted[tile.location]=true
	for region in terrain.data.get_regions_active():
		if not wanted.has(region.location):retire_region(region)
	for tile in packet.tiles:
		if terrain.data.has_region(tile.location):continue
		var region=Terrain3DRegion.new();region.region_size=tile_size;region.location=tile.location
		var maps:Array[Image]=[tile.height,tile.control,tile.color];region.set_maps(maps);terrain.data.add_region(region,false)
	terrain.data.update_maps();published_center=packet.center
	var size=WINDOW;var image=Image.create(size,size,false,Image.FORMAT_R8);var low=published_center
	for location in wanted:image.set_pixelv(location-low,Color.WHITE)
	mask=ImageTexture.create_from_image(image);grid=Vector4(low.x,low.y,size,size);revision+=1
	profile.publications+=1;profile.maxResidentTiles=maxi(profile.maxResidentTiles,wanted.size());profile.maxResidentTexels=maxi(profile.maxResidentTexels,wanted.size()*tile_size*tile_size);profile.workerMs.append(packet.elapsedMs);profile.publicationMs.append(Time.get_ticks_msec()-began)
	if view.detail_world.scenery.has_method("realign_existing"):view.detail_world.scenery.realign_existing()
func apply_ownership():
	var view=view_ref.get_ref();var valid=active>=0 and mask!=null
	if valid:
		var parent=view.parent_terrain
		var binding=[terrain.material.get_shader_rid(),parent.data.get_height_maps_rid(),renderer.coarse_stream.profile.publications]
		if binding!=support_binding:
			preload("res://campaign_fine_support.gd").bind(terrain,parent);support_binding=binding
	terrain.visible=valid;terrain.ocean_enabled=valid and datasets[active].ocean!=null and owns(view.focus);view.parent_terrain.ocean_enabled=not terrain.ocean_enabled
	# Disable the old whole-patch cutouts; only published shared tiles own detail.
	view.parent_terrain.material.set_shader_param("native_patch_rects",PackedVector4Array([Vector4.ZERO,Vector4.ZERO,Vector4.ZERO,Vector4.ZERO]))
	view.parent_terrain.material.set_shader_param("sicily_fine_active",false);view.parent_terrain.material.set_shader_param("sicily_etna_active",false)
	var blank=Image.create(1,1,false,Image.FORMAT_R8);var texture=mask if valid else ImageTexture.create_from_image(blank)
	for material in [view.parent_terrain.material,terrain.material]:
		if material==null:continue
		material.set_shader_param("shared_fine_mask",texture);material.set_shader_param("shared_fine_grid",grid if valid else Vector4(0,0,1,1));material.set_shader_param("shared_fine_span",tile_size*datasets[active].spacing if active>=0 else 2048.)
		var rect=datasets[active].rect if active>=0 else Rect2();material.set_shader_param("shared_fine_rect",Vector4(rect.position.x,rect.position.y,rect.size.x,rect.size.y))
func owns(point):
	if active<0 or mask==null:return false
	var span=tile_size*datasets[active].spacing;var location=Vector2i(floori(point.x/span),floori(point.z/span))
	return datasets[active].rect.has_point(Vector2(point.x,point.z)) and terrain.data.has_region(location)
func retain_source():return {"datasets":datasets.duplicate(),"facade":facade}
func resume_view(view,state):
	view_ref=weakref(view);datasets=state.datasets.duplicate();facade=state.facade;active=-1;closing=false;cancelled=false
	install_mask(view.parent_terrain.material,true)
	if not datasets.is_empty():
		var point=view.frame.geo_to_local(renderer.world.focus.x,renderer.world.focus.y);var selected=pick_dataset(point,renderer.world.distance*1000.)
		select_dataset(maxi(0,selected))
		if selected<0:active=-1
func prepare_close():
	closing=true;terrain.visible=false;terrain.ocean_enabled=false;mutex.lock();cancelled=true;mutex.unlock()
	while worker!=null and worker.is_alive():await get_tree().process_frame
	if worker!=null:worker.wait_to_finish();worker=null
	if terrain.is_inside_tree():RenderingServer.material_set_param(terrain.material.get_material_rid(),"shared_parent_heights",RID())
	clear_tiles();datasets.clear();facade=null;active=-1;view_ref=null;support_binding=[]
func snapshot():return {"terrainId":terrain.get_instance_id(),"residentTiles":terrain.data.get_region_count() if terrain.is_inside_tree() else 0,"activeSource":datasets[active].manifest.id if active>=0 else "","revision":revision,"workerPending":worker!=null,"profile":profile.duplicate(true),"scope":"Bounded fine raster tiles in the persistent native terrain; coarse regional/scenery scene loading remains."}
func _exit_tree():
	if is_instance_valid(terrain) and terrain.get_parent()==null:terrain.free()
