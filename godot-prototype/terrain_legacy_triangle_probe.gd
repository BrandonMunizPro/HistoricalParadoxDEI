extends RefCounted
## Read-only reconstruction of the reviewed legacy ground vertex shader/triangles.
var cells={}
var triangles=[]
var last_error=""
const CELL=32.
func reject(message):last_error=message;return false
func configure(source:MeshInstance3D,frame,rect:Rect2):
	if not triangles.is_empty() or source==null or source.global_transform!=Transform3D.IDENTITY or not source.mesh is ArrayMesh or not source.material_override is ShaderMaterial:return reject("Fresh probe and identity ArrayMesh ground required")
	if source.material_overlay!=null or source.material_override.next_pass!=null:return reject("Additional source material passes require separate review")
	var material=source.material_override;var policy=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/actor-material-review.json")).derivedGround
	if preload("res://terrain_campaign_ground_shader.gd").resolve(material.shader.code,policy).is_empty():return reject("Source vertex shader fingerprint unavailable")
	var bounds=material.get_shader_parameter("tile_bounds");var neighbors=material.get_shader_parameter("neighbors");var reveal=material.get_shader_parameter("reveal")
	if not bounds is Vector4:bounds=Vector4(-12,12,75,62)
	if not neighbors is Vector4:neighbors=Vector4.ONE
	if not reveal is float and not reveal is int:reveal=1.
	var bed_texture=material.get_shader_parameter("reference_lake_bed");var bed=bed_texture.get_image() if bed_texture is Texture2D else null
	for surface in source.mesh.get_surface_count():
		if source.mesh.surface_get_primitive_type(surface)!=Mesh.PRIMITIVE_TRIANGLES:return reject("Only source triangle lists are supported")
		var packed=RenderingServer.mesh_get_surface(source.mesh.get_rid(),surface)
		if not packed.get("lods",[]).is_empty():return reject("Source mesh LOD selection must be measured explicitly")
		var arrays=source.mesh.surface_get_arrays(surface);var positions=arrays[Mesh.ARRAY_VERTEX];var normals=arrays[Mesh.ARRAY_NORMAL];var uv=arrays[Mesh.ARRAY_TEX_UV];var parents=arrays[Mesh.ARRAY_TEX_UV2];var colors=arrays[Mesh.ARRAY_COLOR];var indices=arrays[Mesh.ARRAY_INDEX]
		if not positions is PackedVector3Array or not normals is PackedVector3Array or not uv is PackedVector2Array or not parents is PackedVector2Array or not colors is PackedColorArray or not indices is PackedInt32Array:return reject("Complete reviewed source vertex attributes are required")
		if normals.size()!=positions.size() or uv.size()!=positions.size() or parents.size()!=positions.size() or colors.size()!=positions.size() or indices.size()%3!=0:return reject("Source vertex layout differs")
		var transformed=[];var transformed_normals=[]
		for i in positions.size():
			var geo=Vector2(uv[i].x*87.-12.,62.-uv[i].y*50.);var q=Vector2((geo.x-bounds.x)/(bounds.z-bounds.x),(bounds.w-geo.y)/(bounds.w-bounds.y));var edge=1.
			if neighbors.x<.5:edge=min(edge,q.x/.055)
			if neighbors.y<.5:edge=min(edge,(1.-q.x)/.055)
			if neighbors.z<.5:edge=min(edge,q.y/.055)
			if neighbors.w<.5:edge=min(edge,(1.-q.y)/.055)
			var blend=clamp(edge,0.,1.)*reveal;var point=positions[i];point.y=lerp(parents[i].x,point.y,blend)
			var parent_normal=Vector3(colors[i].r,colors[i].g,colors[i].b)*2.-Vector3.ONE
			transformed_normals.append(parent_normal.lerp(normals[i],blend).normalized())
			var lakeq=Vector2((geo.x-6.)/8.,(47.-geo.y)/4.)
			if lakeq.x>=0. and lakeq.x<=1. and lakeq.y>=0. and lakeq.y<=1.:
				if bed==null:return reject("Source lake deformation requires initialized bed texture")
				var sample=bed.get_pixel(clampi(floori(lakeq.x*bed.get_width()),0,bed.get_width()-1),clampi(floori(lakeq.y*bed.get_height()),0,bed.get_height()-1))
				if sample.r>.5:point.y=min(point.y,sample.g*4.-.025)
			transformed.append(frame.legacy_to_local(point))
		for i in range(0,indices.size(),3):
			var ia=indices[i];var ib=indices[i+1];var ic=indices[i+2]
			if mini(ia,mini(ib,ic))<0 or maxi(ia,maxi(ib,ic))>=transformed.size():return reject("Source index outside vertex layout")
			var a=transformed[ia];var b=transformed[ib];var c=transformed[ic]
			var low=Vector2(minf(a.x,minf(b.x,c.x)),minf(a.z,minf(b.z,c.z)));var high=Vector2(maxf(a.x,maxf(b.x,c.x)),maxf(a.z,maxf(b.z,c.z)))
			if high.x<rect.position.x or high.y<rect.position.y or low.x>rect.end.x or low.y>rect.end.y:continue
			var normal=(b-a).cross(c-a).normalized()
			if normal.y<0.:normal=-normal
			var id=triangles.size();triangles.append({"a":a,"b":b,"c":c,"na":transformed_normals[ia],"nb":transformed_normals[ib],"nc":transformed_normals[ic],"normal":normal})
			var first=Vector2i(floori(maxf(low.x,rect.position.x)/CELL),floori(maxf(low.y,rect.position.y)/CELL));var last=Vector2i(floori(minf(high.x,rect.end.x)/CELL),floori(minf(high.y,rect.end.y)/CELL))
			for x in range(first.x,last.x+1):
				for z in range(first.y,last.y+1):
					var key=Vector2i(x,z)
					if not cells.has(key):cells[key]=[]
					cells[key].append(id)
	return not triangles.is_empty()
func sample(point:Vector3):
	for id in cells.get(Vector2i(floori(point.x/CELL),floori(point.z/CELL)),[]):
		var triangle=triangles[id];var a=triangle.a;var b=triangle.b;var c=triangle.c
		var denominator=(float(b.z)-c.z)*(float(a.x)-c.x)+(float(c.x)-b.x)*(float(a.z)-c.z)
		if abs(denominator)<.000001:continue
		var wa=((float(b.z)-c.z)*(float(point.x)-c.x)+(float(c.x)-b.x)*(float(point.z)-c.z))/denominator
		var wb=((float(c.z)-a.z)*(float(point.x)-c.x)+(float(a.x)-c.x)*(float(point.z)-c.z))/denominator;var wc=1.-wa-wb
		if minf(wa,minf(wb,wc))<-.0000001:continue
		return {"ready":true,"height":wa*a.y+wb*b.y+wc*c.y,"geometricNormal":triangle.normal,"baseNormal":(triangle.na*wa+triangle.nb*wb+triangle.nc*wc).normalized()}
	return {"ready":false}
