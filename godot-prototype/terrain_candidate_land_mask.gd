extends RefCounted
const MAX_PIXELS_PER_DEGREE=65536.
## Immutable cropped nearest-neighbour campaign classification, with provenance.
## Preserves source resolution; never infers land from candidate elevation.
var _image:Image
var _source_bounds={}
var _work_bounds={}
var _offset=Vector2i.ZERO
var _density=0.
var _binding={}
var last_error=""
func reject(reason):last_error=reason;return false
static func digest(bytes):
	var hash=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(bytes)
	return hash.finish().hex_encode()
static func contains(bounds,lon,lat):return lon>=bounds.west and lon<=bounds.east and lat>=bounds.south and lat<=bounds.north
func capture(image:Image,source_bounds:Dictionary,work_bounds:Dictionary,pixels_per_degree:float,source_binding:Dictionary):
	if _image!=null:return reject("Classification snapshot is single use")
	var Authority=preload("res://terrain_surface_authority.gd")
	if image==null or image.is_empty() or not Authority.valid_bounds(source_bounds) or not Authority.valid_bounds(work_bounds) or not is_finite(pixels_per_degree) or pixels_per_degree<=0. or pixels_per_degree>MAX_PIXELS_PER_DEGREE:return reject("Valid source image, bounds and bounded density required")
	if not source_binding.has_all(["path","sha256","policySha256"]) or str(source_binding.sha256).length()!=64 or str(source_binding.policySha256).length()!=64:return reject("Source file and classification policy fingerprints required")
	if not contains(source_bounds,work_bounds.west,work_bounds.south) or not contains(source_bounds,work_bounds.east,work_bounds.north):return reject("Candidate classification work area leaves known source coverage")
	var expected=Vector2i(roundi((source_bounds.east-source_bounds.west)*pixels_per_degree)+1,roundi((source_bounds.north-source_bounds.south)*pixels_per_degree)+1)
	if image.get_size()!=expected:return reject("Source dimensions do not match declared nearest-neighbour grid")
	var low=Vector2i(roundi((work_bounds.west-source_bounds.west)*pixels_per_degree),roundi((source_bounds.north-work_bounds.north)*pixels_per_degree))
	var high=Vector2i(roundi((work_bounds.east-source_bounds.west)*pixels_per_degree),roundi((source_bounds.north-work_bounds.south)*pixels_per_degree))
	if (high.x-low.x+1)*(high.y-low.y+1)>1048576:return reject("Classification crop exceeds bounded sample budget")
	_image=image.get_region(Rect2i(low,high-low+Vector2i.ONE));_image.convert(Image.FORMAT_R8)
	_source_bounds=source_bounds.duplicate(true);_work_bounds=work_bounds.duplicate(true);_offset=low;_density=pixels_per_degree
	_binding=source_binding.duplicate(true)
	_binding.merge({"sourceBounds":_source_bounds.duplicate(true),"workBounds":_work_bounds.duplicate(true),"pixelsPerDegree":_density,"sourcePixelOffset":[low.x,low.y],"cropSize":[_image.get_width(),_image.get_height()],"cropSha256":digest(_image.get_data()),"threshold":.5,"sampling":"nearest-roundi","revision":1,"policyScope":"source-raster-only"},true)
	return true
func classify(lon,lat):
	if _image==null or not is_finite(lon) or not is_finite(lat) or not contains(_work_bounds,lon,lat):return "unknown"
	var pixel=Vector2i(roundi((lon-_source_bounds.west)*_density),roundi((_source_bounds.north-lat)*_density))-_offset
	if pixel.x<0 or pixel.y<0 or pixel.x>=_image.get_width() or pixel.y>=_image.get_height():return "unknown"
	return "land" if _image.get_pixelv(pixel).r>.5 else "water"
func binding():return _binding.duplicate(true)
func image_copy():return _image.duplicate() if _image!=null else null
func restore(crop:Image,metadata:Dictionary):
	if _image!=null:return reject("Classification snapshot is single use")
	var Authority=preload("res://terrain_surface_authority.gd")
	if crop==null or crop.is_empty() or not metadata.has_all(["sourceBounds","workBounds","pixelsPerDegree","sourcePixelOffset","cropSize","cropSha256","path","sha256","policySha256","sampling","threshold","revision"]):return reject("Complete classification snapshot required")
	if metadata.sampling!="nearest-roundi" or metadata.threshold!=.5 or metadata.revision!=1 or metadata.get("policyScope")!="source-raster-only":return reject("Classification policy differs from supported snapshot")
	if not Authority.valid_bounds(metadata.sourceBounds) or not Authority.valid_bounds(metadata.workBounds):return reject("Invalid snapshot geographic bounds")
	var density=metadata.pixelsPerDegree
	if not (density is int or density is float) or not is_finite(density) or density<=0. or density>MAX_PIXELS_PER_DEGREE:return reject("Invalid snapshot grid density")
	var source=metadata.sourceBounds;var work=metadata.workBounds
	if not contains(source,work.west,work.south) or not contains(source,work.east,work.north):return reject("Snapshot leaves source coverage")
	if not metadata.sourcePixelOffset is Array or metadata.sourcePixelOffset.size()!=2 or not metadata.cropSize is Array or metadata.cropSize.size()!=2:return reject("Invalid snapshot grid metadata")
	var low=Vector2i(roundi((work.west-source.west)*density),roundi((source.north-work.north)*density))
	var high=Vector2i(roundi((work.east-source.west)*density),roundi((source.north-work.south)*density))
	if metadata.sourcePixelOffset[0]!=low.x or metadata.sourcePixelOffset[1]!=low.y or metadata.cropSize[0]!=high.x-low.x+1 or metadata.cropSize[1]!=high.y-low.y+1 or crop.get_size()!=high-low+Vector2i.ONE:return reject("Snapshot crop does not match geographic grid")
	if crop.get_width()*crop.get_height()>1048576:return reject("Classification crop exceeds bounded sample budget")
	if str(metadata.sha256).length()!=64 or str(metadata.policySha256).length()!=64:return reject("Snapshot source fingerprints missing")
	var copied=crop.duplicate();copied.convert(Image.FORMAT_R8)
	if digest(copied.get_data())!=metadata.cropSha256:return reject("Classification pixels differ from bound snapshot")
	_image=copied;_source_bounds=source.duplicate(true);_work_bounds=work.duplicate(true)
	_offset=low;_density=density;_binding=metadata.duplicate(true)
	# JSON parses numbers as floats; normalize integer fields after exact checks.
	_binding.sourcePixelOffset=[low.x,low.y];_binding.cropSize=[crop.get_width(),crop.get_height()];_binding.revision=1
	return true
func matches_source(image:Image):
	if _image==null or image==null or image.is_empty():return false
	if _offset.x+_image.get_width()>image.get_width() or _offset.y+_image.get_height()>image.get_height():return false
	var current_crop=image.get_region(Rect2i(_offset,_image.get_size()));current_crop.convert(Image.FORMAT_R8)
	return digest(current_crop.get_data())==_binding.cropSha256
