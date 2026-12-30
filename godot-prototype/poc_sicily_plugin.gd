extends Node3D
## Plugin land/ocean inside the ORIGINAL POC world and viewport. No donor world,
## substitute settlement layouts, sibling viewport or hidden reference scene.
const BASE="res://data/terrain3d/sicily-native/island-coast-v2/"
const RUNTIME="res://data/terrain3d/poc-sicily/v49/runtime.json"
const DETAIL_POLICY=preload("res://poc_sicily_detail_policy.gd")
const SCENERY_CONTACTS=preload("res://poc_sicily_scenery_contacts.gd")
var runtime_manifest={}
var water_lod=preload("res://campaign_water_lod.gd").new()
var world
var frame
var coarse:Terrain3D
var fine:Terrain3D
var proxy_camera:Camera3D
var clipmap_focus:Node3D
var italy_focus:Node3D
var factory
var render_space
var vegetation
var italy
var roma
var native_ready=false
var staged=false
var closing=false
var datasets=[]
var active=-1
var window=Vector2i(99999,99999)
var mask:ImageTexture
var grid=Vector4(0,0,1,1)
var fine_rect=Rect2()
var island:Image
var island_texture:Texture2D
var land_texture:Texture2D
var errors=[]
var publications=0
var retained_regions=0
var uploaded_regions=0
var scenery_contact_count=0
var scenery_contact_nodes=0
var max_resident=0
var source_nodes=[]
var neutral_revision=-1
var neutral_publication=-1
var neutral_contact_samples=0
var ownership_bindings={}
var far_water_shader:Shader
var far_water_uniforms=[]
var far_water_stamps={}
func configure(owner):
	world=owner;frame=world.terrain_surface_authority.frame;process_priority=90
	runtime_manifest=JSON.parse_string(FileAccess.get_file_as_string(RUNTIME))
	if not runtime_manifest is Dictionary or runtime_manifest.get("mode")!="development_candidate":push_error("Missing/invalid POC Sicily development manifest");return
	for path in runtime_manifest.bindings:
		if FileAccess.get_sha256(path)!=runtime_manifest.bindings[path]:push_error("POC Sicily candidate binding changed: "+path);return
	island=Image.load_from_file("res://data/terrain3d/sicily-native/sicily-original-land.png");island_texture=ImageTexture.create_from_image(island)
	land_texture=world.base_material.get_shader_parameter("regional_land")
	factory=preload("res://sicily_native_map.gd").new();factory.frame=frame
	proxy_camera=Camera3D.new();proxy_camera.name="TerrainClipmapTracker";proxy_camera.top_level=true;add_child(proxy_camera)
	clipmap_focus=Node3D.new();clipmap_focus.name="SicilyTerrainFocus";clipmap_focus.top_level=true;add_child(clipmap_focus)
	italy_focus=Node3D.new();italy_focus.name="ItalyTerrainFocus";italy_focus.top_level=true;add_child(italy_focus)
	coarse=make_ground("parent",false);fine=make_ground("",true)
	for group in ["taormina","etna","coast"]:
		var manifest=read(group+"/manifest.json");var maps={}
		for name in manifest.nativeHashes:
			var region=load(manifest.nativeDirectory+"/"+name)
			var color=region.get_color_map()
			if color!=null and color.is_compressed():color=color.duplicate();color.decompress()
			maps[region.location]={"height":region.get_height_map(),"control":region.get_control_map(),"color":color}
		var start=manifest.startMetres;var dimensions=manifest.imageSize;var spacing=float(manifest.spacingMetres)
		datasets.append({"id":group,"maps":maps,"size":int(manifest.nativeRegionSize),"spacing":spacing,"rect":Rect2(start[0]+spacing*2.,start[1]+spacing*2.,(dimensions[0]-4)*spacing,(dimensions[1]-4)*spacing)})
	italy=preload("res://poc_italy_ostia.gd").new(self);roma=preload("res://poc_italy_roma.gd").new(self);datasets.append(italy.dataset())
	mask=ImageTexture.create_from_image(Image.create(1,1,false,Image.FORMAT_R8))
	update_fine();sync_camera();staged=true
	var probe=frame.geo_to_local(world.focus.x,world.focus.y)
	print("POC_SURFACE_PROBE ",str(probe)," parent=",coarse.data.get_surface_height(probe)," fine=",fine.data.get_surface_height(probe)," coarse_count=",coarse.data.get_region_count()," fine_count=",fine.data.get_region_count()," spacing=",fine.vertex_spacing," region=",fine.region_size)
	render_space=preload("res://poc_render_space.gd").new(self)
	vegetation=preload("res://poc_sicily_vegetation.gd").new(self)
	var service=world.terrain_surface_authority
	if not service.register_provider("poc-sicily-candidate-v1",self):errors.append(service.last_error);return
	if not service.set_candidate(runtime_manifest.id,runtime_manifest.bounds,runtime_manifest.providerId,FileAccess.get_sha256(RUNTIME),commit_candidate):errors.append(service.last_error);return
	if not italy.register():errors.append(service.last_error);push_error(service.last_error);return
	if not roma.register():errors.append(service.last_error);push_error(service.last_error);return
	italy.bind_shore();italy.bind_detail();ownership_bindings.clear()
	for t in [coarse,fine]:bind_ownership(t.material);bind_ownership(t.ocean_material)
	print("POC_SICILY_PLUGIN_READY original_world=",world.name," original_camera=",world.camera.get_instance_id()," viewport=",world.get_viewport().get_instance_id()," source_nodes_cloned=0")
func read(path):return JSON.parse_string(FileAccess.get_file_as_string(BASE+path))
func commit_candidate():
	native_ready=true;coarse.visible=true;fine.visible=active>=0
	if world.scenery.has_method("realign_existing"):world.scenery.realign_existing()
	world.settlements.signature=""
	return true
func make_ground(group,is_fine):
	var t=Terrain3D.new();t.name="SicilyPluginFine" if is_fine else "SicilyPluginParent";t.top_level=true
	t.collision_mode=0;t.free_editor_textures=false;t.region_size=1024;t.vertex_spacing=8. if is_fine else 100.
	t.mesh_size=96 if is_fine else 256;t.mesh_lods=10;t.tessellation_level=1 if is_fine else 0
	t.material=load("res://demo/data/M_terrain.tres").duplicate(true);t.material.world_background=0;t.material.displacement_scale=0.
	t.assets=factory.make_assets();t.visible=false
	if not group.is_empty():t.data_directory=read(group+"/manifest.json").nativeDirectory
	add_child(t);t.set_camera(proxy_camera);t.clipmap_target=clipmap_focus
	factory.configure_ground(t,false)
	var code=t.material.shader_override.code.replace("if((sicily_fine_active&&in_fine)||(sicily_etna_active&&etna_core))discard;","")
	var shared="""
uniform sampler2D shared_fine_mask:filter_nearest,repeat_disable;
uniform vec4 shared_fine_grid=vec4(0.,0.,1.,1.);
uniform vec4 shared_fine_rect=vec4(0.);
uniform float shared_fine_span=8192.;
bool shared_fine_owns(vec2 p){
 if(any(lessThan(p,shared_fine_rect.xy))||any(greaterThanEqual(p,shared_fine_rect.xy+shared_fine_rect.zw)))return false;
 vec2 q=(floor(p/shared_fine_span)-shared_fine_grid.xy+.5)/shared_fine_grid.zw;
 return all(greaterThanEqual(q,vec2(0.)))&&all(lessThan(q,vec2(1.)))&&texture(shared_fine_mask,q).r>.5;
}
"""
	code=code.replace("shader_type spatial;","shader_type spatial;\n"+shared+FileAccess.get_file_as_string("res://poc_sicily_ownership.gdshaderinc"))
	# Use the actual POC's decorated identity/border functions and textures.
	var political=preload("res://terrain_campaign_ground_shader.gd").decorate('#include "res://political_map.gdshaderinc"',world.cartographic_rollout,false)
	code=code.replace("shader_type spatial;","shader_type spatial;\n"+political)
	var albedo="ALBEDO=sicily_campaign_ground(ALBEDO,v_vertex,w_normal);"
	assert(code.count(albedo)==1,"Native Sicily ground contract changed")
	code=code.replace(albedo,albedo+"vec2 poc_legacy=v_vertex.xz*.001+poc_origin_km;ALBEDO=mix(ALBEDO,political_land_color(poc_geo(poc_legacy),poc_legacy),political_blend*"+str(world.cartographic_rollout.settings.politicalReplacement)+");")
	code=code.replace("void fragment() {","void fragment() {if(!"+("poc_migrated_owns" if is_fine else "poc_sicily_owns")+"(v_vertex.xz*.001+poc_origin_km))discard;if("+("!" if is_fine else "")+"shared_fine_owns(v_vertex.xz))discard;")
	if is_fine:code=preload("res://campaign_fine_support.gd").decorate(code)
	if is_fine:code=preload("res://poc_italy_ostia.gd").decorate(code)
	var shader=Shader.new();shader.code=code;t.material.shader_override=shader
	for name in ["reference_local_ids","reference_sicily_ids","reference_balkans_ids","reference_controller_ids"]:
		var value=world.base_material.get_shader_parameter(name)
		if value!=null:t.material.set_shader_param(name,value)
	t.material.set_shader_param("sicily_fine_active",false);t.material.set_shader_param("sicily_etna_active",false)
	t.ocean_material=make_water(is_fine);t.ocean_vertex_spacing=4.;t.ocean_mesh_size=64;t.ocean_mesh_lods=10;t.ocean_enabled=false
	return t
func make_water(is_fine=false):
	var m=load("res://addons/terrain_3d/extras/shaders/M_ocean.tres").duplicate(true)
	var code=m.shader.code
	var declarations="uniform sampler2D sicily_shore_type:filter_linear,repeat_disable;uniform vec4 sicily_shore_rect;uniform float poc_water_time;float sicily_sand(vec2 p){vec2 q=(p-sicily_shore_rect.xy)/sicily_shore_rect.zw;if(any(lessThan(q,vec2(0.)))||any(greaterThan(q,vec2(1.))))return 0.;return clamp(texture(sicily_shore_type,q).r,0.,1.);}\n"
	code=code.replace("float hash(vec2 p) {",declarations+"float hash(vec2 p) {")
	code=code.replace("return h * 0.1 * height_scale;","return h * 0.1 * height_scale * mix(1.0, 0.15, sicily_sand(pos));")
	code=code.replace("max(20., sea_level + v_vertex.y - terrain_position.y)","max(0.1, sea_level + v_vertex.y - terrain_position.y)")
	code=code.replace("shore_mask * foam_shore_intensity","shore_mask * mix(foam_shore_intensity, 2.6, sicily_sand(UV))")
	var expression=RegEx.new();expression.compile("\\bTIME\\b");code=expression.sub(code,"poc_water_time",true)
	code=code.replace("shader_type spatial;","shader_type spatial;\n"+FileAccess.get_file_as_string("res://poc_sicily_ownership.gdshaderinc"))
	code=code.replace("shader_type spatial;","shader_type spatial;\n"+FileAccess.get_file_as_string("res://political_map.gdshaderinc"))
	var albedo="ALBEDO = mix(ALBEDO, vec3(0.8), foam_mask);"
	assert(code.count(albedo)==1,"Native ocean albedo contract changed")
	code=code.replace(albedo,albedo+"ALBEDO=mix(ALBEDO,political_water_color(0.),political_blend);")
	if is_fine:code=code.replace("shader_type spatial;","shader_type spatial;\n"+FileAccess.get_file_as_string("res://poc_italy_detail.gdshaderinc"))
	code=code.replace("void fragment() {","void fragment() {if(!poc_migrated_owns(v_vertex.xz*.001+poc_origin_km))discard;"+("if(poc_italy_detail_active&&poc_italy_height(v_vertex.xz)>=sea_level)discard;" if is_fine else ""))
	var shader=Shader.new();shader.code=code;m.shader=shader
	m.set_shader_parameter("sea_level",0.);m.set_shader_parameter("visible_depth",18.);m.set_shader_parameter("depth_curve",.5)
	m.set_shader_parameter("sicily_shore_type",load(BASE+"water-shore-type.res"));m.set_shader_parameter("sicily_shore_rect",Vector4(-307200,-102400,409600,307200));bind_ownership(m)
	# Reuse the accepted donor's far-water policy, retaining Sicily ownership.
	water_lod.bind(m)
	water_lod.entries[m.get_instance_id()].flat=make_far_water(water_lod.entries[m.get_instance_id()].flat)
	return m
func make_far_water(flat):
	if far_water_shader!=null:return far_water_shader
	# Retain native ocean clipmap vertices at every zoom. The POC's own fragment
	# shading keeps physical AND political water continuous across ownership.
	var source=FileAccess.get_file_as_string("res://ocean/ocean_surface.gdshader")
	var source_vertex=source.find("void vertex(){");var source_fragment=source.find("void fragment(){")
	var native_vertex=flat.code.find("void vertex() {");var native_fragment=flat.code.find("void fragment(){")
	assert(source_vertex>0 and source_fragment>source_vertex and native_fragment>native_vertex,"Original/native ocean vertex contract changed")
	var prefix=source.substr(0,source_vertex).replace("render_mode world_vertex_coords,","render_mode skip_vertex_transform,")
	var declarations="""
uniform float sea_level=0.;uniform float poc_water_time=0.;
uniform float _mesh_size=32.;uniform float _subdiv=1.;
uniform float _vertex_spacing=1.;uniform float _vertex_density=1.;
uniform vec3 _target_pos=vec3(0.);uniform vec3 _light_direction=vec3(0.);uniform vec3 _light_color=vec3(1.);
varying vec3 v_vertex;
"""+FileAccess.get_file_as_string("res://poc_sicily_ownership.gdshaderinc")+"\n"
	var vertex=flat.code.substr(native_vertex,native_fragment-native_vertex)
	vertex=vertex.replace("v_vertex.y=sea_level;","v_vertex.y=sea_level;world_pos=v_vertex*.001+vec3(poc_origin_km.x,0.,poc_origin_km.y);wave_height=0.;")
	var fragment=source.substr(source_fragment)
	var ray=RegEx.new();ray.compile("vec3 sea_position=[^;]+;")
	var found=ray.search(fragment);assert(found!=null,"Original ocean sea-ray contract changed")
	fragment=fragment.replace(found.get_string(),found.get_string()+"sea_position=sea_position*.001+vec3(poc_origin_km.x,0.,poc_origin_km.y);if(!poc_migrated_owns(sea_position.xz))discard;")
	# Distant legacy standing-wave rings are too broad for this map scale.
	# Near wash remains the native demo ocean's sandy/rocky response.
	var contact="float contact=campaign_coast_foam(coast_contact,water_time*animation_speed);"
	assert(fragment.count(contact)==1,"Original distant coast-foam contract changed")
	fragment=fragment.replace(contact,"float contact=0.;")
	far_water_shader=Shader.new();far_water_shader.code=prefix+declarations+vertex+fragment
	for uniform in far_water_shader.get_shader_uniform_list():
		if not uniform.name.begins_with("_") and not uniform.name.begins_with("poc_") and uniform.name!="sea_level":far_water_uniforms.append(uniform.name)
	return far_water_shader
func sync_far_water():
	if not water_lod.distant and not italy.active():return
	var values={}
	for key in far_water_uniforms:
		var value=world.water_material.get_shader_parameter(key)
		if value!=null:values[key]=value
	# The source background's patch hole is filled by its separate wave mesh.
	# The native clipmap covers that space itself and must not inherit the hole.
	values["patch_active"]=false;values["render_patch"]=false
	for t in ([coarse,fine] if water_lod.distant else [fine]):
		var m=t.ocean_material;var stamp=far_water_stamps.get(m.get_instance_id(),{})
		for key in values:
			if not stamp.has(key) or stamp[key]!=values[key]:
				m.set_shader_parameter(key,values[key]);var value=values[key]
				stamp[key]=value.duplicate(true) if value is Array or value is Dictionary else value
		far_water_stamps[m.get_instance_id()]=stamp;bind_ownership(m)
func bind_ownership(material):
	if material is ShaderMaterial:
		var id=material.get_instance_id()
		var italy_rect=italy.shader_rect() if italy!=null else Vector4.ZERO
		var roma_rect=roma.shader_rect() if roma!=null else Vector4.ZERO
		# Restoring a water shader's parameters can clear its footprints without
		# changing shader identity or republishing the shared native atlas.
		if ownership_bindings.has(id) and ownership_bindings[id].material.get_ref()==material and ownership_bindings[id].shader==material.shader and ownership_bindings[id].publication==publications and material.get_shader_parameter("poc_italy_rect")==italy_rect and material.get_shader_parameter("poc_roma_rect")==roma_rect:return
		if not "poc_sicily_island" in material.shader.code:return
		material.set_shader_parameter("poc_sicily_island",island_texture);material.set_shader_parameter("poc_legacy_land",land_texture);material.set_shader_parameter("poc_origin_km",Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1]))
		material.set_shader_parameter("poc_italy_rect",italy_rect)
		material.set_shader_parameter("poc_roma_rect",roma_rect)
		ownership_bindings[id]={"material":weakref(material),"shader":material.shader,"publication":publications}
	else:
		material.set_shader_param("poc_sicily_island",island_texture);material.set_shader_param("poc_legacy_land",land_texture);material.set_shader_param("poc_origin_km",Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1]))
		material.set_shader_param("poc_italy_rect",italy.shader_rect() if italy!=null else Vector4.ZERO)
		material.set_shader_param("poc_roma_rect",roma.shader_rect() if roma!=null else Vector4.ZERO)
func owns_ground(lon,lat):return owns(lon,lat) or (italy!=null and italy.owns(lon,lat)) or (roma!=null and roma.owns(lon,lat))
func recontact_scope(lon,lat):return owns(lon,lat) or (italy!=null and italy.contains(lon,lat)) or (roma!=null and roma.contains(lon,lat))
func prune_ownership_bindings():
	for id in ownership_bindings.keys():
		if ownership_bindings[id].material.get_ref()==null:ownership_bindings.erase(id)
func owns(lon,lat):
	if not native_ready or closing or lon<12. or lon>=15.8 or lat<36.4 or lat>=38.35:return false
	if lon<15.3 or lat<37.9:return true
	# Match nearest/clamped GPU texture sampling, including endpoint dimensions.
	var x=floori((lon-11.8)/4.*island.get_width());var y=floori((38.6-lat)/2.2*island.get_height())
	for dy in range(-2,3):
		for dx in range(-2,3):
			var point=Vector2i(x+dx,y+dy)
			if Rect2i(Vector2i.ZERO,island.get_size()).has_point(point) and island.get_pixelv(point).r>.5:return true
	var land=world.regional_land
	return not land.get_pixel(clampi(floori((lon-6.)/14.*land.get_width()),0,land.get_width()-1),clampi(floori((49.-lat)/14.*land.get_height()),0,land.get_height()-1)).r>.5
func is_ready():return staged and not closing and is_instance_valid(coarse) and coarse.data.get_region_count()>0
func can_use_frame(candidate):return candidate==frame
func sample_surface(lon,lat,include_normal=false):
	if not is_ready():return {"status":"unavailable"}
	if italy!=null and italy.owns(lon,lat):return italy.sample_surface(lon,lat,include_normal)
	if roma!=null and roma.owns(lon,lat):return roma.sample_surface(lon,lat,include_normal)
	var p=frame.geo_to_local(lon,lat);var t=fine if active>=0 and fine_rect.has_point(Vector2(p.x,p.z)) and fine.data.has_regionp(p) else coarse
	var h=t.data.get_surface_height(p)
	if not is_finite(h) and t==fine:t=coarse;h=t.data.get_surface_height(p)
	if not is_finite(h):return {"status":"out_of_coverage"}
	return {"status":"ready","elevation_metres":h,"land_or_water":"land" if h>=0. else "water","normal_local":t.data.get_normal(p) if include_normal else null}
func sync_camera():
	var pose=world.camera.global_transform;pose.origin=frame.legacy_to_local(pose.origin);proxy_camera.global_transform=pose
	proxy_camera.fov=world.camera.fov;proxy_camera.near=world.camera.near*1000.;proxy_camera.far=world.camera.far*1000.
	# The real camera remains the render/light camera. Keep terrain clipmaps on
	# the viewed geography instead of kilometres behind it at strategy zoom.
	var bounds=runtime_manifest.bounds
	clipmap_focus.global_position=frame.geo_to_local(clampf(world.focus.x,bounds.west,bounds.east),clampf(world.focus.y,bounds.south,bounds.north))
	italy_focus.global_position=frame.geo_to_local(world.focus.x,world.focus.y)
	var italy_view=italy!=null and (italy.contains(world.focus.x,world.focus.y) or italy.active() or (roma!=null and roma.contains(world.focus.x,world.focus.y)))
	if italy_view:
		var d=datasets[active] if active>=0 and italy.active() else {"rect":roma.source.rect if roma!=null and roma.contains(world.focus.x,world.focus.y) else italy.rect}
		italy_focus.global_position=DETAIL_POLICY.focus_position(d,italy_focus.global_position)
	var focus_node=italy_focus if italy_view else clipmap_focus
	if fine.clipmap_target!=focus_node:fine.clipmap_target=focus_node
func select_dataset(point):
	return DETAIL_POLICY.choose(datasets,point,active,window).index
func window_origin(d,p):
	return DETAIL_POLICY.window_origin(d,p,window if active>=0 and datasets[active]==d else DETAIL_POLICY.EMPTY)
func clear_fine():
	for region in fine.data.get_regions_active():
		for mesh_id in fine.assets.get_mesh_count():fine.instancer.clear_by_region(region,mesh_id)
		fine.data.remove_regionl(region.location,false);region.clear();region.set_deleted(true)
	fine.data.update_maps()
func update_fine():
	if datasets.is_empty():return
	var p=frame.geo_to_local(world.focus.x,world.focus.y);var choice=DETAIL_POLICY.choose_in_view(datasets,p,active,window,proxy_camera);var selected=choice.index
	var next=choice.window
	if selected==active and next==window:return
	var same_dataset=active==selected and active>=0
	var wanted=DETAIL_POLICY.cells(datasets[selected],next) if selected>=0 else []
	# Retire only outgoing cells. Upload once after the complete CPU transaction;
	# never publish an empty intermediate fine atlas to the renderer.
	for region in fine.data.get_regions_active():
		if same_dataset and wanted.has(region.location):retained_regions+=1;continue
		for mesh_id in fine.assets.get_mesh_count():fine.instancer.clear_by_region(region,mesh_id)
		fine.data.remove_regionl(region.location,false);region.clear();region.set_deleted(true)
	active=selected;window=next
	var shape=DETAIL_POLICY.window_shape(datasets[active]) if active>=0 else Vector2i(2,2)
	var image=Image.create(shape.x,shape.y,false,Image.FORMAT_R8);fine_rect=Rect2()
	if active>=0:
		var d=datasets[active]
		if fine.region_size!=d.size:fine.change_region_size(d.size)
		fine.vertex_spacing=d.spacing
		fine_rect=d.rect
		for y in shape.y:
			for x in shape.x:
				var loc=window+Vector2i(x,y)
				if not d.maps.has(loc):continue
				if same_dataset and fine.data.has_region(loc):image.set_pixel(x,y,Color.WHITE);continue
				var source=d.maps[loc];var color=source.color
				if color==null or color.is_empty():color=Image.create(d.size,d.size,false,Image.FORMAT_RGBA8);color.fill(Color(1,1,1,.5))
				var region=Terrain3DRegion.new();region.region_size=d.size;region.location=loc
				var maps:Array[Image]=[source.height,source.control,color];region.set_maps(maps);fine.data.add_region(region,false);image.set_pixel(x,y,Color.WHITE);uploaded_regions+=1
		grid=Vector4(window.x,window.y,shape.x,shape.y)
	fine.data.update_maps()
	mask=ImageTexture.create_from_image(image);publications+=1;max_resident=maxi(max_resident,fine.data.get_region_count())
	for t in [coarse,fine]:
		t.material.set_shader_param("shared_fine_mask",mask);t.material.set_shader_param("shared_fine_grid",grid)
		t.material.set_shader_param("shared_fine_rect",Vector4(fine_rect.position.x,fine_rect.position.y,fine_rect.size.x,fine_rect.size.y))
		t.material.set_shader_param("shared_fine_span",datasets[active].size*datasets[active].spacing if active>=0 else 8192.)
		bind_ownership(t.material)
	if active>=0:preload("res://campaign_fine_support.gd").bind(fine,coarse)
	if native_ready:
		italy.bind_shore();italy.bind_detail()
		world.terrain_surface_authority.publication_revision+=1;world.terrain_surface_authority.notify({"west":12.,"south":36.4,"east":15.8,"north":42.},"candidate_detail",publications)
		var contact=SCENERY_CONTACTS.recontact(world,Callable(self,"recontact_scope"))
		if contact.ok:
			scenery_contact_count+=contact.contacts;scenery_contact_nodes+=contact.changed.size()
			if vegetation!=null:vegetation.recontact_cached(contact.changed)
		else:errors.append(contact.error);push_error(contact.error)
		# The original neutral producer caches by resident tile names. A native
		# detail publication can change heights without changing those names.
		for node in world.settlements.nodes.values():
			var anchor=node.get_meta("anchor",null)
			if anchor is Vector2 and recontact_scope(anchor.x,anchor.y):node.set_meta("terrain","poc-native-revision-"+str(publications))
		world.settlements.signature=""
		world.recontact_catana()
	if proxy_camera!=null:sync_camera()
func _process(_delta):
	if not native_ready or closing:return
	sync_camera();update_fine()
	if italy.active():
		fine.material.set_shader_param("poc_italy_material_camera_km",world.distance);fine.material.set_shader_param("camera_distance",world.distance)
	recontact_neutral()
	if vegetation!=null:vegetation.tick()
	# The camera can move outside Sicily while its coast remains in view. Keep
	# the native ocean over the whole ownership envelope, including overview.
	# Quantized spacing avoids rebuilding the clipmap for tiny camera changes;
	# the demo's fragment wave normals retain their world-space detail.
	var p=proxy_camera.global_position;var radius=Vector2(p.x,p.z).length()+450000.;var size=64
	# This installed native setter caps spacing at 100 m. Grow the supported
	# mesh size first so overview coverage never relies on a rejected value.
	while size<256 and radius>size*256.*64.:size*=2
	var needed=radius/(size*256.);var spacing=4.
	while spacing<needed:spacing*=2.
	spacing=minf(spacing,100.)
	if coarse.ocean_mesh_size!=size:coarse.ocean_mesh_size=size
	if coarse.ocean_vertex_spacing!=spacing:coarse.ocean_vertex_spacing=spacing
	italy.sync_water_mode()
	var was_distant=water_lod.distant;water_lod.update(world.distance)
	if was_distant!=water_lod.distant:far_water_stamps.clear();italy.bind_shore();italy.bind_detail()
	sync_far_water()
	# Focus-centred geometry has no zoom-dependent mesh rebuild or terrain LOD
	# origin jump at 300 km. The parent remains resident over the whole island.
	var landmark=active>=0 and datasets[active].id=="etna"
	for t in [coarse,fine]:
		var protect=landmark or (t==fine and active>=0 and datasets[active].id=="taormina")
		t.material.set_shader_param("auto_height_reduction",.05 if protect else 0.);t.material.set_shader_param("auto_slope",.45 if protect else 1./.6)
		t.ocean_material.set_shader_parameter("poc_water_time",world.water_time)
		bind_ownership(t.ocean_material)
	fine.visible=active>=0
	# Distant water uses the full-envelope parent clipmap even while the coast
	# retains fine land. Its physical/chart shader does not need fine height maps.
	var fine_ocean=active>=0 and not landmark and not water_lod.distant and fine.data.has_regionp(frame.geo_to_local(world.focus.x,world.focus.y))
	fine.ocean_enabled=fine_ocean;coarse.ocean_enabled=not fine_ocean
func recontact_neutral():
	# A fine publication may happen while the original asynchronous producer is
	# suspended. Its later upload can supersede the earlier cache invalidation.
	# Recontact the SAME completed nodes/instance buffers after producer revision
	# changes; preserve instance identity, X/Z, basis, tint and original layout.
	var source=world.settlements
	if source.busy:return
	var revision=source.source_revision()
	if revision<0 or (revision==neutral_revision and publications==neutral_publication):return
	source.actor_revision.begin()
	for node in source.nodes.values():
		var anchor=node.get_meta("anchor",Vector2.ZERO)
		if not owns(anchor.x,anchor.y):continue
		var mm=node.multimesh
		for i in mm.instance_count:
			var pose=mm.get_instance_transform(i)
			if pose.basis.determinant()==0.:continue
			var geo=world.unproject(pose.origin);var sample=world.terrain_surface_authority.sample_surface(geo.x,geo.y)
			if sample.status!="ready":continue
			pose.origin.y=sample.elevation_metres*.001;mm.set_instance_transform(i,pose);neutral_contact_samples+=1
		var label=node.get_meta("label") if node.has_meta("label") else null
		if is_instance_valid(label):
			var height=world.elevation(anchor.x,anchor.y)
			label.position.y=height;label.set_meta("ground_height",height)
	source.actor_revision.end()
	neutral_revision=source.source_revision();neutral_publication=publications
func snapshot():return {"native_ready":native_ready,"entry":"original campaign_boot/world.tscn","originalWorld":world.get_instance_id(),"originalCamera":world.camera.get_instance_id(),"sameViewport":coarse.get_viewport()==world.get_viewport(),"worldVisible":world.visible,"sourceCameraCurrent":world.camera.current,"actorNodesCloned":0,"fineSource":datasets[active].id if active>=0 else "","fineResident":fine.data.get_region_count(),"maximumFineResident":max_resident,"publications":publications,"errors":errors,"renderSpace":render_space.snapshot() if render_space!=null else {},"authority":world.terrain_surface_authority.snapshot(),"regionComplete":runtime_manifest.regionalImplementationComplete,"userApproved":false}
func shutdown():
	closing=true;set_process(false)
	if vegetation!=null:vegetation.shutdown();vegetation=null
	if render_space!=null:render_space.close();render_space=null
	coarse.ocean_enabled=false;fine.ocean_enabled=false;clear_fine()
	coarse.assets.mesh_list=[];fine.assets.mesh_list=[]
	await get_tree().process_frame;await get_tree().process_frame
func _exit_tree():
	if vegetation!=null:vegetation.shutdown();vegetation=null
	if render_space!=null:render_space.close();render_space=null
	if factory!=null:factory.free();factory=null
