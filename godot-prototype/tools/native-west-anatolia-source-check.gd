extends SceneTree
class OriginalOwner:
	extends RefCounted
	var cartographic_rollout=preload("res://cartography_rollout.gd").new()
	var eastern_surfaces=[]
func _initialize():call_deferred("run")
func function_source(path,name):
	var code=FileAccess.get_file_as_string(path);var start=code.find("func "+name+"(");assert(start>=0);var end=code.find("\nfunc ",start+1);var static_end=code.find("\nstatic func ",start+1)
	if static_end>=0 and (end<0 or static_end<end):end=static_end
	return code.substr(start,end-start if end>=0 else -1)+"\n"
func original_sampler(path,names,members):
	# Execute the unchanged original sampling function bodies, without their
	# renderer constructors, streaming nodes or campaign boot.
	var script=GDScript.new();script.source_code="extends RefCounted\n"+members+"\n"
	for name in names:script.source_code+=function_source(path,name)
	assert(script.reload()==OK);return script.new()
func native_terrain(path):
	var t=Terrain3D.new();t.vertex_spacing=100.;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=path;root.add_child(t);return t
func run():
	var out="res://evidence/terrain3d/native-anatolia-west/source-validation-v4.json";assert(not FileAccess.file_exists(out));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	var owner=OriginalOwner.new();var frame=preload("res://terrain_coordinate_frame.gd").new(28.5,38.5);var t=native_terrain("res://data/terrain3d/native-regions/anatolia-west-parent-v3/regions");var old=native_terrain("res://data/terrain3d/native-regions/anatolia_west-v1/regions")
	var balkan=original_sampler("res://balkans_surface.gd",["weight","elevation"],"var world\nvar manifest\nvar heights");balkan.world=owner;balkan.manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/balkans/manifest.json"));balkan.heights=FileAccess.get_file_as_bytes("res://data/balkans/source-metres.bin").to_float32_array()
	var anatolia=original_sampler("res://anatolia_surface.gd",["land_at","placement_height","sample_height"],"var world\nvar manifest\nvar heights\nvar far_heights\nvar land_image");anatolia.world=owner;anatolia.manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/anatolia/manifest.json"));anatolia.heights=FileAccess.get_file_as_bytes("res://data/anatolia/source-metres.bin").to_float32_array();anatolia.far_heights=FileAccess.get_file_as_bytes("res://data/anatolia/far-heights.bin").to_float32_array();anatolia.land_image=Image.load_from_file("res://data/anatolia/land.png")
	var islands=original_sampler("res://eastern_surface.gd",["weight","land_at","sample_height","elevation"],"var world\nvar manifest\nvar heights\nvar far_heights\nvar land_image\nvar settings\nvar resident={}\nvar region='mediterranean_islands'");islands.world=owner;islands.settings={"regions":{"mediterranean_islands":{"kind":"frontier"}}};islands.manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/mediterranean_islands/manifest.json"));islands.heights=FileAccess.get_file_as_bytes("res://data/mediterranean_islands/source-metres.bin").to_float32_array();islands.far_heights=FileAccess.get_file_as_bytes("res://data/mediterranean_islands/far-heights.bin").to_float32_array();islands.land_image=Image.load_from_file("res://data/mediterranean_islands/land.png")
	var lakes=preload("res://native_region_lakes.gd").new("res://data/terrain3d/native-regions/anatolia-west-parent-v3/lakes.json");var authored_lake_samples=0
	var balkan_land=Image.load_from_file("res://data/balkans/land.png");var counts={"mediterranean_islands":0,"anatolia":0,"balkans":0,"original_parent":0};var maximum={"mediterranean_islands":0.,"anatolia":0.,"balkans":0.,"original_parent":0.};var selected_counts={"mediterranean_islands":0,"anatolia":0,"balkans":0,"original_parent":0};var mask_samples=0;var mask_errors=[];var failures=[];var ambiguous=0
	for z in range(-204800,204800,3700):
		for x in range(-204800,409600,3100):
			var p=Vector3(x,0,z);var near_lake=false
			for lake in lakes.records:
				var bb=lake.boundsMetres
				if Rect2(bb[0]-300.,bb[1]-300.,bb[2]-bb[0]+600.,bb[3]-bb[1]+600.).has_point(Vector2(x,z)):near_lake=true;break
			if near_lake:authored_lake_samples+=1;continue
			var g=frame.local_to_geo(p);var geo=Vector2(g.lon,g.lat);var iw=islands.weight(geo);var aw=owner.cartographic_rollout.anatolia_weight(geo);var bw=balkan.weight(geo);var source="original_parent";var base=old.data.get_surface_height(p);var expected=base;var dry=base>=0.
			if absf(iw-.001)<.00001 or absf(aw-.001)<.00001 or absf(bw-.001)<.00001:ambiguous+=1;continue
			if iw>.001:source="mediterranean_islands";dry=islands.land_at(geo);expected=maxf(1.,islands.elevation(geo,0.,true)*1000.) if dry else -80.
			elif aw>.001:source="anatolia";dry=anatolia.land_at(geo);expected=maxf(1.,anatolia.placement_height(geo)*1000.) if dry else -80.
			elif bw>.001:
				source="balkans";dry=preload("res://environment_rules.gd").sample_image(balkan_land,Vector2((g.lon-14.)/11.,(46.-g.lat)/10.)).r>.5
				expected=maxf(1.,balkan.elevation(geo,base*.001,true)*1000.) if base>=0. else maxf(1.,balkan.elevation(geo,0.,true)*1000./bw)
				if not dry:expected=-80.
			var actual=t.data.get_surface_height(p)
			if dry!=(actual>=0.) and mask_errors.size()<20:mask_errors.append({"geo":g,"source":source,"actual":actual})
			mask_samples+=1;selected_counts[source]+=1
			if dry:maximum[source]=maxf(maximum[source],absf(expected-actual));counts[source]+=1
	for source in ["mediterranean_islands","anatolia"]:
		if maximum[source]>.75:failures.append("Original source relief differs: "+source)
	# This window is almost entirely original Anatolian scope. Verify island
	# coverage/masks including its sea padding; do not invent 100 land contacts.
	if counts.anatolia<10000 or counts.mediterranean_islands<1 or selected_counts.mediterranean_islands<1:failures.append("Original source census is incomplete")
	if not mask_errors.is_empty():failures.append("Original source land classification differs")
	var originals=JSON.parse_string(FileAccess.get_file_as_string("res://data/lakes.json"));var levels=JSON.parse_string(FileAccess.get_file_as_string("res://data/regional/lake-levels.json"));var triangles=0
	for lake in lakes.records:
		var found=false
		for ring in lake.ringsMetres:
			for point in ring:
				if not t.data.has_regionp(Vector3(point[0],0,point[1])):failures.append("Complete original lake requires native coverage at every source vertex")
		for original in originals:
			if original.id!=lake.id:continue
			found=true
			if original.indices!=lake.render.indices or original.vertices.size()!=lake.render.vertices.size() or absf(lake.waterLevelMetres-1000.*levels.get(original.id,original.vertices[0][1]))>.0001:failures.append("Original lake topology or level changed")
			for i in original.vertices.size():
				if original.vertices[i][0]!=lake.render.vertices[i][0] or original.vertices[i][2]!=lake.render.vertices[i][2]:failures.append("Original lake XZ anchor changed")
			triangles+=int(original.indices.size()/3)
		if not found:failures.append("Missing original lake identity")
	if lakes.records.size()!=1 or triangles!=71:failures.append("Original inland-water census changed")
	var result={"originalLakeRecords":lakes.records.size(),"originalWaterTriangles":triangles,"authoredLakeAreaSamplesSkipped":authored_lake_samples,"passed":failures.is_empty(),"failures":failures,"selectionSamplesBySource":selected_counts,"landReliefSamplesBySource":counts,"maximumOriginalFunctionDifferenceMetres":maximum,"maskSamples":mask_samples,"maskMismatches":mask_errors,"nearScopeThresholdSkipped":ambiguous,"scope":"Actual original function bodies executed without renderer constructors. Original island coverage, then Anatolian scope, then Balkan scope. Original Vector2 geographic precision is retained for this independent comparison; native construction uses scalar doubles. Tests near the scope decision threshold are reported separately."}
	FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("WEST_ANATOLIA_ORIGINAL_SOURCE_CHECK ",JSON.stringify(result));t.free();old.free();quit(0 if failures.is_empty() else 1)
