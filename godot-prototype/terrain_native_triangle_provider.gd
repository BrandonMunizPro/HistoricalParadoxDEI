extends RefCounted
## Private fine-grid authority. Not ready until actual raster samples verify it.
const Triangles=preload("res://terrain_mesh_surface.gd")
var terrain_ref:WeakRef
var frame
var frame_id=""
var rect=Rect2()
var frozen_rect=Rect2()
var camera_ref:WeakRef
var camera_pose=Transform3D.IDENTITY
var geometry_policy="frozen-camera-256"
var target_ref:WeakRef
var target_pose=Transform3D.IDENTITY
var expected_mesh_size=256
var data
var material
var shader_code=""
var native_version:Callable
var source_version:Callable
var native_epoch
var source_epoch
var classify:Callable
var index
var verified:Image
var certificate={}
var watched=[]
var dirty=false
var closed=false
var configured=false
var last_error=""
func reject(reason):last_error=reason;return false
func invalidate():dirty=true
func watch(resource,signal_name):
	var callback=Callable(self,"invalidate")
	if resource.has_signal(signal_name):resource.connect(signal_name,callback);watched.append([resource,signal_name,callback])
func prepare(terrain,coordinates,coverage:Rect2,native_revision:Callable,source_revision:Callable,land:Callable=Callable(),policy="frozen-camera-256"):
	if configured or closed:return reject("Triangle provider is single use")
	configured=true
	if terrain==null or not terrain.is_inside_tree() or terrain.data==null or coordinates==null or not native_revision.is_valid() or not source_revision.is_valid():return reject("Ready native data, frame and explicit revision callbacks required")
	if policy not in ["frozen-camera-256","focus-window-48"]:return reject("Unknown private fine-grid policy")
	geometry_policy=policy;expected_mesh_size=48 if policy=="focus-window-48" else 256
	if terrain.global_transform!=Transform3D.IDENTITY or terrain.vertex_spacing!=8. or terrain.mesh_size!=expected_mesh_size or terrain.tessellation_level!=0 or terrain.get_camera()==null:return reject("Private fine-grid policy requires identity terrain, 8 m spacing, matching mesh size, no tessellation and explicit camera")
	if policy=="frozen-camera-256" and terrain.get_clipmap_target()!=null:return reject("Frozen camera policy cannot silently change its geometry target")
	if policy=="focus-window-48":
		var target=terrain.get_clipmap_target()
		if target==null or not target.is_inside_tree():return reject("Explicit focus target required")
		target_ref=weakref(target);target_pose=target.global_transform
	for value in [coverage.position.x,coverage.position.y,coverage.size.x,coverage.size.y]:
		if not is_finite(value) or abs(value-snappedf(value,8.))>.00001:return reject("Finite native-grid-aligned coverage required")
	if coverage.size.x<=0. or coverage.size.y<=0. or maxf(coverage.size.x,coverage.size.y)>1024.:return reject("Explicit bounded coverage up to 1024 m required")
	if policy=="focus-window-48":
		# Pinned shader starts LOD0 morphing at (mesh_size+4)*spacing.
		# Reserve four native cells before that threshold, and certify all
		# covered cells independently by actual raster before serving queries.
		for point in [coverage.position,coverage.end,Vector2(coverage.end.x,coverage.position.y),Vector2(coverage.position.x,coverage.end.y)]:
			if maxf(abs(point.x-target_pose.origin.x),abs(point.y-target_pose.origin.z))>48.*8.:return reject("Query window leaves guarded unmorphed focus core")
	native_epoch=native_revision.call();source_epoch=source_revision.call()
	if not native_epoch is int or native_epoch<1 or not source_epoch is int or source_epoch<0:return reject("Positive native and stable source revisions required")
	terrain_ref=weakref(terrain);frame=coordinates;frame_id=frame.frame_id();rect=coverage;frozen_rect=coverage;data=terrain.data;material=terrain.material
	camera_ref=weakref(terrain.get_camera());camera_pose=terrain.get_camera().global_transform;shader_code=RenderingServer.shader_get_code(material.get_shader_rid());native_version=native_revision;source_version=source_revision;classify=land
	var width=roundi(rect.size.x/8.);var depth=roundi(rect.size.y/8.);var vertices=PackedVector3Array();var normals=PackedVector3Array();var topology=PackedInt32Array()
	for z in range(depth+1):
		for x in range(width+1):
			var point=Vector3(rect.position.x+x*8.,0,rect.position.y+z*8.)
			if not data.has_regionp(point):return reject("Native triangle vertex has no imported region")
			point.y=data.get_height(point);var normal=data.get_normal(point)
			if not point.is_finite() or not normal.is_finite() or normal.length_squared()<.5:return reject("Native triangle attributes unavailable")
			vertices.append(point);normals.append(normal.normalized())
	for z in depth:
		for x in width:
			var a=z*(width+1)+x;var b=a+1;var c=a+width+1;var d=c+1
			# a-d diagonal established independently by the actual fine GPU raster.
			topology.append_array(PackedInt32Array([a,c,d,a,d,b]))
	index=Triangles.new()
	if not index.configure(vertices,normals,topology):return reject(index.last_error)
	for signal_name in ["maps_changed","region_map_changed","height_maps_changed","control_maps_changed"]:watch(data,signal_name)
	var edit_callback=func(_area):invalidate()
	data.maps_edited.connect(edit_callback);watched.append([data,"maps_edited",edit_callback])
	for region in data.get_regions_active():watch(region,"changed")
	return true if geometry_current() else reject("Native dependencies changed during preparation")
func geometry_current():
	if closed or dirty or index==null or frame==null or frame.frame_id()!=frame_id or rect!=frozen_rect or not native_version.is_valid() or not source_version.is_valid():return false
	var terrain=terrain_ref.get_ref();var camera=camera_ref.get_ref()
	if terrain==null or not terrain.is_inside_tree() or terrain.data!=data or terrain.material!=material or terrain.global_transform!=Transform3D.IDENTITY or terrain.vertex_spacing!=8. or terrain.mesh_size!=expected_mesh_size or terrain.tessellation_level!=0 or RenderingServer.shader_get_code(material.get_shader_rid())!=shader_code or native_version.call()!=native_epoch or source_version.call()!=source_epoch:return false
	if geometry_policy=="focus-window-48":
		var target=target_ref.get_ref()
		var rendered_target=RenderingServer.material_get_param(material.get_material_rid(),"_target_pos")
		return target!=null and terrain.get_clipmap_target()==target and target.global_transform==target_pose and terrain.get_clipmap_target_position().is_equal_approx(target_pose.origin) and rendered_target is Vector3 and rendered_target.is_equal_approx(target_pose.origin)
	return camera!=null and terrain.get_clipmap_target()==null and terrain.get_camera()==camera and camera.global_transform==camera_pose
func verify_raster_samples(samples:Array):
	if verified!=null or not geometry_current() or samples.is_empty():return reject("Fresh unchanged prepared geometry and actual raster samples required")
	var width=roundi(rect.size.x/8.);var depth=roundi(rect.size.y/8.);var counts=PackedInt32Array();counts.resize(width*depth);var normal_counts=PackedInt32Array();normal_counts.resize(width*depth)
	var height_max=0.;var normal_max=0.;var normal_count=0
	for sample in samples:
		if not sample is Dictionary or not sample.get("point") is Vector3 or not sample.point.is_finite() or not rect.has_point(Vector2(sample.point.x,sample.point.z)) or not is_finite(sample.get("height",NAN)):return reject("Invalid or missing raster coverage sample")
		var value=index.sample(sample.point)
		if not value.ready:return reject("Raster sample has no explicit native triangle")
		var cell=Vector2i(floori((sample.point.x-rect.position.x)/8.),floori((sample.point.z-rect.position.y)/8.));var slot=cell.y*width+cell.x
		height_max=maxf(height_max,abs(value.height-sample.height))
		if sample.has("normal"):
			if not sample.normal is Vector3 or not sample.normal.is_finite() or sample.normal.length_squared()<.5 or value.minimumBarycentric<=.01:return reject("Geometric normal requires strict triangle interior")
			normal_max=maxf(normal_max,rad_to_deg(sample.normal.angle_to(value.geometricNormal)));normal_count+=1
			normal_counts[slot]+=1
		if height_max>.001 or normal_max>.1:return reject("Actual fine-grid raster height/normal agreement failed")
		counts[slot]+=1
	if height_max>.001 or normal_max>.1 or normal_count<width*depth:return reject("Actual fine-grid raster height/normal agreement failed")
	for slot in counts.size():
		if counts[slot]<4 or normal_counts[slot]<1:return reject("Every native cell needs four actual raster heights and one strict triangle normal")
	if not geometry_current():return reject("Native dependencies changed during verification")
	verified=Image.create(width,depth,false,Image.FORMAT_R8);verified.fill(Color.WHITE)
	certificate={"samples":samples.size(),"normalSamples":normal_count,"cells":counts.size(),"heightMaximumMetres":height_max,"geometricNormalMaximumDegrees":normal_max,"frame":frame_id,"coverageRectMetres":[rect.position.x,rect.position.y,rect.size.x,rect.size.y],"lodCameraPositionMetres":[camera_pose.origin.x,camera_pose.origin.y,camera_pose.origin.z],"geometryPolicy":geometry_policy,"focusPositionMetres":[target_pose.origin.x,target_pose.origin.y,target_pose.origin.z] if geometry_policy=="focus-window-48" else null,"nativeShaderSha256":shader_code.sha256_text(),"nativeEpoch":native_epoch,"sourceEpoch":source_epoch,"vertices":index.vertices.size(),"triangles":index.indices.size()/3,"meshSize":expected_mesh_size,"spacingMetres":8.,"privateOnly":true}
	last_error=""
	return true
func is_ready():return verified!=null and geometry_current()
func can_use_frame(candidate):return candidate!=null and candidate.frame_id()==frame_id
func sample_surface(lon,lat,include_normal=false):
	if not is_ready() or not is_finite(lon) or not is_finite(lat) or abs(lon)>180. or abs(lat)>90.:return {"status":"unavailable","reason":"Unverified or stale native triangle geometry/frame/LOD"}
	var point=frame.geo_to_local(lon,lat)
	if not rect.has_point(Vector2(point.x,point.z)):return {"status":"out_of_coverage","reason":"Outside explicit verified native triangles"}
	var value=index.sample(point)
	if not value.ready:return {"status":"unavailable","reason":"Verified triangle missing"}
	var kind="unknown"
	if classify.is_valid():
		var result=classify.call(lon,lat)
		if result is bool:kind="land" if result else "water"
		elif result is String and result in ["land","water","unknown"]:kind=result
	if not is_ready():return {"status":"unavailable","reason":"Native dependencies changed during sample"}
	return {"status":"ready","elevation_metres":value.height,"normal_local":value.geometricNormal if include_normal else null,"land_or_water":kind,"base_normal_local":value.baseNormal,"triangle":value.triangle}
func sample_water_surface(_lon,_lat):return {"status":"unavailable","reason":"No explicit water surface; native ground is not water"}
func migration_binding():return {"backend":"private-native-fine-triangles","eligibleForPublication":false,"originRevision":frame.origin_revision if frame!=null else -1,"rasterCertificate":certificate.duplicate(true)}
func close():
	if closed:return
	for row in watched:
		if is_instance_valid(row[0]) and row[0].is_connected(row[1],row[2]):row[0].disconnect(row[1],row[2])
	watched.clear();closed=true;verified=null;index=null
