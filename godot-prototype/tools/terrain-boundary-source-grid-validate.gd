extends SceneTree
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	if DisplayServer.get_name()=="headless" or not OS.get_cmdline_user_args().has("--building-test-no-save"):printerr("Source-grid audit requires GPU and disabled saving");quit(2);return
	var current=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/terrain3d/campaign-origin-audit.json"))
	var binding=current.pairedCapture.renderedBoundary.binding
	var frame=preload("res://terrain_coordinate_frame.gd").new(binding.frame.originLonLat[0],binding.frame.originLonLat[1])
	var descriptor=JSON.parse_string(FileAccess.get_file_as_string("res://data/roma-terrain.json"))
	var reader=load("res://world.gd").new();reader.mesh_cache_building=true
	var source=MeshInstance3D.new();source.mesh=reader.mesh_from_file(descriptor.mesh,"res://data/regional/roma-local.parent");root.add_child(source);source.visible=false
	var material=ShaderMaterial.new();material.shader=Shader.new();material.shader.code=preload("res://terrain_campaign_ground_shader.gd").decorate(FileAccess.get_file_as_string("res://terrain.gdshader"),preload("res://cartography_rollout.gd").new());source.material_override=material
	var bounds=descriptor.bounds;material.set_shader_parameter("tile_bounds",Vector4(bounds.west,bounds.south,bounds.east,bounds.north));material.set_shader_parameter("neighbors",Vector4.ONE);material.set_shader_parameter("reveal",1.)
	check(material.shader.code.sha256_text()==binding.sourceShaderSha256,"Cold source shader reproduces actual campaign boundary binding")
	var triangles=preload("res://terrain_legacy_triangle_probe.gd").new()
	check(triangles.configure(source,frame,Rect2(-513,-513,1026,1026)) and triangles.triangles.size()==binding.sourceTrianglesInProbeArea,"Cold source triangle census reproduces the actual measurement")
	var viewport=SubViewport.new();viewport.own_world_3d=true;root.add_child(viewport)
	var view=load("res://terrain3d_roma.tscn").instantiate();var bundle=current.candidateSurfaceBinding
	check(view.prepare_candidate_bundle(bundle.candidateBundlePath,bundle.candidateBundleSha256),"Immutable measured guard bundle configures before initialization")
	viewport.add_child(view);view.set_process(false)
	for child in view.get_children():
		if child is CanvasLayer or child is Label3D:child.visible=false
	for i in 4:await process_frame
	var entry={"descriptor":descriptor,"heights":FileAccess.get_file_as_bytes("res://"+descriptor.heights).to_float32_array(),"neighbors":Vector4.ONE,"reveal":1.}
	var vertex_errors=[];var fractional_errors=[];var source_errors=[];var counts={"vertices":0,"fractional":0};var missing=0
	for edge in ["west","east","north","south"]:
		var vertical=edge in ["west","east"];var center=Vector3(-512. if edge=="west" else (512. if edge=="east" else 0.),0.,-512. if edge=="north" else (512. if edge=="south" else 0.))
		for kind in ["vertices","fractional"]:
			for i in (129 if kind=="vertices" else 1024):
				var along=-512.+i*8. if kind=="vertices" else float(i)-511.5
				var point=center+(Vector3(0,0,along) if vertical else Vector3(along,0,0));var geo=frame.local_to_geo(point)
				var native=view.terrain.data.get_surface_height(point);var original=reader.sample_entry(entry,geo.lon,geo.lat)*1000.;var triangle=triangles.sample(point)
				if not is_finite(native) or not is_finite(original) or not triangle.ready:missing+=1;continue
				counts[kind]+=1;source_errors.append(abs(triangle.height-original))
				if kind=="vertices":vertex_errors.append(abs(native-original))
				else:fractional_errors.append(abs(native-original))
	check(missing==0 and counts.vertices==516 and counts.fractional==4096,"All exact 8 m vertices and fractional boundary positions are available")
	var metric=preload("res://terrain_rendered_boundary_probe.gd")
	var vertices=metric.metrics(vertex_errors);var fractional=metric.metrics(fractional_errors);var source_metric=metric.metrics(source_errors)
	check(vertices.get("maximum",INF)<.001,"Imported native boundary vertices retain delivered source heights within 1 mm")
	check(source_metric.get("maximum",INF)<.001,"Reconstructed source triangles retain original source sampler agreement within 1 mm")
	var hashes={}
	for path in ["res://data/roma-terrain.json","res://"+descriptor.mesh,"res://"+descriptor.heights]:hashes[path]=FileAccess.get_sha256(path)
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"counts":counts,"nativeVertexVsOriginalSourceMetres":vertices,"fractionalNativeVsOriginalSourceMetres":fractional,"sourceTriangleVsOriginalSourceMetres":source_metric,"sourceHashes":hashes,"bundle":bundle,"eligibleForPublication":false,"scope":"Cold immutable native guard and the same original Roma source mesh/height sampler; exact vertices versus between-vertex interpolation. Reproduces source shader/census binding, not full campaign feature or source GPU raster parity."}
	FileAccess.open("res://evidence/terrain3d/m0c-boundary-source-grid.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "));print("BOUNDARY_SOURCE_GRID ",JSON.stringify(report));viewport.free();source.free();reader.free();quit(0 if failures.is_empty() else 1)
