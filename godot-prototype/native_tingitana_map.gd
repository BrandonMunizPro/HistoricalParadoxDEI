extends "res://native_cyrenaica_map.gd"
var east_texture
var west_texture
var iberian_texture
var ocean_land_mask:Image
func area_manifest_path():return "res://data/terrain3d/native-regions/tingitana-parent-v1/manifest.json"
func area_origin():return [-5.8,34.7]
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/tingitana-volubilis-relief-v1/manifest.json","res://data/terrain3d/native-regions/tingitana-lixus-coast-v1/manifest.json","res://data/terrain3d/native-regions/tingitana-tingis-coast-v1/manifest.json","res://data/terrain3d/native-regions/tingitana-malaca-coast-v1/manifest.json"]
func area_title():return "Tingitana"
func create_original_details():return preload("res://native_tingitana_details.gd").new()
func initial_view():visit_name("Tingis")
func inspect_island():set_pose(-5.8,34.7,450000.,62.,0.,"Tingitana - original regional landscape")
func inspect_desert():set_pose(-5.554869,34.072875,8000.,48.,25.,"Tingitana - original interior habitat")
func configure_ground(t,fine,landmark=false):
	super.configure_ground(t,fine,landmark)
	var prior=FileAccess.get_file_as_string("res://native_cyrenaica_ground.gdshaderinc");var code=t.material.shader_override.code;assert(code.count(prior)==1)
	var shader=Shader.new();shader.code=code.replace(prior,preload("res://hispania_regions.gd").shader_helpers()+FileAccess.get_file_as_string("res://native_tingitana_ground.gdshaderinc"));t.material.shader_override=shader
	if east_texture==null:east_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/africa_maghreb_east/oases.png"))
	if west_texture==null:west_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/africa_maghreb_west/oases.png"))
	if iberian_texture==null:iberian_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/hispania/oases.png"))
	t.material.set_shader_param("south_nubia_oases",east_texture);t.material.set_shader_param("central_west_oases",west_texture);t.material.set_shader_param("central_iberian_oases",iberian_texture);return t
func _ready():
	super._ready()
	if not native_ready:return
	if marker_records.is_empty():settlement_selector.hide()
	var path="res://data/terrain3d/native-regions/tingitana-ocean-mask-v1/";var meta=JSON.parse_string(FileAccess.get_file_as_string(path+"manifest.json"));assert(FileAccess.get_sha256(path+"land.r8")==meta.maskSha256 and FileAccess.get_sha256(meta.parentManifest)==meta.parentManifestSha256)
	ocean_land_mask=Image.create_from_data(4096,4096,false,Image.FORMAT_R8,FileAccess.get_file_as_bytes(path+"land.r8"))
	var material=parent_terrain.ocean_material;var code=material.shader.code;assert(code.count("void fragment() {")==1)
	var declarations="""
uniform sampler2D tingitana_original_parent_land:filter_nearest,repeat_disable;
bool tingitana_parent_land(vec2 p){
 vec2 q=(p-vec2(-204800.))/vec2(409500.);
 if(any(lessThan(q,vec2(0.)))||any(greaterThan(q,vec2(1.))))return false;
 vec2 size=vec2(textureSize(tingitana_original_parent_land,0));
 return texture(tingitana_original_parent_land,(q*(size-1.)+.5)/size).r>.5;
}
"""
	var shader=Shader.new();shader.code=code.replace("void fragment() {",declarations+"\nvoid fragment() {\nif(tingitana_parent_land(UV))discard;");material.shader=shader;material.set_shader_parameter("tingitana_original_parent_land",ImageTexture.create_from_image(ocean_land_mask))
func inspect_coast(index):
	var target=[Vector2(-4.42,36.72),Vector2(-5.810233,35.787546),Vector2(-6.109952,35.20024)][index];var p=frame.geo_to_local(target.x,target.y);var best=INF;var chosen=p;var angle=180.;var coast=preload("res://coast_catalog.gd").new()
	for sample in patches[index].coastSamples:
		if sample[2]<8. or sample[2]>150. or sample[4]<800.:continue
		var seed=Vector3(sample[0],0,sample[1]);var d=seed.distance_squared_to(p)
		if d>=best or patch_nodes[index].data.get_surface_height(seed)<=0.:continue
		var legacy=frame.local_to_legacy(seed);var nearest=coast.nearest(Vector2(legacy.x,legacy.z))
		if nearest==null or absf(nearest.distance)>.15:continue
		best=d;chosen=seed;angle=rad_to_deg(atan2(-nearest.normal.x,-nearest.normal.y))
	assert(is_finite(best),"Original source-supported coast and material class required")
	var g=frame.local_to_geo(chosen);set_pose(g.lon,g.lat,1100.,37.,angle,["Malaca - original coast","Tingis - original coast","Lixus - original coast"][index])
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="TINGITANA - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Tingis",func():visit_name("Tingis")],["Malaca",func():visit_name("Malaca")],["Lixus",func():visit_name("Lixus")],["Volubilis",func():visit_name("Volubilis")],["Malaca - original coast",func():inspect_coast(0)],["Tingis - original coast",func():inspect_coast(1)],["Lixus - original coast",func():inspect_coast(2)],["Original interior habitat",inspect_desert],["Tingitana overview",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original record...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2500.,48.,35.,r.name+" - original research record"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)
func update_camera():
	super.update_camera()
	if not native_ready:return
	var close=distance<12000.;var selected=native_terrain_at(focus)
	for i in patch_nodes.size():patch_nodes[i].ocean_enabled=i<3 and patch_nodes[i].visible and close and patch_nodes[i]==selected
	parent_terrain.ocean_enabled=not close
