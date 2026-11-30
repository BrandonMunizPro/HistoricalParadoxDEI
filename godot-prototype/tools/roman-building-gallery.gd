extends SceneTree
var stage
func _initialize():call_deferred("run")
func run():
	var output="res://evidence/roman-buildings";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	root.size=Vector2i(1440,1000)
	root.msaa_3d=Viewport.MSAA_4X
	stage=Node3D.new();root.add_child(stage)
	var environment=Environment.new();environment.background_mode=Environment.BG_COLOR;environment.background_color=Color("aca38a")
	environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;environment.ambient_light_color=Color("c8c8b9");environment.ambient_light_energy=.40;environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	var env=WorldEnvironment.new();env.environment=environment;stage.add_child(env)
	var sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-48,-30,0);sun.light_energy=1.1;sun.light_color=Color("fff1db");sun.shadow_enabled=true;sun.directional_shadow_max_distance=.8;sun.shadow_bias=.002;stage.add_child(sun)
	var camera=Camera3D.new();camera.near=.0001;camera.far=2.;camera.position=Vector3(.082,.080,.095);camera.fov=42.;stage.add_child(camera);camera.look_at(Vector3(0,.001,0))
	var canvas=CanvasLayer.new();root.add_child(canvas);var label=Label.new();label.position=Vector2(30,24);label.add_theme_font_size_override("font_size",24);label.add_theme_color_override("font_color",Color("30271f"));canvas.add_child(label)
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://assets/roman-buildings/manifest.json"))
	var changed_only=OS.get_cmdline_user_args().has("--update-detail-pass")
	var changed_ids=[]
	if changed_only:
		var recipes=JSON.parse_string(FileAccess.get_file_as_string("res://assets/roman-buildings/recipes.json"))
		for layout in recipes.layouts:
			if layout.id in ["rome_core_minor_base_1","rome_core_city_base_1"] or layout.parts.any(func(part):return part.mesh in ["roman_wall","roman_gate","roman_tower","roman_latrine"]):changed_ids.append(layout.id)
	var sample_ids=["rome_temple_jupiter_1","rome_temple_jupiter_4","rome_temple_vesta_4","rome_fountain_4","rome_latrine_4","rome_tank_4","rome_barracks_4","rome_armorer_4","rome_siege_4","rome_gold_4","rome_bronze_4","rome_core_fortified_4","rome_games_4","rome_library_4","rome_inn_4"]
	var records=[];var montage=Image.create(1280,960,false,Image.FORMAT_RGB8);montage.fill(Color("aca38a"));var index=0
	if changed_only:
		var previous=JSON.parse_string(FileAccess.get_file_as_string(output+"/gallery.json"))
		assert(previous.passed and not previous.sampleOnly)
		records=previous.views.filter(func(record):return not record.id in changed_ids)
	for scene in manifest.scenes:
		if changed_only and not scene.id in changed_ids:continue
		if OS.get_cmdline_user_args().has("--sample") and not scene.id in sample_ids:continue
		var asset=load(scene.scene).instantiate();stage.add_child(asset);label.text=scene.name+"\nRoman visual study · actual native render"
		for i in 6:await process_frame;RenderingServer.force_draw()
		var file=scene.id+".png";var capture=root.get_texture().get_image();assert(capture.save_png(output+"/"+file)==OK)
		records.append({"id":scene.id,"screenshot":file,"drawCalls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"triangles":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)})
		asset.queue_free();await process_frame
	for scene in manifest.scenes:
		if not scene.id in sample_ids:continue
		var tile=Image.load_from_file(output+"/"+scene.id+".png");tile.resize(320,240,Image.INTERPOLATE_LANCZOS)
		montage.blit_rect(tile,Rect2i(0,0,320,240),Vector2i(index%4*320,index/4*240));index+=1
	assert(montage.save_png(output+"/overview.png")==OK)
	FileAccess.open(output+"/gallery.json",FileAccess.WRITE).store_string(JSON.stringify({"passed":true,"sampleOnly":OS.get_cmdline_user_args().has("--sample"),"views":records,"method":"Identical native GPU camera/light/plot size. Catalog asset rendering, not real terrain acceptance or art-quality certification."},"  "))
	print("ROMAN_GALLERY_COMPLETE views=",records.size());quit()
