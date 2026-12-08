extends SceneTree
var failures=[]
var checks=0
func _initialize():call_deferred("run")
func check(ok,message):
	checks+=1
	if not ok:failures.append(message);push_error(message)
func draw():
	for i in 12:await process_frame
	RenderingServer.force_draw();return root.get_texture().get_image()
func changed(a,b):
	var count=0
	for y in range(0,a.get_height(),6):
		for x in range(320,a.get_width(),6):
			var p=a.get_pixel(x,y);var q=b.get_pixel(x,y)
			if absf(p.r-q.r)+absf(p.g-q.g)+absf(p.b-q.b)>.04:count+=1
	return count
func run():
	var out="res://evidence/terrain3d/sicily-native/candidate-1/"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):out=arg.trim_prefix("--output=").trim_suffix("/")+"/"
	if FileAccess.file_exists(out+"validation.json"):
		push_error("Retain completed native Sicily review records; choose a new output directory")
		quit(1);return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var view=load("res://sicily_native.tscn").instantiate();root.add_child(view)
	check(view.native_ready,"Actual native Sicily scene is ready: "+view.last_error)
	if not view.native_ready:view.free();quit(1);return
	view.set_process(false);view.set_process_unhandled_input(false)
	check(view.terrain is Terrain3D and view.parent_terrain is Terrain3D,"Actual plugin terrain nodes render Sicily")
	check(view.terrain.global_transform==Transform3D.IDENTITY and view.terrain.vertex_spacing==8.,"Unscaled metre-native fine terrain")
	check(view.terrain.ocean_enabled and view.terrain.ocean_material==view.ocean_material,"Actual plugin clipmap ocean enabled")
	check(view.ocean_material.shader.code.contains("v_vertex.xz -= shift * scale * vertex_lerp"),"Demo's native ocean clipmap vertex path retained")
	check(view.ocean_material.shader.code.contains("hint_depth_texture") and view.ocean_material.shader.code.contains("sicily_sand(UV)"),"Demo refraction/depth and beach-specific foam response")
	var upstream=FileAccess.get_file_as_string("res://addons/terrain_3d/extras/shaders/ocean_shader.gdshader")
	check(view.ocean_material.shader.code.contains(upstream.substr(upstream.find("void vertex() {"),upstream.find("void fragment() {")-upstream.find("void vertex() {"))),"Original demo ocean clipmap vertex function retained verbatim")
	check(view.terrain.material.get_shader_param("auto_overlay_texture")==2 and view.parent_terrain.material.get_shader_param("auto_overlay_texture")==2,"Normalized demo grass binding survives native initialization")
	check(view.terrain.material.displacement_scale==0.,"No unqueried material displacement")
	view.ocean_material.set_shader_parameter("time_scale",0.)
	view.parent_ocean_material.set_shader_parameter("time_scale",0.)
	var records=[]
	for kind in ["rock","beach","island"]:
		if kind=="rock":view.inspect_rock()
		elif kind=="beach":view.inspect_beach()
		else:view.inspect_island()
		var im=await draw();check(im.save_png(out+kind+".png")==OK,"Native Sicily GPU capture: "+kind)
		if kind=="rock":
			check(view.focus.y>=12.,"Rock camera targets a real raised native coast")
		var sea=view.terrain if view.fine_active else view.parent_terrain
		sea.ocean_enabled=false;var no_ocean=await draw();sea.ocean_enabled=true
		var ocean_pixels=changed(im,no_ocean)
		check(ocean_pixels>100,"Native ocean contributes visible sea pixels: "+kind)
		if kind=="beach":
			var sand_point=Vector3(snappedf(view.focus.x,8.),0,snappedf(view.focus.z,8.))
			check(view.terrain.data.get_control_base_id(sand_point)==1 and not view.terrain.data.get_control_auto(sand_point) and view.terrain.data.get_control_blend(sand_point)<.5,"Beach camera uses an actual visible native sand cell")
			view.ocean_material.set_shader_parameter("time_scale",8.)
			var waves=await draw();check(waves.save_png(out+"beach-waves.png")==OK,"Native beach wave/wash capture")
			check(changed(im,waves)>10,"Actual plugin waves animate at the sandy shore")
			view.ocean_material.set_shader_parameter("time_scale",0.)
		check(view.terrain.material.get_shader_param("sicily_fine_active")==view.fine_active and view.parent_terrain.material.get_shader_param("sicily_fine_active")==view.fine_active,"Complementary fine/parent ownership: "+kind)
		records.append({"name":kind,"focus":[view.focus.x,view.focus.y,view.focus.z],"distanceMetres":view.distance,"pitch":view.pitch,"yaw":view.yaw,"fineActive":view.fine_active,"nativeOceanChangedSamplePixels":ocean_pixels})
	view.inspect_rock()
	var maximum=0.;var land=0;var water=0
	for z in range(-2500,2501,250):
		for x in range(-2500,2501,250):
			var p=Vector3(x,0,z);var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat,true)
			check(sample.status=="ready","Shared native surface query")
			if sample.status!="ready":continue
			maximum=maxf(maximum,absf(sample.elevation_metres-view.terrain.data.get_surface_height(p)))
			if sample.land_or_water=="land":land+=1
			else:water+=1
	check(maximum<.01 and land>0 and water>0,"Shared service agrees with native ground including continuous seabed")
	# Independent source-ring checks catch the false islands that technical
	# native API agreement alone cannot detect.
	var rings=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/sicily-native/source-coast-v1/rings.json")).rings
	var outlines=[]
	for ring in rings:
		var polygon=PackedVector2Array()
		for p in ring.points:polygon.append(Vector2(p[0],p[1]))
		outlines.append(polygon)
	var source_samples=0;var mismatches=0
	for z in range(-7000,7001,128):
		# Nonzero winding is independent of the source mask's even-odd fill.
		# Avoid Geometry2D's ray degeneracies on long, rounded source rings.
		var crossings=[]
		for polygon in outlines:
			for i in range(1,polygon.size()):
				var a=polygon[i-1];var b=polygon[i]
				if (a.y<=z and b.y>z) or (a.y>z and b.y<=z):
					crossings.append(Vector2(a.x+(z-a.y)*(b.x-a.x)/(b.y-a.y),1. if b.y>a.y else -1.))
		for x in range(-7000,7001,128):
			var winding=0
			for crossing in crossings:
				if crossing.x>x:winding+=int(crossing.y)
			var inside=winding!=0
			var actual=view.terrain.data.get_surface_height(Vector3(x,0,z))>=0.
			source_samples+=1
			if inside!=actual:mismatches+=1
	check(source_samples>10000 and mismatches==0,"Native grid matches independent original closed-ring land containment, including offshore islets")
	var shore=load("res://data/terrain3d/sicily-native/taormina-v7/shore-type.res").get_image();var sandy=0;var rocky=0
	for y in range(0,shore.get_height(),7):
		for x in range(0,shore.get_width(),7):
			if shore.get_pixel(x,y).r>.5:sandy+=1
			else:rocky+=1
	check(sandy>0 and rocky>0,"Sicily shore-type field contains both beach and rock response")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"captures":records,"nativeRegions":{"parent":view.parent_terrain.data.get_regions_active().size(),"fine":view.terrain.data.get_regions_active().size()},"maximumSharedHeightErrorMetres":maximum,"landSamples":land,"waterSamples":water,"sandFieldSamples":sandy,"rockFieldSamples":rocky,"settlementIdentityCount":view.marker_records.size(),"scope":"Actual native metre Terrain3D ground and plugin clipmap ocean on Sicily source geography; shoreline constraints, continuous authored seabed, same shared native height authority, rock/beach/whole-island GPU captures. Visual target requires inspection; not live campaign cutover or full actor/feature migration."}
	report["originalRingSamples"]=source_samples;report["originalRingMismatches"]=mismatches
	report["originalRingContainmentMethod"]="Independent nonzero-winding source-ring census; source grid uses even-odd scan conversion. Includes actual Isola Bella, excludes endpoint-normal wedges."
	await view.prepare_close();view.free()
	var demo=load("res://terrain3d_reference.tscn").instantiate();root.add_child(demo);demo.set_process(false);demo.set_process_unhandled_input(false)
	demo.terrain.ocean_material=demo.terrain.ocean_material.duplicate(true);demo.terrain.ocean_material.set_shader_parameter("time_scale",0.)
	var im=await draw();check(im.save_png(out+"plugin-demo.png")==OK,"Actual plugin reference GPU comparison")
	report.passed=failures.is_empty();report.checks=checks
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("SICILY_NATIVE_REVIEW ",JSON.stringify(report));demo.free();quit(0 if failures.is_empty() else 1)
