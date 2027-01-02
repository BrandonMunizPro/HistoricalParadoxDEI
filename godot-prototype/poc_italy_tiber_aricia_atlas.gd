extends RefCounted
## Prepared three-cell atlas; active V49 keeps the qualified two-cell loader.
const PATH="res://data/terrain3d/poc-italy/tiber-shared-v2/manifest.json"
static func dataset():
	var manifest=JSON.parse_string(FileAccess.get_file_as_string(PATH));assert(manifest.status=="cold_verified_shared_source_composition" and manifest.nativeRegionCount==3 and int(manifest.windowShape[0])==3 and int(manifest.windowShape[1])==1)
	var maps={};var rects=[]
	for name in manifest.nativeHashes:
		var region=load(manifest.nativeDirectory+"/"+name);var color=region.get_color_map()
		if color!=null and color.is_compressed():color=color.duplicate();color.decompress()
		maps[region.location]={"height":region.get_height_map(),"control":region.get_control_map(),"color":color}
	for member in manifest.members:
		var r=member.ownershipRectMetres;rects.append(Rect2(r[0],r[1],r[2],r[3]))
	var bounds=manifest.selectionRectMetres;var origin=manifest.windowOrigin
	return {"id":"italy-ostia","maps":maps,"size":int(manifest.nativeRegionSize),"spacing":float(manifest.spacingMetres),"rect":Rect2(bounds[0],bounds[1],bounds[2],bounds[3]),"selectionRects":rects,"windowShape":Vector2i(3,1),"fixedWindowOrigin":Vector2i(origin[0],origin[1]),"retainInView":true,"viewHeightRange":Vector2(-256.,1024.),"romaSharedAtlas":true,"ariciaSharedAtlas":true}
