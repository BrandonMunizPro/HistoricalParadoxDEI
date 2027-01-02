extends RefCounted
## Render the SAME POC nodes in metres; restore their km API before game/input
## processing. Terrain3D itself stays identity/metre-space in this same viewport.
var plugin
var world
var materials
var geometry=[]
var meshes={}
var restored=[]
var drawn=false
var source_transform=Transform3D.IDENTITY
var clip=Vector2.ZERO
var fog=[]
var errors={}
var frames=0
var maximum_ms=0.
var local_materials={}
var local_shaders={}
var clipped_shaders={}
var regional_rect=Rect2()
var frame_materials={}
var frame_meshes={}
var frame_clipped={}
var recent_ms=[]
var before_ms=0.
var timings={}
var encoded_shaders={}
var encoded_nodes={}
var coast_world_bounds={}
var coast_bounds={}
var coast_view_cache=preload("res://poc_coast_view_cache.gd").new()
var source_materials={}
var mesh_sources={}
var uniform_stamps={}
var permanent={}
var mesh_versions={}
var poc_protocols={}
func mesh_changed(id):call_deferred("invalidate_mesh",id)
func invalidate_mesh(id):
	if not meshes.has(id):return
	mesh_versions[id]=mesh_versions.get(id,0)+1;meshes[id]["dirty"]=true
func bindings_unchanged(node,saved):
	if node.material_override!=saved.get("bound_override"):return false
	if saved.get("mesh")!=null and saved.get("bound_version",0)!=mesh_versions.get(saved.mesh.get_instance_id(),0):return false
	if node is MultiMeshInstance3D:return node.multimesh==saved.get("mm") and node.multimesh!=null and node.multimesh.mesh==saved.get("bound_mesh")
	if node is MeshInstance3D:
		if node.mesh!=saved.get("bound_mesh"):return false
		if node.get_surface_override_material_count()!=saved.get("bound_surfaces",{}).size():return false
		for surface in saved.bound_surfaces:
			if node.get_surface_override_material(surface)!=saved.bound_surfaces[surface]:return false
	return true
func original_material(material):return source_materials.get(material.get_instance_id(),material) if material!=null else null
func original_mesh(mesh):return mesh_sources.get(mesh.get_instance_id(),mesh) if mesh!=null else null
func encoded_coast(node):
	var node_id=node.get_instance_id()
	if encoded_nodes.has(node_id):return encoded_nodes[node_id]
	if not node is MultiMeshInstance3D or node.multimesh==null or not node.material_override is ShaderMaterial:encoded_nodes[node_id]=false;return false
	var shader=original_material(node.material_override).shader;var id=shader.get_instance_id()
	if not encoded_shaders.has(id):encoded_shaders[id]=shader.code.sha256_text()==BEACH_ENCODED
	encoded_nodes[node_id]=encoded_shaders[id];return encoded_nodes[node_id]
func coast_world_aabb(node):
	# The versioned persistent source coast chunks never move in gameplay km.
	var id=node.get_instance_id()
	if not coast_world_bounds.has(id):coast_world_bounds[id]=node.global_transform*source_coast_bounds(node)
	return coast_world_bounds[id]
func source_coast_bounds(node):
	var id=node.multimesh.get_instance_id()
	if not coast_bounds.has(id):coast_bounds[id]=node.multimesh.custom_aabb
	return coast_bounds[id]
var draw_contract={}
func flush_transforms():
	# frame_pre_draw runs AFTER SceneTree's ordinary transform notification
	# flush. Explicitly submit these same live nodes before this frame is drawn.
	if not is_instance_valid(world) or not world.is_inside_tree():return
	world.force_update_transform()
	if is_instance_valid(world.camera) and world.camera.is_inside_tree():world.camera.force_update_transform()
	if is_instance_valid(world.sun) and world.sun.is_inside_tree():world.sun.force_update_transform()
	for reference in geometry:
		var node=reference.get_ref()
		if node!=null and node.is_inside_tree() and not node.is_queued_for_deletion():node.force_update_transform()
func cached_shader(code):
	var key=code.sha256_text()
	if not local_shaders.has(key):
		var shader=Shader.new();shader.code=code;local_shaders[key]=shader
		print("POC_SHADER_PREPARE ",key.substr(0,12))
	return local_shaders[key]
const BEACH_WORLD="2cd9779446e6217dc5343c1eff57f1e09b9bd10d3fddecb669391aa6f50632fa"
const BEACH_ENCODED="98eb160d785c8883186ee229b0fcce8464365c3cc1cd4c2d63fa4ce9e2ab16d3"
func poc_material(source):
	# Exact current POC Italy/Sicily decorations of coastal_beach.gdshader.
	# Keep this bounded extension separate from the frozen donor review catalog.
	var code=source.shader.code;var id=source.get_instance_id()
	var previous=poc_protocols.get(id,{})
	if not previous.is_empty() and previous.source.get_ref()==source and previous.shader==source.shader and previous.code==code and previous.path==source.shader.resource_path:return previous.result
	var digest=code.sha256_text()
	var local=not "world_vertex_coords" in code and ("world_pos=VERTEX" in code or source.shader.resource_path=="res://anatolia_surface.gdshader")
	if not local and not digest in [BEACH_WORLD,BEACH_ENCODED]:return remember_poc_protocol(source,code,null)
	var key=str(source.get_instance_id())+"/"+digest
	if local_materials.has(key):return remember_poc_protocol(source,code,local_materials[key])
	if digest==BEACH_WORLD:
		code=code.replace("void vertex(){","void vertex(){VERTEX=VERTEX*.001+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y);NORMAL=normalize(NORMAL);")
		code=code.replace("style=COLOR.rg;}","style=COLOR.rg;VERTEX=(VERTEX-vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y))*1000.;}")
	elif digest==BEACH_ENCODED:
		code=code.replace("VERTEX=(VIEW_MATRIX*vec4(point,1.)).xyz;","VERTEX=(VIEW_MATRIX*vec4((point-vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y))*1000.+vec3(native_frame_origin_residual_m.x,0.,native_frame_origin_residual_m.y),1.)).xyz;")
		code=code.replace("shader_type spatial;","shader_type spatial;\nuniform vec2 native_frame_origin_residual_m;\nconst bool migration_coast_identity_frame=true;")
	if not local:code=code.replace("shader_type spatial;","shader_type spatial;\nuniform vec2 native_frame_origin_km;")
	var copy=ShaderMaterial.new();copy.render_priority=source.render_priority
	copy.shader=source.shader if local else cached_shader(code)
	if not local:
		var origin=Vector2(plugin.frame.origin_projected_km[0],plugin.frame.origin_projected_km[1])
		copy.set_shader_parameter("native_frame_origin_km",origin)
		if digest==BEACH_ENCODED:copy.set_shader_parameter("native_frame_origin_residual_m",Vector2((float(origin.x)-plugin.frame.origin_projected_km[0])*1000.,(float(origin.y)-plugin.frame.origin_projected_km[1])*1000.))
	local_materials[key]=copy;return remember_poc_protocol(source,source.shader.code,copy)
func remember_poc_protocol(source,code,result):
	poc_protocols[source.get_instance_id()]={"source":weakref(source),"shader":source.shader,"code":code,"path":source.shader.resource_path,"result":result}
	return result
func _init(owner):
	plugin=owner;world=owner.world;materials=preload("res://terrain_campaign_materials.gd").new(owner.frame)
	var points=[]
	for lon in [12.,15.8]:
		for lat in [36.4,38.35]:
			var p=world.project(lon,lat);points.append(Vector2(p.x,p.z))
	regional_rect=Rect2(points[0],Vector2.ZERO)
	for p in points:regional_rect=regional_rect.expand(p)
	regional_rect=regional_rect.grow(5.)
	if plugin.italy!=null:
		var r=plugin.italy.rect;var a=plugin.frame.local_to_legacy(Vector3(r.position.x,0.,r.position.y));var b=plugin.frame.local_to_legacy(Vector3(r.end.x,0.,r.end.y))
		regional_rect=regional_rect.merge(Rect2(Vector2(a.x,a.z),Vector2(b.x-a.x,b.z-a.z)).grow(5.))
	if plugin.roma!=null:
		var r=plugin.roma.source.rect;var a=plugin.frame.local_to_legacy(Vector3(r.position.x,0.,r.position.y));var b=plugin.frame.local_to_legacy(Vector3(r.end.x,0.,r.end.y))
		regional_rect=regional_rect.merge(Rect2(Vector2(a.x,a.z),Vector2(b.x-a.x,b.z-a.z)).grow(5.))
	collect(world)
	world.get_tree().node_added.connect(node_added)
	RenderingServer.frame_pre_draw.connect(before_draw)
	RenderingServer.frame_post_draw.connect(after_draw)
func collect(node):
	if plugin==node:return
	if node is SubViewport:return
	if node is GeometryInstance3D:geometry.append(weakref(node))
	for child in node.get_children():collect(child)
func node_added(node):
	if node is GeometryInstance3D and node.get_viewport()==world.get_viewport() and world.is_ancestor_of(node) and not plugin.is_ancestor_of(node):geometry.append(weakref(node))
func record_error(message):
	if errors.has(message):return
	errors[message]=true;push_error("POC_RENDER_SPACE: "+message)
func adapted(source,regional_clip=true):
	if source==null:return null
	source=original_material(source)
	if source is StandardMaterial3D:return source
	if not source is ShaderMaterial:record_error("Unsupported original material "+source.get_class());return source
	var key=str(source.get_instance_id())+"/"+str(regional_clip)
	if frame_materials.has(key):return frame_materials[key]
	# A mesh-local regional overlay entirely outside Sicily already inherits the
	# correct engine transform. Keep its actual source shader; it needs no cutout.
	if not regional_clip and not "world_vertex_coords" in source.shader.code and ("world_pos=VERTEX" in source.shader.code or source.shader.resource_path=="res://anatolia_surface.gdshader"):return source
	var result=poc_material(source)
	# Existing terrain/overlay shaders compute geography in mesh-local km and
	# leave MODEL_MATRIX to the engine. Their local contract is unchanged by the
	# parent render transform; do not pretend the older review catalog covers it.
	if result==null:result=materials.adapt(source)
	if result==null:
		var path="res://../.runtime/poc-unreviewed-"+source.shader.code.sha256_text().substr(0,12)+".gdshader"
		if not FileAccess.file_exists(path):FileAccess.open(path,FileAccess.WRITE).store_string(source.shader.code)
		record_error(materials.last_error+" diagnostic="+path)
		var fallback_key="unsupported/"+str(source.get_instance_id())+"/"+source.shader.code.sha256_text()
		if not local_materials.has(fallback_key):
			var copy=source.duplicate(false);copy.shader=source.shader.duplicate(false);local_materials[fallback_key]=copy
		result=local_materials[fallback_key]
	# Read live ORIGINAL uniforms, retaining their original source objects.
	var values={};var clock=Time.get_ticks_usec()
	for property in materials.stored_properties(source):
		if property.begins_with("shader_parameter/"):
			var value=source.get(property)
			if value!=null:values[property]=value
	timings["uniformReadMs"]=timings.get("uniformReadMs",0.)+(Time.get_ticks_usec()-clock)*.001;clock=Time.get_ticks_usec()
	var stamp=uniform_stamps.get(result.get_instance_id(),{})
	for property in values:
		# Game code can write the live node material as well as retained source
		# references. Copy only source changes; retain direct live-node updates.
		if not stamp.has(property) or stamp[property]!=values[property]:
			result.set(property,values[property])
			var value=values[property];stamp[property]=value.duplicate(true) if value is Array or value is Dictionary else value
	uniform_stamps[result.get_instance_id()]=stamp
	plugin.bind_ownership(result)
	if result!=source:source_materials[result.get_instance_id()]=source
	timings["uniformWriteMs"]=timings.get("uniformWriteMs",0.)+(Time.get_ticks_usec()-clock)*.001
	frame_materials[key]=result
	return result
func native_mesh(source):
	if source==null:return null
	source=original_mesh(source)
	var id=source.get_instance_id()
	if frame_meshes.has(id):return frame_meshes[id]
	if not meshes.has(id) or meshes[id].get("dirty",false):
		var changed=false
		for surface in source.get_surface_count():
			if source.surface_get_material(surface) is ShaderMaterial:changed=true
		var copy=source
		if changed:
			if source is ImmediateMesh:
				copy=ArrayMesh.new()
				var surfaces=[]
				for surface in source.get_surface_count():surfaces.append(preload("res://terrain_multimesh_readback.gd").surface_data(source.get_rid(),surface))
				copy.set("_surfaces",surfaces)
			else:copy=source.duplicate(false)
		var callback=meshes[id].callback if meshes.has(id) else mesh_changed.bind(id)
		if not source.changed.is_connected(callback):source.changed.connect(callback)
		meshes[id]={"source":weakref(source),"mesh":copy,"callback":callback,"dirty":false}
	var entry=meshes[id]
	if entry.mesh==source:return source
	mesh_sources[entry.mesh.get_instance_id()]=source
	for surface in source.get_surface_count():
		var material=adapted(source.surface_get_material(surface))
		if entry.mesh.surface_get_material(surface)!=material:entry.mesh.surface_set_material(surface,material)
	frame_meshes[id]=entry.mesh
	return entry.mesh
func shader_clip(material):
	# Only terrain, ocean and source shore overlays yield their regional pixels.
	if not material is ShaderMaterial:return
	var code=material.shader.code;var expression=""
	if "varying vec3 world_pos;" in code and ("shore_blend_strength" in code or "uniform bool render_patch" in code or "regional_ocean" in code):expression="world_pos.xz"
	elif "varying vec3 point;" in code and ("focus_coast_weight" in code or "migration_coast_identity_frame" in code):expression="point.xz"
	if expression.is_empty() or "poc_sicily_owns" in code:return
	var key=code.sha256_text()
	if clipped_shaders.has(key):material.shader=clipped_shaders[key];return
	var marker="void fragment() {" if code.count("void fragment() {")==1 else "void fragment(){"
	if code.count(marker)!=1:record_error("Source ground/ocean fragment contract changed");return
	var declarations=FileAccess.get_file_as_string("res://poc_sicily_ownership.gdshaderinc")+"\n"
	if "uniform bool render_patch" in code:
		var ray=RegEx.new();ray.compile("vec3 sea_position=[^;]+;")
		var found=ray.search(code)
		if found==null:record_error("Original ocean sea-position contract changed");return
		code=code.replace(found.get_string(),found.get_string()+"if(poc_migrated_owns(sea_position.xz))discard;")
		code=code.replace(marker,declarations+marker)
	else:code=code.replace(marker,declarations+marker+"if(poc_migrated_owns("+expression+"))discard;")
	material.shader=cached_shader(code);clipped_shaders[key]=material.shader
func before_draw():
	if drawn or not plugin.native_ready or plugin.closing or not world.is_inside_tree():return
	var began=Time.get_ticks_usec();restored=[];frame_materials.clear();frame_meshes.clear();frame_clipped.clear()
	timings={}
	# The coast baseline derives shaders from original source materials during
	# startup. Commit stable bindings only after that original producer completes.
	var stable=world.coastal_focus!=null and world.coastal_focus.get("baseline_ready")==true
	if stable:
		# Shared live controls update once per material. Stable geometry bindings
		# need no per-frame surface discovery or mesh/resource replacement.
		for source in source_materials.values():adapted(source)
	coast_view_cache.begin(world.camera)
	var coast_tests=coast_view_cache.tests;var coast_hits=coast_view_cache.hits
	for i in range(geometry.size()-1,-1,-1):
		var node=geometry[i].get_ref()
		if node==null or not node.is_inside_tree() or node.is_queued_for_deletion():geometry.remove_at(i);continue
		if not node.is_visible_in_tree():continue
		var node_id=node.get_instance_id()
		# These exact source coast strips never cast shadows. Avoid converting
		# worldwide batches outside the original camera's kilometre frustum.
		# Godot auto-renames duplicate siblings to @MultiMeshInstance3D@... .
		# Identify the exact source shader protocol, never the display node name.
		if coast_view_cache.enabled and node.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and coast_view_cache.results.has(node_id):
			# These IDs were already qualified as immutable encoded coast chunks
			# for this exact view. Avoid repeating protocol/bounds lookups on hits.
			coast_view_cache.hits+=1
			if not coast_view_cache.results[node_id]:continue
		elif encoded_coast(node) and node.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			var bounds=coast_world_aabb(node)
			# The unchanged source AABB inherits the same 1000x/rebase transform
			# as the camera, so GPU frustum culling remains correct. Keep these
			# nodes untouched rather than hide/show thousands of batches per draw.
			if not coast_view_cache.includes(node_id,bounds):continue
		var row={"node":weakref(node),"override":node.material_override,"end":node.visibility_range_end,"begin":node.visibility_range_begin,"margin":node.visibility_range_end_margin}
		row["persistent"]=stable
		if stable and permanent.has(node_id) and bindings_unchanged(node,permanent[node_id]):
			if encoded_coast(node):
				row["mm"]=node.multimesh;row["gpu_coast"]=true;row["bounds"]=source_coast_bounds(node)
				var b=row.bounds;RenderingServer.multimesh_set_custom_aabb(row.mm.get_rid(),AABB(plugin.frame.legacy_to_local(b.position),b.size*1000.))
				timings["coastRows"]=timings.get("coastRows",0)+1
			if row.end!=0.:node.visibility_range_end=row.end*1000.
			if row.begin!=0.:node.visibility_range_begin=row.begin*1000.
			if row.margin!=0.:node.visibility_range_end_margin=row.margin*1000.
			restored.append(row);continue
		var saved={"node":weakref(node),"override":original_material(node.material_override)}
		if node.material_override is ShaderMaterial:
			var regional_clip=true
			if node is MeshInstance3D and node.mesh!=null:
				var bounds=node.global_transform*node.mesh.get_aabb()
				regional_clip=regional_rect.intersects(Rect2(Vector2(bounds.position.x,bounds.position.z),Vector2(bounds.size.x,bounds.size.z)),true)
			var converted=adapted(node.material_override,regional_clip)
			if converted!=node.material_override and not frame_clipped.has(converted.get_instance_id()):
				shader_clip(converted);plugin.bind_ownership(converted);frame_clipped[converted.get_instance_id()]=true
			if converted!=node.material_override:node.material_override=converted
		if node is MultiMeshInstance3D and node.multimesh!=null:
			row["mm"]=node.multimesh;row["mesh"]=node.multimesh.mesh
			saved["mm"]=row.mm;saved["mesh"]=original_mesh(row.mesh)
			var mesh=native_mesh(row.mesh)
			if mesh!=row.mesh:
				# Change the render binding only. Keep the original MultiMesh mesh
				# resource/instance buffer and avoid Resource.changed cascades.
				if stable:node.multimesh.mesh=mesh
				else:RenderingServer.multimesh_set_mesh(row.mm.get_rid(),mesh.get_rid());row["gpu_mesh"]=true
			if node.material_override is ShaderMaterial and "migration_coast_identity_frame" in node.material_override.shader.code:
				timings["coastRows"]=timings.get("coastRows",0)+1
				row["gpu_coast"]=true;row["bounds"]=source_coast_bounds(node)
				var b=row.bounds;RenderingServer.multimesh_set_custom_aabb(row.mm.get_rid(),AABB(plugin.frame.legacy_to_local(b.position),b.size*1000.))
		elif node is MeshInstance3D:
			row["mesh"]=node.mesh;var mesh=native_mesh(node.mesh)
			saved["mesh"]=original_mesh(row.mesh)
			if mesh!=row.mesh:
				if stable:node.mesh=mesh
				else:RenderingServer.instance_set_base(node.get_instance(),mesh.get_rid());row["gpu_base"]=true
			var overrides={}
			var original_surfaces={}
			for surface in node.get_surface_override_material_count():
				var material=node.get_surface_override_material(surface)
				original_surfaces[surface]=original_material(material)
				if material!=null:
					var converted=adapted(material)
					if converted!=material:overrides[surface]=material;node.set_surface_override_material(surface,converted)
			row["surfaces"]=overrides
			saved["surfaces"]=original_surfaces
		if stable:
			saved["bound_override"]=node.material_override
			if node is MultiMeshInstance3D:saved["bound_mesh"]=node.multimesh.mesh if node.multimesh!=null else null
			elif node is MeshInstance3D:
				saved["bound_mesh"]=node.mesh;saved["bound_surfaces"]={}
				for surface in node.get_surface_override_material_count():saved.bound_surfaces[surface]=node.get_surface_override_material(surface)
			if saved.get("mesh")!=null:saved["bound_version"]=mesh_versions.get(saved.mesh.get_instance_id(),0)
			permanent[node_id]=saved
		if row.end!=0.:node.visibility_range_end=row.end*1000.
		if row.begin!=0.:node.visibility_range_begin=row.begin*1000.
		if row.margin!=0.:node.visibility_range_end_margin=row.margin*1000.
		restored.append(row)
	timings["geometryMs"]=(Time.get_ticks_usec()-began)*.001
	timings["coastFrustumTests"]=coast_view_cache.tests-coast_tests;timings["coastFrustumHits"]=coast_view_cache.hits-coast_hits
	timings["adaptedNodes"]=restored.size()
	source_transform=world.transform;clip=Vector2(world.camera.near,world.camera.far)
	var e=world.scene_environment
	fog=[e.fog_depth_begin,e.fog_depth_end,e.fog_density,e.ssao_radius,world.sun.directional_shadow_max_distance]
	e.fog_depth_begin*=1000.;e.fog_depth_end*=1000.;e.fog_density/=1000.;e.ssao_radius*=1000.;world.sun.directional_shadow_max_distance*=1000.
	world.camera.near*=1000.;world.camera.far*=1000.
	world.transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*1000.),Vector3(-plugin.frame.origin_projected_km[0]*1000.,0,-plugin.frame.origin_projected_km[1]*1000.))
	flush_transforms()
	# The encoded coast matrices are data. Override only their draw transform;
	# changing Node.top_level would rebuild native instances twice per frame.
	for row in restored:
		if row.has("gpu_coast"):RenderingServer.instance_set_transform(row.node.get_ref().get_instance(),Transform3D.IDENTITY)
	timings["drawTransformsMs"]=(Time.get_ticks_usec()-began)*.001-timings.geometryMs
	draw_contract={"cameraMetres":world.camera.global_position,"expectedCameraMetres":plugin.frame.legacy_to_local(world.camera.position),"parentIdentity":plugin.coarse.global_transform==Transform3D.IDENTITY,"fineIdentity":plugin.fine.global_transform==Transform3D.IDENTITY}
	drawn=true;frames+=1;maximum_ms=maxf(maximum_ms,(Time.get_ticks_usec()-began)*.001)
	before_ms=(Time.get_ticks_usec()-began)*.001
	if frames==1:print("POC_RENDER_BRIDGE_FIRST_FRAME geometry=",geometry.size()," ms=",maximum_ms)
func after_draw():
	if not drawn:return
	var began=Time.get_ticks_usec()
	world.transform=source_transform;world.camera.near=clip.x;world.camera.far=clip.y
	var e=world.scene_environment;e.fog_depth_begin=fog[0];e.fog_depth_end=fog[1];e.fog_density=fog[2];e.ssao_radius=fog[3];world.sun.directional_shadow_max_distance=fog[4]
	for row in restored:
		var node=row.node.get_ref()
		if node==null:continue
		var step=Time.get_ticks_usec()
		if not row.persistent and node.material_override!=row.override:node.material_override=row.override
		if row.end!=0.:node.visibility_range_end=row.end
		if row.begin!=0.:node.visibility_range_begin=row.begin
		if row.margin!=0.:node.visibility_range_end_margin=row.margin
		timings["overrideRestoreMs"]=timings.get("overrideRestoreMs",0.)+(Time.get_ticks_usec()-step)*.001;step=Time.get_ticks_usec()
		if row.has("mm"):
			if row.has("gpu_mesh"):RenderingServer.multimesh_set_mesh(row.mm.get_rid(),row.mesh.get_rid())
			if row.has("gpu_coast"):RenderingServer.multimesh_set_custom_aabb(row.mm.get_rid(),row.bounds)
		elif row.has("mesh") and not row.persistent:
			if row.has("gpu_base"):RenderingServer.instance_set_base(node.get_instance(),row.mesh.get_rid())
			for surface in row.surfaces:node.set_surface_override_material(surface,row.surfaces[surface])
		timings["meshRestoreMs"]=timings.get("meshRestoreMs",0.)+(Time.get_ticks_usec()-step)*.001
	restored=[];drawn=false
	timings["restoreMs"]=(Time.get_ticks_usec()-began)*.001
	flush_transforms()
	timings["restoreTransformsMs"]=(Time.get_ticks_usec()-began)*.001-timings.restoreMs
	if frames%60==0 and not permanent.is_empty():prune_retired_bindings()
	recent_ms.append(before_ms+(Time.get_ticks_usec()-began)*.001)
	if recent_ms.size()>120:recent_ms.pop_front()
func remember_material(material,active):
	material=original_material(material)
	while material!=null and not active.has(material.get_instance_id()):
		active[material.get_instance_id()]=true;material=original_material(material.next_pass)
func prune_retired_bindings():
	# Retired original actors must release their buffers and tile textures. Keep
	# derivatives only while their actual source nodes/meshes are still live.
	var active_meshes={};var active_materials={};var active_nodes={}
	for reference in geometry:
		var node=reference.get_ref()
		if node!=null:active_nodes[node.get_instance_id()]=true
	for id in permanent.keys():
		var saved=permanent[id];var node=saved.node.get_ref()
		if node==null:permanent.erase(id);continue
		saved.override=original_material(node.material_override)
		if node.material_override!=null and source_materials.has(node.material_override.get_instance_id()):remember_material(node.material_override,active_materials)
		if node is MultiMeshInstance3D:
			if node.multimesh==null:saved.erase("mm");saved.erase("mesh")
			else:saved["mm"]=node.multimesh;saved["mesh"]=original_mesh(node.multimesh.mesh)
		elif node is MeshInstance3D:
			saved["mesh"]=original_mesh(node.mesh);saved["surfaces"]={}
			for surface in node.get_surface_override_material_count():
				var material=original_material(node.get_surface_override_material(surface));saved.surfaces[surface]=material;remember_material(material,active_materials)
		if saved.get("mesh")!=null:active_meshes[saved.mesh.get_instance_id()]=saved.mesh
	for mesh in active_meshes.values():
		for surface in mesh.get_surface_count():remember_material(mesh.surface_get_material(surface),active_materials)
	for id in meshes.keys():
		if active_meshes.has(id) or frame_meshes.has(id):continue
		var source=meshes[id].source.get_ref()
		if source!=null and source.changed.is_connected(meshes[id].callback):source.changed.disconnect(meshes[id].callback)
		mesh_sources.erase(meshes[id].mesh.get_instance_id());meshes.erase(id)
		mesh_versions.erase(id)
	for id in mesh_sources.keys():
		if not active_meshes.has(mesh_sources[id].get_instance_id()) or instance_from_id(id)==null:mesh_sources.erase(id)
	for id in source_materials.keys():
		if active_materials.has(source_materials[id].get_instance_id()):continue
		source_materials.erase(id);uniform_stamps.erase(id)
	for key in local_materials.keys():
		if not source_materials.has(local_materials[key].get_instance_id()):local_materials.erase(key)
	for id in poc_protocols.keys():
		if not active_materials.has(id):poc_protocols.erase(id)
	plugin.prune_ownership_bindings()
	for id in materials.cache.keys():
		if active_materials.has(id):continue
		materials.cache.erase(id);materials.originals.erase(id);materials.structures.erase(id);materials.states.erase(id)
	for id in encoded_nodes.keys():
		if not active_nodes.has(id):encoded_nodes.erase(id);coast_world_bounds.erase(id)
func close():
	after_draw()
	for entry in meshes.values():
		var source=entry.source.get_ref()
		if source!=null and source.changed.is_connected(entry.callback):source.changed.disconnect(entry.callback)
	frame_materials.clear()
	for id in source_materials.keys():adapted(source_materials[id])
	# Restore current original bindings, with the live values accumulated through
	# either the source controls or direct node controls during the migration.
	for id in source_materials:
		var source=source_materials[id];var converted=instance_from_id(id)
		if converted==null:continue
		var values={}
		for property in materials.stored_properties(source):
			if property.begins_with("shader_parameter/"):values[property]=converted.get(property)
		for property in values:source.set(property,values[property])
	for saved in permanent.values():
		var node=saved.node.get_ref()
		if node==null:continue
		node.material_override=saved.override
		if saved.has("mm"):saved.mm.mesh=saved.mesh
		elif saved.has("mesh"):
			node.mesh=saved.mesh
			var count=node.mesh.get_surface_count() if node.mesh!=null else 0
			for surface in saved.surfaces:
				if surface<count and surface<node.get_surface_override_material_count():node.set_surface_override_material(surface,saved.surfaces[surface])
	permanent.clear()
	if RenderingServer.frame_pre_draw.is_connected(before_draw):RenderingServer.frame_pre_draw.disconnect(before_draw)
	if RenderingServer.frame_post_draw.is_connected(after_draw):RenderingServer.frame_post_draw.disconnect(after_draw)
	if world.get_tree().node_added.is_connected(node_added):world.get_tree().node_added.disconnect(node_added)
func snapshot():return {"frames":frames,"sourceGeometryNodes":geometry.size(),"actorNodesCloned":0,"maximumBridgeMs":maximum_ms,"recentBridgeMeanMs":recent_ms.reduce(func(a,b):return a+b,0.)/maxi(1,recent_ms.size()),"lastFrameTimings":timings,"errors":errors.keys(),"sameViewport":true,"originalCameraCurrent":world.camera.current,"originalWorldVisible":world.visible,"sourceTransformRestored":not drawn and world.transform==Transform3D.IDENTITY,"drawContract":draw_contract}
