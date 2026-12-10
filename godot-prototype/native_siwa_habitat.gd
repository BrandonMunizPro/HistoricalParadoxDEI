extends RefCounted
var egypt=preload("res://native_egypt_habitat_v2.gd").new()
var africa=preload("res://native_africa_habitat.gd").new("africa_cyrenaica")
var alluvium=Image.load_from_file("res://data/egypt/alluvium.png")
var ecology=Image.load_from_file("res://data/global/ecology.png")
func wet(geo):
	var point=Vector2(geo.lon,geo.lat);var w=egypt.weight(point);var sample=preload("res://environment_rules.gd");var flood=sample.sample_image(alluvium,Vector2((point.x-27.)/8.,(33.-point.y)/9.)).r
	if w>=.999999:return flood
	var c=sample.sample_image(ecology,Vector2((point.x+12.)/87.,(62.-point.y)/50.));c.g=lerp(c.g,lerp(.08,.78,flood),w);c.b=lerp(c.b,lerp(.92,.28,flood),w);c=africa.climate_override(c,point)
	return clampf((c.g-.08)/.70,0.,1.)
