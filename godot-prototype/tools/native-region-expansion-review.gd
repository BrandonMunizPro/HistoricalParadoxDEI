extends SceneTree
var failures=[]
var checks=0
var out="res://evidence/terrain3d/native-expansion/review-1/"
func _initialize():call_deferred("run")
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func settle(view):
	var deadline=Time.get_ticks_msec()+100000
	while Time.get_ticks_msec()<deadline:
		await process_frame
		if view.detail_world.visible_detail_ready():break
	check(view.detail_world.visible_detail_ready(),"Original scenery producers finish: "+view.review_title)
	for i in 12:await process_frame
func capture(name):
	for i in 8:await process_frame
	RenderingServer.force_draw();root.get_texture().get_image().save_png(out+name+".png")
func tree_checks(view):
	var trees=view.detail_world.native_trees;var maximum=0.;var count=0
	for terrain in trees.terrains:
		for region in terrain.data.get_regions_active():
			var origin=Vector3(region.get_location().x,0,region.get_location().y)*terrain.region_size*terrain.vertex_spacing
			for slot in trees.slots.values():
				for cell in region.instances.get(slot,{}).values():
					for pose in cell[0]:
						var p=pose.origin+origin;var geo=view.frame.local_to_geo(p);var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
						check(sample.status=="ready" and sample.land_or_water=="land","Native tree retains source land anchor")
						maximum=maxf(maximum,absf(p.y-sample.elevation_metres));count+=1
	check(count==trees.active_count and count<=256,"Native instancing bounded to 256 trees")
	check(count>0 and maximum<.02,"Actual native tree roots match shared rendered heights")
	return {"instances":count,"maximumRootErrorMetres":maximum,"assets":trees.assets.size()}
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.trim_prefix("--out=")
	assert(not FileAccess.file_exists(out+"validation.json"),"Retain previous evidence")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out));root.size=Vector2i(1600,1000);root.msaa_3d=Viewport.MSAA_4X
	var sicily=load("res://sicily_native.tscn").instantiate();root.add_child(sicily)
	check(sicily.native_ready,"Accepted Sicily still loads after tree upgrade")
	await settle(sicily)
	var trees=tree_checks(sicily);await capture("sicily-trees-coast")
	if sicily.detail_world.native_trees.hidden.size()>0:
		var item=sicily.detail_world.native_trees.hidden[0];var node=item.node.get_ref();var p=node.global_transform*item.pose.origin;var geo=sicily.frame.local_to_geo(p)
		sicily.set_pose(geo.lon,geo.lat,140.,28.,120.,"Original Sicily tree - native 3D geometry");await settle(sicily);await capture("sicily-native-tree-close")
	sicily.inspect_island();await process_frame
	check(sicily.detail_world.native_trees.active_count==0 and sicily.detail_world.native_trees.hidden.is_empty(),"Zooming out removes native close trees and restores original woodland")
	await sicily.prepare_close();sicily.free();for i in 4:await process_frame
	var italy=load("res://native_region.tscn").instantiate();root.add_child(italy)
	check(italy.native_ready,"Italy original regional presentation loads")
	if not italy.native_ready:quit(1);return
	check(italy.parent_terrain.transform==Transform3D.IDENTITY and italy.parent_terrain.vertex_spacing==100.,"Italy uses identity native metres, not a scaled old map")
	check(italy.parent_terrain.ocean_enabled,"Italy uses actual demo native ocean")
	check(italy.marker_records.size()==44,"All 44 original regional identities retained")
	check(italy.detail_world.city_layers.size()==3,"Original Roma/Ostia/Aricia actors transferred")
	var cities=[]
	for city in italy.detail_world.city_layers:
		var source=load(city.manifest.actorScene).instantiate();check(source.get_child_count()==city.actors.get_child_count(),"Original city mesh-part census retained: "+city.manifest.key)
		var instances=0;var maximum=0.
		for i in source.get_child_count():
			var original=source.get_child(i);var actual=city.actors.get_child(i)
			if original is MultiMeshInstance3D:
				check(actual.multimesh.instance_count==original.multimesh.instance_count,"Original city instance count retained")
				for j in original.multimesh.instance_count:
					var a=original.multimesh.get_instance_transform(j);var b=actual.multimesh.get_instance_transform(j)
					check(a.basis.is_equal_approx(b.basis),"Original architectural basis retained")
					maximum=maxf(maximum,Vector2(a.origin.x-b.origin.x,a.origin.z-b.origin.z).length()*1000.);instances+=1
		check(maximum<.02,"Original city XZ anchors preserved")
		cities.append({"key":city.manifest.key,"instances":instances,"maximumXZErrorMetres":maximum,"groundedArchitecture":city.grounded_instances,"supportVertices":city.support_vertices});source.free()
	await settle(italy);await capture("roma-native-original")
	italy.visit_key("aricia");await settle(italy);await capture("aricia-native-original")
	italy.set_pose(12.235,41.75,3000.,38.,95.,"Ostia - native coast");await settle(italy);await capture("ostia-native-coast")
	check(italy.patch_nodes[0].vertex_spacing==8. and italy.patch_nodes[0].ocean_enabled and not italy.parent_terrain.ocean_enabled,"Ostia uses its actual 8 m native coastline and close ocean clipmap")
	var coast=italy.patches[0];var coast_checks=0
	for p in coast.coastSamples:
		var point=Vector3(p[0],0,p[1]);var edge=minf(minf(point.x-coast.startMetres[0],coast.startMetres[0]+16376.-point.x),minf(point.z-coast.startMetres[1],coast.startMetres[1]+16376.-point.z))
		# The captured original field blends to parent terrain at its perimeter.
		# Shore-side parity applies inside that recorded 500 m transition.
		var field_edge=minf(minf(point.x+113600.,-97600.-point.x),minf(point.z+36800.,-20800.-point.z))
		if absf(p[2])>150. or absf(p[2])<12. or edge<600. or field_edge<600.:continue
		var geo=italy.frame.local_to_geo(point);var sample=italy.surface_authority.sample_surface(geo.lon,geo.lat)
		check(sample.status=="ready" and (sample.land_or_water=="land")==bool(p[2]>=0.),"Ostia native shoreline side matches original source coast field");coast_checks+=1
	check(coast_checks>20,"Ostia original coast has independent land/water query coverage")
	italy.visit_key("ostia");await settle(italy);await capture("ostia-native-original")
	italy.visit_key("neapolis");await settle(italy);await capture("neapolis-native-original")
	italy.inspect_island();await capture("central-italy-native-overview")
	var mode=root.mode;italy.toggle_fullscreen();await process_frame;check(italy.is_fullscreen(),"Italy fullscreen enters");italy.toggle_fullscreen();await process_frame;check(root.mode==mode,"Italy fullscreen restores window")
	await italy.prepare_close();italy.free();for i in 6:await process_frame
	var result={"checks":checks,"failures":failures,"sicilyTrees":trees,"cities":cities,"scope":"Actual native GPU views, original city layout census and tree lifecycle; private visual presentation only, not campaign gameplay cutover."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("NATIVE_EXPANSION_REVIEW ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
