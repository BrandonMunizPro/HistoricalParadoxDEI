extends SceneTree
var checks=0
var failures=[]
var viewport:SubViewport
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func solid(color):
	var image=Image.create(2,2,false,Image.FORMAT_RGBA8);image.fill(color);return ImageTexture.create_from_image(image)
func capture():
	for i in 5:await process_frame;RenderingServer.force_draw()
	return viewport.get_texture().get_image()
func region_error(a,b,from_x,to_x):
	var result=0.
	for y in a.get_height():
		for x in range(from_x,to_x):
			var d=a.get_pixel(x,y)-b.get_pixel(x,y);result+=abs(d.r)+abs(d.g)+abs(d.b)
	return result/float((to_x-from_x)*a.get_height()*3)
func _initialize():call_deferred("run")
func run():
	if DisplayServer.get_name()=="headless":printerr("Material transition fixture requires GPU");quit(2);return
	var frame=preload("res://terrain_coordinate_frame.gd").new(12.491258174555,41.889976986485)
	viewport=SubViewport.new();viewport.size=Vector2i(128,128);viewport.own_world_3d=true;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
	var view=load("res://terrain3d_roma.tscn").instantiate();view.get_node("Terrain3D").material=view.get_node("Terrain3D").material.duplicate(true);viewport.add_child(view);view.set_process(false)
	for child in view.get_children():
		if child is CanvasLayer or child is Label3D:child.visible=false
	view.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;view.camera.size=512.;view.camera.position=Vector3(0,3000,0);view.camera.look_at(Vector3.ZERO,Vector3.FORWARD)
	var source=ShaderMaterial.new();source.shader=Shader.new();source.shader.code=preload("res://terrain_campaign_ground_shader.gd").decorate(FileAccess.get_file_as_string("res://terrain.gdshader"),preload("res://cartography_rollout.gd").new())
	var original=source.shader.code;var white=solid(Color.WHITE);var black=solid(Color.BLACK);var soil=solid(Color(.4,.2,.08))
	for name in ["regional_land","global_land","strategic_land"]:source.set_shader_parameter(name,white)
	for name in ["quality_ground","quality_rock","quality_mosaic","foundation_ground","quality_temperate","quality_arid","quality_alluvium"]:source.set_shader_parameter(name,soil)
	source.set_shader_parameter("reference_lake_bed",black);source.set_shader_parameter("camera_distance",2.);source.set_shader_parameter("foundation_normal",solid(Color(.5,.5,1.)));source.set_shader_parameter("strategic_relief",solid(Color(.5,1.,.5)))
	var skin=preload("res://terrain_native_surface_skin.gd").new();var policy=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/actor-material-review.json")).derivedGround
	check(skin.configure(frame,source,view.terrain.material,policy),"Reviewed native skin prepares")
	var dry=await capture();var before_height=view.terrain.data.get_height(Vector3.ZERO)
	var pixels=Image.create(8,8,false,Image.FORMAT_R8);pixels.fill(Color.WHITE)
	var mask=preload("res://terrain_ground_ownership.gd").new();mask.configure(frame,Rect2(-256,-256,512,512),pixels)
	check(not skin.enable_material_transition(mask,NAN) and not skin.enable_material_transition(mask,0.) and not skin.enable_material_transition(mask,300.),"Invalid or oversized transition widths reject without altering the skin")
	var holes=pixels.duplicate();holes.set_pixel(3,3,Color.BLACK);var irregular=preload("res://terrain_ground_ownership.gd").new();irregular.configure(frame,mask.rect,holes)
	check(not skin.enable_material_transition(irregular,96.),"Irregular ownership rejects until hole-distance behavior is implemented")
	check(skin.enable_material_transition(mask,96.),"Source material transition binds inside native ownership: "+skin.last_error)
	check(not skin.enable_material_transition(mask,96.),"Transition cannot be replaced in place")
	var blended=await capture();var edge_error=region_error(dry,blended,0,16);var center_error=region_error(dry,blended,48,80)
	# Check a center square: top/bottom edge transitions also affect center columns.
	var dry_center=dry.get_region(Rect2i(48,48,32,32));var blended_center=blended.get_region(Rect2i(48,48,32,32));center_error=region_error(dry_center,blended_center,0,32)
	check(edge_error>.005 and center_error<.0001,"Transition changes the ownership edge and preserves native PBR in the interior")
	check(source.shader.code==original and view.terrain.data.get_height(Vector3.ZERO)==before_height and mask.current(),"Source shader, native terrain height and ownership mask remain unchanged")
	check(view.terrain.material.get_shader_param("quality_ground")==soil,"Transition retains original source material texture identity")
	soil.update(solid(Color(.1,.2,.4)).get_image());skin.sync_uniforms();var updated=await capture()
	check(region_error(blended,updated,0,16)>.005 and region_error(blended_center,updated.get_region(Rect2i(48,48,32,32)),0,32)<.0001,"Live source texture changes update only the transition band")
	RenderingServer.global_shader_parameter_set("political_layers_enabled",false);RenderingServer.global_shader_parameter_set("political_blend",1.);RenderingServer.global_shader_parameter_set("political_neutral",Color.RED)
	var political_red=await capture();RenderingServer.global_shader_parameter_set("political_neutral",Color.BLUE);var political_blue=await capture()
	check(region_error(political_red,political_blue,0,16)>.01,"Live political color changes reach the source-material transition")
	check(region_error(updated,political_blue,0,16)>.01,"Political map mode retains a visible transition response")
	RenderingServer.global_shader_parameter_set("political_blend",0.)
	check(region_error(updated,await capture(),0,128)<.0001,"Returning to natural mode restores identical material transition pixels")
	view.terrain.material.set_shader_param("migration_material_width_m",0.);var disabled=await capture()
	check(region_error(dry,disabled,0,128)<.0001,"Disabling material transition restores the native PBR baseline")
	check(skin.sync_uniforms() and view.terrain.material.get_shader_param("migration_material_width_m")==96.,"Source synchronization restores the configured transition width")
	frame.origin_revision+=1;check(not skin.current() and not skin.sync_uniforms(),"Origin changes invalidate the combined material stage")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"edgeMeanError":edge_error,"interiorMeanError":center_error,"scope":"Private generated Terrain3D material transition over solid rectangular ownership; source textures, native interior, height/mask isolation and frame invalidation. No height/contact seam or full campaign visual acceptance."}
	FileAccess.open("res://evidence/terrain3d/m0c-native-material-transition.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "));print("NATIVE_MATERIAL_TRANSITION ",JSON.stringify(report));viewport.free();quit(0 if failures.is_empty() else 1)
