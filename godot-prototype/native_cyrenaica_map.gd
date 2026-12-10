extends "res://native_egypt_map_v3.gd"
var cyrenaica_texture
func area_manifest_path():return "res://data/terrain3d/native-regions/cyrenaica-parent-v2/manifest.json"
func area_origin():return [22.,32.]
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/ptolemais-cyrenaica-v1/manifest.json","res://data/terrain3d/native-regions/apollonia-cyrene-v1/manifest.json"]
func area_title():return "Cyrenaica"
func create_original_details():return preload("res://native_cyrenaica_details.gd").new()
func initial_view():visit_name("Cyrene")
func inspect_rocky():inspect_shore(false,0,21.9725,32.9039,"Apollonia - original rocky coast")
func inspect_beach():inspect_shore(true,1,21.4089,32.6397,"Ptolemais - original sandy coast")
func inspect_desert():set_pose(22.,31.4,8000.,48.,25.,"Cyrenaican desert")
func inspect_island():set_pose(22.,32.,450000.,62.,0.,"Cyrenaica - original regional landscape")
func make_assets():
	var assets=super.make_assets();var rock=assets.get_texture_asset(0)
	rock.normal_depth=.4;rock.ao_strength=.25;rock.roughness=.08;rock.uv_scale=.18;rock.detiling_rotation=.35;rock.detiling_shift=.3
	return assets
func update_camera():
	super.update_camera()
	if not native_ready:return
	var detailed=distance<40000.;var rectangles=PackedVector4Array()
	if detailed:
		for patch in patches:
			var r=patch.ownershipRectMetres;rectangles.append(Vector4(r[0],r[1],r[2],r[3]))
	while rectangles.size()<4:rectangles.append(Vector4.ZERO)
	parent_terrain.material.set_shader_param("native_patch_rects",rectangles)
	var selected=native_terrain_at(focus);var close=distance<12000. and selected in patch_nodes
	for patch in patch_nodes:patch.visible=detailed;patch.ocean_enabled=close and patch==selected
	parent_terrain.ocean_enabled=not close
func configure_ground(t,fine,landmark=false):
	super.configure_ground(t,fine,landmark)
	var previous=FileAccess.get_file_as_string("res://native_egypt_ground_v3.gdshaderinc");var code=t.material.shader_override.code;assert(code.count(previous)==1)
	code=code.replace(previous,preload("res://africa_regions.gd").shader_helpers()+FileAccess.get_file_as_string("res://native_cyrenaica_ground.gdshaderinc"));var shader=Shader.new();shader.code=code;t.material.shader_override=shader
	if cyrenaica_texture==null:cyrenaica_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/africa_cyrenaica/oases.png"))
	t.material.set_shader_param("south_nubia_oases",cyrenaica_texture);return t
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="CYRENAICA - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Cyrene",func():visit_name("Cyrene")],["Apollonia - rocky coast",inspect_rocky],["Ptolemais - sandy coast",inspect_beach],["Apollonia",func():visit_name("Apollonia")],["Ptolemais",func():visit_name("Ptolemais")],["Berenice",func():visit_name("Berenice")],["Balagrae",func():visit_name("Balagrae")],["Darnis",func():visit_name("Darnis")],["Antipyrgos",func():visit_name("Antipyrgos")],["Cyrenaican desert",inspect_desert],["Cyrenaica",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)
