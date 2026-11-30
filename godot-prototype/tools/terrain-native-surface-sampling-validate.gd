extends SceneTree
const Frame=preload("res://terrain_coordinate_frame.gd")
const Provider=preload("res://terrain3d_surface_provider.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	if DisplayServer.get_name()=="headless":quit(2);return
	var camera=Camera3D.new();root.add_child(camera);camera.position=Vector3(0,100,100);camera.look_at(Vector3.ZERO);camera.current=true
	var terrain=Terrain3D.new();terrain.region_size=256;terrain.vertex_spacing=8.;terrain.collision_mode=0;root.add_child(terrain);terrain.material.world_background=0
	for rx in [-1,0]:
		for rz in [-1,0]:
			var image=Image.create(256,256,false,Image.FORMAT_RF)
			for z in 256:
				for x in 256:image.set_pixel(x,z,Color(100.+(rx*2048+x*8)*.125+(rz*2048+z*8)*.0625,0,0))
			terrain.data.import_images([image,null,null],Vector3(rx*2048,0,rz*2048))
	var frame=Frame.new(12.5,41.9);var provider=Provider.new(terrain,frame,func(_lon,_lat):return true)
	var maximum=0.
	for point in [Vector3(.1,0,.1),Vector3(-.1,0,-.1),Vector3(-.1,0,24.),Vector3(24.,0,-.1),Vector3(3.25,0,6.5),Vector3.ZERO]:
		var geo=frame.local_to_geo(point);var sampled=provider.sample_surface(geo.lon,geo.lat,true)
		var expected=100.+point.x*.125+point.z*.0625
		check(sampled.status=="ready","Fractional and cross-region surface samples are ready")
		if sampled.status=="ready":
			maximum=maxf(maximum,abs(sampled.elevation_metres-expected))
			check(abs(sampled.elevation_metres-expected)<.0001,"Provider matches the independent analytic plane rather than raw grid steps")
			check(sampled.normal_local.distance_to(Vector3(-.125,1,-.0625).normalized())<.0001,"Native surface normal uses the same interpolated plane")
	var point=Vector3(3.25,0,6.5)
	check(abs(terrain.data.get_height(point)-(100.+point.x*.125+point.z*.0625))>.1,"Fixture distinguishes raw pixel height from interpolated contact height")
	terrain.data.set_control_hole(Vector3.ZERO,true)
	var geo=frame.local_to_geo(Vector3.ZERO)
	check(provider.sample_surface(geo.lon,geo.lat).status=="unavailable","Actual native control holes cannot provide a finite contact height")
	terrain.data.set_control_hole(Vector3.ZERO,false)
	check(provider.sample_surface(geo.lon,geo.lat).status=="ready","Cleared native hole restores the surface")
	terrain.data.remove_regionl(Vector2i(0,0))
	geo=frame.local_to_geo(Vector3(-.1,0,-.1))
	check(provider.sample_surface(geo.lon,geo.lat).status=="unavailable","Missing neighbor interpolation never falls back to a raw edge pixel")
	terrain.free();camera.free();await process_frame
	var view=load("res://terrain3d_roma.tscn").instantiate();root.add_child(view);view.set_process(false)
	var publication=view.surface_authority.publication_revision
	view.terrain.data.set_control_hole(Vector3.ZERO,true);view.terrain.data.update_maps(Terrain3DRegion.TYPE_CONTROL)
	check(view.surface_authority.publication_revision>publication,"Native preview control-hole edits invalidate the shared sampling revision")
	var sampled=view.surface_authority.sample_surface(view.surface_authority.frame.origin_lon,view.surface_authority.frame.origin_lat)
	check(sampled.status!="ready","Updated shared authority rejects the edited native control hole")
	view.terrain.data.set_control_hole(Vector3.ZERO,false);view.terrain.data.update_maps(Terrain3DRegion.TYPE_CONTROL)
	check(view.surface_authority.sample_surface(view.surface_authority.frame.origin_lon,view.surface_authority.frame.origin_lat).status=="ready","Control-hole recovery restores shared native queries")
	view.free();await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"maximumAnalyticPlaneErrorMetres":maximum,"scope":"Actual native fractional/region-boundary contact interpolation, coherent normals, control holes and missing neighbors. Synthetic analytic surface; no live campaign cutover."}
	FileAccess.open("res://evidence/terrain3d/m0c-native-surface-sampling.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("NATIVE_SURFACE_SAMPLING_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
