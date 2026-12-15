extends "res://terrain_world_area_sources.gd"
## One read-only source policy for the overview and every native close window.
var italy_land:Image
func configure_continuous(sections):
	configure({"id":"campaign-continuous","sourceSections":sections})
	italy_land=Image.load_from_file("res://data/regional/land.png")
	fingerprint("res://data/regional/land.png")
func is_land(lon,lat):
	if not contains(world_bounds,lon,lat):return false
	if lon>=6. and lon<=20. and lat>=35. and lat<=49.:
		return italy_land.get_pixel(clampi(roundi((lon-6.)*512.),0,italy_land.get_width()-1),clampi(roundi((49.-lat)*512.),0,italy_land.get_height()-1)).r>.5
	return super.is_land(lon,lat)
func ground_height(lon,lat):return height_metres(lon,lat) if is_land(lon,lat) else -80.
