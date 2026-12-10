extends "res://native_cyrenaica_map.gd"
var original_lakes
var frontier_texture
var punic_africa_texture
var ocean_land_mask:Image
func area_manifest_path():return "res://data/terrain3d/native-regions/punic-africa-parent-v2/manifest.json"
func area_origin():return [10.,36.]
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/cossyra-island-v1/manifest.json","res://data/terrain3d/native-regions/hadrumetum-coast-v1/manifest.json","res://data/terrain3d/native-regions/hippo-lake-coast-v1/manifest.json","res://data/terrain3d/native-regions/carthago-coast-v1/manifest.json"]
func area_title():return "Punic Africa"
func create_original_details():
	assert(surface_authority.regions.is_empty() and surface_authority.subscribers.is_empty() and detail_world==null)
	surface_authority=preload("res://terrain_surface_authority.gd").new(frame)
	surface_authority.register_provider("native-punic-africa-private-water-v1",preload("res://native_north_surface.gd").new(self,frame,original_lakes),true)
	return preload("res://native_punic_africa_details.gd").new()
func initial_view():visit_name("Carthago")
func inspect_island():set_pose(10.,36.,450000.,62.,0.,"Punic Africa - original regional landscape")
func inspect_desert():set_pose(9.2206,36.4236,8000.,48.,25.,"Punic Africa - original interior habitat")
func configure_ground(t,fine,landmark=false):
	super.configure_ground(t,fine,landmark)
	var prior=FileAccess.get_file_as_string("res://native_cyrenaica_ground.gdshaderinc");var code=t.material.shader_override.code;assert(code.count(prior)==1)
	var shader=Shader.new();shader.code=code.replace(prior,preload("res://frontier_regions.gd").shader_helpers(["mediterranean_islands"])+FileAccess.get_file_as_string("res://native_punic_africa_ground.gdshaderinc"));t.material.shader_override=shader
	if punic_africa_texture==null:punic_africa_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/africa_maghreb_east/oases.png"))
	t.material.set_shader_param("south_nubia_oases",punic_africa_texture)
	if frontier_texture==null:frontier_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/mediterranean_islands/oases.png"))
	t.material.set_shader_param("punic_island_oases",frontier_texture);t.material.set_shader_param("mediterranean_islands_coverage",preload("res://frontier_regions.gd").texture_for("mediterranean_islands"));return t
func _ready():
	original_lakes=preload("res://native_region_topology_lakes.gd").new("res://data/terrain3d/native-regions/punic-africa-parent-v2/lakes.json")
	super._ready()
	if not native_ready:return
	var path="res://data/terrain3d/native-regions/punic-africa-ocean-mask-v1/";var meta=JSON.parse_string(FileAccess.get_file_as_string(path+"manifest.json"));assert(FileAccess.get_sha256(path+"land.r8")==meta.maskSha256 and FileAccess.get_sha256(meta.parentManifest)==meta.parentManifestSha256)
	ocean_land_mask=Image.create_from_data(4096,4096,false,Image.FORMAT_R8,FileAccess.get_file_as_bytes(path+"land.r8"))
	var material=parent_terrain.ocean_material;var code=material.shader.code;assert(code.count("void fragment() {")==1)
	var declarations="""
uniform sampler2D punic_africa_original_parent_land:filter_nearest,repeat_disable;
bool punic_africa_parent_land(vec2 p){
 vec2 q=(p-vec2(-204800.))/vec2(409500.);
 if(any(lessThan(q,vec2(0.)))||any(greaterThan(q,vec2(1.))))return false;
 vec2 size=vec2(textureSize(punic_africa_original_parent_land,0));
 return texture(punic_africa_original_parent_land,(q*(size-1.)+.5)/size).r>.5;
}
"""
	var shader=Shader.new();shader.code=code.replace("void fragment() {",declarations+"\nvoid fragment() {\nif(punic_africa_parent_land(UV))discard;");material.shader=shader;material.set_shader_parameter("punic_africa_original_parent_land",ImageTexture.create_from_image(ocean_land_mask))
	original_lakes.exclude_ocean(parent_terrain.ocean_material)
	for patch in patch_nodes:original_lakes.exclude_ocean(patch.ocean_material)
func inspect_coast(index):
	var target=[Vector2(10.3217,36.8528),Vector2(9.8667,37.2667),Vector2(10.6342,35.8242),Vector2(11.98,36.78)][index];var p=frame.geo_to_local(target.x,target.y);var best=INF;var chosen=p;var angle=180.;var coast=preload("res://coast_catalog.gd").new()
	for sample in patches[index].coastSamples:
		if sample[2]<8. or sample[2]>150. or sample[4]<800.:continue
		var seed=Vector3(sample[0],0,sample[1]);var d=seed.distance_squared_to(p)
		if d>=best or patch_nodes[index].data.get_surface_height(seed)<=0.:continue
		var legacy=frame.local_to_legacy(seed);var nearest=coast.nearest(Vector2(legacy.x,legacy.z))
		if nearest==null or absf(nearest.distance)>.15:continue
		best=d;chosen=seed;angle=rad_to_deg(atan2(-nearest.normal.x,-nearest.normal.y))
	assert(is_finite(best),"Original native coastal bookmark requires source-supported land")
	var geo=frame.local_to_geo(chosen);set_pose(geo.lon,geo.lat,1100.,37.,angle,["Carthago","Hippo Diarrhytus","Hadrumetum","Cossyra"][index]+" - original coastline")
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="PUNIC AFRICA - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Carthago",func():visit_name("Carthago")],["Carthago coast",func():inspect_coast(0)],["Hippo Diarrhytus",func():visit_name("Hippo Diarrhytus")],["Northern coast",func():inspect_coast(1)],["Original northern lake",inspect_lake],["Hadrumetum",func():visit_name("Hadrumetum")],["Hadrumetum coast",func():inspect_coast(2)],["Cossyra",func():visit_name("Cossyra")],["Cossyra coast",func():inspect_coast(3)],["Thugga interior habitat",inspect_desert],["Punic Africa",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
		var button=Button.new();button.text=entry[0];button.pressed.connect(entry[1]);box.add_child(button)
	settlement_selector=OptionButton.new();settlement_selector.add_item("Visit an original settlement...");box.add_child(settlement_selector)
	settlement_selector.item_selected.connect(func(i):
		if i>0:
			var r=settlement_selector.get_item_metadata(i);set_pose(r.lon,r.lat,2200.,48.,35.,r.name+" - original settlement"))
	var controls=Label.new();controls.text="WASD / arrows: pan - right drag: orbit\nWheel: zoom - Home: regional overview\nF11: fullscreen - Escape: return";box.add_child(controls)

func inspect_lake():
	var lake=original_lakes.records[0];var b=lake.boundsMetres;var center=Vector2((b[0]+b[2])*.5,(b[1]+b[3])*.5);var chosen=center;var best=INF
	for y in range(1,40):
		for x in range(1,40):
			var p=Vector2(lerpf(b[0],b[2],x/40.),lerpf(b[1],b[3],y/40.))
			if original_lakes.at(p).get("id","")==lake.id and p.distance_squared_to(center)<best:chosen=p;best=p.distance_squared_to(center)
	assert(is_finite(best));var g=frame.local_to_geo(Vector3(chosen.x,0,chosen.y));set_pose(g.lon,g.lat,8500.,48.,0.,"Original northern lake - preserved 2 m water level")
