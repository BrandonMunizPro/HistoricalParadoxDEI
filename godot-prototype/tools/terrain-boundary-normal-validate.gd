extends SceneTree
## Read immutable campaign rasters; independently fit native grid triangles by height.
const Probe=preload("res://terrain_rendered_boundary_probe.gd")
const Triangles=preload("res://terrain_mesh_surface.gd")
var checks=0
var failures=[]
var cells={}
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func cell_models(terrain,key):
	if cells.has(key):return cells[key]
	var points=PackedVector3Array();var normals=PackedVector3Array()
	for offset in [Vector2i(0,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)]:
		var point=Vector3((key.x+offset.x)*8.,0,(key.y+offset.y)*8.);point.y=terrain.data.get_height(point);points.append(point);normals.append(Vector3.UP)
	var models=[]
	for topology in [PackedInt32Array([0,2,1,1,2,3]),PackedInt32Array([0,2,3,0,3,1])]:
		var model=Triangles.new()
		if not model.configure(points,normals,topology):return null
		models.append(model)
	var value={"models":models,"errors":[0.,0.],"samples":0,"selected":-1};cells[key]=value;return value
func cell_key(point):return Vector2i(floori(point.x/8.),floori(point.z/8.))
func position(edge,x,y):
	if edge in ["west","east"]:return Vector3((-384. if edge=="west" else 384.)+x-8.,0.,y-383.5)
	return Vector3(x-383.5,0.,(-384. if edge=="north" else 384.)+y-8.)
func query(point):
	var value=cells.get(cell_key(point))
	if value==null or value.selected<0:return {"ready":false}
	return value.models[value.selected].sample(point)
func run():
	if DisplayServer.get_name()=="headless" or "--building-test-no-save" not in OS.get_cmdline_user_args():printerr("Normal audit requires cold native guard and disabled saving");quit(2);return
	var audit=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/terrain3d/campaign-origin-audit.json"))
	var composition=audit.pairedCapture.boundaryComposition
	var experiment={}
	for item in composition.innerLodExperiments:
		if item.meshSize==256:experiment=item
	if experiment.is_empty():printerr("Completed actual size-256 composition required");quit(2);return
	var binding=experiment.measurement.binding;var input_dir=audit.pairedCapture.path.path_join("boundary-inner-mesh-256")
	check(FileAccess.file_exists(input_dir.path_join("rendered-boundary.json")) and composition.restored and composition.restoredMeshSize==48,"Completed/restored campaign experiment supplies immutable raster inputs")
	var frame=preload("res://terrain_coordinate_frame.gd").new(binding.frame.originLonLat[0],binding.frame.originLonLat[1],int(binding.frame.originRevision))
	var descriptor=JSON.parse_string(FileAccess.get_file_as_string("res://data/roma-terrain.json"))
	var reader=load("res://world.gd").new();reader.mesh_cache_building=true
	var source=MeshInstance3D.new();source.mesh=reader.mesh_from_file(descriptor.mesh,"res://data/regional/roma-local.parent");root.add_child(source);source.visible=false
	var material=ShaderMaterial.new();material.shader=Shader.new();material.shader.code=preload("res://terrain_campaign_ground_shader.gd").decorate(FileAccess.get_file_as_string("res://terrain.gdshader"),preload("res://cartography_rollout.gd").new());source.material_override=material
	var bounds=descriptor.bounds;material.set_shader_parameter("tile_bounds",Vector4(bounds.west,bounds.south,bounds.east,bounds.north));material.set_shader_parameter("neighbors",Vector4.ONE);material.set_shader_parameter("reveal",1.)
	check(material.shader.code.sha256_text()==binding.sourceShaderSha256 and frame.frame_id()==binding.frame.id,"Cold frame/source shader match actual campaign binding")
	var viewport=SubViewport.new();viewport.own_world_3d=true;root.add_child(viewport)
	var view=load("res://terrain3d_roma.tscn").instantiate();var bundle=audit.candidateSurfaceBinding
	check(view.prepare_candidate_bundle(bundle.candidateBundlePath,bundle.candidateBundleSha256),"Immutable campaign guard prepares cold without rewriting data")
	viewport.add_child(view);view.set_process(false)
	for i in 4:await process_frame
	var provider=preload("res://terrain3d_surface_provider.gd").new(view.terrain,frame)
	var ring=preload("res://terrain_boundary_surface.gd").new()
	check(ring.configure(frame,provider,source,Rect2(-384,-384,768,768),Rect2(-512,-512,1024,1024),8.,func():return 1,func():return 1),"Same real-Roma boundary ring reconstructs privately: "+ring.last_error)
	if not ring.is_ready():ring.close();viewport.free();source.free();reader.free();quit(1);return
	check(ring.snapshot().vertices==composition.surface.vertices and ring.snapshot().triangles==composition.surface.triangles,"Reconstructed ring census agrees with actual campaign composition")
	var images={};var input_hashes={};var unavailable=0
	for edge in ["west","east","north","south"]:
		var path=input_dir.path_join(edge+"-native-0.png");var heights=Image.load_from_file(path);input_hashes[path]=FileAccess.get_sha256(path)
		var normal_path=input_dir.path_join(edge+"-native-1.png");var normals=Image.load_from_file(normal_path);input_hashes[normal_path]=FileAccess.get_sha256(normal_path);images[edge]={"heights":heights,"normals":normals}
		check(heights.get_size()==(Vector2i(17,768) if edge in ["west","east"] else Vector2i(768,17)) and normals.get_size()==heights.get_size(),"Retained height/normal raster dimensions match edge "+edge)
		for y in heights.get_height():
			for x in heights.get_width():
				var point=position(edge,x,y)
				# Exact grid lines can be assigned to either neighboring cell by
				# GPU interpolation; fit only strict cell-interior height samples.
				if abs(point.x-snappedf(point.x,8.))<.001 or abs(point.z-snappedf(point.z,8.))<.001:continue
				var height=Probe.height(heights,x,y);var cell=cell_models(view.terrain,cell_key(point))
				if not is_finite(height) or cell==null:unavailable+=1;continue
				for diagonal in 2:
					var value=cell.models[diagonal].sample(point)
					if not value.ready:unavailable+=1;continue
					cell.errors[diagonal]=maxf(cell.errors[diagonal],abs(height-value.height))
				cell.samples+=1
	var fitted=0;var invalid=0;var fitted_height=[];var ambiguous=0;var diagonals=[0,0];var unique_diagonals=[0,0];var api_errors=[]
	for cell in cells.values():
		cell.selected=0 if cell.errors[0]<=cell.errors[1] else 1
		if cell.samples<4 or cell.errors[cell.selected]>.001:invalid+=1;cell.selected=-1;continue
		if maxf(cell.errors[0],cell.errors[1])<=.001:ambiguous+=1
		else:unique_diagonals[cell.selected]+=1
		fitted+=1;diagonals[cell.selected]+=1;fitted_height.append(cell.errors[cell.selected])
	check(unavailable==0 and invalid==0 and fitted>500,"All observed native cells fit a grid-triangle diagonal by height alone within 1 mm")
	for key in cells:
		var cell=cells[key]
		if cell.selected<0:continue
		var point=Vector3(key.x*8.+2.25,0,key.y*8.+4.75);var height=view.terrain.data.get_surface_height(point);var model=cell.models[cell.selected].sample(point)
		if is_finite(height) and model.ready:api_errors.append(abs(height-model.height))
	check(api_errors.size()==fitted,"Off-grid native surface API cross-check covers every fitted cell")
	var gpu_normals=[];var gpu_heights=[];var quad_count=0;var skipped=0;var edges={}
	for edge in images:
		var heights=images[edge].heights;var normals=images[edge].normals;var edge_errors=[]
		for y in range(0,heights.get_height()-1,2):
			for x in range(0,heights.get_width()-1,2):
				var point=position(edge,x,y);var value=query(point)
				if not value.ready:skipped+=1;continue
				var key=cell_key(point);var same=true
				for delta in [Vector2i.ZERO,Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)]:
					var q=position(edge,x+delta.x,y+delta.y);var sampled=query(q)
					if cell_key(q)!=key or not sampled.ready or sampled.triangle!=value.triangle or abs(q.x-snappedf(q.x,8.))<.001 or abs(q.z-snappedf(q.z,8.))<.001:same=false
				if not same:skipped+=1;continue
				var measured=Probe.normal(normals,x,y);var measured_height=Probe.height(heights,x,y)
				if not measured.is_finite() or not is_finite(measured_height):unavailable+=1;continue
				var error=rad_to_deg(value.geometricNormal.angle_to(measured));gpu_normals.append(error);edge_errors.append(error);gpu_heights.append(abs(value.height-measured_height));quad_count+=1
		edges[edge]={"gpuVsHeightFittedTriangleNormalDegrees":Probe.metrics(edge_errors)}
	check(unavailable==0 and quad_count>1000,"GPU derivative comparisons use complete 2x2 quads inside individual native triangles")
	check(Probe.metrics(gpu_normals).get("maximum",INF)<.1 and Probe.metrics(gpu_heights).get("maximum",INF)<.001,"Height-fitted native triangles independently reproduce GPU heights and geometric normals")
	var intrinsic=[];var ring_outside=[];var ring_inside=[];var old_line=[];var count=0;var missing=0;var worst={};var maximum=-1.
	for edge in images:
		var outward=Vector3(-1,0,0) if edge=="west" else (Vector3(1,0,0) if edge=="east" else (Vector3(0,0,-1) if edge=="north" else Vector3(0,0,1)))
		for i in 768:
			var point=position(edge,8,i) if edge in ["west","east"] else position(edge,i,8)
			var inside=query(point-outward*.01);var outside=query(point+outward*.01);var boundary=ring.index.sample(point)
			if not inside.ready or not outside.ready or not boundary.ready:missing+=1;continue
			var original=rad_to_deg(inside.geometricNormal.angle_to(outside.geometricNormal));var added=rad_to_deg(boundary.geometricNormal.angle_to(outside.geometricNormal));var joined=rad_to_deg(boundary.geometricNormal.angle_to(inside.geometricNormal))
			intrinsic.append(original);ring_outside.append(added);ring_inside.append(joined);count+=1
			var normal=Probe.normal(images[edge].normals,8,i) if edge in ["west","east"] else Probe.normal(images[edge].normals,i,8)
			old_line.append(rad_to_deg(normal.angle_to(boundary.geometricNormal)))
			if added>maximum:
				maximum=added;var vertices=[]
				for offset in 3:
					var vertex=ring.index.vertices[ring.index.indices[int(boundary.triangle)*3+offset]];vertices.append([vertex.x,vertex.y,vertex.z])
				worst={"edge":edge,"pointMetres":[point.x,point.z],"ringTriangle":boundary.triangle,"ringVerticesMetres":vertices,"nativeAcrossGridEdgeDegrees":original,"ringVsNativeExteriorDegrees":added,"ringVsNativeInteriorDegrees":joined}
	check(missing==0 and count==3072,"Both sides of every actual inner-edge position have fitted native and ring triangle normals")
	check(abs(Probe.metrics(old_line).maximum-experiment.measurement.geometricNormalDegrees.maximum)<.001,"Cold ring and immutable rasters reproduce the prior 4.67-degree edge result")
	var collar=preload("res://terrain_boundary_surface.gd").new()
	check(collar.configure(frame,provider,source,ring.inner,ring.outer,8.,func():return 1,func():return 1,Callable(),true),"Opt-in native grid collar builds against same original source/guard")
	var collar_heights=[];var collar_normals=[];var collar_join=[];var collar_missing=0
	for edge in images:
		var outward=Vector3(-1,0,0) if edge=="west" else (Vector3(1,0,0) if edge=="east" else (Vector3(0,0,-1) if edge=="north" else Vector3(0,0,1)))
		for i in 768:
			var point=position(edge,8,i) if edge in ["west","east"] else position(edge,i,8)
			var q=point+outward*.01;var actual=collar.index.sample(q);var native=query(q);var joined=collar.index.sample(point)
			if not actual.ready or not native.ready or not joined.ready:collar_missing+=1;continue
			collar_heights.append(abs(actual.height-native.height));collar_normals.append(rad_to_deg(actual.geometricNormal.angle_to(native.geometricNormal)))
			var original=ring.index.sample(point);collar_join.append(abs(joined.height-original.height))
	check(collar_missing==0 and collar_heights.size()==3072,"Native collar covers every measured exterior edge position")
	check(Probe.metrics(collar_heights).get("maximum",INF)<.001 and Probe.metrics(collar_normals).get("maximum",INF)<.05,"Native collar adds no geometric slope versus actual fitted native exterior triangles")
	check(Probe.metrics(collar_join).get("maximum",INF)<.001,"Collar preserves original inner-edge heights")
	var outer_errors=[]
	for edge in ["west","east","north","south"]:
		for i in 1024:
			var point=Vector3(-512. if edge=="west" else (512. if edge=="east" else i-511.5),0.,-512. if edge=="north" else (512. if edge=="south" else i-511.5))
			var actual=collar.index.sample(point);var original=ring.source_index.sample(point)
			if not actual.ready or not original.ready:collar_missing+=1;continue
			outer_errors.append(abs(actual.height-original.height))
	check(collar_missing==0 and outer_errors.size()==4096 and Probe.metrics(outer_errors).get("maximum",INF)<.001,"Collar variant retains original source outer join at all 4096 points")
	var collar_report={"snapshot":collar.snapshot(),"nativeExteriorHeightMetres":Probe.metrics(collar_heights),"nativeExteriorNormalDegrees":Probe.metrics(collar_normals),"innerJoinHeightMetres":Probe.metrics(collar_join),"outerOriginalSourceHeightMetres":Probe.metrics(outer_errors),"scope":"Private collar preserves fine native exterior triangles at original inner edge. Remaining blend band, native interior API, supported LOD and campaign staging not accepted."};collar.close()
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"inputDirectory":input_dir,"inputHashes":input_hashes,"bundle":bundle,"fittedNativeCells":fitted,"heightAmbiguousCells":ambiguous,"selectedDiagonals":diagonals,"unambiguousDiagonals":unique_diagonals,"nativeApiVsFittedTriangleHeightMetres":Probe.metrics(api_errors),"heightFitMaximumPerCellMetres":Probe.metrics(fitted_height),"sameTriangleQuads":quad_count,"skippedGridOrTriangleEdgeQuads":skipped,"nativeGpuVsFittedTriangleNormalDegrees":Probe.metrics(gpu_normals),"nativeGpuVsFittedHeightMetres":Probe.metrics(gpu_heights),"nativeAcrossGridEdgeDegrees":Probe.metrics(intrinsic),"ringVsNativeExteriorDegrees":Probe.metrics(ring_outside),"ringVsNativeInteriorDegrees":Probe.metrics(ring_inside),"reproducedOriginalEdgeDegrees":Probe.metrics(old_line),"edges":edges,"worstAdditionalExteriorChange":worst,"eligibleForPublication":false,"scope":"Actual size-256 campaign rasters; native diagonal inferred solely from immutable vertex heights and off-grid raster heights, independently checked by same-triangle GPU derivative quads. Cold reconstructed source/ring; no geometry edits, production performance, contacts or publication acceptance."}
	report["nativeGridCollar"]=collar_report
	FileAccess.open("res://evidence/terrain3d/m0c-boundary-normals.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "));print("BOUNDARY_NORMAL_AUDIT ",JSON.stringify(report));ring.close();viewport.free();source.free();reader.free();quit(0 if failures.is_empty() else 1)
