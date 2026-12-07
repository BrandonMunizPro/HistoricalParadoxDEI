extends "res://world.gd"
## Regular campaign integration of the reviewed northern Italy corrections.
## Research coordinates and the rest of the campaign geography remain intact.
var cartographic_rollout=preload("res://cartography_rollout.gd").new()
var alpine_surface
var balkans_surface
var anatolia_surface
var anatolia_identities
var eastern_surfaces=[]
var reference_labels
var regional_cpu_ms={}
var coastal_focus
var italy_sicily_surface
var italy_sicily_coast
func native_campaign_refined_coast_sources():
	if coastal_focus==null:return null
	if not is_instance_valid(coastal_focus.beach) or not is_instance_valid(coastal_focus.surf):return null
	return {"coast/refined-beach":coastal_focus.beach,"coast/refined-surf":coastal_focus.surf}
var reference_faction_ids=["boii","insubres","cenomani","veneti-italy","ligurian-polities","etruscan-polities","rome","samnites","lucanians","bruttians","messapians","daunians","tarentum","rhegion","croton","syracuse"]
func uses_northern_labels():
	return cartographic_rollout.contains(focus) and distance>=30. and distance<=1400. and political_map.enabled and political_map.factions!=null and political_map.factions.enabled and political_map.blend>.01
func read_json(path):
	if not OS.get_cmdline_user_args().has("--border-baseline") and FileAccess.file_exists("res://data/world-border-review/scenario-278.json"):
		if path=="data/factions/scenario-278.json":return super.read_json("data/world-border-review/scenario-278.json")
		if path=="data/factions/label-placements.json":return super.read_json("data/world-border-review/label-placements.json")
		if path=="data/geographic-regions/definitions.json":return super.read_json("data/world-border-review/definitions.json")
		if path=="data/geographic-regions/initial-owners.json" and FileAccess.file_exists("res://data/world-border-review/initial-owners.json"):return super.read_json("data/world-border-review/initial-owners.json")
	if path=="data/hydrology.json" and FileAccess.file_exists("res://data/levant/hydrology-supplement.json") and not OS.get_cmdline_user_args().has("--eastern-baseline"):
		var data=super.read_json(path);var extra=super.read_json("data/levant/hydrology-supplement.json")
		data.rivers.append_array(extra.rivers);data.lakes.append_array(extra.lakes);return data
	if path=="data/factions/scenario-278.json":return super.read_json("data/northern-italy-reference/scenario-278.json")
	if path=="data/lakes.json":
		var lakes=super.read_json(path)
		if FileAccess.file_exists("res://data/levant/hydrology-supplement.json") and not OS.get_cmdline_user_args().has("--eastern-baseline"):lakes.append_array(super.read_json("data/levant/hydrology-supplement.json").renderLakes)
		for source in super.read_json("data/northern-italy-reference/lake-rings.json"):
			if source.rings.size()!=1:continue # Preserve island holes in original mesh.
			var ring=source.rings[0];var points=PackedVector2Array();var vertices=[]
			for i in ring.size()-1:
				var p=project(ring[i][0],ring[i][1]);points.append(Vector2(p.x,p.z));vertices.append([p.x,0.,p.z])
			var indices=Geometry2D.triangulate_polygon(points)
			assert(indices.size()>0,"Lake triangulation failed")
			for lake in lakes:
				if lake.id!=source.id:continue
				for v in vertices:v[1]=lake.vertices[0][1]
				lake.vertices=vertices;lake.indices=Array(indices)
		return lakes
	return super.read_json(path)

func _ready():
	super._ready()
	italy_sicily_surface=preload("res://italy_sicily_surface.gd").new(self)
	var shader=base_material.shader
	shader.code=preload("res://terrain_campaign_ground_shader.gd").decorate(shader.code,cartographic_rollout)
	var bed=ImageTexture.create_from_image(Image.load_from_file("res://data/northern-italy-reference/lake-bed.png"))
	base_material.set_shader_parameter("reference_lake_bed",bed)
	var local_path="res://data/northern-italy-reference/territory-ids.png"
	if not OS.get_cmdline_user_args().has("--border-baseline") and FileAccess.file_exists("res://data/world-border-review/local-ids.png"):local_path="res://data/world-border-review/local-ids.png"
	var local_ids=ImageTexture.create_from_image(Image.load_from_file(local_path))
	base_material.set_shader_parameter("reference_local_ids",local_ids)
	var detail_path="res://data/geographic-regions/italy-ids.png"
	if not OS.get_cmdline_user_args().has("--border-baseline") and FileAccess.file_exists("res://data/world-border-review/sicily-ids.png"):detail_path="res://data/world-border-review/sicily-ids.png"
	var detail_ids=Image.load_from_file(detail_path)
	detail_ids.convert(Image.FORMAT_RG8) # Two identity bytes; confidence stays in source data.
	base_material.set_shader_parameter("reference_sicily_ids",ImageTexture.create_from_image(detail_ids))
	base_material.set_shader_parameter("reference_controller_ids",political_map.factions.owner_texture)
	for node in [context_node,regional_node]:
		node.material_override.set_shader_parameter("reference_lake_bed",bed)
		node.material_override.set_shader_parameter("reference_local_ids",local_ids)
		node.material_override.set_shader_parameter("reference_sicily_ids",base_material.get_shader_parameter("reference_sicily_ids"))
		node.material_override.set_shader_parameter("reference_controller_ids",political_map.factions.owner_texture)
	var factions=political_map.factions
	reference_labels=load("res://northern_italy_labels.gd").new();reference_labels.world=self;factions.layer.add_child(reference_labels)
	if FileAccess.file_exists("res://data/alpine/manifest.json") and not OS.get_cmdline_user_args().has("--alpine-baseline"):
		alpine_surface=load("res://alpine_surface.gd").new(self)
	if FileAccess.file_exists("res://data/balkans/manifest.json"):
		balkans_surface=load("res://balkans_surface.gd").new(self)
		for id in political_map.factions.by_id:
			var f=political_map.factions.by_id[id]
			if cartographic_rollout.contains(Vector2(f.label[0],f.label[1])) and not id in reference_faction_ids:reference_faction_ids.append(id)
	if cartographic_rollout.settings.get("anatoliaActive",false) and FileAccess.file_exists("res://data/anatolia/manifest.json"):
		anatolia_surface=load("res://anatolia_surface.gd").new(self)
		anatolia_identities=load("res://political_identities.gd").new(self)
		political_map.factions.local_identities=anatolia_identities;political_map.factions.populate_list("")
		for id in political_map.factions.by_id:
			var geo=political_map.factions.label_for(id)
			if geo!=null and cartographic_rollout.contains_anatolia(geo) and not id in reference_faction_ids:reference_faction_ids.append(id)
	for region in ["levant","egypt"]:
		if FileAccess.file_exists("res://data/"+region+"/manifest.json") and not OS.get_cmdline_user_args().has("--eastern-baseline"):
			eastern_surfaces.append(load("res://eastern_surface.gd").new(self,region))
	# Strategic river vertices are sampled once; refresh after source surfaces load.
	if not eastern_surfaces.is_empty():
		strategic_world_rivers.queue_free();strategic_regional_rivers.queue_free();make_rivers()
	if FileAccess.file_exists("res://data/coastal-focus/pellaro.json") and not OS.get_cmdline_user_args().has("--coast-baseline"):
		var coast_script="res://world_coast.gd" if FileAccess.file_exists("res://data/world-coasts/manifest.json") and not OS.get_cmdline_user_args().has("--world-coast-baseline") else "res://coastal_focus.gd"
		coastal_focus=load(coast_script).new();add_child(coastal_focus);coastal_focus.setup(self)
		italy_sicily_surface.bind_coast(coastal_focus.beach.material_override,base_material.get_shader_parameter("global_ecology"))
	italy_sicily_coast=preload("res://italy_sicily_coast.gd").new(self)

func _process(delta):
	var profile_start=Time.get_ticks_usec()
	super._process(delta)
	if italy_sicily_surface!=null:italy_sicily_surface.update_coast(coastal_focus,distance)
	if italy_sicily_coast!=null:italy_sicily_coast.update(self)
	var base_end=Time.get_ticks_usec()
	if alpine_surface!=null:alpine_surface.tick()
	if balkans_surface!=null:balkans_surface.tick()
	var old_end=Time.get_ticks_usec()
	if anatolia_surface!=null:anatolia_surface.tick()
	for surface in eastern_surfaces:surface.tick()
	regional_cpu_ms={"base":(base_end-profile_start)/1000.,"previousRegions":(old_end-base_end)/1000.,"anatolia":(Time.get_ticks_usec()-old_end)/1000.}

func is_settled():
	if coastal_focus!=null and coastal_focus.has_method("is_ready") and not coastal_focus.is_ready():return false
	for surface in eastern_surfaces:
		if not surface.is_ready():return false
	return super.is_settled() and (anatolia_surface==null or anatolia_surface.is_ready())

func river_view_signature():
	var signature=super.river_view_signature()
	for surface in eastern_surfaces:signature+=str(surface.resident.keys())+str(surface.is_ready())
	return signature

func legacy_surface_elevation(lon,lat):
	var original=super.legacy_surface_elevation(lon,lat)
	if distance<3300.:
		if alpine_surface!=null:original=alpine_surface.elevation(Vector2(lon,lat),original)
		if balkans_surface!=null:original=balkans_surface.elevation(Vector2(lon,lat),original)
		if anatolia_surface!=null:original=anatolia_surface.elevation(Vector2(lon,lat),original)
		for surface in eastern_surfaces:original=surface.elevation(Vector2(lon,lat),original)
	return original

func scenery_elevation(lon,lat,local_surfaces=null):
	if coastal_focus!=null:
		var sample=coastal_focus.coastal_sample(lon,lat)
		if sample!=null:return coastal_focus.profile_sample_height(sample)
	var geo=Vector2(lon,lat)
	var surfaces=eastern_surfaces if local_surfaces==null else local_surfaces
	for surface in surfaces:
		if surface.weight(geo)>.001:return surface.elevation(geo,super.legacy_surface_elevation(lon,lat),true)
	if anatolia_surface!=null and cartographic_rollout.anatolia_weight(geo)>.001:return anatolia_surface.placement_height(geo)
	if balkans_surface!=null:
		var base=super.legacy_surface_elevation(lon,lat)
		if alpine_surface!=null:base=alpine_surface.elevation(geo,base)
		return balkans_surface.elevation(geo,base,true)
	return elevation(lon,lat)

func is_land(lon,lat,local_surfaces=null):
	if coastal_focus!=null:
		var sample=coastal_focus.coastal_sample(lon,lat)
		if sample!=null:return sample.distance>coastal_focus.plant_clearance(sample)
	var surfaces=eastern_surfaces if local_surfaces==null else local_surfaces
	for surface in surfaces:
		if surface.weight(Vector2(lon,lat))>.001:return surface.land_at(Vector2(lon,lat))
	if anatolia_surface!=null and cartographic_rollout.anatolia_weight(Vector2(lon,lat))>.001:return anatolia_surface.land_at(Vector2(lon,lat))
	return super.is_land(lon,lat)

func load_tile(id):
	var result=super.load_tile(id)
	if resident.has(id):
		if coastal_focus!=null:coastal_focus.bind(resident[id].node.material_override)
		for parameter in ["reference_lake_bed","reference_local_ids","reference_controller_ids","reference_sicily_ids"]:resident[id].node.material_override.set_shader_parameter(parameter,base_material.get_shader_parameter(parameter))
		if alpine_surface!=null:alpine_surface.bind(resident[id].node.material_override)
		if balkans_surface!=null:balkans_surface.bind(resident[id].node.material_override)
		if anatolia_surface!=null:anatolia_surface.bind(resident[id].node.material_override)
		for surface in eastern_surfaces:surface.bind(resident[id].node.material_override)
	return result

