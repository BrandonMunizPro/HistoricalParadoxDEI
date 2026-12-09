extends "res://native_region_map.gd"
func area_manifest_path():return "res://data/terrain3d/native-regions/egypt-delta-parent-v3/manifest.json"
func area_origin():return [30.5,30.5]
func city_terrain_manifest_path():return ""
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/memphis-nile-v2/manifest.json","res://data/terrain3d/native-regions/alexandria-canopus-v2/manifest.json"]
func area_title():return "Egypt delta and Nile"
func initial_view():inspect_beach()
func _ready():
	area_rect=Rect2(-204800,-204800,409600,409600);super._ready()
func create_original_details():return preload("res://native_egypt_details_v3.gd").new()
func set_pose(lon,lat,r,p,y,title):
	super.set_pose(lon,lat,r,p,y,title)
	if native_ready and surface_authority!=null:
		var sample=surface_authority.sample_surface(lon,lat)
		if sample.status=="ready":focus.y=maxf(0.,sample.elevation_metres);update_camera()

func update_camera():
	super.update_camera()
	if native_ready:
		var selected=native_terrain_at(focus);var close=distance<12000. and selected==patch_nodes[0]
		for t in patch_nodes:t.ocean_enabled=close and t==selected
		parent_terrain.ocean_enabled=not close and not (distance<12000. and selected==patch_nodes[1])
	if native_ready:
		for marker in marker_root.get_children():marker.pixel_size=clampf(distance*.00025,4.,80.)
func inspect_island():set_pose(30.5,30.5,400000.,62.,0.,"Egypt delta and Nile - original regional terrain")
func visit_name(name):
	for r in marker_records:
		if r.name==name:set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement");return
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="EGYPT DELTA AND NILE - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();info.text="Loading original Egypt delta and Nile landscape...";box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Canopus - sandy coast",inspect_beach],["Alexandria",func():visit_name("Alexandria")],["Canopus",func():visit_name("Canopus")],["Memphis",func():visit_name("Memphis")],["Nile floodplain",inspect_nile],["Western desert",inspect_desert],["Naucratis",func():visit_name("Naucratis")],["Sais",func():visit_name("Sais")],["Krokodilopolis",func():visit_name("Krokodilopolis")],["Egypt delta and Nile",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)

func inspect_beach():inspect_shore(true,0,30.0667,31.3167,"Canopus - original sandy coast")
func inspect_nile():set_pose(31.25,29.85,4000.,48.,15.,"Nile - original fertile alluvium and source river")
func inspect_desert():set_pose(29.2,30.1,6000.,48.,15.,"Western desert - original dry alluvium")
func inspect_shore(sandy,index,lon,lat,title):
	if not native_ready:return
	var target=frame.geo_to_local(lon,lat);var best=INF;var chosen=target;var angle=190.;var coast=preload("res://coast_catalog.gd").new()
	for point in patches[index].coastSamples:
		if point[2]<8. or point[2]>150. or point[4]<800.:continue
		if (sandy and point[3]<.6) or (not sandy and point[3]>.4):continue
		var seed=Vector3(point[0],0,point[1])
		if seed.distance_to(target)>18000.:continue
		for z in range(-64,65,8):
			for x in range(-64,65,8):
				var p=seed+Vector3(x,0,z);var t=native_terrain_at(p)
				if t!=patch_nodes[index]:continue
				var h=t.data.get_surface_height(p)
				if sandy:
					if h<.05 or h>12. or t.data.get_control_base_id(p)!=1 or t.data.get_control_auto(p) or t.data.get_control_blend(p)>.4:continue
				elif h<16. or h>120. or t.data.get_control_base_id(p)==1:continue
				var d=p.distance_squared_to(target)
				if d<best:
					var legacy=frame.local_to_legacy(p);var shore=coast.nearest(Vector2(legacy.x,legacy.z))
					if shore==null or shore.distance<.008 or shore.distance>.09:continue
					best=d;chosen=p;angle=rad_to_deg(atan2(-shore.normal.x,-shore.normal.y))
	assert(is_finite(best),"Actual original Egypt delta sandy shore is required")
	var geo=frame.local_to_geo(chosen);set_pose(geo.lon,geo.lat,1100.,37. if sandy else 35.,angle,title)
var egypt_arid_texture
var egypt_alluvium_texture
func configure_ground(t,fine,landmark=false):
	super.configure_ground(t,fine,landmark)
	var code=t.material.shader_override.code
	assert(code.count("ALBEDO = sicily_campaign_ground(")==1 and code.count("void fragment(){")==1)
	code=code.replace("ALBEDO = sicily_campaign_ground(","ALBEDO = egypt_campaign_ground(").replace("void fragment(){",FileAccess.get_file_as_string("res://native_egypt_ground_v3.gdshaderinc")+"\nvoid fragment(){")
	var shader=Shader.new();shader.code=code;t.material.shader_override=shader
	if egypt_alluvium_texture==null:egypt_alluvium_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/egypt/alluvium.png"))
	if egypt_arid_texture==null:
		var image=Image.load_from_file("res://assets/environment/arid-ground.png");image.generate_mipmaps();egypt_arid_texture=ImageTexture.create_from_image(image)
	t.material.set_shader_param("egypt_native_arid",egypt_arid_texture)
	t.material.set_shader_param("egypt_native_alluvium",egypt_alluvium_texture);return t
