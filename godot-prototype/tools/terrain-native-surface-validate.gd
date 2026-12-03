extends SceneTree
const SurfaceSkin=preload("res://terrain_native_surface_skin.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var checks=0
var failures=[]
var viewport:SubViewport
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func solid(color):
	var image=Image.create(2,2,false,Image.FORMAT_RGBA8);image.fill(color)
	return ImageTexture.create_from_image(image)
func distance_field(value):
	return ImageTexture.create_from_image(Image.create_from_data(2,2,false,Image.FORMAT_RF,PackedFloat32Array([value,value,value,value]).to_byte_array()))
func capture():
	for index in 4:await process_frame;RenderingServer.force_draw()
	return viewport.get_texture().get_image()
func visible_pixels(image):
	var count=0
	for y in image.get_height():
		for x in image.get_width():
			var c=image.get_pixel(x,y)
			if not (c.r>.8 and c.b>.8 and c.g<.2):count+=1
	return count
func delta(a,b):
	var total=0.
	for y in a.get_height():
		for x in a.get_width():
			var c=a.get_pixel(x,y)-b.get_pixel(x,y);total+=abs(c.r)+abs(c.g)+abs(c.b)
	return total/float(a.get_width()*a.get_height()*3)
func _initialize():call_deferred("run")
func run():
	if DisplayServer.get_name()=="headless":printerr("Native surface validation requires GPU");quit(2);return
	var frame=Frame.new(12.491258174555,41.889976986485)
	var source=ShaderMaterial.new();source.shader=Shader.new();source.shader.code=preload("res://terrain_campaign_ground_shader.gd").decorate(FileAccess.get_file_as_string("res://terrain.gdshader"),preload("res://cartography_rollout.gd").new())
	var original=source.shader.code;var policy=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/actor-material-review.json")).derivedGround
	viewport=SubViewport.new();viewport.size=Vector2i(128,128);viewport.own_world_3d=true;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
	var view=load("res://terrain3d_roma.tscn").instantiate()
	view.get_node("Terrain3D").material=view.get_node("Terrain3D").material.duplicate(true)
	viewport.add_child(view);view.set_process(false)
	for child in view.get_children():
		if child is CanvasLayer or child is Label3D:child.visible=false
		if child is WorldEnvironment:
			child.environment=child.environment.duplicate(true);child.environment.background_mode=Environment.BG_COLOR;child.environment.background_color=Color.MAGENTA
	view.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;view.camera.size=512.;view.camera.position=Vector3(0,3000,0);view.camera.look_at(Vector3.ZERO,Vector3.FORWARD)
	var white=solid(Color.WHITE);var black=solid(Color.BLACK)
	for name in ["regional_land","global_land","strategic_land"]:source.set_shader_parameter(name,white)
	source.set_shader_parameter("reference_lake_bed",black);source.set_shader_parameter("camera_distance",2.)
	var skin=SurfaceSkin.new()
	check(skin.configure(frame,source,view.terrain.material,policy),"Reviewed legacy masks/political helpers bind actual generated Terrain3D: "+skin.last_error)
	if not skin.current():viewport.free();quit(1);return
	check(not skin.configure(frame,source,view.terrain.material,policy),"Native skin is single use")
	check(source.shader.code==original and not source.shader.code.contains("migration_surface_origin_km"),"Native surface staging preserves original campaign ground shader")
	var dry=await capture();check(visible_pixels(dry)==16384,"Native PBR terrain remains visible on source land")
	var paint_origin=frame.local_to_legacy(Vector3.ZERO)
	var paint_rect=Vector4(paint_origin.x-.256,paint_origin.z-.256,.512,.512)
	var stripe=Image.create(32,32,false,Image.FORMAT_RGBA8);stripe.fill(Color(0,0,0,0))
	for x in range(14,18):
		for y in 32:stripe.set_pixel(x,y,Color(0,0,1,0))
	var paint_texture=ImageTexture.create_from_image(stripe)
	source.set_shader_parameter("roma_landscape_rect",paint_rect);source.set_shader_parameter("roma_landscape_mask",paint_texture);source.set_shader_parameter("foundation_ground",black)
	check(skin.sync_uniforms() and target_has(skin,"roma_landscape_mask",paint_texture) and target_has(skin,"roma_landscape_rect",paint_rect),"Native paint retains source mask identity and kilometre rectangle")
	var road=await capture();var center_error=0.;var exterior_error=0.
	for y in range(16,112):
		for x in 128:
			var a=road.get_pixel(x,y);var b=dry.get_pixel(x,y);var error=abs(a.r-b.r)+abs(a.g-b.g)+abs(a.b-b.b)
			if x>=60 and x<68:center_error+=error
			if x<40 or x>=88:exterior_error+=error
	check(center_error>1. and exterior_error<.001,"Source road stripe changes the geographically aligned native strip and leaves unpainted PBR intact")
	source.set_shader_parameter("foundation_ground",white);skin.sync_uniforms()
	check(delta(road,await capture())>.001,"Road response retains original photograph modulation")
	source.set_shader_parameter("roma_landscape_rect",Vector4(paint_rect.x+1.,paint_rect.y,paint_rect.z,paint_rect.w));skin.sync_uniforms()
	check(delta(dry,await capture())<.0001,"Moving source mask outside the view restores unpainted native PBR")
	source.set_shader_parameter("roma_landscape_rect",paint_rect)
	for channel in [Color(1,0,0,0),Color(0,1,0,0),Color(0,0,0,1)]:
		stripe.fill(channel);paint_texture.update(stripe);skin.sync_uniforms()
		check(delta(dry,await capture())>.005,"Native ground preserves source crop/tilled/path channel "+str(channel))
	stripe.fill(Color(0,0,0,0));paint_texture.update(stripe);skin.sync_uniforms()
	check(delta(dry,await capture())<.0001,"Cleared live paint texture restores native PBR without a terrain rebuild")
	source.set_shader_parameter("roma_landscape_rect",Vector4.ZERO);skin.sync_uniforms()
	source.set_shader_parameter("regional_land",black);skin.sync_uniforms()
	check(visible_pixels(await capture())==0,"Source regional water raster suppresses native soil")
	source.set_shader_parameter("regional_land",white);skin.sync_uniforms()
	check(visible_pixels(await capture())==16384,"Restored source land returns native soil")
	source.set_shader_parameter("strategic_land",black);source.set_shader_parameter("camera_distance",4001.);skin.sync_uniforms()
	check(visible_pixels(await capture())==0,"Distant native soil follows source strategic water coverage")
	source.set_shader_parameter("strategic_land",white);source.set_shader_parameter("camera_distance",2.);skin.sync_uniforms()
	var origin=frame.local_to_legacy(Vector3.ZERO)
	source.set_shader_parameter("focus_coast_enabled",true);source.set_shader_parameter("focus_coast_bounds",Vector4(origin.x-10.,origin.z-10.,20.,20.));source.set_shader_parameter("focus_coast_coverage",white)
	for sample in [[-.05,0,"negative coast distance"],[.005,0,"resident refined shore strip"],[.15,16384,"land beyond refined strip"]]:
		source.set_shader_parameter("focus_coast_distance",distance_field(sample[0]));skin.sync_uniforms()
		check(visible_pixels(await capture())==sample[1],"Native source coastal policy retains "+sample[2])
	source.set_shader_parameter("focus_coast_enabled",false);skin.sync_uniforms()
	for name in ["roma_showcase_ground","minor_identity_ground"]:
		source.set_shader_parameter(name,Vector3(origin.x,origin.z,10.));check(skin.sync_uniforms(),"Source "+name+" change synchronizes")
		check(visible_pixels(await capture())==0,"Authored "+name+" ground replaces native soil at near zoom")
		source.set_shader_parameter("camera_distance",20.);skin.sync_uniforms()
		check(visible_pixels(await capture())==16384,"Authored exclusion retains original near-distance condition")
		source.set_shader_parameter(name,Vector3.ZERO);source.set_shader_parameter("camera_distance",2.);skin.sync_uniforms()
	# Shared global palette/neutral values must update without recompiling or
	# regenerating geographic geometry. Use neutral first, then live ID palette.
	RenderingServer.global_shader_parameter_set("political_layers_enabled",false)
	RenderingServer.global_shader_parameter_set("political_blend",1.)
	RenderingServer.global_shader_parameter_set("political_neutral",Color(1.,0.,0.,1.))
	var red=await capture()
	RenderingServer.global_shader_parameter_set("political_neutral",Color(0.,0.,1.,1.))
	var blue=await capture()
	check(delta(red,blue)>.02,"Live political global color changes tint native PBR")
	check(delta(dry,blue)>.005 and delta(red,blue)<.5,"Political tint preserves a restrained native material contribution")
	RenderingServer.global_shader_parameter_set("political_blend",0.)
	check(delta(dry,await capture())<.0001,"Natural map mode restores identical native PBR")
	var ids=solid(Color(1./255.,0,0))
	for name in ["reference_local_ids","reference_sicily_ids","reference_balkans_ids","reference_controller_ids"]:source.set_shader_parameter(name,ids)
	check(skin.sync_uniforms() and target_has(skin,"reference_sicily_ids",ids),"Native surface copies the original territory identity textures")
	RenderingServer.global_shader_parameter_set("political_layer_bounds",Vector4(-12,12,87,50))
	RenderingServer.global_shader_parameter_set("political_boundary_layer",ids)
	RenderingServer.global_shader_parameter_set("political_ids_mode",true)
	RenderingServer.global_shader_parameter_set("political_layers_enabled",true)
	RenderingServer.global_shader_parameter_set("political_boundaries_enabled",true)
	RenderingServer.global_shader_parameter_set("political_blend",1.)
	var palette=solid(Color.RED);RenderingServer.global_shader_parameter_set("political_palette",palette)
	var controlled_red=await capture()
	palette.update(solid(Color.BLUE).get_image())
	var transferred_blue=await capture()
	check(delta(controlled_red,transferred_blue)>.02,"Live faction palette recolors unchanged territory IDs without a terrain rebuild")
	check(target_has(skin,"reference_controller_ids",ids) and source.shader.code==original,"Political updates preserve controller texture and original geometry shader")
	# Isolate controller boundaries from palette colors: both territories have
	# identical colors, but ownership changes across a visible geographic seam.
	var territories=Image.create(4096,2,false,Image.FORMAT_RGBA8)
	var seam=roundi((frame.origin_lon-6.)/14.*4096.)
	for x in 4096:
		for y in 2:territories.set_pixel(x,y,Color((1. if x<seam else 2.)/255.,0.,0.,1.))
	var territory_texture=ImageTexture.create_from_image(territories)
	source.set_shader_parameter("reference_sicily_ids",territory_texture)
	var controllers=Image.create(3,1,false,Image.FORMAT_RGBA8);controllers.fill(Color(1./255.,0.,0.,1.))
	var controller_texture=ImageTexture.create_from_image(controllers)
	source.set_shader_parameter("reference_controller_ids",controller_texture)
	RenderingServer.global_shader_parameter_set("political_palette",solid(Color(.65,.65,.65,1.)))
	check(skin.sync_uniforms(),"Nonuniform territory and controller textures synchronize independently")
	var friendly=await capture()
	RenderingServer.global_shader_parameter_set("political_boundaries_enabled",false)
	check(delta(friendly,await capture())<.0001,"Adjacent territories with the same controller have no false native border")
	controllers.set_pixel(2,0,Color(2./255.,0.,0.,1.));controller_texture.update(controllers)
	check(delta(friendly,await capture())<.0001,"Disabled borders ignore live controller changes")
	RenderingServer.global_shader_parameter_set("political_boundaries_enabled",true)
	var hostile=await capture()
	check(delta(friendly,hostile)>.0001,"Different controllers draw a native border even with identical palette colors")
	controllers.set_pixel(2,0,Color(1./255.,0.,0.,1.));controller_texture.update(controllers)
	check(delta(friendly,await capture())<.0001,"Live ownership transfer removes the border without regenerating native terrain")
	RenderingServer.global_shader_parameter_set("political_blend",0.)
	# Italy lake bed lies north of the pilot; use a separate private geographic
	# frame to exercise that shared source mask, without calling it pilot coverage.
	frame.origin_revision+=1
	check(not skin.current() and not skin.sync_uniforms(),"Origin revision invalidates native surface skin")
	var north_frame=Frame.new(12.,45.);var target=view.terrain.material
	target.shader_override_enabled=false
	var lakes=SurfaceSkin.new();check(lakes.configure(north_frame,source,target,policy),"Separate northern diagnostic frame binds source lake policy")
	source.set_shader_parameter("reference_lake_bed",white);lakes.sync_uniforms()
	check(visible_pixels(await capture())==0,"Reference lake bed prevents native soil over inland water")
	source.set_shader_parameter("reference_lake_bed",black);lakes.sync_uniforms()
	check(visible_pixels(await capture())==16384,"Lake-bed removal restores native soil")
	source.shader.code+="\n// unreviewed change"
	check(not lakes.current() and not lakes.sync_uniforms(),"Changed source shader invalidates the skin")
	check(SurfaceSkin.patch("shader_type spatial;void fragment(){}",original).is_empty(),"Unsupported native coordinate contract rejects")
	viewport.free();await process_frame
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Private actual generated Terrain3D PBR with reviewed water/coast/lake/authored exclusions, geographic source road/crop/tilled/path paint and live texture updates, political colors and controller boundaries/transfers. No terrain height/contact, full campaign coastline, regional publication or visual acceptance."}
	FileAccess.open("res://evidence/terrain3d/m0c-native-surface.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("NATIVE_SURFACE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
func target_has(skin,name,value):return skin.target_ref.get_ref().get_shader_param(name)==value
