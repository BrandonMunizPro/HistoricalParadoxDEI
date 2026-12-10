extends "res://native_cyrenaica_map.gd"
var tripolitania_texture
var ocean_land_mask:Image
func area_manifest_path():return "res://data/terrain3d/native-regions/tripolitania-parent-v2/manifest.json"
func area_origin():return [14.,32.]
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/sabratha-coast-v1/manifest.json","res://data/terrain3d/native-regions/oea-coast-v1/manifest.json","res://data/terrain3d/native-regions/leptis-magna-coast-v1/manifest.json"]
func area_title():return "Tripolitania"
func create_original_details():return preload("res://native_tripolitania_details.gd").new()
func initial_view():visit_name("Leptis Magna")
func inspect_island():set_pose(14.,32.,450000.,62.,0.,"Tripolitania - original regional landscape")
func inspect_desert():set_pose(14.,31.,8000.,48.,25.,"Tripolitania - original interior habitat")
func configure_ground(t,fine,landmark=false):
	super.configure_ground(t,fine,landmark)
	var prior=FileAccess.get_file_as_string("res://native_cyrenaica_ground.gdshaderinc");var code=t.material.shader_override.code;assert(code.count(prior)==1)
	var shader=Shader.new();shader.code=code.replace(prior,FileAccess.get_file_as_string("res://native_tripolitania_ground.gdshaderinc"));t.material.shader_override=shader
	if tripolitania_texture==null:tripolitania_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/africa_tripolitania/oases.png"))
	t.material.set_shader_param("south_nubia_oases",tripolitania_texture);return t
func _ready():
	super._ready()
	if not native_ready:return
	var path="res://data/terrain3d/native-regions/tripolitania-ocean-mask-v1/";var meta=JSON.parse_string(FileAccess.get_file_as_string(path+"manifest.json"));assert(FileAccess.get_sha256(path+"land.r8")==meta.maskSha256 and FileAccess.get_sha256(meta.parentManifest)==meta.parentManifestSha256)
	ocean_land_mask=Image.create_from_data(4096,4096,false,Image.FORMAT_R8,FileAccess.get_file_as_bytes(path+"land.r8"))
	var material=parent_terrain.ocean_material;var code=material.shader.code;assert(code.count("void fragment() {")==1)
	var declarations="""
uniform sampler2D tripolitania_original_parent_land:filter_nearest,repeat_disable;
bool tripolitania_parent_land(vec2 p){
 vec2 q=(p-vec2(-204800.))/vec2(409500.);
 if(any(lessThan(q,vec2(0.)))||any(greaterThan(q,vec2(1.))))return false;
 vec2 size=vec2(textureSize(tripolitania_original_parent_land,0));
 return texture(tripolitania_original_parent_land,(q*(size-1.)+.5)/size).r>.5;
}
"""
	var shader=Shader.new();shader.code=code.replace("void fragment() {",declarations+"\nvoid fragment() {\nif(tripolitania_parent_land(UV))discard;");material.shader=shader;material.set_shader_parameter("tripolitania_original_parent_land",ImageTexture.create_from_image(ocean_land_mask))
func inspect_coast(index):
	var target=[Vector2(14.2908,32.6328),Vector2(13.1776,32.8967),Vector2(12.4842,32.8067)][index];var p=frame.geo_to_local(target.x,target.y);var best=INF;var chosen=p;var angle=180.;var coast=preload("res://coast_catalog.gd").new()
	for sample in patches[index].coastSamples:
		if sample[2]<8. or sample[2]>150. or sample[4]<800.:continue
		var seed=Vector3(sample[0],0,sample[1]);var d=seed.distance_squared_to(p)
		if d>=best or patch_nodes[index].data.get_surface_height(seed)<=0.:continue
		var legacy=frame.local_to_legacy(seed);var nearest=coast.nearest(Vector2(legacy.x,legacy.z))
		if nearest==null or absf(nearest.distance)>.15:continue
		best=d;chosen=seed;angle=rad_to_deg(atan2(-nearest.normal.x,-nearest.normal.y))
	assert(is_finite(best),"Original native coastal bookmark requires source-supported land")
	var geo=frame.local_to_geo(chosen);set_pose(geo.lon,geo.lat,1100.,37.,angle,["Leptis Magna","Oea","Sabratha"][index]+" - original coastline")
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="TRIPOLITANIA - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Leptis Magna",func():visit_name("Leptis Magna")],["Leptis Magna coast",func():inspect_coast(0)],["Oea",func():visit_name("Oea")],["Oea coast",func():inspect_coast(1)],["Sabratha",func():visit_name("Sabratha")],["Sabratha coast",func():inspect_coast(2)],["Original interior habitat",inspect_desert],["Tripolitania",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)
