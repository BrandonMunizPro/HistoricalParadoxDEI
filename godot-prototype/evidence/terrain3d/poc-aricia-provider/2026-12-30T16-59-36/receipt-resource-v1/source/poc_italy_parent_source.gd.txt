extends RefCounted
## Prepared original parent field; no donor or optional local mesh substitution.
var manifest={}
var frame
var rect:Rect2
var parent
func _init(path,shared_frame,source_land=null,source_texture=null):
	manifest=JSON.parse_string(FileAccess.get_file_as_string(path));assert(manifest.status=="cold_verified_original_poc_parent_source" and manifest.coldBytesEqual and manifest.sourceTile.id=="N41E12")
	frame=shared_frame;var r=manifest.ownershipRectMetres;rect=Rect2(r[0],r[1],r[2],r[3]);parent=preload("res://poc_italy_frontier.gd").new(frame,rect,source_land,source_texture)
func height_geo(lon,lat):return parent.source_height(lon,lat)
func height_at(p):
	var geo=frame.local_to_geo(p);return height_geo(geo.lon,geo.lat)
func land_geo(lon,lat):return parent.source_land(lon,lat)
