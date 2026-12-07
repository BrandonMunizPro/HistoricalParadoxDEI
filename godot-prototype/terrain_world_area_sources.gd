extends RefCounted
## Read-only source census and strategic regridding. Never replaces campaign authority.
const Frame=preload("res://terrain_coordinate_frame.gd")
const ROOT="res://data/terrain3d/world-areas/v1/"
const REGIONAL_ROOT="res://data/terrain3d/world-areas/v2/"
const METRES_PER_UNIT=100.
var layers=[]
var sources=[]
var land:Image
var ecology:Image
var world_bounds={"west":-12.,"east":75.,"south":12.,"north":62.}
static func read(path):return JSON.parse_string(FileAccess.get_file_as_string(path))
static func contains(b,lon,lat):return lon>=b.west and lon<=b.east and lat>=b.south and lat<=b.north
static func regional_catalog():
	var result=catalog()
	result.insert(2,{"id":"sicily","name":"Sicily","group":"Italy","sourceSection":"mediterranean_islands","bounds":{"west":11.8,"east":15.8,"south":35.4,"north":38.6}})
	for group in ["Africa","Eastern map"]:
		var sections=[];var first=-1
		var bounds={"west":INF,"east":-INF,"south":INF,"north":-INF}
		for i in result.size():
			if result[i].group==group:
				sections.append(result[i].id)
				var b=result[i].bounds
				bounds.west=minf(bounds.west,b.west);bounds.east=maxf(bounds.east,b.east)
				bounds.south=minf(bounds.south,b.south);bounds.north=maxf(bounds.north,b.north)
				if first<0:first=i
		var africa=group=="Africa"
		result.insert(first,{"id":"africa" if africa else "east","name":"All African work areas" if africa else "Whole eastern map","group":group,"sourceSections":sections,"bounds":bounds})
	return result
static func active_index_path():
	return REGIONAL_ROOT+"index.json" if FileAccess.file_exists(REGIONAL_ROOT+"index.json") else ROOT+"index.json"
static func catalog():
	var result=[{"id":"world","name":"Whole existing map","group":"Overview","bounds":{"west":-12.,"east":75.,"south":12.,"north":62.}}, {"id":"italy","name":"Italy and Sicily","group":"Italy","bounds":{"west":6.,"east":20.,"south":35.,"north":49.}}]
	var names={"hispania":"Spain and Portugal","gaul":"Gaul and France","britannia":"Britain and Ireland","alpine":"Alpine arc","balkans":"Balkans and Greece","europe_central":"Central Europe","europe_northwest":"Northwest Europe","europe_northeast":"Northeast Europe","mediterranean_islands":"Mediterranean islands","egypt":"Egypt and Nile delta","africa_maghreb_west":"Western Maghreb","africa_maghreb_east":"Eastern Maghreb and Carthage","africa_tripolitania":"Tripolitania","africa_cyrenaica":"Cyrenaica","africa_sahara_west":"Western Sahara","africa_sahara_central":"Central Sahara","africa_nubia":"Nubia and northeast Africa"}
	var inventory=read("res://../docs/terrain3d/migration-inventory.json")
	for source in inventory.physicalSections:
		var id=source.section
		var group="Africa" if id.begins_with("africa_") or id=="egypt" else ("Europe" if id in ["hispania","gaul","britannia","alpine","balkans","europe_central","europe_northwest","europe_northeast","mediterranean_islands"] else "Eastern map")
		result.append({"id":id,"name":names.get(id,id.replace("_"," ").capitalize()),"group":group,"bounds":source.bounds})
	result.sort_custom(func(a,b):
		var order=["Overview","Italy","Europe","Africa","Eastern map"]
		return order.find(a.group)<order.find(b.group) if a.group!=b.group else a.name<b.name)
	return result
func fingerprint(path):
	sources.append({"path":path,"sha256":FileAccess.get_sha256(path)})
func load_layer(descriptor,path,multiplier):
	var values=FileAccess.get_file_as_bytes(path).to_float32_array()
	assert(values.size()==int(descriptor.width)*int(descriptor.height),"Height source dimensions mismatch: "+path)
	layers.append({"bounds":descriptor.bounds,"width":int(descriptor.width),"height":int(descriptor.height),"values":values,"multiplier":multiplier})
	fingerprint(path)
func configure(area):
	layers.clear();sources.clear()
	var world=read("res://data/world.json")
	load_layer(world.tiles[0],"res://"+world.tiles[0].heights,1.5)
	# Regional backdrop is already presented in kilometres; other files are raw metres.
	var italy=read("res://data/regional/manifest.json")
	load_layer(italy,"res://"+italy.heights,1000.)
	if area.id=="world":
		for entry in catalog():
			if entry.id in ["world","italy"]:continue
			load_section(entry.id)
	elif area.has("sourceSections"):
		for id in area.sourceSections:load_section(id)
	elif area.id!="italy":load_section(area.get("sourceSection",area.id))
	land=Image.load_from_file("res://data/global/land.png")
	ecology=Image.load_from_file("res://data/global/ecology.png")
	fingerprint("res://data/global/land.png");fingerprint("res://data/global/ecology.png")
func load_section(id):
	var path="res://data/"+id+"/manifest.json"
	var descriptor=read(path);fingerprint(path)
	load_layer(descriptor,"res://data/"+id+"/source-metres.bin",1.5)
static func grid(layer,lon,lat):
	var b=layer.bounds
	var px=clampf((lon-b.west)/(b.east-b.west)*(layer.width-1),0.,layer.width-1.000001)
	var py=clampf((b.north-lat)/(b.north-b.south)*(layer.height-1),0.,layer.height-1.000001)
	var x=int(px);var y=int(py);var u=px-x;var v=py-y;var w=layer.width;var h=layer.values
	return lerpf(lerpf(h[y*w+x],h[y*w+x+1],u),lerpf(h[(y+1)*w+x],h[(y+1)*w+x+1],u),v)*layer.multiplier
func height_metres(lon,lat):
	var height=grid(layers[0],lon,lat)
	for i in range(1,layers.size()):
		var layer=layers[i];var b=layer.bounds
		if not contains(b,lon,lat):continue
		var edge=minf(minf(lon-b.west,b.east-lon),minf(lat-b.south,b.north-lat))
		height=lerpf(height,grid(layer,lon,lat),smoothstep(0.,.25,edge))
	return maxf(1.,height)
func global_pixel(image,lon,lat):
	return image.get_pixel(clampi(roundi((lon+12.)/87.*(image.get_width()-1)),0,image.get_width()-1),clampi(roundi((62.-lat)/50.*(image.get_height()-1)),0,image.get_height()-1))
func is_land(lon,lat):return contains(world_bounds,lon,lat) and global_pixel(land,lon,lat).r>.5
func color_at(lon,lat,height):
	var eco=global_pixel(ecology,lon,lat)
	var color=Color("7e8961").lerp(Color("c2a478"),clampf(eco.b,0.,1.))
	color=color.lerp(Color("456449"),clampf(eco.r*.65+eco.g*.15,0.,.7))
	color=color.lerp(Color("918779"),smoothstep(1200.,3500.,height)*.8)
	color=color.lerp(Color("e4e7dc"),smoothstep(3200.,5200.,height))
	color.a=1.;return color
