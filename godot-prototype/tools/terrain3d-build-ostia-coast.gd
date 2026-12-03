extends SceneTree
const OUT="res://data/terrain3d/italy-coast/ostia-v3/"
const DETAIL="res://data/terrain3d/italy-details/ostia-v1/manifest.json"
const Frame=preload("res://terrain_coordinate_frame.gd")
func _initialize():call_deferred("run")
func sha(bytes):
	var h=HashingContext.new();h.start(HashingContext.HASH_SHA256);h.update(bytes);return h.finish().hex_encode()
func run():
	if FileAccess.file_exists(OUT+"manifest.json"):printerr("Retain versioned coastline; use a new derivative version");quit(2);return
	var frame=Frame.new(13.,42.);var m=JSON.parse_string(FileAccess.get_file_as_string(DETAIL))
	# The old city AOI ends on the sea edge. Extend one native region west,
	# preserving the original four tiles as the inland source of this derivative.
	m.startRenderUnits[0]-=64.;m.imageSize[0]+=256
	var rect=Rect2(m.startRenderUnits[0],m.startRenderUnits[1],m.imageSize[0]*.25,m.imageSize[1]*.25).grow(-5.)
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world);world.capture_done=true
	world.select_site("ostia");world.focus=Vector2(12.235,41.75);world.goal_focus=world.focus;world.distance=3.;world.goal_distance=3.;world.queue_tiles()
	var stable=0;var deadline=Time.get_ticks_msec()+240000
	while Time.get_ticks_msec()<deadline:
		await process_frame;RenderingServer.force_draw();stable=stable+1 if world.is_settled() else 0
		if stable>=6:break
	if stable<6:push_error("Original Ostia shoreline did not settle");world.free();quit(1);return
	world.set_process(false);world.coastal_focus.set_process(false)
	var coast=world.coastal_focus;assert(coast.global_mode and coast.active and coast.beach.mesh!=null)
	var image=coast.field_texture.get_image();assert(image!=null and not image.is_empty(),"Portable source coast field readback required")
	var texture=ImageTexture.create_from_image(image);var actors=Node3D.new();actors.name="OriginalOstiaCoast"
	var adapter=preload("res://terrain_campaign_materials.gd").new(frame);var census=[]
	for source in [coast.beach,coast.surf]:
		var a=source.mesh.surface_get_arrays(0);var ids=PackedInt32Array();var original=a[Mesh.ARRAY_INDEX];var vertices=a[Mesh.ARRAY_VERTEX]
		for i in range(0,original.size(),6):
			var keep=true
			for j in 6:
				var p=frame.legacy_to_local(vertices[original[i+j]])/100.;keep=keep and rect.has_point(Vector2(p.x,p.z))
			if keep:
				for j in 6:ids.append(original[i+j])
		a[Mesh.ARRAY_INDEX]=ids;var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		var node=MeshInstance3D.new();node.name="Beach" if source==coast.beach else "Surf";node.mesh=mesh;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var material=adapter.adapt(source.material_override);assert(material!=null,adapter.last_error)
		material.set_shader_parameter("focus_coast_distance",texture);material.set_shader_parameter("coast_baseline_enabled",false)
		# Do not serialize GPU-only baseline lookup textures. This frozen patch
		# uses its own captured original field and the exact source mesh subset.
		for uniform in material.shader.get_shader_uniform_list():
			if str(uniform.name).begins_with("coast_baseline_") and material.get_shader_parameter(uniform.name) is Texture:material.set_shader_parameter(uniform.name,null)
		node.material_override=material;actors.add_child(node);node.owner=actors
		census.append({"name":node.name,"sourcePath":str(source.get_path()),"vertexSha256":sha(vertices.to_byte_array()),"indexSha256":sha(ids.to_byte_array()),"sourceIndexSha256":sha(original.to_byte_array()),"vertices":vertices.size(),"indices":ids.size()})
	for shader in adapter.shaders.values():shader.code=shader.code.replace("VERTEX=VERTEX*.001+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y);","VERTEX=VERTEX*.1+vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y);").replace("VERTEX=(VERTEX-vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y))*1000.;","VERTEX=(VERTEX-vec3(native_frame_origin_km.x,0.,native_frame_origin_km.y))*10.;")
	# Preserve the existing native sea color/roughness below the source surf.
	# Full original animated ocean remains a separate migration layer.
	var sea=MeshInstance3D.new();sea.name="NativeSeaUnderSurf";sea.mesh=actors.get_child(1).mesh
	var sea_material=actors.get_child(1).material_override.duplicate(false);var shader=Shader.new();shader.code="shader_type spatial;render_mode world_vertex_coords,cull_disabled,shadows_disabled;\n#include \"res://coastal_focus.gdshaderinc\"\nuniform vec2 native_frame_origin_km;varying vec2 legacy_point;void vertex(){legacy_point=VERTEX.xz*.1+native_frame_origin_km;}void fragment(){if(UV.y>0.||focus_coast_sample(legacy_point).r>=0.)discard;ALBEDO=vec3(.012,.075,.125);ROUGHNESS=.35;SPECULAR=.4;NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(0.,1.,0.));}";sea_material.shader=shader;sea.material_override=sea_material;sea.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;actors.add_child(sea);sea.owner=actors
	var probe=preload("res://terrain_world_coast_probe.gd").new();probe.configure(actors.get_child(0).mesh,frame,image,coast.patch_bounds)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"));assert(ResourceSaver.save(texture,OUT+"field.res",ResourceSaver.FLAG_COMPRESS)==OK)
	var packed=PackedScene.new();assert(packed.pack(actors)==OK);assert(ResourceSaver.save(packed,OUT+"actors.scn",ResourceSaver.FLAG_COMPRESS)==OK)
	var original=Terrain3D.new();original.region_size=256;original.vertex_spacing=.25;original.collision_mode=0;original.free_editor_textures=false;original.data_directory=m.nativeDirectory;root.add_child(original);original.visible=false
	var parent=Terrain3D.new();parent.region_size=256;parent.vertex_spacing=16.;parent.collision_mode=0;parent.free_editor_textures=false;parent.data_directory="res://data/terrain3d/world-areas/v1/italy/regions";root.add_child(parent);parent.visible=false
	var bed=Image.create(m.imageSize[0],m.imageSize[1],false,Image.FORMAT_RF);var changed=0;var max_lowering=0.
	for z in bed.get_height():
		for x in bed.get_width():
			var point=Vector3(m.startRenderUnits[0]+x*.25,0,m.startRenderUnits[1]+z*.25);var h=original.data.get_surface_height(point);var legacy=frame.local_to_legacy(point*100.);var field=probe.field_at(legacy)
			var cut=lerpf(.008,.10,field.b);var geo=frame.local_to_geo(point*100.)
			var edge=minf(minf(x,bed.get_width()-1-x),minf(z,bed.get_height()-1-z))*25.
			if not is_finite(h):h=lerpf(parent.data.get_surface_height(point),world.elevation(geo.lon,geo.lat)*10.,smoothstep(0.,500.,edge))
			if field.r>-.23 and field.r<cut+.06 and rect.has_point(Vector2(point.x,point.z)):
				var weight=smoothstep(-.23,-.19,field.r)*(1.-smoothstep(cut*.5,cut+.015,field.r))*smoothstep(500.,550.,edge)
				var target=minf(h,-.05);var lowered=lerpf(h,target,weight);max_lowering=maxf(max_lowering,(h-lowered)*100.);if lowered<h:changed+=1
				h=lowered
			bed.set_pixel(x,z,Color(h,0,0))
		if z%16==0:await process_frame
	var native=Terrain3D.new();native.region_size=256;native.vertex_spacing=.25;native.collision_mode=0;native.free_editor_textures=false;root.add_child(native);native.visible=false;var maps:Array[Image]=[bed,null,null];native.data.import_images(maps,Vector3(m.startRenderUnits[0],0,m.startRenderUnits[1]));native.data.save_directory(OUT+"regions")
	var hashes={}
	for file in DirAccess.get_files_at(OUT+"regions"):
		if file.ends_with(".res"):hashes[file]=FileAccess.get_sha256(OUT+"regions/"+file)
	var sources={}
	for file in [DETAIL,"res://world_coast.gd","res://coastal_beach.gdshader","res://coastal_surf.gdshader","res://coastal_focus.gdshaderinc","res://data/world-coasts/manifest.json","res://terrain_campaign_materials.gd"]:sources[file]=FileAccess.get_sha256(file)
	var report={"schemaVersion":1,"settlementId":m.settlementId,"key":"ostia","actorScene":OUT+"actors.scn","actorSha256":FileAccess.get_sha256(OUT+"actors.scn"),"field":OUT+"field.res","fieldSha256":FileAccess.get_sha256(OUT+"field.res"),"fieldBounds":[coast.patch_bounds.x,coast.patch_bounds.y,coast.patch_bounds.z,coast.patch_bounds.w],"frameOriginLonLat":[13.,42.],"metresPerRenderUnit":100.,"focusLonLat":[12.235,41.75],"startRenderUnits":m.startRenderUnits,"imageSize":m.imageSize,"sourceDistanceKm":3.,"geometry":census,"nativeDirectory":OUT+"regions","nativeHashes":hashes,"changedBedVertices":changed,"maximumBedLoweringMetres":max_lowering,"sources":sources,"regionCutover":false,"scope":"Original beach/surf mesh and captured field subset within Ostia native patch extended one region west to cover the sea edge. Source geometry unchanged; new native presentation bed beneath shore, same native sea response beneath surf. Shared queries resolve highest visible native/beach/sea surface. No new bathymetric measurements, full ocean, harbor or regional-live acceptance."}
	FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("OSTIA_COAST_BUILT ",JSON.stringify({"geometry":census,"changedBedVertices":changed,"maximumBedLoweringMetres":max_lowering}));native.free();original.free();parent.free();actors.free();world.free();quit()
