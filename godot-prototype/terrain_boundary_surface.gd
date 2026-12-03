extends RefCounted
## Private three-domain surface prototype. No migration/publication eligibility.
const Source=preload("res://terrain_legacy_triangle_probe.gd")
const Triangles=preload("res://terrain_mesh_surface.gd")
const MAX_VERTICES=50000
const MAX_TRIANGLES=100000
var frame
var frame_id=""
var inner=Rect2()
var outer=Rect2()
var mesh:ArrayMesh
var index
var source_index
var native_provider
var native_revision:Callable
var source_revision:Callable
var native_epoch
var source_epoch
var classify:Callable
var source_ref:WeakRef
var source_mesh
var source_material
var source_shader
var source_code=""
var geometry_parameters={}
var watched=[]
var closed=false
var dirty=false
var configured=false
var last_error=""
var edge_knots=[]
var native_collar_metres=0.
var legacy_query_rect=Rect2()
var retained_native_queries={}
func extend_legacy_query_coverage(coverage:Rect2):
	if not is_ready() or not coverage.encloses(outer.grow(32.)) or maxf(coverage.size.x,coverage.size.y)>8192.:return reject("Bounded explicit source coverage must enclose the boundary")
	for value in [coverage.position.x,coverage.position.y,coverage.size.x,coverage.size.y]:
		if not is_finite(value):return reject("Finite source query extent required")
	var replacement=Source.new()
	if not replacement.configure(source_ref.get_ref(),frame,coverage):return reject(replacement.last_error)
	if not is_ready():return reject("Source changed during query extent preparation")
	source_index=replacement;legacy_query_rect=coverage;return true
func bind_verified_native(provider,land:Callable):
	if not retained_native_queries.is_empty() or not is_ready() or provider==null or provider.get_script()!=preload("res://terrain_native_triangle_provider.gd") or not provider.is_ready() or not provider.can_use_frame(frame) or provider.rect!=inner or not land.is_valid():return reject("Current verified native triangles must match the exact boundary interior")
	retained_native_queries={"provider":native_provider,"classify":classify};native_provider=provider;classify=land
	return is_ready()
func restore_native_queries():
	if retained_native_queries.is_empty():return false
	native_provider=retained_native_queries.provider;classify=retained_native_queries.classify;retained_native_queries.clear();return is_ready()
func reject(message):last_error=message;return false
func changed():dirty=true
func watch(resource):
	if resource!=null and not watched.has(resource):resource.changed.connect(Callable(self,"changed"));watched.append(resource)
static func corners(rect:Rect2):return [rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]
func owner_local(point:Vector2):
	if not point.is_finite():return "unavailable"
	if not outer.has_point(point):return "legacy"
	return "native" if inner.has_point(point) else "boundary"
func _native(point:Vector3):
	var geo=frame.local_to_geo(point);var sample=native_provider.sample_surface(geo.lon,geo.lat,true)
	if sample.get("status")!="ready" or not is_finite(sample.get("elevation_metres",NAN)) or not sample.get("normal_local") is Vector3 or not sample.normal_local.is_finite() or sample.normal_local.length_squared()<.5:return {"ready":false}
	return {"ready":true,"height":sample.elevation_metres,"baseNormal":sample.normal_local.normalized()}
func _knots(a:Vector2,b:Vector2,grid_count:int):
	var values=[0.,1.]
	for i in range(1,grid_count):values.append(float(i)/grid_count)
	var vertical=is_equal_approx(a.x,b.x);var fixed=a.x if vertical else a.y;var begin=a.y if vertical else a.x;var span=(b.y-a.y) if vertical else (b.x-a.x)
	for triangle in source_index.triangles:
		for pair in [[triangle.a,triangle.b],[triangle.b,triangle.c],[triangle.c,triangle.a]]:
			var p=Vector2(pair[0].x,pair[0].z);var q=Vector2(pair[1].x,pair[1].z);var start=p.x if vertical else p.y;var end=q.x if vertical else q.y
			if abs(end-start)<.00000001:
				if abs(start-fixed)<.00001:
					for point in [p,q]:
						var t=((point.y if vertical else point.x)-begin)/span
						if t>0. and t<1.:values.append(t)
				continue
			var along=(fixed-start)/(end-start)
			if along<0. or along>1.:continue
			var crossing=p.lerp(q,along);var t=((crossing.y if vertical else crossing.x)-begin)/span
			if t>0. and t<1.:values.append(t)
	values.sort();var unique=[]
	for t in values:
		if unique.is_empty() or t-unique.back()>.0000001:unique.append(t)
	unique[-1]=1.;return unique
func configure(coordinates,native,source:MeshInstance3D,inner_rect:Rect2,outer_rect:Rect2,spacing:float,native_version:Callable,source_version:Callable,land:Callable=Callable(),native_grid_collar=false):
	if configured:return reject("Boundary surface is single use")
	configured=true
	if coordinates==null or native==null or not native_version.is_valid() or not source_version.is_valid() or source==null:return reject("Explicit frame, native/source dependencies and revision callbacks required")
	if not is_finite(spacing) or spacing<1. or spacing>32. or inner_rect.size.x<=0. or inner_rect.size.y<=0. or outer_rect.size.x>2048. or outer_rect.size.y>2048.:return reject("Bounded positive surface dimensions and 1-32 m spacing required")
	for value in [inner_rect.position.x,inner_rect.position.y,inner_rect.size.x,inner_rect.size.y,outer_rect.position.x,outer_rect.position.y,outer_rect.size.x,outer_rect.size.y]:
		if not is_finite(value) or abs(value-snappedf(value,spacing))>.00001:return reject("Boundary rectangles must be finite and native-grid aligned")
	if inner_rect.position.x<=outer_rect.position.x or inner_rect.position.y<=outer_rect.position.y or inner_rect.end.x>=outer_rect.end.x or inner_rect.end.y>=outer_rect.end.y:return reject("Native interior must lie strictly within the exterior")
	if native_grid_collar and (spacing!=8. or not outer_rect.encloses(inner_rect.grow(16.))):return reject("Private verified-grid collar requires 8 m spacing and room for transition")
	frame=coordinates;frame_id=frame.frame_id();inner=inner_rect;outer=outer_rect;native_provider=native;native_revision=native_version;source_revision=source_version;classify=land
	native_epoch=native_revision.call();source_epoch=source_revision.call()
	if native_epoch==null or source_epoch==null or native_epoch==-1 or source_epoch==-1 or not native_provider.is_ready() or not native_provider.can_use_frame(frame):return reject("Source/native readiness or revisions unavailable")
	source_index=Source.new();legacy_query_rect=outer.grow(32.)
	if not source_index.configure(source,frame,legacy_query_rect):return reject(source_index.last_error)
	source_ref=weakref(source);source_mesh=source.mesh;source_material=source.material_override;source_shader=source_material.shader;source_code=source_shader.code
	for name in ["tile_bounds","neighbors","reveal","reference_lake_bed"]:geometry_parameters[name]=source_material.get_shader_parameter(name)
	var vertices=PackedVector3Array();var normals=PackedVector3Array();var topology=PackedInt32Array();var uv=PackedVector2Array();var tangents=PackedFloat32Array()
	var blend_inner=inner
	if native_grid_collar:
		# Explicit fine-grid collar preserves native exterior triangles at the
		# inner join. Actual campaign raster calibration established the a-d
		# diagonal in all 437 non-coplanar observed cells. Private opt-in only;
		# this does not certify native LOD/zoom coverage or interior API queries.
		native_collar_metres=8.;blend_inner=inner.grow(8.)
		for x in range(roundi(blend_inner.position.x/8.),roundi(blend_inner.end.x/8.)):
			for z in range(roundi(blend_inner.position.y/8.),roundi(blend_inner.end.y/8.)):
				if inner.has_point(Vector2(x*8.+4.,z*8.+4.)):continue
				var offset=vertices.size()
				for corner in [Vector2i(0,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)]:
					var point=Vector3((x+corner.x)*8.,0,(z+corner.y)*8.);var sample=_native(point)
					if not sample.ready:return reject("Native collar grid vertex unavailable")
					point.y=sample.height;var normal=sample.baseNormal;vertices.append(point);normals.append(normal)
					var geo=frame.local_to_geo(point);uv.append(Vector2((geo.lon+12.)/87.,(62.-geo.lat)/50.));var tangent=Vector3(normal.y,-normal.x,0).normalized();tangents.append_array(PackedFloat32Array([tangent.x,tangent.y,tangent.z,1.]))
				topology.append_array(PackedInt32Array([offset,offset+2,offset+3,offset,offset+3,offset+1]))
	var inside=corners(blend_inner);var outside=corners(outer)
	var radial_count=1
	for corner in 4:radial_count=maxi(radial_count,ceili(inside[corner].distance_to(outside[corner])/spacing))
	for edge in 4:
		var a=inside[edge];var b=inside[(edge+1)%4];var c=outside[edge];var d=outside[(edge+1)%4]
		var grid_count=roundi(a.distance_to(b)/spacing);var knots=_knots(c,d,grid_count);edge_knots.append(knots.duplicate())
		var stride=knots.size();var offset=vertices.size();var native_edge=[]
		for i in range(grid_count+1):
			var point=a.lerp(b,float(i)/grid_count);var sample=_native(Vector3(point.x,0,point.y))
			if not sample.ready:return reject("Missing native boundary vertex")
			native_edge.append(sample)
		if vertices.size()+(radial_count+1)*stride>MAX_VERTICES or topology.size()/3+radial_count*(stride-1)*2>MAX_TRIANGLES:return reject("Boundary geometry exceeds the diagnostic budget")
		for row in range(radial_count+1):
			var s=float(row)/radial_count;var blend=s*s*(3.-2.*s)
			for t in knots:
				var start=a.lerp(b,t);var end=c.lerp(d,t);var p=start.lerp(end,s);var point=Vector3(p.x,0,p.y);var original=source_index.sample(point);var target
				if not original.ready:return reject("Source triangles do not cover boundary surface")
				if row==0:
					# Interpolate the actual native edge vertices, avoiding the
					# surface API's 1 cm nearest-vertex snap for added source knots.
					var at=t*grid_count;var i=mini(floori(at),grid_count-1);var weight=at-i
					target={"ready":true,"height":lerp(native_edge[i].height,native_edge[i+1].height,weight),"baseNormal":native_edge[i].baseNormal.lerp(native_edge[i+1].baseNormal,weight).normalized()}
				else:target=_native(point)
				if not target.ready:return reject("Native data unavailable while preparing boundary")
				point.y=lerp(target.height,original.height,blend);var normal=target.baseNormal.lerp(original.baseNormal,blend).normalized();vertices.append(point);normals.append(normal)
				var geo=frame.local_to_geo(point);uv.append(Vector2((geo.lon+12.)/87.,(62.-geo.lat)/50.));var tangent=Vector3(normal.y,-normal.x,0).normalized();tangents.append_array(PackedFloat32Array([tangent.x,tangent.y,tangent.z,1.]))
		for row in radial_count:
			for column in range(stride-1):
				var ia=offset+row*stride+column;var ib=ia+1;var ic=ia+stride;var id=ic+1;topology.append_array(PackedInt32Array([ia,ib,ic,ib,id,ic]))
	index=Triangles.new()
	if not index.configure(vertices,normals,topology):return reject(index.last_error)
	var arrays=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_TANGENT]=tangents;arrays[Mesh.ARRAY_TEX_UV]=uv;arrays[Mesh.ARRAY_INDEX]=topology
	mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	watch(mesh);watch(source_mesh);watch(source_shader);watch(geometry_parameters.reference_lake_bed)
	return is_ready()
func is_ready():
	if closed or dirty or mesh==null or frame==null or frame.frame_id()!=frame_id or not native_revision.is_valid() or not source_revision.is_valid():return false
	var source=source_ref.get_ref() if source_ref!=null else null
	if source==null or source.mesh!=source_mesh or source.global_transform!=Transform3D.IDENTITY or source.material_override!=source_material or source.material_overlay!=null or source_material.next_pass!=null or source_material.shader!=source_shader or source_shader.code!=source_code:return false
	for name in geometry_parameters:
		if source_material.get_shader_parameter(name)!=geometry_parameters[name]:return false
	return native_provider.is_ready() and native_provider.can_use_frame(frame) and native_revision.call()==native_epoch and source_revision.call()==source_epoch
func can_use_frame(candidate):return frame!=null and candidate!=null and candidate.frame_id()==frame_id
func sample_local(point:Vector3,closed_edges=false):
	if not is_ready() or (not closed_edges and owner_local(Vector2(point.x,point.z))!="boundary"):return {"ready":false}
	return index.sample(point)
func sample_surface(lon,lat,include_normal=false):
	if not is_finite(lon) or not is_finite(lat) or abs(lon)>180. or abs(lat)>90.:return {"status":"unavailable","reason":"Invalid geographic position"}
	if not is_ready():return {"status":"unavailable","reason":"Boundary dependencies or frame changed"}
	var point=frame.geo_to_local(lon,lat);var owner=owner_local(Vector2(point.x,point.z))
	if owner=="native":return native_provider.sample_surface(lon,lat,include_normal)
	var value=index.sample(point) if owner=="boundary" else source_index.sample(point)
	if not value.ready:return {"status":"out_of_coverage","reason":"No explicit source/boundary geometry"}
	var kind="unknown"
	if classify.is_valid():
		var classification=classify.call(lon,lat)
		if classification is bool:kind="land" if classification else "water"
		elif classification in ["land","water","unknown"]:kind=classification
	if not is_ready():return {"status":"unavailable","reason":"Boundary dependencies changed during sample"}
	return {"status":"ready","elevation_metres":value.height,"normal_local":value.geometricNormal if include_normal else null,"land_or_water":kind,"boundary_domain":owner}
func sample_water_surface(_lon,_lat):return {"status":"unavailable","reason":"No explicit water-surface provider; ground height is not water height"}
func migration_binding():return {"backend":"private-boundary-prototype","eligibleForPublication":false,"originRevision":frame.origin_revision if frame!=null else -1}
func snapshot():return {"ready":is_ready(),"vertices":index.vertices.size() if index!=null else 0,"triangles":index.indices.size()/3 if index!=null else 0,"nativeGridCollarMetres":native_collar_metres,"legacyQueryRectMetres":[legacy_query_rect.position.x,legacy_query_rect.position.y,legacy_query_rect.size.x,legacy_query_rect.size.y],"innerRectMetres":[inner.position.x,inner.position.y,inner.size.x,inner.size.y],"outerRectMetres":[outer.position.x,outer.position.y,outer.size.x,outer.size.y],"eligibleForPublication":false,"scope":"Private boundary triangle mesh/query prototype; native interior delegates existing provider and is not newly accepted"}
func close():
	for resource in watched:
		if resource.changed.is_connected(Callable(self,"changed")):resource.changed.disconnect(Callable(self,"changed"))
	watched.clear();closed=true;mesh=null;index=null;source_index=null;native_provider=null
	retained_native_queries.clear()
