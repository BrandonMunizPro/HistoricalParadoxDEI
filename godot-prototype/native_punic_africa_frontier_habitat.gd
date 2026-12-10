extends RefCounted
## Preserve the original frontier scope and climate without another renderer.
var region="mediterranean_islands"
var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/mediterranean_islands/manifest.json"))
var oases_image=Image.load_from_file("res://data/mediterranean_islands/oases.png")
func weight(geo):return preload("res://frontier_regions.gd").weight(region,geo,null)
func climate_override(c,geo):
	var w=weight(geo)
	if w<=.001:return c
	var b=manifest.bounds;var oasis=preload("res://environment_rules.gd").sample_image(oases_image,Vector2((geo.x-b.west)/(b.east-b.west),(b.north-geo.y)/(b.north-b.south))).r
	var g=c.g*(1.-smoothstep(.55,.85,c.b));return c.lerp(Color(c.r,lerpf(g,.78,oasis),lerpf(c.b,.30,oasis),maxf(c.a,oasis*.35)),w)
