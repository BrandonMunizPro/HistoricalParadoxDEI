extends RefCounted
## Original physical scope/oasis climate without a terrain renderer or campaign.
var region=""
var manifest={}
var oases_image:Image
func _init(name):
	region=name;manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/"+region+"/manifest.json"));oases_image=Image.load_from_file("res://data/"+region+"/oases.png")
func weight(geo):
	var rules=preload("res://africa_regions.gd");var w=rules.raw_weight(region,geo)
	if w<=.001:return 0.
	w*=1.-smoothstep(.001,.01,rules.egypt_weight(geo))
	for earlier in rules.settings().order:
		if earlier==region:break
		w*=1.-smoothstep(.001,.01,rules.raw_weight(earlier,geo))
	return w
func climate_override(c,geo):
	var w=weight(geo)
	if w<=.001:return c
	var rules=preload("res://africa_regions.gd").settings();var b=manifest.bounds
	var oasis=preload("res://environment_rules.gd").sample_image(oases_image,Vector2((geo.x-b.west)/(b.east-b.west),(b.north-geo.y)/(b.north-b.south))).r
	var g=c.g*(1.-smoothstep(rules.dryFertilityRules[0],rules.dryFertilityRules[1],c.b));var result=Color(c.r,lerp(g,.78,oasis),lerp(c.b,.30,oasis),maxf(c.a,oasis*.35))
	return c.lerp(result,w)
