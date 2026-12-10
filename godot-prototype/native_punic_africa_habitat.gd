extends RefCounted
var africa=preload("res://native_africa_habitat.gd").new("africa_maghreb_east")
var frontier=preload("res://native_punic_africa_frontier_habitat.gd").new()
var ecology=Image.load_from_file("res://data/global/ecology.png")
func wet(geo):
	var point=Vector2(geo.lon,geo.lat);var c=preload("res://environment_rules.gd").sample_image(ecology,Vector2((point.x+12.)/87.,(62.-point.y)/50.))
	c=africa.climate_override(c,point);c=frontier.climate_override(c,point);return clampf((c.g-.08)/.70,0.,1.)
