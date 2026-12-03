extends RefCounted
## Immutable local-metre triangle lookup, shared by a boundary mesh and its queries.
const CELL=32.
var vertices=PackedVector3Array()
var normals=PackedVector3Array()
var indices=PackedInt32Array()
var cells={}
var last_error=""
func configure(points:PackedVector3Array,base_normals:PackedVector3Array,topology:PackedInt32Array):
	if not vertices.is_empty() or points.is_empty() or points.size()!=base_normals.size() or topology.is_empty() or topology.size()%3!=0:return false
	vertices=points.duplicate();normals=base_normals.duplicate();indices=topology.duplicate()
	for i in vertices.size():
		if not vertices[i].is_finite() or not normals[i].is_finite() or normals[i].length_squared()<.5:last_error="Nonfinite or invalid triangle attributes";return false
	for i in range(0,indices.size(),3):
		var ia=indices[i];var ib=indices[i+1];var ic=indices[i+2]
		if mini(ia,mini(ib,ic))<0 or maxi(ia,maxi(ib,ic))>=vertices.size():last_error="Triangle index outside vertex array";return false
		var a=vertices[ia];var b=vertices[ib];var c=vertices[ic]
		if (b-a).cross(c-a).y<=.000001:last_error="Degenerate or downward boundary triangle";return false
		var low=Vector2i(floori(minf(a.x,minf(b.x,c.x))/CELL),floori(minf(a.z,minf(b.z,c.z))/CELL));var high=Vector2i(floori(maxf(a.x,maxf(b.x,c.x))/CELL),floori(maxf(a.z,maxf(b.z,c.z))/CELL))
		for x in range(low.x,high.x+1):
			for z in range(low.y,high.y+1):
				var key=Vector2i(x,z)
				if not cells.has(key):cells[key]=[]
				cells[key].append(i)
	return true
func sample(point:Vector3):
	if not point.is_finite():return {"ready":false}
	for i in cells.get(Vector2i(floori(point.x/CELL),floori(point.z/CELL)),[]):
		var ia=indices[i];var ib=indices[i+1];var ic=indices[i+2];var a=vertices[ia];var b=vertices[ib];var c=vertices[ic]
		var denominator=(float(b.z)-c.z)*(float(a.x)-c.x)+(float(c.x)-b.x)*(float(a.z)-c.z)
		var wa=((float(b.z)-c.z)*(float(point.x)-c.x)+(float(c.x)-b.x)*(float(point.z)-c.z))/denominator
		var wb=((float(c.z)-a.z)*(float(point.x)-c.x)+(float(a.x)-c.x)*(float(point.z)-c.z))/denominator;var wc=1.-wa-wb
		if minf(wa,minf(wb,wc))<-.000001:continue
		return {"ready":true,"height":wa*a.y+wb*b.y+wc*c.y,"geometricNormal":(b-a).cross(c-a).normalized(),"baseNormal":(normals[ia]*wa+normals[ib]*wb+normals[ic]*wc).normalized(),"triangle":i/3,"minimumBarycentric":minf(wa,minf(wb,wc))}
	return {"ready":false}
