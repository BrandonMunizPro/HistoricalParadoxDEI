extends RefCounted
## Diagnostic raster measurement only. Never grants region/contact readiness.
const HEIGHT_LOW=-1024.
const HEIGHT_SPAN=2048.
const HEIGHT_STEPS=16777216.
var last_error=""
static func closing_brace(code:String,opening:int):
	var depth=0;var line=false;var block=false;var i=opening
	while i<code.length():
		var c=code[i];var next=code[i+1] if i+1<code.length() else ""
		if line:
			if c=="\n":line=false
		elif block:
			if c=="*" and next=="/":block=false;i+=1
		elif c=="/" and next=="/":line=true;i+=1
		elif c=="/" and next=="*":block=true;i+=1
		elif c=="{":depth+=1
		elif c=="}":
			depth-=1
			if depth==0:return i
		i+=1
	return -1
static func instrument(code:String,native:bool):
	if not native:return "" # Source measurement uses reviewed triangle reconstruction.
	var vertex=code.find("void vertex()");var fragment=code.find("void fragment()")
	if vertex<0 or fragment<vertex or code.count("void vertex()")!=1 or code.count("void fragment()")!=1 or "migration_probe_position" in code:return ""
	if native and ("skip_vertex_transform" not in code or "vec3 w_normal =" not in code or "vec3 displacement" not in code or "vec4(v_vertex + displacement, 1.0)" not in code):return ""
	var vertex_end=closing_brace(code,code.find("{",vertex));var fragment_end=closing_brace(code,code.find("{",fragment))
	if vertex_end<0 or fragment_end<0:return ""
	var helpers="""
varying vec3 migration_probe_position;
uniform int migration_probe_mode=0;
vec3 migration_probe_linear(vec3 c){return mix(pow((c+vec3(.055))/1.055,vec3(2.4)),c/12.92,lessThanEqual(c,vec3(.04045)));}
vec3 migration_probe_pack(float n){return vec3(floor(n/65536.),mod(floor(n/256.),256.),mod(n,256.))/255.;}
vec3 migration_probe_normal(vec3 n){
 n=normalize(n);vec2 p=n.xz/(abs(n.x)+abs(n.y)+abs(n.z));
 if(n.y<0.)p=(1.-abs(p.yx))*vec2(p.x>=0.?1.:-1.,p.y>=0.?1.:-1.);
 vec2 q=round(clamp(p*.5+.5,vec2(0.),vec2(1.))*4095.);
 return migration_probe_pack(q.x*4096.+q.y);
}
"""
	var position="v_vertex+displacement"
	var base_normal="w_normal"
	var output="""
 vec3 migration_probe_color=vec3(1.);
 if(migration_probe_mode==0){
  float encoded=floor((migration_probe_position.y+1024.)*8192.);
  if(encoded>=0.&&encoded<16777215.)migration_probe_color=migration_probe_pack(encoded);
 }else{
  vec3 measured_normal;
  if(migration_probe_mode==1){measured_normal=cross(dFdx(migration_probe_position),dFdy(migration_probe_position));if(measured_normal.y<0.)measured_normal=-measured_normal;}
  else{measured_normal=MIGRATION_BASE_NORMAL;}
  if(length(measured_normal)>.00001)migration_probe_color=migration_probe_normal(measured_normal);
 }
 ALBEDO=migration_probe_linear(migration_probe_color);EMISSION=vec3(0.);
""".replace("MIGRATION_BASE_NORMAL",base_normal)
	# First edit the later function so the earlier offsets remain valid.
	code=code.substr(0,fragment_end)+output+code.substr(fragment_end)
	code=code.substr(0,vertex_end)+"\n migration_probe_position="+position+";\n"+code.substr(vertex_end)
	code=code.substr(0,vertex)+helpers+code.substr(vertex)
	var modes=RegEx.new();modes.compile("render_mode\\s+([^;]+);")
	var match=modes.search(code)
	if match==null:return ""
	code=code.substr(0,match.get_start())+"render_mode "+match.get_string(1)+",unshaded,fog_disabled;"+code.substr(match.get_end())
	# Probe both sides of the edge using the existing private terrain geometry.
	# Only the private diagnostic shader drops ownership clipping; source masks
	# and control holes remain, and the original shader is restored afterward.
	if native:code=code.replace("if(!migration_native_owns(v_vertex.xz))discard;","").replace("if(migration_boundary_owner(v_vertex.xz)!=2)discard;","")
	return code
static func code24(image:Image,x:int,y:int):
	var c=image.get_pixel(x,y)
	return roundi(c.r*255.)*65536+roundi(c.g*255.)*256+roundi(c.b*255.)
static func height(image:Image,x:int,y:int):
	var value=code24(image,x,y)
	return NAN if value==16777215 else HEIGHT_LOW+float(value)*HEIGHT_SPAN/HEIGHT_STEPS
static func normal(image:Image,x:int,y:int):
	var value=code24(image,x,y)
	if value==16777215:return Vector3.INF
	var p=Vector2(float(value/4096),float(value%4096))/4095.*2.-Vector2.ONE
	var n=Vector3(p.x,1.-abs(p.x)-abs(p.y),p.y)
	if n.y<0.:
		var old=n;n.x=(1.-abs(old.z))*(1. if old.x>=0. else -1.);n.z=(1.-abs(old.x))*(1. if old.z>=0. else -1.)
	return n.normalized()
static func metrics(values:Array):
	if values.is_empty():return {"samples":0}
	values.sort();var total=0.
	for value in values:total+=value
	return {"samples":values.size(),"maximum":values.back(),"mean":total/values.size(),"p95":values[mini(values.size()-1,int(ceil(values.size()*.95))-1)]}
func capture(viewport:SubViewport,warmup_ms=0):
	var deadline=Time.get_ticks_msec()+warmup_ms;var frames=0
	while frames<4 or Time.get_ticks_msec()<deadline:
		await viewport.get_tree().process_frame;RenderingServer.force_draw();frames+=1
	return viewport.get_texture().get_image()
func measure(view,viewport:SubViewport,frame,source:MeshInstance3D,rect:Rect2,hidden_roots:Array,output_dir:String,legacy_height:Callable=Callable(),comparison:Callable=Callable()):
	if not is_instance_valid(view) or not is_instance_valid(source) or not source.material_override is ShaderMaterial or source.global_transform!=Transform3D.IDENTITY or view.terrain.can_process():
		return {"completed":false,"reason":"Frozen native terrain, identity source mesh and reviewed material required"}
	if rect not in [Rect2(-512,-512,1024,1024),Rect2(-384,-384,768,768),Rect2(-392,-392,784,784)]:return {"completed":false,"reason":"Reviewed Roma outer/inner/collar rectangle required"}
	var count=roundi(rect.size.x);var half=rect.size.x*.5
	if not DirAccess.dir_exists_absolute(output_dir) or FileAccess.file_exists(output_dir.path_join("rendered-boundary.json")):return {"completed":false,"reason":"New diagnostic output directory required"}
	var terrain=view.terrain;var material=terrain.material;var camera=view.camera;var original_camera=terrain.get_camera()
	var original_code=RenderingServer.shader_get_code(material.get_shader_rid());var source_code=source.material_override.shader.code
	var policy=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/actor-material-review.json")).derivedGround
	if preload("res://terrain_campaign_ground_shader.gd").resolve(source_code,policy).is_empty():return {"completed":false,"reason":"Source ground shader fingerprint is unavailable"}
	var native_code=instrument(original_code,true)
	if native_code.is_empty():return {"completed":false,"reason":"Ground shader vertex/fragment contract unavailable"}
	var source_triangles=preload("res://terrain_legacy_triangle_probe.gd").new()
	if not source_triangles.configure(source,frame,rect.grow(1.)):return {"completed":false,"reason":source_triangles.last_error}
	var saved={"size":viewport.size,"update":viewport.render_target_update_mode,"msaa_3d":viewport.msaa_3d,"screen_space_aa":viewport.screen_space_aa,"use_taa":viewport.use_taa,"scaling_3d_scale":viewport.scaling_3d_scale,"scaling_3d_mode":viewport.scaling_3d_mode,"use_debanding":viewport.use_debanding}
	var original_parameters=material.get("_shader_parameters")
	if not original_parameters is Dictionary:return {"completed":false,"reason":"Native shader parameter restoration contract unavailable"}
	var override=material.shader_override;var enabled=material.shader_override_enabled;var parameters=original_parameters.duplicate();var terrain_visible=terrain.visible
	var debug_flags={}
	for property in material.get_property_list():
		var name=String(property.name)
		if name.begins_with("show_") and material.get(name) is bool:
			debug_flags[name]=material.get(name)
			if debug_flags[name]:material.set(name,false)
	var visibility=[]
	for node in hidden_roots:
		if is_instance_valid(node):visibility.append([node,node.visible]);node.visible=false
	var neutral=Environment.new();neutral.background_mode=Environment.BG_COLOR;neutral.background_color=Color.WHITE;neutral.tonemap_mode=Environment.TONE_MAPPER_LINEAR;neutral.tonemap_exposure=1.
	var probe_camera=Camera3D.new();probe_camera.process_mode=Node.PROCESS_MODE_ALWAYS;probe_camera.environment=neutral;probe_camera.projection=Camera3D.PROJECTION_ORTHOGONAL;probe_camera.near=.5;probe_camera.far=8192.;view.add_child(probe_camera);probe_camera.make_current()
	terrain.set_camera(original_camera)
	viewport.msaa_3d=Viewport.MSAA_DISABLED;viewport.screen_space_aa=Viewport.SCREEN_SPACE_AA_DISABLED;viewport.use_taa=false;viewport.use_debanding=false;viewport.scaling_3d_scale=1.;viewport.scaling_3d_mode=Viewport.SCALING_3D_MODE_BILINEAR;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var shader=Shader.new();shader.code=native_code;material.shader_override=shader;material.shader_override_enabled=true
	FileAccess.open(output_dir.path_join("native-probe.gdshader"),FileAccess.WRITE).store_string(native_code)
	var edges={};var heights=[];var geometric=[];var shading=[];var native_api=[];var legacy_api=[];var errors=[];var lod_current=true;var worst={};var maximum=-1.
	for edge in ["west","east","north","south"]:
		var vertical=edge in ["west","east"];var center=Vector3(-half if edge=="west" else (half if edge=="east" else 0.),0.,-half if edge=="north" else (half if edge=="south" else 0.))
		viewport.size=Vector2i(17,count) if vertical else Vector2i(count,17);probe_camera.keep_aspect=Camera3D.KEEP_HEIGHT if vertical else Camera3D.KEEP_WIDTH;probe_camera.size=rect.size.x;probe_camera.position=center+Vector3(0,2048,0);probe_camera.look_at(center,Vector3.FORWARD)
		probe_camera.force_update_transform()
		var images={}
		terrain.visible=true
		for mode in 3:
			material.set_shader_param("migration_probe_mode",mode)
			var image=await capture(viewport,1000 if edge=="west" and mode==0 else 0);var name=edge+"-native-"+str(mode);images["native"+str(mode)]=image
			if viewport.get_camera_3d()!=probe_camera:errors.append("Probe camera is not current: "+name)
			if "migration_probe_position" not in RenderingServer.shader_get_code(material.get_shader_rid()):errors.append("Native probe shader was replaced: "+name)
			if image.is_empty():errors.append("Empty raster: "+name)
			elif FileAccess.file_exists(output_dir.path_join(name+".png")) or image.save_png(output_dir.path_join(name+".png"))!=OK:errors.append("Cannot retain new raster: "+name)
			lod_current=lod_current and terrain.get_camera()==original_camera and not terrain.can_process()
		var edge_heights=[];var edge_geometric=[];var edge_shading=[];var missing=0
		for i in count:
			var x=8 if vertical else i;var y=i if vertical else 8
			var point=center+Vector3(0,0,float(i)-half+.5) if vertical else center+Vector3(float(i)-half+.5,0,0)
			var legacy_sample=comparison.call(point) if comparison.is_valid() else source_triangles.sample(point);var b=height(images.native0,x,y);var gb=normal(images.native1,x,y);var sb=normal(images.native2,x,y)
			if not legacy_sample.ready or not is_finite(b) or not gb.is_finite() or not sb.is_finite():missing+=1;continue
			var a=legacy_sample.height;var ga=legacy_sample.geometricNormal;var sa=legacy_sample.baseNormal
			var delta=abs(a-b);var g=rad_to_deg(ga.angle_to(gb));var s=rad_to_deg(sa.angle_to(sb))
			heights.append(delta);edge_heights.append(delta);geometric.append(g);edge_geometric.append(g);shading.append(s);edge_shading.append(s)
			var api=terrain.data.get_surface_height(point)
			if is_finite(api):native_api.append(abs(b-api))
			if legacy_height.is_valid():
				var geo=frame.local_to_geo(point);var value=legacy_height.call(geo.lon,geo.lat)
				if is_finite(value):legacy_api.append(abs(a-value*1000.))
			if delta>maximum:maximum=delta;worst={"edge":edge,"pointMetres":[point.x,point.z],"legacyTriangleHeightMetres":a,"nativeRenderedHeightMetres":b,"nativeSurfaceApiHeightMetres":api,"geometricNormalDegrees":g,"baseNormalDegrees":s}
		edges[edge]={"heightDifferenceMetres":metrics(edge_heights),"geometricNormalDegrees":metrics(edge_geometric),"baseNormalDegrees":metrics(edge_shading),"missingSamples":missing}
	# Restore every temporary renderer setting before reporting, including the
	# complete original parameter dictionary and the original LOD camera binding.
	terrain.visible=terrain_visible;material.shader_override=override;material.shader_override_enabled=enabled
	for name in debug_flags:material.set(name,debug_flags[name])
	material.set("_shader_parameters",parameters)
	camera.make_current();terrain.set_camera(original_camera);probe_camera.free()
	for key in saved:viewport.set("render_target_update_mode" if key=="update" else key,saved[key])
	for item in visibility:item[0].visible=item[1]
	var restored=material.shader_override==override and material.shader_override_enabled==enabled and material.get("_shader_parameters")==parameters and viewport.size==saved.size and terrain.get_camera()==original_camera and viewport.get_camera_3d()==camera
	for name in debug_flags:restored=restored and material.get(name)==debug_flags[name]
	for key in saved:restored=restored and viewport.get("render_target_update_mode" if key=="update" else key)==saved[key]
	for item in visibility:restored=restored and item[0].visible==item[1]
	var complete=errors.is_empty() and heights.size()==count*4 and geometric.size()==count*4 and shading.size()==count*4 and native_api.size()==count*4 and (not legacy_height.is_valid() or legacy_api.size()==count*4) and restored and lod_current
	var result={"completed":complete,"errors":errors,"samples":heights.size(),"edges":edges,"heightDifferenceMetres":metrics(heights),"geometricNormalDegrees":metrics(geometric),"baseNormalDegrees":metrics(shading),"nativeRenderedVsSurfaceApiMetres":metrics(native_api),"legacyTriangleVsSharedAuthorityMetres":metrics(legacy_api),"worstHeightDifference":worst,"restored":restored,"lodCameraAndProcessingFrozen":lod_current,"heightWithinDiagnosticOneCentimetre":complete and heights.back()<=.01,"normalWithinDiagnosticOneDegree":complete and geometric.back()<=1.,"eligibleForPublication":false,"legacyMeasurement":"reviewed vertex deformation and source mesh triangle reconstruction; not source GPU raster parity","scope":"Native GPU raster versus frozen source triangles at 4096 boundary centers, one metre spacing, original native LOD camera retained. RGB24 heights and 12-bit-per-axis octahedral normals; no material-normal-map, full zoom/LOD, contact or publication acceptance."}
	var pose=original_camera.global_transform
	result["comparisonSurface"]="explicit boundary triangle callback" if comparison.is_valid() else "original legacy source triangles"
	result["localRectMetres"]=[rect.position.x,rect.position.y,rect.size.x,rect.size.y]
	if comparison.is_valid():result.legacyMeasurement="Explicit boundary mesh triangle query; not legacy source GPU parity";result.scope="Native GPU raster versus prepared boundary triangles at the inner ownership edge; frozen original LOD camera. No contact, visual or publication acceptance."
	if rect==Rect2(-392,-392,784,784):result.scope="Native GPU versus ring collar-to-blend boundary heights and transition-side geometric normals. Exact grid-edge derivatives retain side ambiguity; no contact, visual or publication acceptance."
	result["binding"]={"frame":frame.snapshot(),"sourceShaderSha256":source_code.sha256_text(),"nativeShaderSha256":original_code.sha256_text(),"sourceTrianglesInProbeArea":source_triangles.triangles.size(),"vertexSpacingMetres":terrain.vertex_spacing,"meshSize":terrain.mesh_size,"cameraPositionMetres":[pose.origin.x,pose.origin.y,pose.origin.z],"cameraBasis":[[pose.basis.x.x,pose.basis.x.y,pose.basis.x.z],[pose.basis.y.x,pose.basis.y.y,pose.basis.y.z],[pose.basis.z.x,pose.basis.z.y,pose.basis.z.z]]}
	FileAccess.open(output_dir.path_join("rendered-boundary.json"),FileAccess.WRITE).store_string(JSON.stringify(result,"  "));return result
