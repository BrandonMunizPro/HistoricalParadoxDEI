extends SceneTree
const CampaignUI=preload("res://ui/campaign_ui.gd")
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/roma/manifest.json"))
	var original=FileAccess.get_sha256("res://"+manifest.source)
	check(original==manifest.sourceSha256,"Original geographic heights are unchanged")
	var view=load("res://terrain3d_roma.tscn").instantiate();root.add_child(view)
	check(view.terrain.version=="1.1.0","Official Terrain3D extension loads")
	check(view.terrain.vertex_spacing==8.,"Metre-space vertex spacing is explicit")
	check(view.terrain.data.get_regions_active().size()==4,"Four saved geographic regions reload in a fresh process")
	check(view.terrain.assets.get_texture_count()==3,"Grass, soil and rock texture sets reload")
	var first_texture=view.terrain.assets.get_texture_asset(0).albedo_texture.get_image()
	for index in 3:
		var texture=view.terrain.assets.get_texture_asset(index)
		for image in [texture.albedo_texture.get_image(),texture.normal_texture.get_image()]:
			check(image.get_size()==first_texture.get_size() and image.get_format()==first_texture.get_format(),"Terrain texture array dimensions and formats agree")
	check(view.terrain.material.world_background==0,"Geographic preview does not invent demo noise outside imported data")
	var heights=FileAccess.get_file_as_bytes("res://"+manifest.source).to_float32_array()
	var d=JSON.parse_string(FileAccess.get_file_as_string("res://data/roma-terrain.json"))
	var projection=load("res://world.gd").new()
	var origin=projection.project(manifest.originLonLat[0],manifest.originLonLat[1])
	for position in [Vector3.ZERO,Vector3(-1024,0,-1024),Vector3(1024,0,-1024),Vector3(-1024,0,1024),Vector3(1024,0,1024)]:
		var geo=projection.unproject(origin+position*.001)
		var x=(geo.x-d.bounds.west)/(d.bounds.east-d.bounds.west)*(d.width-1);var y=(d.bounds.north-geo.y)/(d.bounds.north-d.bounds.south)*(d.height-1)
		var ix=int(x);var iy=int(y);var w=int(d.width)
		var expected=maxf(1.,lerpf(lerpf(heights[iy*w+ix],heights[iy*w+ix+1],x-ix),lerpf(heights[(iy+1)*w+ix],heights[(iy+1)*w+ix+1],x-ix),y-iy)*1.5)
		var actual=view.terrain.data.get_height(position)
		check(is_finite(actual) and abs(actual-expected)<.02,"Projected height and metre conversion agree at "+str(position))
	projection.free()
	var wheel=InputEventMouseButton.new();wheel.pressed=true;wheel.button_index=MOUSE_BUTTON_WHEEL_UP
	view._unhandled_input(wheel);check(view.distance<2100.,"Wheel zoom changes terrain-view camera")
	var movement=InputEventMouseMotion.new();movement.button_mask=MOUSE_BUTTON_MASK_RIGHT;movement.relative=Vector2(20,10)
	view._unhandled_input(movement);check(view.yaw!=25.,"Right drag orbits terrain-view camera")
	if OS.get_cmdline_user_args().has("--capture"):
		root.size=Vector2i(1280,800);root.msaa_3d=Viewport.MSAA_4X
		view.distance=1600.;view.update_camera()
		for frame in 30:await process_frame;RenderingServer.force_draw()
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://evidence/terrain3d"))
		check(root.get_texture().get_image().save_png("res://evidence/terrain3d/roma.png")==OK,"Native Terrain3D map screenshot saved")
	view.free();await process_frame
	if OS.get_cmdline_user_args().has("--capture"):
		# Exercise the actual campaign window entry without loading the huge map.
		var ui=CampaignUI.new();root.add_child(ui);ui.root=Control.new();ui.add_child(ui.root)
		var world=Node3D.new();root.add_child(world);world.set_process(true);ui.world=world
		for scene_path in ["res://terrain3d_roma.tscn","res://terrain3d_roma.tscn","res://terrain3d_reference.tscn"]:
			ui.show_terrain3d_map(scene_path)
			check(not world.is_processing(),"Opening preview suspends campaign updates")
			check(root.disable_3d,"Opening preview suspends background campaign 3D rendering")
			var preview=ui.terrain_map_window.get_child(0)
			for frame in 4:await process_frame;RenderingServer.force_draw()
			preview.leave();await process_frame
			check(world.is_processing() and not is_instance_valid(ui.terrain_map_window),"Closing preview restores campaign updates and frees the window")
			check(not root.disable_3d,"Closing preview restores background 3D rendering")
		ui.free();world.free()
	check(FileAccess.get_sha256("res://"+manifest.source)==original,"Inspection does not rewrite geographic source data")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"plugin":"Terrain3D 1.1.0","scope":"4.096km Roma integration preview; full campaign replacement is not yet implemented"}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://evidence/terrain3d"))
	FileAccess.open("res://evidence/terrain3d/validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("TERRAIN3D_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
