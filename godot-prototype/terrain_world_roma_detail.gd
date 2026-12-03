extends RefCounted
## Read-only original Roma visual layer in the Italy strategic frame.
const MANIFEST="res://data/terrain3d/italy-details/roma-v3/manifest.json"
var manifest_path=MANIFEST
func _init(path=MANIFEST):manifest_path=path
var terrain
var actors
var manifest={}
var rect=Rect2()
var last_error=""
var grounded_instances=0
var support_vertices=0
var floors=[]
var grounded_scenery=0
var environment=preload("res://terrain_world_city_environment.gd").new()
var coast=preload("res://terrain_world_ostia_coast.gd").new()
func vector(value):
	if value is Array:return Vector3(value[0],value[1],value[2])
	var numbers=str(value).trim_prefix("(").trim_suffix(")").split(",")
	return Vector3(float(numbers[0]),float(numbers[1]),float(numbers[2]))
func native_km(view,legacy):return view.native_height(view.frame.legacy_to_local(legacy)/100.)*.1
func ground_actors(view):
	floors.clear();grounded_instances=0;grounded_scenery=0;support_vertices=0
	for contact in manifest.sourceContacts:
		var center=vector(contact.center);floors.append({"source":center,"height":native_km(view,center)+.00015})
	if floors.is_empty() and manifest.key=="roma":last_error="Original Roma contact census missing";return false
	for index in actors.get_child_count():
		var node=actors.get_child(index);var description=manifest.geometry[index]
		if node is MultiMeshInstance3D:
			node.multimesh=node.multimesh.duplicate(false)
			for i in node.multimesh.instance_count:
				var pose=node.multimesh.get_instance_transform(i);var point=node.transform*pose.origin
				var matched=false
				for floor in floors:
					if Vector2(point.x-floor.source.x,point.z-floor.source.z).length()<.0001:
						pose.origin+=node.transform.basis.inverse()*Vector3(0,floor.height-point.y,0);node.multimesh.set_instance_transform(i,pose);grounded_instances+=1;matched=true;break
				if not matched:
					pose.origin+=node.transform.basis.inverse()*Vector3(0,native_km(view,point)-point.y,0);node.multimesh.set_instance_transform(i,pose)
					if manifest.key=="roma":grounded_scenery+=1
					else:grounded_instances+=1
		elif description.foundation or description.wall:
			var arrays=node.mesh.surface_get_arrays(0);var vertices=arrays[Mesh.ARRAY_VERTEX].duplicate();var original=vertices.duplicate()
			if description.foundation and vertices.size()!=floors.size()*36:last_error="Foundation topology no longer matches original contact order";return false
			var lows={}
			if description.wall:
				for p in vertices:
					var key=Vector2(p.x,p.z);lows[key]=minf(lows.get(key,INF),p.y)
			for i in vertices.size():
				var p=vertices[i];var point=node.transform*p;var surface=native_km(view,point)
				if description.foundation:
					var floor=floors[i/36];p.y=floor.height if absf(point.y-floor.source.y)<.00002 else surface-.0003
				else:p.y+=surface-.0004-lows[Vector2(p.x,p.z)]
				vertices[i]=p;support_vertices+=1
			arrays[Mesh.ARRAY_VERTEX]=vertices
			var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays);mesh.surface_set_material(0,node.mesh.surface_get_material(0));node.mesh=mesh
	return true
func open(view):
	last_error=""
	if view.current_area.id!="italy" or not FileAccess.file_exists(manifest_path):return false
	manifest=JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
	if manifest.frameOriginLonLat!=[view.frame.origin_lon,view.frame.origin_lat]:last_error="Roma detail frame mismatch";return false
	if FileAccess.get_sha256(manifest.actorScene)!=manifest.actorSha256:last_error="Roma actor snapshot changed";return false
	for file in manifest.nativeHashes:
		if FileAccess.get_sha256(manifest.nativeDirectory+"/"+file)!=manifest.nativeHashes[file]:last_error="Roma native tile changed";return false
	if manifest.key=="ostia" and not coast.prepare(view.frame):last_error=coast.last_error;return false
	var s=manifest.startRenderUnits;var size=manifest.imageSize;var spacing=manifest.spacingRenderUnits
	if manifest.key=="ostia":s=coast.manifest.startRenderUnits;size=coast.manifest.imageSize
	rect=Rect2(s[0]+spacing,s[1]+spacing,(size[0]-3)*spacing,(size[1]-3)*spacing)
	terrain=Terrain3D.new();terrain.name=manifest.key.capitalize()+"NativeDetail";terrain.region_size=256;terrain.vertex_spacing=spacing;terrain.mesh_lods=10;terrain.mesh_size=64;terrain.collision_mode=0;terrain.free_editor_textures=false;terrain.data_directory=coast.manifest.nativeDirectory if manifest.key=="ostia" else manifest.nativeDirectory
	terrain.material=Terrain3DMaterial.new();terrain.material.world_background=0;view.add_child(terrain);terrain.set_camera(view.camera)
	var shader=Shader.new();shader.code=view.surface_material.patch(view.area_shader());terrain.material.shader_override=shader;terrain.material.shader_override_enabled=true;terrain.material.show_checkered=false
	view.surface_material.bind(terrain.material,shader,view.frame)
	var bounds=Vector4(rect.position.x,rect.position.y,rect.size.x,rect.size.y)
	terrain.material.set_shader_param("area_detail_rect",bounds);terrain.material.set_shader_param("area_detail_clip",true)
	if manifest.key=="ostia":coast.open(view);coast.bind(terrain.material)
	actors=load(manifest.actorScene).instantiate();actors.name="TransferredRomaBuildingsAndScenery"
	# Source actor mesh/instance coordinates remain kilometres. Apply one exact
	# uniform conversion and origin subtraction to the complete frozen layout.
	actors.transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*10.),Vector3(-view.frame.origin_projected_km[0]*10.,0,-view.frame.origin_projected_km[1]*10.))
	view.add_child(actors)
	if not ground_actors(view):close();return false
	if not environment.open(view,manifest.key):last_error=environment.last_error;close();return false
	return true
func contains(point):return is_instance_valid(terrain) and rect.has_point(Vector2(point.x,point.z))
func height(point):
	var native=terrain.data.get_surface_height(point);var shore=coast.surface(point,native*100.)
	return shore.height/100. if shore.ready else native
func update(distance,surface):
	if is_instance_valid(terrain):surface.update_camera(terrain.material,distance)
	if is_instance_valid(actors):actors.visible=distance<600.
	environment.update(distance)
func close():
	coast.close()
	environment.close()
	if is_instance_valid(actors):actors.free()
	if is_instance_valid(terrain):terrain.free()
	actors=null;terrain=null
