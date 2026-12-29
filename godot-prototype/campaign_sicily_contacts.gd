extends RefCounted
## Rebuild existing Sicily proxies against the resident shared native surface.
## Stable source layouts/IDs remain in the original detail world; no save edits.
var renderer
var signature=""
var refreshes=0
var max_refresh_ms=0.
var last_error=""
var city_source_parts=0
var foundations=[]
var street_segments=0
func _init(owner):renderer=owner
func terrain_height(detail,point):
	var geo=detail.unproject(point);var sample=detail.terrain_surface_authority.sample_surface(geo.x,geo.y)
	return sample.elevation_metres*.001 if sample.status=="ready" and sample.land_or_water=="land" else NAN
func footprint(detail,pose,half=Vector2(.5,.5)):
	var low=INF;var high=-INF
	for x in [-half.x,half.x]:
		for z in [-half.y,half.y]:
			var point=pose.origin+pose.basis*Vector3(x,0,z);var height=terrain_height(detail,point)
			if not is_finite(height):return {}
			low=minf(low,height);high=maxf(high,height)
	return {"low":low,"high":high}
func tick():
	if renderer.area_id!="sicily" or not is_instance_valid(renderer.view) or renderer.busy:return
	var stream=renderer.fine_stream
	if stream.worker!=null or (stream.active>=0 and stream.mask==null):return
	var detail=renderer.view.detail_world
	if not detail.prepared:return
	var key=str(renderer.view.get_instance_id())+"/"+str(stream.revision)+"/"+str(detail.last_fine_active)+"/"+str(detail.last_etna_active)
	if key==signature:return
	var began=Time.get_ticks_usec();signature=key;last_error="";foundations=[];street_segments=0
	detail.detail_revision+=1;detail.build_towns()
	for child in detail.city_root.get_children():child.free()
	detail.build_catana();reground_city(detail);detail.count_catana();detail.river_signature=""
	refreshes+=1;max_refresh_ms=maxf(max_refresh_ms,(Time.get_ticks_usec()-began)*.001)
func reground_city(detail):
	var bodies={};var nodes=detail.city_root.get_children();city_source_parts=0
	var center=detail.project(15.088142,37.502959)
	var hero=footprint(detail,Transform3D(Basis.IDENTITY.scaled(Vector3(.075,1.,.045)),center))
	var hero_delta=hero.high-terrain_height(detail,center) if not hero.is_empty() else 0.
	for node in nodes:
		if not node is MultiMeshInstance3D:continue
		city_source_parts+=node.multimesh.instance_count
		if not node.multimesh.mesh is BoxMesh:continue
		for index in node.multimesh.instance_count:
			var pose=node.multimesh.get_instance_transform(index);var dimensions=Vector3(pose.basis.x.length(),pose.basis.y.length(),pose.basis.z.length())
			if dimensions.x<.011 or dimensions.x>.028 or dimensions.z<.013 or dimensions.z>.031 or dimensions.y<.0085 or dimensions.y>.019:continue
			var ground_pose=pose;ground_pose.origin.y-=dimensions.y*.5
			var support=footprint(detail,ground_pose)
			var key=str(roundi(pose.origin.x*100000.))+"/"+str(roundi(pose.origin.z*100000.))
			if support.is_empty():bodies[key]={"valid":false};continue
			var delta=support.high-ground_pose.origin.y
			bodies[key]={"valid":true,"delta":delta}
			var depth=maxf(.0015,support.high-support.low+.0008)
			var rotation=atan2(pose.basis.z.x,pose.basis.z.z)
			var base=Transform3D(Basis(Vector3.UP,rotation).scaled(Vector3(dimensions.x*1.02,depth,dimensions.z*1.02)),Vector3(pose.origin.x,support.high-depth*.5,pose.origin.z))
			foundations.append(base)
	for node in nodes:
		if not node is MultiMeshInstance3D:continue
		for index in node.multimesh.instance_count:
			var pose=node.multimesh.get_instance_transform(index)
			var key=str(roundi(pose.origin.x*100000.))+"/"+str(roundi(pose.origin.z*100000.))
			if bodies.has(key):
				if bodies[key].valid:pose.origin.y+=bodies[key].delta
				else:pose.basis=Basis.IDENTITY.scaled(Vector3.ZERO)
			else:
				var dimensions=Vector3(pose.basis.x.length(),pose.basis.y.length(),pose.basis.z.length())
				# Keep the original three street routes, replacing their flat boxes
				# with ribbons following this exact native surface.
				if absf(dimensions.x-.008)<.00001 and absf(dimensions.z-.65)<.00001:pose.basis=Basis.IDENTITY.scaled(Vector3.ZERO)
				elif absf(pose.origin.x-center.x)<.045 and absf(pose.origin.z-center.z)<.03:pose.origin.y+=hero_delta
			node.multimesh.set_instance_transform(index,pose)
	if not hero.is_empty():
		var depth=maxf(.0015,hero.high-hero.low+.0008)
		foundations.append(Transform3D(Basis.IDENTITY.scaled(Vector3(.0765,depth,.0459)),Vector3(center.x,hero.high-depth*.5,center.z)))
	var mesh=BoxMesh.new();mesh.size=Vector3.ONE;var material=StandardMaterial3D.new();material.albedo_color=Color("8e8269");material.roughness=1.;mesh.material=material
	if not foundations.is_empty():
		var instances=MultiMesh.new();instances.transform_format=MultiMesh.TRANSFORM_3D;instances.mesh=mesh;instances.instance_count=foundations.size()
		for index in foundations.size():instances.set_instance_transform(index,foundations[index])
		var support_node=MultiMeshInstance3D.new();support_node.name="NativeCatanaHouseFoundations";support_node.multimesh=instances;detail.city_root.add_child(support_node)
	build_streets(detail)
func build_streets(detail):
	var center=detail.project(15.088142,37.502959);var vertices=PackedVector3Array();var indices=PackedInt32Array()
	for lane in [-1,0,1]:
		for step in 52:
			var points=[];var valid=true
			for offset in [Vector2(-.004,float(step)/52.*.65-.325),Vector2(.004,float(step)/52.*.65-.325),Vector2(-.004,float(step+1)/52.*.65-.325),Vector2(.004,float(step+1)/52.*.65-.325)]:
				var point=center+Vector3(lane*.18+offset.x,0,offset.y);var height=terrain_height(detail,point)
				if not is_finite(height):valid=false;break
				point.y=height+.00015;points.append(point)
			if not valid:continue
			var first=vertices.size();vertices.append_array(PackedVector3Array(points));indices.append_array(PackedInt32Array([first,first+2,first+1,first+1,first+2,first+3]));street_segments+=1
	if vertices.is_empty():return
	var arrays=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_INDEX]=indices
	var normals=PackedVector3Array();normals.resize(vertices.size());normals.fill(Vector3.UP);arrays[Mesh.ARRAY_NORMAL]=normals
	var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var material=StandardMaterial3D.new();material.albedo_color=Color("b2a17e");material.roughness=1.;material.cull_mode=BaseMaterial3D.CULL_DISABLED
	var node=MeshInstance3D.new();node.name="NativeCatanaOriginalStreetRoutes";node.mesh=mesh;node.material_override=material;detail.city_root.add_child(node)
func snapshot():return {"refreshes":refreshes,"maxRefreshMs":max_refresh_ms,"sourceCatanaParts":city_source_parts,"houseFoundations":foundations.size(),"originalStreetSegments":street_segments,"error":last_error,"scope":"Existing Sicily town footprints, paired Catana house/roof supports and original street routes on the resident shared surface; no new settlement IDs or gameplay capabilities."}
