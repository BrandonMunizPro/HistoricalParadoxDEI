extends "res://world.gd"
## Original Sicily presentation systems, rendered in the native metre frame.
## This private consumer does not boot a second campaign or publish regions.
class PhysicalView:
	extends RefCounted
	var blend=0.
	func weight_at(_distance):return 0.
var sicily_view_ref:WeakRef
var detail_revision=1
var prepared=false
var last_fine_active=true
var last_etna_active=true
var native_materials
var adapted_meshes={}
var town_root:Node3D
var town_records=[]
var town_counts={}
var house_count=0
var rejected_houses=0
var catana_instances=0
var details_error=""
var detail_manifest={}
var native_trees
func _ready():pass
func _input(_event):pass
func _unhandled_input(_event):pass
func native_view():return sicily_view_ref.get_ref() if sicily_view_ref!=null else null
func detail_manifest_path():return "res://data/terrain3d/sicily-native/detail-v6/manifest.json"
func contains_river_point(p):return p[0]>12. and p[0]<15.8 and p[1]>36.4 and p[1]<38.35
func prepare(view):
	var path=detail_manifest_path()
	if not FileAccess.file_exists(path):details_error="Missing original Sicily detail manifest";push_error(details_error);return
	detail_manifest=JSON.parse_string(FileAccess.get_file_as_string(path))
	if detail_manifest.frameOriginLonLat!=[view.frame.origin_lon,view.frame.origin_lat] or detail_manifest.settlements!=view.marker_records:
		details_error="Sicily detail frame or original settlement identities changed";push_error(details_error);return
	for input in detail_manifest.sources:
		var binding=detail_manifest.sources[input]
		var actual=FileAccess.get_file_as_string(input).replace("\r\n","\n").sha256_text() if binding.encoding=="utf8-lf" else FileAccess.get_sha256(input)
		if actual!=binding.sha256:details_error="Original Sicily detail input changed: "+input;push_error(details_error);return
	sicily_view_ref=weakref(view);terrain_surface_authority=view.surface_authority
	transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*1000.),Vector3(-view.frame.origin_projected_km[0]*1000.,0,-view.frame.origin_projected_km[1]*1000.))
	global_ecology=Image.load_from_file("res://data/global/ecology.png")
	regional_manifest=read_json("data/regional/manifest.json")
	manifest=read_json("data/world.json")
	for descriptor in manifest.tiles:tiles[descriptor.id]=descriptor
	sites=read_json("data/sites.json");town_records=view.marker_records.duplicate(true)
	hydrology=read_json("data/hydrology.json")
	# Keep original source river features; no invented routes or shore geometry.
	hydrology.rivers=hydrology.rivers.filter(func(r):
		var lines=r.geometry.coordinates if r.geometry.type=="MultiLineString" else [r.geometry.coordinates]
		for line in lines:
			for p in line:
				if contains_river_point(p):return true
		return false)
	presentation=preload("res://environment_rules.gd").new(self)
	political_map=PhysicalView.new()
	base_material=ShaderMaterial.new();var dummy=Shader.new();dummy.code="shader_type spatial;uniform sampler2D quality_rock;";base_material.shader=dummy
	var scree=Image.load_from_file("res://assets/slice/limestone-scree.png");scree.generate_mipmaps()
	base_material.set_shader_parameter("quality_rock",ImageTexture.create_from_image(scree))
	vegetation_root=Node3D.new();vegetation_root.name="OriginalSicilyVegetation";add_child(vegetation_root)
	city_root=Node3D.new();city_root.name="OriginalCatanaCity";add_child(city_root)
	town_root=Node3D.new();town_root.name="OriginalSicilySettlementLayouts";add_child(town_root)
	native_materials=preload("res://terrain_campaign_materials.gd").new(view.frame)
	scenery=preload("res://regional_scenery.gd").new(self)
	inland_water_material=ShaderMaterial.new();inland_water_material.shader=load("res://inland_water.gdshader")
	var ripples=Image.load_from_file("res://data/visual/water-ripples.png")
	if ripples!=null:ripples.generate_mipmaps();inland_water_material.set_shader_parameter("ripple_normals",ImageTexture.create_from_image(ripples))
	inland_water_material=native_materials.adapt(inland_water_material)
	if inland_water_material==null:details_error=native_materials.last_error;push_error(details_error);return
	sync_view();build_towns();build_catana();count_catana();native_trees=preload("res://native_region_trees.gd").new(self);prepared=true
	print("SICILY_SOURCE_DETAILS_READY towns=",town_counts.size()," houses=",house_count," catana_parts=",catana_instances," source_rivers=",hydrology.rivers.size())
func terrain_publication_revision():return detail_revision
func sample_placement_surface(lon,lat,_legacy_policy:Callable):
	var sample=terrain_surface_authority.sample_surface(lon,lat)
	sample["height"]=sample.elevation_metres*.001 if sample.status=="ready" else NAN
	sample["land"]=sample.status=="ready" and sample.land_or_water=="land"
	return sample
func sample_placement_land(lon,lat,_legacy_policy:Callable):return is_land(lon,lat)
func elevation(lon,lat):
	if terrain_surface_authority==null:return NAN
	var sample=terrain_surface_authority.sample_surface(lon,lat)
	return sample.elevation_metres*.001 if sample.status=="ready" else NAN
func scenery_elevation(lon,lat,_local_surfaces=null):return elevation(lon,lat)
func is_land(lon,lat,_local_surfaces=null):
	if terrain_surface_authority==null or lon<12. or lon>15.8 or lat<36.4 or lat>38.35:return false
	var sample=terrain_surface_authority.sample_surface(lon,lat)
	return sample.status=="ready" and sample.land_or_water=="land"
func sync_view():
	var view=native_view()
	if view==null:return
	var geo=view.frame.local_to_geo(view.focus);focus=Vector2(geo.lon,geo.lat);distance=view.distance*.001;target=project(geo.lon,geo.lat);camera=view.camera
	resident.clear()
	for dy in [-1,0,1]:
		for dx in [-1,0,1]:
			var id="N%dE%02d"%[floori(geo.lat)+dy,floori(geo.lon)+dx]
			if tiles.has(id):resident[id]={"descriptor":tiles[id],"reveal":1.}
func build_towns():
	for child in town_root.get_children():child.free()
	house_count=0;rejected_houses=0;town_counts.clear()
	var house=preload("res://neutral_settlement.gd").house()
	var foundation=BoxMesh.new();foundation.size=Vector3.ONE
	var stone=StandardMaterial3D.new();stone.albedo_color=Color("8e8269");stone.roughness=1.;foundation.material=stone
	for record in town_records:
		if record.get("key","")=="catana":continue
		var poses=[];var supports=[];var tints=[];var center=project(record.lon,record.lat)
		for item in preload("res://neutral_settlement.gd").layout(record.id.hash(),int(read_json("data/foundation-settings.json").settlements.close_houses)):
			var point=center+item.offset;var geo=unproject(point)
			if not is_land(geo.x,geo.y):rejected_houses+=1;continue
			var basis=Basis(Vector3.UP,item.angle).scaled(item.scale)
			var low=INF;var high=-INF;var valid=true
			for corner in [Vector3(-.56,0,-.57),Vector3(.56,0,-.57),Vector3(-.56,0,.57),Vector3(.56,0,.57)]:
				var g=unproject(point+basis*corner)
				if not is_land(g.x,g.y):valid=false;break
				var h=elevation(g.x,g.y);low=minf(low,h);high=maxf(high,h)
			if not valid or high-low>.018:rejected_houses+=1;continue
			point.y=maxf(high,elevation(geo.x,geo.y));poses.append(Transform3D(basis,point));tints.append(item.tint)
			var depth=maxf(.0015,point.y-low+.0008)
			supports.append(Transform3D(Basis(Vector3.UP,item.angle).scaled(Vector3(item.scale.x*1.12,depth,item.scale.z*1.14)),point-Vector3(0,depth*.5,0)))
		var root=Node3D.new();root.name=record.name.validate_node_name();root.set_meta("source_record",record.duplicate(true));town_root.add_child(root)
		make_instances(root,house,poses,tints);make_instances(root,foundation,supports,[])
		town_counts[record.id]=poses.size();house_count+=poses.size()
func make_instances(parent,mesh,poses,tints):
	if poses.is_empty():return
	var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=not tints.is_empty();mm.mesh=mesh;mm.instance_count=poses.size()
	for i in poses.size():
		mm.set_instance_transform(i,poses[i])
		if mm.use_colors:mm.set_instance_color(i,tints[i])
	var node=MultiMeshInstance3D.new();node.multimesh=mm;node.visibility_range_end=90000.;parent.add_child(node)
func count_catana():
	catana_instances=0
	for node in city_root.get_children():
		node.visibility_range_end=40000.
		if node is MultiMeshInstance3D:catana_instances+=node.multimesh.instance_count
func river_view_signature():return super.river_view_signature()+"|sicily-native:"+str(detail_revision)
func adapt_mesh(mesh):
	if adapted_meshes.has(mesh.get_instance_id()):return adapted_meshes[mesh.get_instance_id()]
	var copy=mesh.duplicate(false)
	for i in copy.get_surface_count():
		var source=mesh.surface_get_material(i);var material=native_materials.adapt(source)
		if source!=null and material==null:details_error=native_materials.last_error;push_error(details_error)
		copy.surface_set_material(i,material)
	adapted_meshes[mesh.get_instance_id()]=copy;return copy
func adapt_scenery():
	for group in [scenery.roots,scenery.local_roots]:
		for root in group.values():
			for node in root.get_children():
				if node.has_meta("native_sicily_adapted"):continue
				# Correct only Y after the original float32 kilometre transforms
				# reach their actual native XZ; keep source layouts and attributes.
				var buffer=node.multimesh.buffer
				assert(buffer.size()==node.multimesh.instance_count*20,"Original scenery transform/color/custom protocol changed")
				for i in node.multimesh.instance_count:
					var offset=i*20;var point=node.global_transform*Vector3(buffer[offset+3],buffer[offset+7],buffer[offset+11])
					var geo=native_view().frame.local_to_geo(point)
					var sample=terrain_surface_authority.sample_surface(geo.lon,geo.lat)
					if sample.status=="ready":buffer[offset+7]=sample.elevation_metres*.001
				node.multimesh.buffer=buffer
				node.multimesh.mesh=adapt_mesh(node.multimesh.mesh);node.visibility_range_end*=1000.;node.visibility_range_end_margin*=1000.;node.extra_cull_margin*=1000.
				node.set_meta("native_sicily_adapted",true)
func _process(delta):
	if not prepared or native_view()==null:return
	sync_view();water_time+=delta
	if native_view().fine_active!=last_fine_active or native_view().etna_active!=last_etna_active:
		last_fine_active=native_view().fine_active;last_etna_active=native_view().etna_active;detail_revision+=1
		build_towns();for child in city_root.get_children():child.free()
		build_catana();count_catana();river_signature=""
	scenery.tick();adapt_scenery()
	if native_trees!=null:native_trees.tick()
	if is_instance_valid(native_view().detail_status):native_view().detail_status.text="Original Sicily landscape" if visible_detail_ready() else "Loading original landscape..."
	for material in native_materials.cache.values():
		if material is ShaderMaterial:
			material.set_shader_parameter("camera_distance",distance);material.set_shader_parameter("foliage_time",water_time)
	inland_water_material.set_shader_parameter("water_time",water_time)
	if not river_building and river_signature!=river_view_signature() and distance<190.:
		river_signature=river_view_signature();make_regional_rivers(river_signature)
func visible_detail_ready():return prepared and details_error.is_empty() and scenery.visible_pending_cells().is_empty() and not river_building
func shutdown():
	prepared=false;set_process(false);distance=9999.;river_signature="closed"
	if native_trees!=null:native_trees.shutdown();native_trees=null
	if scenery!=null:
		for group in [scenery.roots,scenery.local_roots]:
			for root in group.values():root.visible=false;root.queue_free()
			group.clear()
		# Keep the original producer alive until its existing ownership guards
		# cancel generation/upload and its worker thread has joined.
		while scenery.busy or river_building:await get_tree().process_frame
