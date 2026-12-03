extends Node3D
## Native strategic terrain work areas. Campaign contacts/publication stay separate.
signal return_requested
signal area_loaded(id)
const Sources=preload("res://terrain_world_area_sources.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
var reference_mode=false
var terrain
var camera:Camera3D
var frame
var current_area={}
var areas=[]
var selector:OptionButton
var settlement_selector:OptionButton
var detail:Label
var marker_root:Node3D
var focus=Vector3.ZERO
var distance=14000.
var yaw=0.
var pitch=62.
var overview_distance=14000.
var busy=false
var error=""
var labels_enabled=true
var surface_material=preload("res://terrain_world_surface_material.gd").new()
var roma_detail=preload("res://terrain_world_roma_detail.gd").new()
var surface_authority
var sun:DirectionalLight3D
func _ready():
	var path=Sources.ROOT+"index.json"
	if not FileAccess.file_exists(path):
		error="Regional terrain has not been built. Run tools/terrain3d-build-world-areas.gd.";push_error(error);return
	areas=Sources.read(path).areas
	camera=Camera3D.new();camera.fov=42.;camera.near=10.;camera.far=100000.;add_child(camera);camera.current=true
	var env=WorldEnvironment.new();var settings=Environment.new()
	settings.background_mode=Environment.BG_COLOR;settings.background_color=Color("102734")
	settings.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;settings.ambient_light_color=Color("b5c6d1");settings.ambient_light_energy=.72
	settings.tonemap_mode=Environment.TONE_MAPPER_FILMIC;env.environment=settings;add_child(env)
	settings.ssao_enabled=true;settings.ssao_radius=.04;settings.ssao_intensity=1.1
	sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-38,-35,0);sun.light_energy=1.65;sun.light_color=Color("fff1dc");add_child(sun)
	sun.shadow_enabled=false;sun.directional_shadow_max_distance=200.
	make_ui()
	detail.text="Loading original campaign terrain materials…"
	await get_tree().process_frame
	if not surface_material.prepare(sun):error=surface_material.last_error;detail.text=error;return
	var initial="world"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--terrain-area="):initial=arg.trim_prefix("--terrain-area=")
	await select_area(initial)
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas)
	var panel=PanelContainer.new();panel.position=Vector2(18,18);panel.custom_minimum_size.x=305;canvas.add_child(panel)
	var style=StyleBoxFlat.new();style.bg_color=Color(.055,.07,.075,.96);style.border_color=Color("9f8553");style.set_border_width_all(1);style.set_content_margin_all(14);panel.add_theme_stylebox_override("panel",style)
	var box=VBoxContainer.new();box.add_theme_constant_override("separation",10);panel.add_child(box)
	var title=Label.new();title.text="TERRAIN3D · CAMPAIGN AREAS";title.add_theme_color_override("font_color",Color("dfc58e"));box.add_child(title)
	selector=OptionButton.new();selector.custom_minimum_size.x=285;box.add_child(selector)
	for area in areas:selector.add_item(area.group+" · "+area.name)
	selector.item_selected.connect(func(index):select_area(areas[index].id))
	detail=Label.new();detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;detail.custom_minimum_size.x=285;box.add_child(detail)
	settlement_selector=OptionButton.new();settlement_selector.clip_text=true;settlement_selector.custom_minimum_size.x=285;box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(focus_settlement)
	var inspect=Button.new();inspect.text="Inspect Roma";inspect.pressed.connect(inspect_roma);box.add_child(inspect)
	var labels=CheckButton.new();labels.text="Settlement labels";labels.button_pressed=true;box.add_child(labels)
	labels.toggled.connect(func(value):labels_enabled=value;if_valid_markers())
	var reset=Button.new();reset.text="Show entire area";reset.pressed.connect(reset_view);box.add_child(reset)
	var controls=Label.new();controls.text="WASD / arrows: pan\nRight drag: orbit · Wheel: zoom\nHome: entire area · Escape: return";box.add_child(controls)
	var close=Button.new();close.text="Return to campaign";close.pressed.connect(leave);box.add_child(close)
func if_valid_markers():
	if is_instance_valid(marker_root):marker_root.visible=labels_enabled
func select_area(id):
	if busy:return false
	var found=areas.filter(func(area):return area.id==id)
	if found.is_empty():error="Unknown terrain area: "+id;return false
	busy=true;selector.disabled=true;detail.text="Loading "+found[0].name+"…"
	await get_tree().process_frame
	roma_detail.close()
	if is_instance_valid(marker_root):marker_root.free()
	if is_instance_valid(terrain):terrain.free()
	current_area=found[0];frame=Frame.new(current_area.originLonLat[0],current_area.originLonLat[1])
	terrain=Terrain3D.new();terrain.name="Terrain3D";terrain.region_size=int(current_area.nativeRegionSize)
	terrain.vertex_spacing=current_area.vertexSpacingRenderUnits;terrain.mesh_lods=10;terrain.mesh_size=64
	terrain.collision_mode=0;terrain.free_editor_textures=false;terrain.data_directory=current_area.dataDirectory
	terrain.material=Terrain3DMaterial.new();terrain.material.world_background=0
	add_child(terrain);terrain.set_camera(camera)
	var shader=Shader.new();shader.code=surface_material.patch(area_shader())
	if shader.code.is_empty():error=surface_material.last_error;detail.text=error;busy=false;selector.disabled=false;return false
	terrain.material.shader_override=shader;terrain.material.shader_override_enabled=true
	surface_material.bind(terrain.material,shader,frame)
	# Native initialization enables its diagnostic checker when no texture assets
	# are assigned. This shader deliberately uses the imported color maps instead.
	terrain.material.show_checkered=false
	surface_authority=preload("res://terrain_surface_authority.gd").new(frame)
	surface_authority.register_provider("private-strategic-native",preload("res://terrain_world_native_surface.gd").new(self,frame),true)
	if not roma_detail.open(self) and not roma_detail.last_error.is_empty():error=roma_detail.last_error;detail.text=error;busy=false;selector.disabled=false;return false
	marker_root=Node3D.new();marker_root.name="SettlementIdentities";add_child(marker_root)
	settlement_selector.clear();settlement_selector.add_item("Find a settlement…")
	var records=current_area.settlements
	for record in records:settlement_selector.add_item(record.name+("" if record.approved else " · reference"))
	for i in areas.size():
		if areas[i].id==id:selector.select(i)
	reset_view();refresh_markers();if_valid_markers()
	detail.text=current_area.name+"\n"+str(records.size())+" existing settlement identities\n"+("Roma buildings and nearby scenery available" if is_instance_valid(roma_detail.actors) else "Original terrain materials")
	error="";busy=false;selector.disabled=false;area_loaded.emit(id);print("TERRAIN_WORLD_AREA_READY ",id," regions=",terrain.data.get_regions_active().size())
	return true
static func area_shader():
	# Keep upstream clipmap geometry, height morphing and normal reconstruction.
	var code=FileAccess.get_file_as_string("res://addons/terrain_3d/extras/shaders/minimum.gdshader")
	code=code.replace("//uniform highp sampler2DArray _color_maps", "uniform highp sampler2DArray _color_maps")
	code=code.replace("ALBEDO = vec3(.2);", "vec4 surface_color=texelFetch(_color_maps,index[0],0)*weights[0]+texelFetch(_color_maps,index[1],0)*weights[1]+texelFetch(_color_maps,index[2],0)*weights[2]+texelFetch(_color_maps,index[3],0)*weights[3];\n ALBEDO=surface_color.rgb;\n SPECULAR=mix(.45,.12,surface_color.a);")
	code=code.replace("ROUGHNESS = .7;", "ROUGHNESS=mix(.3,.9,surface_color.a);")
	return code
func to_render(lon,lat,height=0.):return frame.geo_to_local(lon,lat,height)/Sources.METRES_PER_UNIT
func native_height(point):
	var geo=frame.local_to_geo(point*100.);var sample=surface_authority.sample_surface(geo.lon,geo.lat)
	return sample.elevation_metres/100. if sample.status=="ready" else NAN
func reset_view():
	if current_area.is_empty():return
	# Fit the geographic work extent, rather than its padded native tile rectangle.
	var b=current_area.bounds;var points=[];var low=Vector2(INF,INF);var high=Vector2(-INF,-INF)
	for i in 33:
		var f=float(i)/32.
		for geo in [Vector2(lerpf(b.west,b.east,f),b.south),Vector2(lerpf(b.west,b.east,f),b.north),Vector2(b.west,lerpf(b.south,b.north,f)),Vector2(b.east,lerpf(b.south,b.north,f))]:
			var point=to_render(geo.x,geo.y);points.append(point);low=low.min(Vector2(point.x,point.z));high=high.max(Vector2(point.x,point.z))
	focus=Vector3((low.x+high.x)*.5,0,(low.y+high.y)*.5)
	distance=maxf(high.x-low.x,high.y-low.y)*2.;yaw=0.;pitch=62.
	var viewport_size=get_viewport().get_visible_rect().size
	var fit=Rect2(350.,30.,maxf(300.,viewport_size.x-380.),maxf(300.,viewport_size.y-60.))
	for attempt in 70:
		update_camera()
		if points.any(func(point):return camera.is_position_behind(point) or not fit.has_point(camera.unproject_position(point))):
			distance/=.96;break
		distance*=.96
	overview_distance=distance;update_camera()
func refresh_markers():
	# Labels obey original approval/reference status; no records are promoted.
	for child in marker_root.get_children():child.free()
	var records=current_area.settlements
	var ranked=records.duplicate()
	ranked.sort_custom(func(a,b):return label_priority(a)<label_priority(b))
	for record in ranked:
		var point=to_render(record.lon,record.lat);point.y=native_height(point)+maxf(3.,distance*.0015)
		var label=Label3D.new();label.text=record.name;label.position=point;label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.set_meta("ground_height",native_height(point))
		label.no_depth_test=true;label.fixed_size=true;label.pixel_size=.001;label.font_size=22 if record.approved else 17
		label.modulate=Color("ffe0a0") if record.approved else Color("b7c5bd")
		label.outline_size=5
		# Approved labels remain at overview. Reference labels reveal on approach.
		label.visibility_range_end=overview_distance*(1.5 if record.approved else .42)
		label.visibility_range_end_margin=overview_distance*.04
		marker_root.add_child(label)
	update_camera()
static func label_priority(record):
	if record.get("key","")=="roma":return -1
	return 0 if record.approved else 1
func declutter_labels():
	if not is_instance_valid(marker_root):return
	var occupied=[]
	for label in marker_root.get_children():
		label.visible=false
		label.position.y=label.get_meta("ground_height")+maxf(.02,distance*.0015)
		if distance<30.:continue
		if camera.is_position_behind(label.global_position) or camera.global_position.distance_to(label.global_position)>label.visibility_range_end:continue
		var point=camera.unproject_position(label.global_position)
		var size=Vector2(maxf(38.,label.text.length()*label.font_size*.55),label.font_size+6.)
		var rect=Rect2(point-size*.5,size).grow(4.)
		if rect.intersects(Rect2(0,0,335,430)) or occupied.any(func(other):return rect.intersects(other)):continue
		label.visible=true;occupied.append(rect)
func focus_settlement(index):
	if index<=0 or busy:return
	var record=current_area.settlements[index-1]
	if record.get("key","")=="roma" and current_area.id!="italy":await select_area("italy")
	for i in current_area.settlements.size():
		if current_area.settlements[i].id==record.id:settlement_selector.select(i+1);break
	focus=to_render(record.lon,record.lat);focus.y=native_height(focus)
	distance=maxf(350.,overview_distance*.08);pitch=52.;update_camera()
	if record.get("key","")=="roma" and is_instance_valid(roma_detail.terrain):distance=15.;update_camera()
func inspect_roma():
	if busy:return
	if current_area.id!="italy":await select_area("italy")
	for i in current_area.settlements.size():
		if current_area.settlements[i].get("key","")=="roma":await focus_settlement(i+1);return
func update_camera():
	if camera==null:return
	var direction=Vector3(0,sin(deg_to_rad(pitch)),cos(deg_to_rad(pitch))).rotated(Vector3.UP,deg_to_rad(yaw))
	camera.position=focus+direction*distance;camera.look_at(focus)
	# Keep projection depth well conditioned across continent and city scales.
	camera.near=maxf(.02,distance*.0005);camera.far=maxf(1000.,distance*4.)
	if is_instance_valid(sun):sun.shadow_enabled=distance<600.
	var viewport_size=get_viewport().get_visible_rect().size
	camera.h_offset=-distance*tan(deg_to_rad(camera.fov)*.5)*350./maxf(1.,viewport_size.y)
	if is_instance_valid(terrain):surface_material.update_camera(terrain.material,distance)
	roma_detail.update(distance,surface_material)
	declutter_labels()
func _process(delta):
	if busy or current_area.is_empty():return
	var input=Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if input!=Vector2.ZERO:
		focus+=Vector3(input.x,0,input.y).rotated(Vector3.UP,deg_to_rad(yaw))*distance*.65*delta
		var size=current_area.imageSize;var spacing=current_area.vertexSpacingRenderUnits;var start=current_area.startRenderUnits
		focus.x=clampf(focus.x,start[0]+spacing,start[0]+(size[0]-2)*spacing)
		focus.z=clampf(focus.z,start[1]+spacing,start[1]+(size[1]-2)*spacing);focus.y=native_height(focus)
	update_camera()
func _unhandled_input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode==KEY_ESCAPE:leave();get_viewport().set_input_as_handled()
		elif event.keycode==KEY_HOME:reset_view();get_viewport().set_input_as_handled()
	if event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_RIGHT:
		yaw-=event.relative.x*.25;pitch=clampf(pitch+event.relative.y*.2,15.,88.);get_viewport().set_input_as_handled()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:distance=maxf(3.,distance*.85);get_viewport().set_input_as_handled()
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:distance=minf(overview_distance*1.5,distance/.85);get_viewport().set_input_as_handled()
func leave():
	if return_requested.get_connections().is_empty():get_tree().change_scene_to_file("res://campaign_boot.tscn")
	else:return_requested.emit()
