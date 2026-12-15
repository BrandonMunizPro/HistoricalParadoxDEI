extends "res://native_cyrenaica_map.gd"
var original_lakes
var tripolitania_texture
var frontier_texture
var numidia_east_texture
var ocean_land_mask:Image
func area_manifest_path():return "res://data/terrain3d/native-regions/numidia-east-parent-v3/manifest.json"
func area_origin():return [7.6,35.7]
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/numidia-east-lake-v2/manifest.json","res://data/terrain3d/native-regions/hippo-regius-coast-v1/manifest.json","res://data/terrain3d/native-regions/thubursicum-relief-v1/manifest.json","res://data/terrain3d/native-regions/calama-relief-v1/manifest.json"]
func area_title():return "Eastern Numidia"
func create_original_details():
	assert(surface_authority.regions.is_empty() and surface_authority.subscribers.is_empty() and detail_world==null)
	surface_authority=preload("res://terrain_surface_authority.gd").new(frame)
	surface_authority.register_provider("native-numidia-east-private-water-v1",preload("res://native_north_surface.gd").new(self,frame,original_lakes),true)
	return preload("res://native_numidia_east_details.gd").new()
func initial_view():visit_name("Calama")
func inspect_island():set_pose(7.6,35.7,450000.,62.,0.,"Eastern Numidia - original regional landscape")
func inspect_desert():set_pose(7.6581,36.1936,8000.,48.,25.,"Eastern Numidia - original interior habitat")
func configure_ground(t,fine,landmark=false):
	super.configure_ground(t,fine,landmark)
	var prior=FileAccess.get_file_as_string("res://native_cyrenaica_ground.gdshaderinc");var code=t.material.shader_override.code;assert(code.count(prior)==1)
	var shader=Shader.new();shader.code=code.replace(prior,preload("res://frontier_regions.gd").shader_helpers(["mediterranean_islands"])+FileAccess.get_file_as_string("res://native_numidia_east_ground.gdshaderinc"));t.material.shader_override=shader
	if tripolitania_texture==null:tripolitania_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/africa_tripolitania/oases.png"))
	t.material.set_shader_param("east_tripolitania_oases",tripolitania_texture)
	if numidia_east_texture==null:numidia_east_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/africa_maghreb_east/oases.png"))
	t.material.set_shader_param("south_nubia_oases",numidia_east_texture)
	if frontier_texture==null:frontier_texture=ImageTexture.create_from_image(Image.load_from_file("res://data/mediterranean_islands/oases.png"))
	t.material.set_shader_param("punic_island_oases",frontier_texture);t.material.set_shader_param("mediterranean_islands_coverage",preload("res://frontier_regions.gd").texture_for("mediterranean_islands"));return t
func _ready():
	original_lakes=preload("res://native_region_topology_lakes.gd").new("res://data/terrain3d/native-regions/numidia-east-parent-v3/lakes.json")
	super._ready()
	if not native_ready:return
	var path="res://data/terrain3d/native-regions/numidia-east-ocean-mask-v1/";var meta=JSON.parse_string(FileAccess.get_file_as_string(path+"manifest.json"));assert(FileAccess.get_sha256(path+"land.r8")==meta.maskSha256 and FileAccess.get_sha256(meta.parentManifest)==meta.parentManifestSha256)
	ocean_land_mask=Image.create_from_data(4096,4096,false,Image.FORMAT_R8,FileAccess.get_file_as_bytes(path+"land.r8"))
	var material=parent_terrain.ocean_material;var code=material.shader.code;assert(code.count("void fragment() {")==1)
	var declarations="""
uniform sampler2D numidia_east_original_parent_land:filter_nearest,repeat_disable;
bool numidia_east_parent_land(vec2 p){
 vec2 q=(p-vec2(-204800.))/vec2(409500.);
 if(any(lessThan(q,vec2(0.)))||any(greaterThan(q,vec2(1.))))return false;
 vec2 size=vec2(textureSize(numidia_east_original_parent_land,0));
 return texture(numidia_east_original_parent_land,(q*(size-1.)+.5)/size).r>.5;
}
"""
	var shader=Shader.new();shader.code=code.replace("void fragment() {",declarations+"\nvoid fragment() {\nif(numidia_east_parent_land(UV))discard;");material.shader=shader;material.set_shader_parameter("numidia_east_original_parent_land",ImageTexture.create_from_image(ocean_land_mask))
	original_lakes.exclude_ocean(parent_terrain.ocean_material)
	for patch in patch_nodes:original_lakes.exclude_ocean(patch.ocean_material)
func inspect_coast(index):
	var target=[Vector2.ZERO,Vector2.ZERO,Vector2(7.7461,36.8858),Vector2(9.6,37.23)][index];var p=frame.geo_to_local(target.x,target.y);var best=INF;var chosen=p;var angle=180.;var coast=preload("res://coast_catalog.gd").new()
	for sample in patches[index].coastSamples:
		if sample[2]<8. or sample[2]>150. or sample[4]<800.:continue
		var seed=Vector3(sample[0],0,sample[1]);var d=seed.distance_squared_to(p)
		if d>=best or patch_nodes[index].data.get_surface_height(seed)<=0.:continue
		var legacy=frame.local_to_legacy(seed);var nearest=coast.nearest(Vector2(legacy.x,legacy.z))
		if nearest==null or absf(nearest.distance)>.15:continue
		best=d;chosen=seed;angle=rad_to_deg(atan2(-nearest.normal.x,-nearest.normal.y))
	assert(is_finite(best),"Original native coastal bookmark requires source-supported land")
	var geo=frame.local_to_geo(chosen);set_pose(geo.lon,geo.lat,1100.,37.,angle,["Calama","Thubursicum Numidarum","Hippo Regius","Northern coast"][index]+" - original coastline")
func make_ui():
	var canvas=CanvasLayer.new();add_child(canvas);var panel=PanelContainer.new();panel.position=Vector2(18,18);canvas.add_child(panel);var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text="EASTERN NUMIDIA - TERRAIN3D";box.add_child(title)
	fullscreen_button=Button.new();fullscreen_button.pressed.connect(toggle_fullscreen);box.add_child(fullscreen_button);refresh_window_button();get_window().size_changed.connect(refresh_window_button)
	info=Label.new();box.add_child(info);detail_status=Label.new();box.add_child(detail_status)
	for entry in [["Calama",func():visit_name("Calama")],["Thubursicum Numidarum",func():visit_name("Thubursicum Numidarum")],["Hippo Regius",func():visit_name("Hippo Regius")],["Hippo Regius coast",func():inspect_coast(2)],["Original northern lake",inspect_lake],["Northern coast",func():inspect_coast(3)],["Original interior habitat",inspect_desert],["Eastern Numidia overview",inspect_island],["Compare plugin demo",open_demo],["Return to campaign",leave]]:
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

func update_camera():
	super.update_camera()
	if not native_ready:return
	var close=distance<12000.;var selected=native_terrain_at(focus)
	var marine=close and selected in [patch_nodes[2],patch_nodes[3]] and original_lakes.at(Vector2(focus.x,focus.z)).is_empty()
	for patch in patch_nodes:patch.ocean_enabled=patch.visible and marine and patch==selected
	parent_terrain.ocean_enabled=not close
