extends "res://sicily_native_map.gd"
## Continuous campaign derivative. The accepted source scene/scripts remain sealed.
const COAST="res://data/terrain3d/sicily-native/island-coast-v2/"
var campaign_coastal_dataset={}
func load_manifest(path):
	if path.ends_with("sicily-v2/manifest.json"):path=COAST+"parent/manifest.json"
	elif path.ends_with("taormina-v7/manifest.json"):path=COAST+"taormina/manifest.json"
	elif path.ends_with("etna-v2/manifest.json"):path=COAST+"etna/manifest.json"
	return super.load_manifest(path)
func _ready():
	super._ready()
	if not native_ready:return
	var manifest=load_manifest(COAST+"coast/manifest.json")
	if manifest.is_empty():native_ready=false;return
	var maps={};var texels=0
	for name in manifest.nativeHashes:
		# Resource-only source cache: do not allocate a second full-island GPU ground.
		var region=load(manifest.nativeDirectory+"/"+name)
		if not region is Terrain3DRegion:last_error="Invalid native coastal source region";native_ready=false;return
		maps[region.location]={"height":region.get_height_map(),"control":region.get_control_map(),"color":region.get_color_map()}
		texels+=region.region_size*region.region_size
	var material=parent_terrain.material.duplicate(false)
	var shader=Shader.new();shader.code=parent_terrain.material.shader_override.code.replace("if((sicily_fine_active&&in_fine)||(sicily_etna_active&&etna_core))discard;","")
	material.shader_override=shader
	var parameters={}
	for key in parent_terrain.material.get("_shader_parameters"):
		var value=parent_terrain.material.get_shader_param(key)
		if value!=null:parameters[key]=value
	parameters["auto_height_reduction"]=0.;parameters["auto_slope"]=1./.6
	parameters["sicily_fine_active"]=false;parameters["sicily_etna_active"]=false
	var water=terrain.ocean_material.duplicate(false)
	water.set_shader_parameter("sicily_shore_type",load(COAST+"water-shore-type.res"))
	water.set_shader_parameter("sicily_shore_rect",Vector4(-307200,-102400,409600,307200))
	# The parent owns ocean at distant/inland-focus views too. Bind the same
	# source-derived shore response to its own native height maps, so every coast
	# retains sandy wash and rocky reflection beyond the moving fine window.
	parent_terrain.ocean_material=water.duplicate(false)
	parent_terrain.ocean_vertex_spacing=terrain.ocean_vertex_spacing
	campaign_coastal_dataset={"manifest":manifest,"rect":Rect2(-307150,-102350,409500,307100),"maps":maps,"parameters":parameters,"size":1024,"spacing":25.,"material":material,"assets":parent_terrain.assets.duplicate(false),"ocean":water,"meshSize":96,"lods":10,"tessellation":1,"oceanSpacing":terrain.ocean_vertex_spacing,"oceanSize":terrain.ocean_mesh_size,"oceanLods":terrain.ocean_mesh_lods,"texels":texels,"sparseCoast":true}
	print("SICILY_ISLAND_COAST_READY source_tiles=",maps.size()," cpu_texels=",texels," ocean_spacing=",terrain.ocean_vertex_spacing)
