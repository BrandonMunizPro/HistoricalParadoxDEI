extends RefCounted
class IberianHabitat:
	extends RefCounted
	var region="hispania"
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/hispania/manifest.json"))
	var oases_image=Image.load_from_file("res://data/hispania/oases.png")
	func weight(geo):return preload("res://hispania_regions.gd").weight(geo)
	func climate_override(c,geo):
		var w=weight(geo)
		if w<=.001:return c
		var rules=preload("res://hispania_regions.gd").settings();var b=manifest.bounds;var oasis=preload("res://environment_rules.gd").sample_image(oases_image,Vector2((geo.x-b.west)/(b.east-b.west),(b.north-geo.y)/(b.north-b.south))).r
		var g=c.g*(1.-smoothstep(rules.dryFertilityRules[0],rules.dryFertilityRules[1],c.b));var result=Color(c.r,lerpf(g,.78,oasis),lerpf(c.b,.30,oasis),maxf(c.a,oasis*.35));result=preload("res://hispania_regions.gd").climate(result,geo)
		return c.lerp(result,w)
var surfaces=[preload("res://native_africa_habitat.gd").new("africa_maghreb_east"),preload("res://native_africa_habitat.gd").new("africa_maghreb_west"),IberianHabitat.new()]
var ecology=Image.load_from_file("res://data/global/ecology.png")
func wet(geo):
	var point=Vector2(geo.lon,geo.lat);var c=preload("res://environment_rules.gd").sample_image(ecology,Vector2((point.x+12.)/87.,(62.-point.y)/50.))
	for surface in surfaces:c=surface.climate_override(c,point)
	return clampf((c.g-.08)/.70,0.,1.)
