extends "res://native_cyrenaica_map.gd"
## Isolated geometry/layout evidence harness; no campaign menu or region cutover.
class EmptyDetails:
	extends Node3D
	var prepared=false
	var details_error=""
	func prepare(_view):prepared=true
	func shutdown():pass
var east_texture
var west_texture
var iberian_texture
func area_manifest_path():return "res://data/terrain3d/native-regions/hispania-south-parent-v1/manifest.json"
func area_origin():return [-4.8,38.2]
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/hispania-south-sexi-coast-v1/manifest.json"]
func area_title():return "Sexi original coast audit"
func create_original_details():return EmptyDetails.new()
func initial_view():set_pose(-3.69,36.73,1400.,42.,180.,"Sexi original coordinate - fine terrain/layout audit")
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var box=VBoxContainer.new();box.position=Vector2(18,18);canvas.add_child(box)
	var title=Label.new();title.text="SEXI ORIGINAL COAST / LAYOUT AUDIT";box.add_child(title)
	info=Label.new();box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	settlement_selector=OptionButton.new();box.add_child(settlement_selector);settlement_selector.hide()
	fullscreen_button=Button.new();fullscreen_button.text="Fullscreen";fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button)
func configure_ground(t,fine,landmark=false):
	super.configure_ground(t,fine,landmark)
	var prior=FileAccess.get_file_as_string("res://native_cyrenaica_ground.gdshaderinc");var code=t.material.shader_override.code;assert(code.count(prior)==1)
	var shader=Shader.new();shader.code=code.replace(prior,preload("res://hispania_regions.gd").shader_helpers()+FileAccess.get_file_as_string("res://native_tingitana_ground.gdshaderinc"));t.material.shader_override=shader
	if east_texture==null:east_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/africa_maghreb_east/oases.png"))
	if west_texture==null:west_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/africa_maghreb_west/oases.png"))
	if iberian_texture==null:iberian_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/hispania/oases.png"))
	t.material.set_shader_param("south_nubia_oases",east_texture);t.material.set_shader_param("central_west_oases",west_texture);t.material.set_shader_param("central_iberian_oases",iberian_texture);return t
