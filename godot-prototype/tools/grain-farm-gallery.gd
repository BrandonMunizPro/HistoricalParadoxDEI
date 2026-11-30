extends SceneTree
var stage
var label
func _initialize():call_deferred("run")
func run():
	var output="res://evidence/grain-farms";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	root.mode=Window.MODE_WINDOWED;root.size=Vector2i(1440,1000)
	stage=Node3D.new();root.add_child(stage)
	var environment=Environment.new();environment.background_mode=Environment.BG_COLOR;environment.background_color=Color("aca38a")
	environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;environment.ambient_light_color=Color("c8c8b9");environment.ambient_light_energy=.40;environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	var env=WorldEnvironment.new();env.environment=environment;stage.add_child(env)
	var sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-48,-30,0);sun.light_energy=1.1;sun.light_color=Color("fff1db");sun.shadow_enabled=true;sun.directional_shadow_max_distance=.8;sun.shadow_bias=.002;stage.add_child(sun)
	var camera=Camera3D.new();camera.near=.0001;camera.far=2.;camera.position=Vector3(.082,.080,.095);camera.fov=42.;stage.add_child(camera);camera.look_at(Vector3(0,.001,0))
	var canvas=CanvasLayer.new();root.add_child(canvas);label=Label.new();label.position=Vector2(30,24);label.add_theme_font_size_override("font_size",28);label.add_theme_color_override("font_color",Color("f8eed8"));label.add_theme_color_override("font_shadow_color",Color("322c20"));label.add_theme_constant_override("shadow_offset_x",2);label.add_theme_constant_override("shadow_offset_y",2);canvas.add_child(label)
	var records=[]
	for level in range(1,5):
		var asset=load("res://assets/grain-farms/level-"+str(level)+".tscn").instantiate();stage.add_child(asset)
		label.text="GRAIN FARM "+["I","II","III","IV"][level-1]+"  ·  100 × 100 metre slot\nActual Godot asset render"
		for i in 12:await process_frame;RenderingServer.force_draw()
		var file="level-"+str(level)+".png";assert(root.get_texture().get_image().save_png(output+"/"+file)==OK)
		records.append({"level":level,"screenshot":file,"drawCalls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"triangles":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)})
		asset.queue_free();await process_frame
	FileAccess.open(output+"/gallery.json",FileAccess.WRITE).store_string(JSON.stringify({"passed":true,"views":records,"method":"Identical native GPU camera, lighting and plot size. Static asset gallery, separate from real-map acceptance."},"  "))
	print("GRAIN_GALLERY_COMPLETE ",JSON.stringify(records));quit()
