extends RefCounted
## Frozen original regional scenery/rivers, grounded by the private native API.
var actors
var manifest={}
var last_error=""
var instances=0
var river_vertices=0
func open(view,key):
	var path="res://data/terrain3d/italy-environment/"+key+"-v1/manifest.json"
	if not key in ["ostia","aricia"]:return true
	if not FileAccess.file_exists(path):last_error="Missing accepted "+key+" environment";return false
	manifest=JSON.parse_string(FileAccess.get_file_as_string(path))
	if manifest.key!=key or manifest.frameOriginLonLat!=[view.frame.origin_lon,view.frame.origin_lat] or manifest.metresPerRenderUnit!=100.:last_error="Environment identity/frame mismatch";return false
	if FileAccess.get_sha256(manifest.actorScene)!=manifest.actorSha256 or FileAccess.get_sha256(manifest.detailManifest)!=manifest.detailManifestSha256:last_error="Environment derivative/terrain binding changed";return false
	for source in manifest.sources:
		if FileAccess.get_sha256(source)!=manifest.sources[source]:last_error="Environment source changed: "+source;return false
	actors=load(manifest.actorScene).instantiate();actors.name=key.capitalize()+"TransferredEnvironment"
	actors.transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*10.),Vector3(-view.frame.origin_projected_km[0]*10.,0,-view.frame.origin_projected_km[1]*10.));view.add_child(actors)
	instances=0;river_vertices=0
	for node in actors.get_children():
		if node is MultiMeshInstance3D:
			node.multimesh=node.multimesh.duplicate(false);var offsets=node.get_meta("source_ground_offsets_km")
			for i in node.multimesh.instance_count:
				var pose=node.multimesh.get_instance_transform(i);var point=node.transform*pose.origin
				var height=view.native_height(view.frame.legacy_to_local(point)/100.)*.1+offsets[i]
				pose.origin+=node.transform.basis.inverse()*Vector3(0,height-point.y,0);node.multimesh.set_instance_transform(i,pose);instances+=1
		elif node is MeshInstance3D:
			var mesh=ArrayMesh.new()
			for surface in node.mesh.get_surface_count():
				var arrays=node.mesh.surface_get_arrays(surface);var vertices=arrays[Mesh.ARRAY_VERTEX].duplicate()
				for i in range(0,vertices.size(),6):
					for bank in [[0,1,3],[2,4,5]]:
						var height=-INF
						for offset in bank:
							var point=node.transform*vertices[i+offset];height=maxf(height,view.native_height(view.frame.legacy_to_local(point)/100.)*.1+.003)
						for offset in bank:
							var point=node.transform*vertices[i+offset];vertices[i+offset]+=node.transform.basis.inverse()*Vector3(0,height-point.y,0)
				arrays[Mesh.ARRAY_VERTEX]=vertices;mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays);mesh.surface_set_material(surface,node.mesh.surface_get_material(surface));river_vertices+=vertices.size()
			node.mesh=mesh
	return true
func update(distance):
	if is_instance_valid(actors):actors.visible=distance<370.
func close():
	if is_instance_valid(actors):actors.free()
	actors=null;instances=0;river_vertices=0;last_error=""
