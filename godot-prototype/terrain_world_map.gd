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
var region_shortcuts={}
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
var ostia_detail=preload("res://terrain_world_roma_detail.gd").new("res://data/terrain3d/italy-details/ostia-v1/manifest.json")
var aricia_detail=preload("res://terrain_world_roma_detail.gd").new("res://data/terrain3d/italy-details/aricia-v1/manifest.json")
var etna_detail=preload("res://terrain_world_landmark_detail.gd").new()
func city_details():return [roma_detail,ostia_detail,aricia_detail]
func surface_details():return city_details()+[etna_detail]
func detail_for_point(point):
	for layer in surface_details():
		if layer.contains(point):return layer
	return null
var surface_authority
var sun:DirectionalLight3D
var building_context
var building_session=""
var building_plot_anchors={}
var building_box:VBoxContainer
var building_status:Label
var farm_build:Button
var farm_turn:Button
var controls_scroll:ScrollContainer
var controls_box:VBoxContainer
func _ready():
	var path=Sources.active_index_path()
	if not FileAccess.file_exists(path):
		error="Regional terrain has not been built. Run tools/terrain3d-build-world-areas.gd.";push_error(error);return
	areas=Sources.read(path).areas
	camera=Camera3D.new();camera.fov=42.;camera.near=10.;camera.far=100000.;add_child(camera);camera.current=true
	var env=WorldEnvironment.new();var settings=Environment.new()
	settings.background_mode=Environment.BG_COLOR;settings.background_color=Color("102734")
	settings.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;settings.ambient_light_color=Color("b5c6d1");settings.ambient_light_energy=.72
	settings.tonemap_mode=Environment.TONE_MAPPER_FILMIC;env.environment=settings;add_child(env)
	if not "--terrain-legacy-surface" in OS.get_cmdline_user_args():
		settings.background_mode=Environment.BG_SKY
		var sky=Sky.new();var sky_material=ProceduralSkyMaterial.new()
		sky_material.sky_top_color=Color(.19,.28,.51);sky_material.sky_horizon_color=Color(.51,.62,.71)
		sky_material.ground_bottom_color=Color(.21,.31,.55);sky_material.ground_horizon_color=Color(.51,.62,.71)
		sky.sky_material=sky_material;settings.sky=sky
		settings.ambient_light_source=Environment.AMBIENT_SOURCE_SKY;settings.ambient_light_energy=.40
	settings.ssao_enabled=true;settings.ssao_radius=.04;settings.ssao_intensity=1.1
	sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-38,-35,0);sun.light_energy=1.65;sun.light_color=Color("fff1dc");add_child(sun)
	if not "--terrain-legacy-surface" in OS.get_cmdline_user_args():sun.rotation_degrees=Vector3(-42,-30,0);sun.light_energy=1.15;sun.light_color=Color("fff0dc")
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
	controls_scroll=ScrollContainer.new();controls_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;panel.add_child(controls_scroll)
	var box=VBoxContainer.new();controls_box=box;box.custom_minimum_size.x=285;box.add_theme_constant_override("separation",10);controls_scroll.add_child(box)
	get_viewport().size_changed.connect(resize_controls)
	var title=Label.new();title.text="TERRAIN3D · CAMPAIGN AREAS";title.add_theme_color_override("font_color",Color("dfc58e"));box.add_child(title)
	selector=OptionButton.new();selector.custom_minimum_size.x=285;box.add_child(selector)
	for area in areas:selector.add_item(area.group+" · "+area.name)
	selector.item_selected.connect(func(index):select_area(areas[index].id))
	for entries in [[["Italy","italy"],["Sicily","sicily"],["Anatolia","anatolia"]],[["Africa","africa"],["East","east"]]]:
		var row=HBoxContainer.new();box.add_child(row)
		for entry in entries:
			var button=Button.new();button.text=entry[0];button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			button.disabled=not areas.any(func(area):return area.id==entry[1])
			button.pressed.connect(select_area.bind(entry[1]));row.add_child(button);region_shortcuts[entry[1]]=button
	detail=Label.new();detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;detail.custom_minimum_size.x=285;box.add_child(detail)
	settlement_selector=OptionButton.new();settlement_selector.clip_text=true;settlement_selector.custom_minimum_size.x=285;box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(focus_settlement)
	var inspect=Button.new();inspect.text="Inspect Roma";inspect.pressed.connect(inspect_roma);box.add_child(inspect)
	var cities=HBoxContainer.new();box.add_child(cities)
	for key in ["ostia","aricia"]:
		var city_button=Button.new();city_button.text="Inspect "+key.capitalize();city_button.pressed.connect(inspect_city.bind(key));cities.add_child(city_button)
	var coast_button=Button.new();coast_button.text="Inspect Ostia coast";coast_button.pressed.connect(inspect_ostia_coast);box.add_child(coast_button)
	var etna_button=Button.new();etna_button.text="Inspect Etna landscape";etna_button.pressed.connect(inspect_etna);box.add_child(etna_button)
	building_box=VBoxContainer.new();box.add_child(building_box);building_box.visible=false
	building_status=Label.new();building_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;building_status.custom_minimum_size.x=285;building_box.add_child(building_status)
	farm_build=Button.new();farm_build.text="Build / upgrade grain farm";farm_build.pressed.connect(build_farm);building_box.add_child(farm_build)
	var farm_row=HBoxContainer.new();building_box.add_child(farm_row)
	farm_turn=Button.new();farm_turn.text="Advance turn";farm_turn.pressed.connect(advance_building_turn);farm_row.add_child(farm_turn)
	var focus_farm=Button.new();focus_farm.text="Inspect farm";focus_farm.pressed.connect(inspect_farm);farm_row.add_child(focus_farm)
	var labels=CheckButton.new();labels.text="Settlement labels";labels.button_pressed=true;box.add_child(labels)
	labels.toggled.connect(func(value):labels_enabled=value;if_valid_markers())
	var reset=Button.new();reset.text="Show entire area";reset.pressed.connect(reset_view);box.add_child(reset)
	var controls=Label.new();controls.text="WASD / arrows: pan\nRight drag: orbit · Wheel: zoom\nHome: entire area · Escape: return";box.add_child(controls)
	var close=Button.new();close.text="Return to campaign";close.pressed.connect(leave);box.add_child(close)
	call_deferred("resize_controls")
func resize_controls():
	if not is_inside_tree() or get_viewport()==null:return
	if is_instance_valid(controls_scroll):controls_scroll.custom_minimum_size.y=minf(controls_box.get_combined_minimum_size().y,maxf(200.,get_viewport().get_visible_rect().size.y-64.))
func if_valid_markers():
	if is_instance_valid(marker_root):marker_root.visible=labels_enabled
func select_area(id):
	if busy:return false
	var found=areas.filter(func(area):return area.id==id)
	if found.is_empty():error="Unknown terrain area: "+id;return false
	busy=true;selector.disabled=true;detail.text="Loading "+found[0].name+"…"
	await get_tree().process_frame
	if is_instance_valid(building_context):building_context.preserve_session();building_context.free();building_context=null
	building_box.visible=false
	for layer in surface_details():layer.close()
	if is_instance_valid(marker_root):marker_root.free()
	if is_instance_valid(terrain):terrain.free()
	current_area=found[0];frame=Frame.new(current_area.originLonLat[0],current_area.originLonLat[1])
	terrain=Terrain3D.new();terrain.name="Terrain3D";terrain.region_size=int(current_area.nativeRegionSize)
	terrain.vertex_spacing=current_area.vertexSpacingRenderUnits;terrain.mesh_lods=10;terrain.mesh_size=64
	terrain.collision_mode=0;terrain.free_editor_textures=false;terrain.data_directory=current_area.dataDirectory
	surface_material.configure_native(terrain)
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
	for layer in surface_details():
		if not layer.open(self) and not layer.last_error.is_empty():error=layer.last_error;detail.text=error;busy=false;selector.disabled=false;return false
	var detail_rects=[]
	for layer in surface_details():
		if is_instance_valid(layer.terrain):detail_rects.append(Vector4(layer.rect.position.x,layer.rect.position.y,layer.rect.size.x,layer.rect.size.y))
	terrain.material.set_shader_param("area_detail_count",detail_rects.size());terrain.material.set_shader_param("area_detail_hole",not detail_rects.is_empty())
	while detail_rects.size()<3:detail_rects.append(Vector4.ZERO)
	terrain.material.set_shader_param("area_detail_rects",detail_rects)
	if is_instance_valid(roma_detail.actors):
		building_context=preload("res://terrain_world_building_context.gd").new();building_context.name="NativeBuildingSession";add_child(building_context)
		if not await building_context.configure(self):error="Native building session could not prepare";detail.text=error;busy=false;selector.disabled=false;return false
		building_context.system.model.changed.connect(func():call_deferred("refresh_building_ui"))
		building_box.visible=true;refresh_building_ui()
	marker_root=Node3D.new();marker_root.name="SettlementIdentities";add_child(marker_root)
	settlement_selector.clear();settlement_selector.add_item("Find a settlement…")
	var records=current_area.settlements
	for record in records:settlement_selector.add_item(record.name+("" if record.approved else " · reference"))
	for i in areas.size():
		if areas[i].id==id:selector.select(i)
	reset_view();refresh_markers();if_valid_markers()
	detail.text=current_area.name+"\n"+str(records.size())+" existing settlement identities\n"+("Roma, Ostia and Aricia detail available" if is_instance_valid(roma_detail.actors) and is_instance_valid(ostia_detail.actors) and is_instance_valid(aricia_detail.actors) else "Original terrain materials")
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
	var city=record.get("key","")
	if city in ["roma","ostia","aricia"] and current_area.id!="italy":await select_area("italy")
	if city in ["roma","ostia","aricia"] and is_instance_valid(building_context) and building_context.sites[0].key!=city:await activate_buildings(city)
	for i in current_area.settlements.size():
		if current_area.settlements[i].id==record.id:settlement_selector.select(i+1);break
	focus=to_render(record.lon,record.lat);focus.y=native_height(focus)
	distance=maxf(350.,overview_distance*.08);pitch=52.;update_camera()
	if city in ["roma","ostia","aricia"] and detail_for_point(focus)!=null:distance=15.;update_camera()
func activate_buildings(city):
	if busy:return false
	busy=true;selector.disabled=true
	if is_instance_valid(building_context):building_context.preserve_session();building_context.free();building_context=null
	building_context=preload("res://terrain_world_building_context.gd").new();add_child(building_context)
	var ready=await building_context.configure(self,city)
	building_context.system.model.changed.connect(func():call_deferred("refresh_building_ui"));refresh_building_ui()
	busy=false;selector.disabled=false;return ready
func inspect_roma():
	await inspect_city("roma")
func inspect_etna():
	if busy:return
	if current_area.id!="sicily":await select_area("sicily")
	focus=to_render(15.,37.75,1500.);distance=100.;pitch=42.;yaw=25.;update_camera()
func inspect_ostia_coast():
	if busy:return
	await inspect_city("ostia")
	var position=ostia_detail.coast.manifest.focusLonLat
	focus=to_render(position[0],position[1]);focus.y=native_height(focus);distance=30.;pitch=52.;update_camera()
func inspect_city(city):
	if busy:return
	if current_area.id!="italy":await select_area("italy")
	for i in current_area.settlements.size():
		if current_area.settlements[i].get("key","")==city:await focus_settlement(i+1);return
func farm_target():
	if not is_instance_valid(building_context):return ""
	var state=building_context.system.model.settlements[building_context.sites[0].id].slots[1]
	return {"":"agriculture_1","agriculture_1":"grain_2","grain_2":"grain_3","grain_3":"grain_4"}.get(state.node,"")
func refresh_building_ui():
	if not is_instance_valid(building_context) or not building_context.system.ready:return
	var system=building_context.system;var id=building_context.sites[0].id;var slot=system.model.slot_at(id,1);var target=farm_target()
	var description="Empty grain plot" if slot.node=="" else system.model.nodes[slot.node].name
	if not slot.queue.is_empty():description+="\n"+str(slot.queue.remaining)+" turns to "+system.model.nodes[slot.queue.target].name
	var reason=system.reason(id,1,target) if target!="" else "Grain chain complete"
	building_status.text=building_context.sites[0].name+" building session · not saved\n"+description+"\nTreasury: "+str(system.model.treasury)+" · Turn "+str(system.model.turn)
	if target!="":building_status.text+="\nNext: "+str(system.model.nodes[target].cost)+" · "+str(system.model.nodes[target].turns)+" turns"
	if reason!="" and slot.queue.is_empty():building_status.text+="\n"+reason
	farm_build.disabled=target=="" or reason!=""
	call_deferred("resize_controls")
func build_farm():
	if busy or not is_instance_valid(building_context):return false
	var target=farm_target()
	var result=target!="" and building_context.system.construct(building_context.sites[0].id,1,target)
	refresh_building_ui();return result
func advance_building_turn():
	if busy or not is_instance_valid(building_context):return
	building_context.system.model.advance_turn();building_context.system.tick();refresh_building_ui()
func inspect_farm():
	if busy or not is_instance_valid(building_context):return
	var system=building_context.system;var id=building_context.sites[0].id;var anchor=system.sockets[id][1]
	var point=building_context.project(building_context.sites[0].lon,building_context.sites[0].lat)+Vector3(anchor.x,0,anchor.y)
	focus=frame.legacy_to_local(point)/100.;focus.y=native_height(focus);distance=3.;pitch=42.;yaw=0.;update_camera()
func update_camera():
	if camera==null:return
	var direction=Vector3(0,sin(deg_to_rad(pitch)),cos(deg_to_rad(pitch))).rotated(Vector3.UP,deg_to_rad(yaw))
	camera.position=focus+direction*distance;camera.look_at(focus)
	# Keep projection depth well conditioned across continent and city scales.
	camera.near=maxf(.02,distance*.0005);camera.far=maxf(1000.,distance*4.)
	if is_instance_valid(sun):
		sun.shadow_enabled=distance<(8000. if surface_material.reference_enabled else 600.)
		sun.directional_shadow_max_distance=clampf(distance*2.5,20.,8000.) if surface_material.reference_enabled else 200.
	var viewport_size=get_viewport().get_visible_rect().size
	camera.h_offset=-distance*tan(deg_to_rad(camera.fov)*.5)*350./maxf(1.,viewport_size.y)
	if is_instance_valid(terrain):surface_material.update_camera(terrain.material,distance)
	for layer in surface_details():layer.update(distance,surface_material)
	declutter_labels()
func _process(delta):
	if busy or current_area.is_empty():return
	surface_material.tick(delta)
	ostia_detail.coast.tick(delta)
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
