extends SceneTree
func _initialize():call_deferred("run")
func run():
	var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/patraic-gulf-v1/manifest.json"));var frame=preload("res://terrain_coordinate_frame.gd").new(22.,38.5)
	var t=Terrain3D.new();t.vertex_spacing=8.;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=m.nativeDirectory;root.add_child(t)
	var polygons=[]
	var original_rings=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/patraic-gulf-v1/coast/rings.json")).rings
	for ring in original_rings:
		var polygon=PackedVector2Array()
		for p in ring.points:polygon.append(Vector2(p[0],p[1]))
		polygons.append(polygon)
	var mismatches=[];var roundtrips=[];var total=0;var double_errors=0
	for y in range(100,int(m.imageSize[1])-100,61):
		for x in range(100,int(m.imageSize[0])-100,53):
			var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var expected=false
			for polygon in polygons:
				if Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),polygon):expected=true;break
			var h=t.data.get_surface_height(p)
			if absf(h)<.1:continue
			var double_inside=false
			for ring in original_rings:
				var inside=false;var points=ring.points;var j=points.size()-1
				for i in points.size():
					var a=points[j];var b=points[i]
					if (a[1]>p.z)!=(b[1]>p.z) and p.x<(b[0]-a[0])*(p.z-a[1])/(b[1]-a[1])+a[0]:inside=not inside
					j=i
				if inside:double_inside=true;break
			if double_inside!=(h>=0.):double_errors+=1
			var geo=frame.local_to_geo(p);var p2=frame.geo_to_local(geo.lon,geo.lat);var h2=t.data.get_surface_height(p2)
			if (h>=0.)!=expected and mismatches.size()<25:mismatches.append([p.x,p.z,h,expected,geo])
			if (h2>=0.)!=expected and roundtrips.size()<25:roundtrips.append([p.x,p.z,h,h2,p2.x-p.x,p2.z-p.z,geo])
			total+=1
	var coast=preload("res://coast_catalog.gd").new();var candidates=[];var target=frame.geo_to_local(21.664,38.372)
	for point in m.coastSamples:
		if point[2]<15. or point[2]>90. or point[3]>.5 or point[4]<800.:continue
		var p=Vector3(point[0],0,point[1]);var h=t.data.get_surface_height(p)
		if h<16. or h>120. or t.data.get_control_base_id(p)==1:continue
		var legacy=frame.local_to_legacy(p);var nearest=coast.nearest(Vector2(legacy.x,legacy.z))
		if nearest==null or nearest.distance<.015 or nearest.distance>.09:continue
		candidates.append({"geo":frame.local_to_geo(p),"height":h,"distance":p.distance_to(target),"shore":nearest.distance})
	candidates.sort_custom(func(a,b):return a.distance<b.distance)
	if candidates.size()>10:candidates.resize(10)
	print("GREECE_COAST_DIAG ",JSON.stringify({"samples":total,"gridMismatches":mismatches,"doublePrecisionMismatches":double_errors,"roundtripMismatches":roundtrips,"rockCandidates":candidates}));t.free();quit()
