extends SceneTree
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/native-greece/source-validation.json";assert(not FileAccess.file_exists(out));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	var current=Terrain3D.new();current.vertex_spacing=100.;current.collision_mode=0;current.free_editor_textures=false;current.data_directory="res://data/terrain3d/native-regions/greece-west-parent-v2/regions";root.add_child(current)
	var old=Terrain3D.new();old.vertex_spacing=100.;old.collision_mode=0;old.free_editor_textures=false;old.data_directory="res://data/terrain3d/native-regions/greece_west-v1/regions";root.add_child(old)
	var frame=preload("res://terrain_coordinate_frame.gd").new(22.,38.5)
	var source=JSON.parse_string(FileAccess.get_file_as_string("res://data/balkans/manifest.json"));var heights=FileAccess.get_file_as_bytes("res://data/balkans/source-metres.bin").to_float32_array();var land=Image.load_from_file("res://data/balkans/land.png")
	var settings=JSON.parse_string(FileAccess.get_file_as_string("res://data/cartographic-rollout.json"));var samples=0;var mask_samples=0;var mask_errors=0;var maximum=0.;var failures=[]
	for z in range(-204800,204800,3700):
		for x in range(-204800,204800,3100):
			var p=Vector3(x,0,z);var geo=frame.local_to_geo(p);var blend=0.
			for r in settings.extensionRects:blend=maxf(blend,smoothstep(r[0]-.2,r[0]+.2,geo.lon)*(1.-smoothstep(r[2]-.2,r[2]+.2,geo.lon))*smoothstep(r[1]-.2,r[1]+.2,geo.lat)*(1.-smoothstep(r[3]-.2,r[3]+.2,geo.lat)))
			for c in settings.extensionCorridors:
				var a=Vector2(c[0]*.75,c[1]);var b=Vector2(c[2]*.75,c[3]);var q=Vector2(geo.lon*.75,geo.lat);var d=b-a;var t=clampf((q-a).dot(d)/d.length_squared(),0.,1.)
				blend=maxf(blend,1.-smoothstep(c[4]-.15,c[4]+.15,q.distance_to(a+d*t)))
			if blend<=.001:continue
			var px=clampf((geo.lon-14.)/11.*(land.get_width()-1),0.,land.get_width()-1.00001);var py=clampf((46.-geo.lat)/10.*(land.get_height()-1),0.,land.get_height()-1.00001);var ix=int(px);var iy=int(py)
			var coverage=lerpf(lerpf(land.get_pixel(ix,iy).r,land.get_pixel(ix+1,iy).r,px-ix),lerpf(land.get_pixel(ix,iy+1).r,land.get_pixel(ix+1,iy+1).r,px-ix),py-iy);var dry=coverage>.5;var actual=current.data.get_surface_height(p)
			if (actual>=0.)!=dry:mask_errors+=1
			mask_samples+=1
			if not dry:continue
			var u0=clampf((geo.lon-14.)*128.,0.,source.width-1.0001);var v0=clampf((46.-geo.lat)*128.,0.,source.height-1.0001);var i=int(u0);var j=int(v0);var u=u0-i;var v=v0-j;var w=int(source.width)
			var a=heights[j*w+i];var b=heights[j*w+i+1];var c=heights[(j+1)*w+i];var d=heights[(j+1)*w+i+1]
			var physical=a+(b-a)*u+(c-a)*v if u+v<1. else d+(c-d)*(1.-u)+(b-d)*(1.-v)
			var base=old.data.get_surface_height(p);var expected=maxf(1.,lerpf(base,maxf(1.,physical*1.5),blend)) if base>=0. else maxf(1.,physical*1.5)
			maximum=maxf(maximum,absf(expected-actual));samples+=1
	if samples<5000 or maximum>.003 or mask_errors!=0:failures.append("Original scoped relief or source coverage differs from actual native vertices")
	var original_lakes=0
	for lake in JSON.parse_string(FileAccess.get_file_as_string("res://data/lakes.json")):
		var b=Rect2();var first=true
		for vertex in lake.vertices:
			var p=frame.legacy_to_local(Vector3(vertex[0],vertex[1],vertex[2]));var point=Vector2(p.x,p.z)
			if first:b=Rect2(point,Vector2.ZERO);first=false
			else:b=b.expand(point)
		if b.intersects(Rect2(-204800,-204800,409600,409600)):original_lakes+=1
	if original_lakes!=0:failures.append("Original inland-water inventory must be handled explicitly")
	var result={"passed":failures.is_empty(),"failures":failures,"originalReliefSamples":samples,"maximumReliefErrorMetres":maximum,"originalMaskSamples":mask_samples,"maskMismatches":mask_errors,"originalLakeRenderRecords":original_lakes,"scope":"Independent original rollout/triangle relief and bilinear original source coverage against actual native 100 m vertices. Original lake-render inventory census; no invented lake features."}
	FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("GREECE_ORIGINAL_SOURCE_CHECK ",JSON.stringify(result));current.free();old.free();quit(0 if failures.is_empty() else 1)
