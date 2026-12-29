extends RefCounted
## Cloned actor materials for meshes retaining legacy local vertex units.
const ShaderPreparation=preload("res://terrain_shader_preparation.gd")
var frame
var cache={}
var shaders={}
var shader_sources={}
var shader_identities={}
var shader_identity_hits=0
func remember_shader(source,converted,policy,derived,resolved_path):
	var dependencies=review.get("dependencies",{}).duplicate()
	dependencies.merge(policy.get("dependencies",{}),true)
	if not derived:dependencies[resolved_path]=policy.sha256
	shader_identities[source.get_instance_id()]={"source":weakref(source),"path":source.resource_path,"code":source.code.replace("\r\n","\n"),"review":review.duplicate(true),"dependencies":dependencies,"converted":converted,"convertedCode":converted.code}
	return converted
var visiting={}
var last_error=""
var review
var originals={}
var structures={}
var states={}
var profiling=false
var operation_profile={}
var shader_preparation
var shader_preparation_started=false
var shader_preparation_ready=false
var shader_preparation_cancelled=false
func prepare_material_shaders(source,seen=null):
	if shader_preparation_started or shader_preparation_cancelled:return reject("Shader collection has already ended")
	if source==null:return true
	if seen==null:seen={}
	var id=source.get_instance_id()
	if seen.has(id):return reject("Cyclic material next-pass chain")
	seen[id]=true
	if source.get_script()!=null:return reject("Scripted actor materials require explicit adaptation")
	if source is ShaderMaterial:
		if source.shader==null:return reject("Actor material has no shader")
		if shader_for(source.shader)==null:return false
	elif source is StandardMaterial3D:
		if source.uv1_world_triplanar or source.uv2_world_triplanar:return reject("World-triplanar material requires explicit adaptation")
	else:return reject("Unsupported actor material type")
	return prepare_material_shaders(source.next_pass,seen)
func begin_shader_preparation():
	if shader_preparation_started or shader_preparation_cancelled:return false
	shader_preparation_started=true;shader_preparation=ShaderPreparation.new()
	if not shader_preparation.request(shaders.values()):return reject("Cannot start converted shader preparation")
	return true
func poll_shader_preparation():
	if shader_preparation==null:return {"done":false,"cancelled":shader_preparation_cancelled,"failed":true,"error":"Shader preparation has not started","elapsedUsec":0,"shaderCount":0}
	var state=shader_preparation.poll()
	shader_preparation_ready=state.done and not state.cancelled and not state.failed
	if state.failed:last_error=state.error
	return state
func cancel_shader_preparation():
	shader_preparation_cancelled=true;shader_preparation_ready=false
	if shader_preparation!=null:shader_preparation.cancel()
func profile_operation(label,started,source):
	if not profiling:return
	var elapsed=Time.get_ticks_usec()-started
	if not operation_profile.has(label):operation_profile[label]={"calls":0,"totalUsec":0,"maxUsec":0,"worstSource":""}
	var item=operation_profile[label];item.calls+=1;item.totalUsec+=elapsed
	if elapsed>item.maxUsec:
		item.maxUsec=elapsed;item.worstSource=source.get_class()+":"+source.resource_path
		if source is ShaderMaterial and source.shader!=null:item.worstSource+=" shader="+source.shader.resource_path
static var property_cache={}
static func stored_properties(source):
	# Reviewed materials have fixed property layouts. Cache reflection, not values;
	# shader code is part of the key validation because uniforms can change.
	var key=source.get_class()
	var code=""
	if source is ShaderMaterial and source.shader!=null:key+="/"+str(source.shader.get_instance_id());code=source.shader.code
	if property_cache.has(key) and property_cache[key].code==code:return property_cache[key].names
	var names=PackedStringArray()
	for property in source.get_property_list():
		if (int(property.usage)&PROPERTY_USAGE_STORAGE)==0 or property.name in ["script","next_pass"] or property.name.begins_with("metadata/"):continue
		names.append(property.name)
	property_cache[key]={"code":code,"names":names}
	return names
static func structure(source):
	return [source.get_class(),source.get_script(),source.next_pass,source.shader,source.shader.code if source.shader!=null else null] if source is ShaderMaterial else [source.get_class(),source.get_script(),source.next_pass]
func plan_updates(only_shaders=false):
	var updates=[]
	for id in originals:
		var source=originals[id].get_ref()
		if only_shaders and source!=null and not source is ShaderMaterial:continue
		if source==null or structure(source)!=structures[id]:return reject("Actor material structure changed")
		if source is StandardMaterial3D and (source.uv1_world_triplanar or source.uv2_world_triplanar):return reject("World-triplanar material requires explicit adaptation")
		var current=state_stamp(source)
		if current==states[id]:continue
		var values={}
		for key in stored_properties(source):
			if key=="shader" or key.begins_with("resource_"):continue
			var value=source.get(key)
			if source is StandardMaterial3D and key in ["proximity_fade_distance","distance_fade_min_distance","distance_fade_max_distance"]:value*=1000.
			values[key]=value
		updates.append({"id":id,"source":source,"stamp":current,"values":values})
	return updates
func apply_updates(updates):
	for update in updates:
		for property in update["values"]:cache[update.id].set(property,update["values"][property])
		states[update.id]=update.stamp
func _init(coordinates):
	frame=coordinates
	review=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/actor-material-review.json"))
func reject(message):last_error=message;return null
static func state_stamp(source,depth=0):
	if source==null:return []
	if depth>16:return ["material-pass-depth-exceeded"]
	var names=stored_properties(source)
	var result=[names]
	for property in names:
		var value=source.get(property)
		result.append(value.duplicate(true) if value is Array or value is Dictionary else value)
	if source is ShaderMaterial and source.shader!=null:result.append(source.shader.code)
	result.append(state_stamp(source.next_pass,depth+1))
	return result
func patch_once(code,before,after):
	if code.count(before)!=1:return reject("Reviewed world-space shader expression changed")
	return code.replace(before,after)
func shader_for(source):
	if shader_preparation_started and not shader_preparation_ready:return reject("Converted shader preparation is pending or canceled")
	if shader_preparation_cancelled:return reject("Converted shader preparation was canceled")
	var identity=shader_identities.get(source.get_instance_id(),{})
	if not identity.is_empty() and identity.source.get_ref()==source and identity.path==source.resource_path and identity.code==source.code.replace("\r\n","\n") and identity.review==review:
		# Discovery already resolved this exact immutable source. Keep every file
		# fingerprint check, but do not regenerate the derived source just to find
		# the same converted shader again during each material clone.
		for dependency in identity.dependencies:
			if FileAccess.get_sha256(dependency)!=identity.dependencies[dependency]:return reject("Reviewed shader dependency changed: "+dependency)
		if identity.converted.code!=identity.convertedCode:return reject("Prepared converted shader was modified")
		shader_identity_hits+=1;return identity.converted
	var path=source.resource_path
	# Resource duplication can strip a shader's file path. Accept only exact reviewed
	# source or reproducible reviewed regional ocean decoration, then run all normal
	# source/include fingerprint checks below. Never assign a path to the source.
	if path.is_empty() and review is Dictionary and review.get("shaders") is Dictionary:
		for reviewed_path in review.shaders:
			if source.code.replace("\r\n","\n")==FileAccess.get_file_as_string(reviewed_path).replace("\r\n","\n"):
				path=reviewed_path;break
	var derived={}
	if path in ["","res://terrain.gdshader"] and review is Dictionary:
		derived=preload("res://terrain_campaign_ground_shader.gd").resolve(source.code,review.get("derivedGround",{}))
		if not derived.is_empty():path=derived.path
	if path.is_empty() and review is Dictionary:
		derived=preload("res://terrain_ocean_shader_review.gd").resolve(source.code,review.get("derivedOcean",{}))
		if not derived.is_empty():path=derived.path
	if path.is_empty() and review is Dictionary:
		derived=preload("res://terrain_inland_water_shader.gd").resolve(source.code,review.get("derivedInland",{}))
		if not derived.is_empty():path=derived.path
	if path.is_empty() and review is Dictionary:
		derived=preload("res://terrain_coast_shader_review.gd").resolve(source.code,review.get("derivedCoast",{}))
		if not derived.is_empty():path=derived.path
	if shaders.has(path):
		if source.code.replace("\r\n","\n")!=shader_sources[path]:return reject("Runtime shader conflicts with reviewed path cache")
		var cached_policy=review.shaders[path] if derived.is_empty() else derived
		return remember_shader(source,shaders[path],cached_policy,not derived.is_empty(),path)
	if shader_preparation_started:return reject("Actor shader was not collected before preparation")
	if not review is Dictionary or not review.get("shaders") is Dictionary or (not review.shaders.has(path) and derived.is_empty()):return reject("Actor shader has no metre-space review: "+path)
	for dependency in review.get("dependencies",{}):
		if FileAccess.get_sha256(dependency)!=review.dependencies[dependency]:return reject("Reviewed shader include changed: "+dependency)
	var policy=review.shaders[path] if derived.is_empty() else derived
	for dependency in policy.get("dependencies",{}):
		if FileAccess.get_sha256(dependency)!=policy.dependencies[dependency]:return reject("Reviewed surface include changed: "+dependency)
	if derived.is_empty() and FileAccess.get_sha256(path)!=policy.sha256:return reject("Actor shader source changed since review: "+path)
	var code=FileAccess.get_file_as_string(path) if derived.is_empty() else derived.code
	if source.code.replace("\r\n","\n")!=code.replace("\r\n","\n"):return reject("Runtime actor shader differs from reviewed source")
	shader_sources[path]=code.replace("\r\n","\n")
	if policy.mode=="foliage_world":
		code=patch_once(code,"vec2 origin=MODEL_MATRIX[3].xz;","vec2 origin=MODEL_MATRIX[3].xz*.001+native_frame_origin_km;")
		if code==null:return null
		code=patch_once(code,"position_world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;","position_world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz*.001+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y);")
	elif policy.mode=="vegetation_world":code=patch_once(code,"vec2 anchor=MODEL_MATRIX[3].xz;","vec2 anchor=MODEL_MATRIX[3].xz*.001+native_frame_origin_km;")
	elif policy.mode=="marker_view":code=patch_once(code,"VERTEX.xy*marker_size","VERTEX.xy*marker_size*1000.")
	elif policy.mode=="impostor_world":
		# Billboard dimensions already inherit the 1000x actor basis. Wind is
		# added directly in world space, so convert its phase and amplitude.
		code=patch_once(code,"sin(foliage_time*.8+world_center.x*17.+world_center.z*13.)*.00012","sin(foliage_time*.8+(world_center.x*.001+native_frame_origin_km.x)*17.+(world_center.z*.001+native_frame_origin_km.y)*13.)*.12")
	elif policy.mode=="ocean_world":
		# Preserve kilometre geographic masks, FFT phase, coastal contact and time.
		# Only world-space input/output and the reconstructed camera ray cross units.
		code=patch_once(code,"void vertex(){","void vertex(){\n VERTEX=VERTEX*.001+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y);")
		if code==null:return null
		code=patch_once(code,"world_pos=VERTEX;wave_height=displacement.y*1000.;","world_pos=VERTEX;wave_height=displacement.y*1000.;\n VERTEX=(VERTEX-vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y))*1000.;")
		if code==null:return null
		code=patch_once(code,"vec3 sea_position=render_patch?world_pos:CAMERA_POSITION_WORLD+ray_world*(-CAMERA_POSITION_WORLD.y/min(-.000001,ray_world.y));","vec3 native_camera_km=CAMERA_POSITION_WORLD*.001+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y);\n vec3 sea_position=render_patch?world_pos:native_camera_km+ray_world*(-native_camera_km.y/min(-.000001,ray_world.y));")
	elif policy.mode=="inland_world":
		code=patch_once(code,"world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;","world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz*.001+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y);")
	elif policy.mode=="coast_world":
		code=patch_once(code,"void vertex(){","void vertex(){VERTEX=VERTEX*.001+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y);NORMAL=normalize(NORMAL);")
		if code==null:return null
		var conversion="VERTEX=(VERTEX-vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y))*1000.;"
		if path=="res://coastal_beach.gdshader":code=patch_once(code,"style=COLOR.rg;}","style=COLOR.rg;"+conversion+"}")
		else:
			var wave="VERTEX.y+=.00015+.00030*pow(max(0.,cos(phase)),4.)*smoothstep(0.,12.,offshore);"
			code=patch_once(code,wave,wave+conversion)
	elif policy.mode=="coast_encoded":
		# Dedicated coast nodes keep identity transforms and share immutable
		# encoded instance assets. Preserve every matrix attribute bit; convert
		# only the decoded geographic position and use native culling bounds.
		code=patch_once(code,"VERTEX=(VIEW_MATRIX*vec4(point,1.)).xyz;","VERTEX=(VIEW_MATRIX*vec4((point-vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y))*1000.+vec3(native_frame_origin_residual_m.x,0.,native_frame_origin_residual_m.y),1.)).xyz;")
		if code!=null:code=code.replace("shader_type spatial;","shader_type spatial;\nuniform vec2 native_frame_origin_residual_m;\nconst bool migration_coast_identity_frame=true;")
	elif policy.mode!="mesh_local":return reject("Unknown actor shader review mode")
	if code==null:return null
	if policy.mode in ["foliage_world","vegetation_world","impostor_world","ocean_world","inland_world","coast_world","coast_encoded"]:code=code.replace("shader_type spatial;","shader_type spatial;\nuniform vec2 native_frame_origin_km;")
	var converted=Shader.new();converted.code=code;shaders[path]=converted;return remember_shader(source,converted,policy,not derived.is_empty(),path)
func adapt(source):
	var started=Time.get_ticks_usec()
	var result
	if shader_preparation_cancelled or (shader_preparation_started and not shader_preparation_ready):result=reject("Converted shader preparation is pending or canceled")
	else:result=adapt_internal(source)
	if source!=null:profile_operation("adapt_total",started,source)
	return result
func adapt_internal(source):
	if source==null:return null
	if source.get_script()!=null:return reject("Scripted actor materials require explicit adaptation")
	var id=source.get_instance_id()
	if visiting.has(id):return reject("Cyclic material next-pass chain")
	if cache.has(id):return cache[id]
	visiting[id]=true
	var converted
	if source is ShaderMaterial:
		if source.shader==null:visiting.erase(id);return reject("Actor material has no shader")
		var review_started=Time.get_ticks_usec()
		var shader=shader_for(source.shader)
		profile_operation("shader_review",review_started,source)
		if shader==null:visiting.erase(id);return null
		# Resource.duplicate() reflects the shader through RenderingServer for each
		# material. Reuse the reviewed/cached layout and copy stored parameters;
		# source defaults remain identical in the adapted shader code.
		var create_started=Time.get_ticks_usec()
		converted=ShaderMaterial.new()
		profile_operation("shader_material_create",create_started,source)
		var binding_started=Time.get_ticks_usec()
		converted.shader=shader
		profile_operation("shader_material_bind",binding_started,source)
		var metadata_started=Time.get_ticks_usec()
		converted.render_priority=source.render_priority;converted.resource_name=source.resource_name;converted.resource_local_to_scene=source.resource_local_to_scene
		profile_operation("shader_material_metadata",metadata_started,source)
		var layout_started=Time.get_ticks_usec()
		var properties=stored_properties(source)
		profile_operation("shader_layout",layout_started,source)
		var parameters_started=Time.get_ticks_usec()
		for property in properties:
			if not property.begins_with("shader_parameter/"):continue
			var value=source.get(property)
			if value!=null:converted.set_shader_parameter(property.trim_prefix("shader_parameter/"),value)
		profile_operation("shader_parameters",parameters_started,source)
		var origin_started=Time.get_ticks_usec()
		if "native_frame_origin_km" in shader.code:converted.set_shader_parameter("native_frame_origin_km",Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1]))
		if "native_frame_origin_residual_m" in shader.code:
			var origin_float=Vector2(frame.origin_projected_km[0],frame.origin_projected_km[1])
			converted.set_shader_parameter("native_frame_origin_residual_m",Vector2((float(origin_float.x)-frame.origin_projected_km[0])*1000.,(float(origin_float.y)-frame.origin_projected_km[1])*1000.))
		profile_operation("shader_native_origin",origin_started,source)
	elif source is StandardMaterial3D:
		if source.uv1_world_triplanar or source.uv2_world_triplanar:visiting.erase(id);return reject("World-triplanar material requires explicit adaptation")
		var duplicate_started=Time.get_ticks_usec()
		converted=source.duplicate(false)
		profile_operation("standard_duplicate",duplicate_started,source)
		converted.proximity_fade_distance=source.proximity_fade_distance*1000.
		converted.distance_fade_min_distance=source.distance_fade_min_distance*1000.
		converted.distance_fade_max_distance=source.distance_fade_max_distance*1000.
	else:visiting.erase(id);return reject("Unsupported actor material type")
	var next_pass_started=Time.get_ticks_usec()
	if source.next_pass!=null:
		converted.next_pass=adapt(source.next_pass)
		if converted.next_pass==null:visiting.erase(id);return null
	profile_operation("material_next_pass",next_pass_started,source)
	visiting.erase(id);cache[id]=converted;originals[id]=weakref(source);structures[id]=structure(source)
	var stamp_started=Time.get_ticks_usec()
	states[id]=state_stamp(source)
	profile_operation("state_capture",stamp_started,source)
	return converted
