extends RefCounted
const PATH="res://data/terrain3d/continuous-base/detail-catalog-v1.json"
static func areas(include_south=false):
	if not FileAccess.file_exists(PATH):return []
	var data=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	for path in data.sources:
		if FileAccess.get_sha256(path)!=data.sources[path]:push_warning("Prepared detail catalog input changed: "+path);return []
	var result=[]
	for record in data.records:
		# Existing three routing policies stay stable during the broader rollout.
		if record.id=="south" and not include_south:continue
		var entry=record.duplicate(true);var b=record.bounds;entry.bounds=Rect2(b[0],b[1],b[2],b[3]);result.append(entry)
	var additions="res://data/terrain3d/continuous-base/detail-additions-v1.json"
	if FileAccess.file_exists("res://data/terrain3d/continuous-base/detail-additions-v2.json"):additions="res://data/terrain3d/continuous-base/detail-additions-v2.json"
	for catalog in [additions,"res://data/terrain3d/continuous-base/detail-corsica-v1.json","res://data/terrain3d/continuous-base/detail-malta-v1.json","res://data/terrain3d/continuous-base/detail-crete-v1.json","res://data/terrain3d/continuous-base/detail-macedonia-v1.json","res://data/terrain3d/continuous-base/detail-thrace-v1.json","res://data/terrain3d/continuous-base/detail-illyria-v1.json","res://data/terrain3d/continuous-base/detail-istria-v1.json","res://data/terrain3d/continuous-base/detail-pontus-v1.json","res://data/terrain3d/continuous-base/detail-blacksea_west-v1.json","res://data/terrain3d/continuous-base/detail-blacksea_northwest-v1.json","res://data/terrain3d/continuous-base/detail-crimea-v1.json","res://data/terrain3d/continuous-base/detail-caucasus_coast-v1.json","res://data/terrain3d/continuous-base/detail-kerch_pityus-v1.json"]:
		if not FileAccess.file_exists(catalog):continue
		var extra=JSON.parse_string(FileAccess.get_file_as_string(catalog));var valid=true
		for path in extra.sources:
			if FileAccess.get_sha256(path)!=extra.sources[path]:push_warning("Additional detail input changed: "+path);valid=false
		if valid:
			for record in extra.records:
				var entry=record.duplicate(true);var b=record.bounds;entry.bounds=Rect2(b[0],b[1],b[2],b[3]);result.append(entry)
	return result
static func southern_supplement():
	for area in areas(true):
		if area.id!="south":continue
		var m=JSON.parse_string(FileAccess.get_file_as_string(area.parentManifest))
		# Use interior native sample bounds, not the larger geographic envelope.
		area.localRect=Rect2(m.startMetres[0]+m.spacingMetres*2.,m.startMetres[1]+m.spacingMetres*2.,(m.imageSize[0]-5.)*m.spacingMetres,(m.imageSize[1]-5.)*m.spacingMetres)
		area.frame=preload("res://terrain_coordinate_frame.gd").new(m.frameOriginLonLat[0],m.frameOriginLonLat[1])
		return area
	return {}
