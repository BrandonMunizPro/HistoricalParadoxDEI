extends RefCounted
## Frozen original beach triangles in frame-local metres; no shader-only ground.
const CELL=64.
var arrays=[]
var points=PackedVector3Array()
var cells={}
var field:Image
var bounds:Vector4
func configure(mesh,frame,image,field_bounds):
	arrays=mesh.surface_get_arrays(0);field=image;bounds=field_bounds
	for p in arrays[Mesh.ARRAY_VERTEX]:points.append(frame.legacy_to_local(p))
	var indices=arrays[Mesh.ARRAY_INDEX]
	for i in range(0,indices.size(),3):
		var a=points[indices[i]];var b=points[indices[i+1]];var c=points[indices[i+2]]
		var low=Vector2i(floori(minf(a.x,minf(b.x,c.x))/CELL),floori(minf(a.z,minf(b.z,c.z))/CELL))
		var high=Vector2i(floori(maxf(a.x,maxf(b.x,c.x))/CELL),floori(maxf(a.z,maxf(b.z,c.z))/CELL))
		for x in range(low.x,high.x+1):
			for z in range(low.y,high.y+1):
				var key=Vector2i(x,z)
				if not cells.has(key):cells[key]=[]
				cells[key].append(i)
func field_at(legacy):
	var q=(Vector2(legacy.x,legacy.z)-Vector2(bounds.x,bounds.y))/Vector2(bounds.z,bounds.w)
	if q.x<0. or q.y<0. or q.x>1. or q.y>1.:return Color(1,0,0,0)
	return preload("res://environment_rules.gd").sample_image(field,q)
func sample(point,legacy):
	if absf(field_at(legacy).r)>=.54:return {"ready":false}
	var result={"ready":false};var ids=arrays[Mesh.ARRAY_INDEX];var uv=arrays[Mesh.ARRAY_TEX_UV]
	for i in cells.get(Vector2i(floori(point.x/CELL),floori(point.z/CELL)),[]):
		var ia=ids[i];var ib=ids[i+1];var ic=ids[i+2];var a=points[ia];var b=points[ib];var c=points[ic]
		var denominator=(float(b.z)-c.z)*(float(a.x)-c.x)+(float(c.x)-b.x)*(float(a.z)-c.z)
		if absf(denominator)<.0000001:continue
		var wa=((float(b.z)-c.z)*(float(point.x)-c.x)+(float(c.x)-b.x)*(float(point.z)-c.z))/denominator
		var wb=((float(c.z)-a.z)*(float(point.x)-c.x)+(float(a.x)-c.x)*(float(point.z)-c.z))/denominator;var wc=1.-wa-wb
		if minf(wa,minf(wb,wc))<-.000001:continue
		var shore=uv[ia].y*wa+uv[ib].y*wb+uv[ic].y*wc
		var height=wa*a.y+wb*b.y+wc*c.y
		# Offshore surface is the existing native sea response at sea level. Surf
		# displacement is cosmetic; the source beach beneath it is not dry land.
		if shore<0.:
			if field_at(legacy).r>=0.:continue
			height=0.
		if result.ready and result.height>=height:continue
		var normal=(b-a).cross(c-a).normalized();if normal.y<0.:normal=-normal
		result={"ready":true,"height":height,"land":shore>=0.,"shoreKm":shore,"normal":normal if shore>=0. else Vector3.UP,"triangle":i/3}
	return result
