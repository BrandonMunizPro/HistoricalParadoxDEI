extends SceneTree
var failures=[]
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/native-adriatic/source-validation.json"
	assert(not FileAccess.file_exists(out))
	var current=Terrain3D.new();current.vertex_spacing=100.;current.collision_mode=0;current.free_editor_textures=false;current.data_directory="res://data/terrain3d/native-regions/italy-adriatic-parent-v2/regions";root.add_child(current)
	var old=Terrain3D.new();old.vertex_spacing=100.;old.collision_mode=0;old.free_editor_textures=false;old.data_directory="res://data/terrain3d/native-regions/italy_adriatic-v1/regions";root.add_child(old)
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.7,42.7)
	var lakes=preload("res://native_region_lakes.gd").new("res://data/terrain3d/native-regions/italy-adriatic-parent-v2/lakes.json")
	var source=JSON.parse_string(FileAccess.get_file_as_string("res://data/balkans/manifest.json"));var heights=FileAccess.get_file_as_bytes("res://data/balkans/source-metres.bin").to_float32_array()
	var settings=JSON.parse_string(FileAccess.get_file_as_string("res://data/cartographic-rollout.json"));var samples=0;var maximum=0.
	for z in range(-204800,204800,3700):
		for x in range(-204800,204800,3100):
			var p=Vector3(x,0,z);var geo=frame.local_to_geo(p);var blend=0.
			for r in settings.extensionRects:blend=maxf(blend,smoothstep(r[0]-.2,r[0]+.2,geo.lon)*(1.-smoothstep(r[2]-.2,r[2]+.2,geo.lon))*smoothstep(r[1]-.2,r[1]+.2,geo.lat)*(1.-smoothstep(r[3]-.2,r[3]+.2,geo.lat)))
			for c in settings.extensionCorridors:
				var a=Vector2(c[0]*.75,c[1]);var b=Vector2(c[2]*.75,c[3]);var q=Vector2(geo.lon*.75,geo.lat);var d=b-a;var t=clampf((q-a).dot(d)/d.length_squared(),0.,1.)
				blend=maxf(blend,1.-smoothstep(c[4]-.15,c[4]+.15,q.distance_to(a+d*t)))
			var base=old.data.get_surface_height(p)
			if blend<.001 or base<0.:continue
			var near_lake=false
			for lake in lakes.records:
				var b=lake.boundsMetres
				if Rect2(b[0]-300,b[1]-300,b[2]-b[0]+600,b[3]-b[1]+600).has_point(Vector2(x,z)):near_lake=true;break
			if near_lake:continue
			var u0=clampf((geo.lon-14.)*128.,0.,source.width-1.0001);var v0=clampf((46.-geo.lat)*128.,0.,source.height-1.0001);var i=int(u0);var j=int(v0);var u=u0-i;var v=v0-j;var w=int(source.width)
			var a=heights[j*w+i];var b=heights[j*w+i+1];var c=heights[(j+1)*w+i];var d=heights[(j+1)*w+i+1]
			var physical=a+(b-a)*u+(c-a)*v if u+v<1. else d+(c-d)*(1.-u)+(b-d)*(1.-v)
			var expected=lerpf(base,maxf(1.,physical*1.5),blend);maximum=maxf(maximum,absf(expected-current.data.get_surface_height(p)));samples+=1
	if samples<500 or maximum>.003:failures.append("Original rollout-scoped triangle relief differs from actual native grid")
	var source_lakes=JSON.parse_string(FileAccess.get_file_as_string("res://data/lakes.json"));var levels=JSON.parse_string(FileAccess.get_file_as_string("res://data/regional/lake-levels.json"));var triangles=0
	for lake in lakes.records:
		var found=false
		for original in source_lakes:
			if original.id!=lake.id:continue
			found=true
			if original.indices!=lake.render.indices or original.vertices.size()!=lake.render.vertices.size() or absf(lake.waterLevelMetres-1000.*levels.get(original.id,original.vertices[0][1]))>.0001:failures.append("Original lake identity, topology or level changed")
			for i in original.vertices.size():
				if original.vertices[i][0]!=lake.render.vertices[i][0] or original.vertices[i][2]!=lake.render.vertices[i][2]:failures.append("Original water anchor changed")
			triangles+=int(original.indices.size()/3)
		if not found:failures.append("Missing original inland water identity")
	var result={"passed":failures.is_empty(),"failures":failures,"originalReliefSamples":samples,"maximumReliefErrorMetres":maximum,"originalLakes":lakes.records.size(),"originalWaterTriangles":triangles,"scope":"Independent original rollout and triangle interpolation against actual 100 m native vertices, excluding authored lake banks. Exact original water anchor/topology/level comparison."}
	FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("ADRIATIC_ORIGINAL_SOURCE_CHECK ",JSON.stringify(result));current.free();old.free();quit(0 if failures.is_empty() else 1)
