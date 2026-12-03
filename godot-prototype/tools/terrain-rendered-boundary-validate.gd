extends SceneTree
const Probe=preload("res://terrain_rendered_boundary_probe.gd")
class ProbeView extends Node3D:
	var terrain
	var camera
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func plane_height(x,z):return 100.+x*.125+z*.0625
func solid(color):
	var image=Image.create(2,2,false,Image.FORMAT_RGBA8);image.fill(color);return ImageTexture.create_from_image(image)
func source_plane(frame):
	var vertices=PackedVector3Array();var normals=PackedVector3Array();var uv=PackedVector2Array();var uv2=PackedVector2Array();var colors=PackedColorArray();var tangents=PackedFloat32Array()
	var normal=Vector3(-.125,1.,-.0625).normalized();var tangent=Vector3(normal.y,-normal.x,0).normalized()
	for point in [Vector2(-1024,-1024),Vector2(1024,-1024),Vector2(-1024,1024),Vector2(1024,1024)]:
		var local=Vector3(point.x,plane_height(point.x,point.y),point.y);var geo=frame.local_to_geo(local)
		vertices.append(frame.local_to_legacy(local));normals.append(normal);uv.append(Vector2((geo.lon+12.)/87.,(62.-geo.lat)/50.));uv2.append(Vector2(local.y*.001,0));colors.append(Color(normal.x*.5+.5,normal.y*.5+.5,normal.z*.5+.5));tangents.append_array(PackedFloat32Array([tangent.x,tangent.y,tangent.z,1.]))
	var arrays=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_TANGENT]=tangents;arrays[Mesh.ARRAY_TEX_UV]=uv;arrays[Mesh.ARRAY_TEX_UV2]=uv2;arrays[Mesh.ARRAY_COLOR]=colors;arrays[Mesh.ARRAY_INDEX]=PackedInt32Array([0,2,1,1,2,3])
	var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var source=MeshInstance3D.new();source.mesh=mesh;var material=ShaderMaterial.new();material.shader=Shader.new();material.shader.code=preload("res://terrain_campaign_ground_shader.gd").decorate(FileAccess.get_file_as_string("res://terrain.gdshader"),preload("res://cartography_rollout.gd").new())
	for name in ["regional_land","global_land","strategic_land"]:material.set_shader_parameter(name,solid(Color.WHITE))
	material.set_shader_parameter("reference_lake_bed",solid(Color.BLACK));material.set_shader_parameter("camera_distance",2.);source.material_override=material;return source
func _initialize():call_deferred("run")
func run():
	if DisplayServer.get_name()=="headless":printerr("Rendered boundary fixture requires GPU");quit(2);return
	var viewport=SubViewport.new();viewport.own_world_3d=true;viewport.size=Vector2i(128,128);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
	var view=ProbeView.new();viewport.add_child(view);view.camera=Camera3D.new();view.add_child(view.camera);view.camera.position=Vector3(0,1100,1100);view.camera.look_at(Vector3(0,100,0));view.camera.current=true;view.camera.far=20000.
	var terrain=Terrain3D.new();terrain.region_size=256;terrain.vertex_spacing=8.;terrain.collision_mode=0;view.add_child(terrain);view.terrain=terrain;terrain.material.world_background=0;terrain.set_camera(view.camera)
	for rx in [-1,0]:
		for rz in [-1,0]:
			var image=Image.create(256,256,false,Image.FORMAT_RF)
			for z in 256:
				for x in 256:image.set_pixel(x,z,Color(plane_height(rx*2048+x*8,rz*2048+z*8),0,0))
			terrain.data.import_images([image,null,null],Vector3(rx*2048,0,rz*2048))
	var frame=preload("res://terrain_coordinate_frame.gd").new(13.5,41.5);var source=source_plane(frame);root.add_child(source);source.visible=false
	for i in 8:await process_frame;RenderingServer.force_draw()
	view.process_mode=Node.PROCESS_MODE_DISABLED
	var source_shader=source.material_override.shader;var native_height=terrain.data.get_surface_height(Vector3(512,0,0));var parameters=terrain.material.get("_shader_parameters").duplicate()
	var output=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d/rendered-boundary-fixtures/run-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]).simplify_path();DirAccess.make_dir_recursive_absolute(output)
	ResourceSaver.save(source.mesh,output.path_join("analytic-source.res"))
	var probe=Probe.new();var result=await probe.measure(view,viewport,frame,source,Rect2(-512,-512,1024,1024),[],output,func(lon,lat):var p=frame.geo_to_local(lon,lat);return plane_height(p.x,p.z)*.001)
	check(result.get("completed",false),"Analytic rendered-boundary probe completes all four edges and restores resources: "+JSON.stringify(result))
	if result.get("completed",false):
		check(result.samples==4096,"All one-metre boundary samples have source/native raster heights and normals")
		check(result.heightDifferenceMetres.maximum<.001,"Native/legacy analytic plane raster heights agree within 1 mm")
		check(result.nativeRenderedVsSurfaceApiMetres.maximum<.001 and result.legacyTriangleVsSharedAuthorityMetres.maximum<.001,"Raster codec and reconstructed triangles agree with independent analytic height queries within 1 mm")
		check(result.geometricNormalDegrees.maximum<.1 and result.baseNormalDegrees.maximum<.1,"Both raster normal measurements agree on an analytic slope")
		check(result.restored and result.lodCameraAndProcessingFrozen and not result.eligibleForPublication,"Measurement retains original LOD selection and cannot authorize publication")
	check(source.material_override.shader==source_shader and terrain.material.get("_shader_parameters")==parameters and terrain.data.get_surface_height(Vector3(512,0,0))==native_height,"Original source shader, native parameter dictionary and height maps remain untouched")
	var inner_dir=output.path_join("inner-edge");DirAccess.make_dir_recursive_absolute(inner_dir)
	var independent=func(point):return {"ready":true,"height":plane_height(point.x,point.z),"geometricNormal":Vector3(-.125,1.,-.0625).normalized(),"baseNormal":Vector3(-.125,1.,-.0625).normalized()}
	var inner=await probe.measure(view,viewport,frame,source,Rect2(-384,-384,768,768),[],inner_dir,Callable(),independent)
	check(inner.get("completed",false) and inner.samples==3072 and inner.heightDifferenceMetres.maximum<.001 and inner.geometricNormalDegrees.maximum<.1 and inner.restored,"Inner-edge raster and explicit triangle comparison callback calibrate against independent analytic plane")
	var collar_dir=output.path_join("collar-edge");DirAccess.make_dir_recursive_absolute(collar_dir)
	var collar=await probe.measure(view,viewport,frame,source,Rect2(-392,-392,784,784),[],collar_dir,Callable(),independent)
	check(collar.get("completed",false) and collar.samples==3136 and collar.heightDifferenceMetres.maximum<.001 and collar.geometricNormalDegrees.maximum<.1 and collar.restored,"Collar-to-blend rectangle calibrates against independent analytic height and normal")
	var old_size=terrain.mesh_size;var old_process=terrain.process_mode
	for mesh_size in [128,256]:
		terrain.mesh_size=mesh_size;terrain.process_mode=Node.PROCESS_MODE_ALWAYS
		for i in 8:await process_frame;RenderingServer.force_draw()
		terrain.process_mode=old_process
		var size_dir=output.path_join("mesh-size-"+str(mesh_size));DirAccess.make_dir_recursive_absolute(size_dir)
		var measured=await probe.measure(view,viewport,frame,source,Rect2(-512,-512,1024,1024),[],size_dir)
		check(measured.get("completed",false) and measured.heightDifferenceMetres.maximum<.001 and measured.binding.meshSize==mesh_size,"Analytic raster remains calibrated after native mesh rebuild at size "+str(mesh_size))
	terrain.mesh_size=old_size;terrain.process_mode=Node.PROCESS_MODE_ALWAYS
	for i in 8:await process_frame;RenderingServer.force_draw()
	terrain.process_mode=old_process
	check(terrain.mesh_size==old_size and terrain.data.get_surface_height(Vector3(512,0,0))==native_height,"Geometry experiments restore original mesh size without editing height maps")
	var morph_source=source_plane(frame);root.add_child(morph_source);morph_source.visible=false
	var morph_arrays=morph_source.mesh.surface_get_arrays(0);var parent=morph_arrays[Mesh.ARRAY_TEX_UV2]
	for i in parent.size():parent[i].x-=.01
	morph_arrays[Mesh.ARRAY_TEX_UV2]=parent;var morphed=ArrayMesh.new();morphed.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,morph_arrays);morph_source.mesh=morphed
	for reveal in [0.,.5,1.]:
		morph_source.material_override.set_shader_parameter("reveal",reveal);var triangles=preload("res://terrain_legacy_triangle_probe.gd").new()
		check(triangles.configure(morph_source,frame,Rect2(-513,-513,1026,1026)) and abs(triangles.sample(Vector3(256,0,256)).height-(148.-10.*(1.-reveal)))<.001,"Source triangle reconstruction retains independent parent reveal blend "+str(reveal))
	morph_source.free()
	var saddle=source_plane(frame);root.add_child(saddle);saddle.visible=false;var saddle_arrays=saddle.mesh.surface_get_arrays(0);var saddle_vertices=saddle_arrays[Mesh.ARRAY_VERTEX];saddle_vertices[3].y+=.02;saddle_arrays[Mesh.ARRAY_VERTEX]=saddle_vertices;var saddle_mesh=ArrayMesh.new();saddle_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,saddle_arrays);saddle.mesh=saddle_mesh
	var saddle_probe=preload("res://terrain_legacy_triangle_probe.gd").new();check(saddle_probe.configure(saddle,frame,Rect2(-513,-513,1026,1026)),"Nonplanar source triangle fixture prepares")
	check(abs(saddle_probe.sample(Vector3(256,0,256)).height-153.)<.001 and abs(saddle_probe.sample(Vector3(-256,0,-256)).height-52.)<.001,"Source probe follows the original diagonal triangles rather than bilinear interpolation")
	var saddle_sample=saddle_probe.sample(Vector3(256,0,256));check(saddle_sample.geometricNormal.angle_to(Vector3(-.134765625,1.,-.072265625).normalized())<.0001 and saddle_sample.baseNormal.angle_to(Vector3(-.125,1.,-.0625).normalized())<.0001,"Geometric and interpolated base normals remain distinct")
	saddle.free()
	check(Probe.instrument("shader_type spatial;void vertex(){}void fragment(){}",true).is_empty(),"Unsupported native shader coordinate contract rejects")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"output":output,"measurement":result,"scope":"Native GPU height/geometric/base normal calibration against an independent analytic plane and source triangle reconstruction, including parent reveal and nonplanar diagonal. No source GPU raster parity or campaign seam acceptance."}
	FileAccess.open("res://evidence/terrain3d/m0c-rendered-boundary-fixture.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "));print("RENDERED_BOUNDARY_FIXTURE ",JSON.stringify(report));source.free();viewport.free();quit(0 if failures.is_empty() else 1)
