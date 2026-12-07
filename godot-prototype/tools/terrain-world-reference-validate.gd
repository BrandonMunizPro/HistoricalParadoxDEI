extends SceneTree
var checks=0
var failures=[]
var landmark={}
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var legacy="--terrain-legacy-surface" in OS.get_cmdline_user_args()
	var out="res://evidence/terrain3d/reference-surface/"+("before/" if legacy else "after/")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--reference-visual-out="):out=arg.trim_prefix("--reference-visual-out=").trim_suffix("/")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var view=load("res://terrain3d_world.tscn").instantiate();root.add_child(view)
	var timeout=Time.get_ticks_msec()+120000
	while view.busy or view.current_area.is_empty():
		if Time.get_ticks_msec()>timeout:push_error("Map readiness timed out: "+view.error);quit(1);return
		await process_frame
	view.set_process(false);view.set_process_unhandled_input(false)
	check(view.surface_material.reference_enabled==not legacy,"Requested legacy/reference material mode")
	var records=[]
	for id in ["sicily","anatolia","africa_maghreb_east","east"]:
		check(await view.select_area(id),"Area loads: "+id)
		if not legacy:
			check(view.terrain.assets.get_texture_count()==3,"Actual normalized demo PBR assets are bound: "+id)
			check(view.terrain.tessellation_level==0 and view.terrain.material.displacement_scale==0.,"No shader-only terrain displacement: "+id)
			if id=="sicily":
				var layer=view.etna_detail
				check(is_instance_valid(layer.terrain) and layer.terrain.region_size==512 and layer.terrain.vertex_spacing==.25,"Original-resolution Etna patch loads in the actual Sicily view")
				check(is_instance_valid(layer.terrain) and layer.terrain.tessellation_level==3 and layer.terrain.material.displacement_scale==0.,"Reference fine-mesh interpolation retains zero material displacement")
				if is_instance_valid(layer.terrain):
					for file in layer.manifest.nativeHashes:check(FileAccess.get_sha256(layer.manifest.nativeDirectory+"/"+file)==layer.manifest.nativeHashes[file],"Etna native bytes retained: "+file)
					var max_edge=0.;var max_query=0.;var boundary_checks=0
					var r=layer.rect
					for i in 65:
						var f=float(i)/64.
						for p in [Vector2(lerpf(r.position.x,r.end.x,f),r.position.y),Vector2(lerpf(r.position.x,r.end.x,f),r.end.y),Vector2(r.position.x,lerpf(r.position.y,r.end.y,f)),Vector2(r.end.x,lerpf(r.position.y,r.end.y,f))]:
							var point=Vector3(p.x,0,p.y);var fine=layer.terrain.data.get_surface_height(point);var parent=view.terrain.data.get_surface_height(point)
							max_edge=maxf(max_edge,absf(fine-parent)*100.);boundary_checks+=1
					check(max_edge<.2,"Fine Etna perimeter meets the existing native parent within 20 cm")
					for i in 33:
						var point=Vector3(1024.+i*.25,0,-850.);var geo=view.frame.local_to_geo(point*100.)
						var sample=view.surface_authority.sample_surface(geo.lon,geo.lat)
						check(sample.status=="ready" and view.detail_for_point(point)==layer,"Shared geographic query owns the displayed Etna patch")
						if sample.status=="ready":max_query=maxf(max_query,absf(sample.elevation_metres-layer.terrain.data.get_surface_height(point)*100.))
					check(max_query<.05,"Shared Etna query agrees with displayed native heights within 5 cm")
					landmark={"boundaryChecks":boundary_checks,"maximumBoundaryHeightDifferenceMetres":max_edge,"maximumSharedQueryDifferenceMetres":max_query,"nativeRegions":layer.terrain.data.get_regions_active().size(),"sourceManifestSha256":layer.manifest.sourceManifestSha256}
		for file in view.current_area.nativeRegionHashes:
			check(FileAccess.get_sha256(view.current_area.dataDirectory+"/"+file)==view.current_area.nativeRegionHashes[file],"Native terrain bytes unchanged: "+id+"/"+file)
		for close in [false,true] if id in ["sicily","anatolia"] else [false]:
			var name=id
			if close:
				var lon=15. if id=="sicily" else 34.896467
				var lat=37.75 if id=="sicily" else 36.914043
				view.focus=view.to_render(lon,lat);view.focus.y=view.terrain.data.get_surface_height(view.focus)
				view.distance=240.;view.pitch=42.;view.yaw=25.;view.update_camera();name+="-close"
			for i in 16:await process_frame
			RenderingServer.force_draw()
			var image=root.get_texture().get_image();check(image.save_png(out+name+".png")==OK,"GPU capture: "+name)
			records.append({"name":name,"area":id,"focus":[view.focus.x,view.focus.y,view.focus.z],"distanceRenderUnits":view.distance,"pitch":view.pitch,"yaw":view.yaw,"capture":out+name+".png"})
		if id=="sicily":
			await view.inspect_etna()
			for i in 16:await process_frame
			RenderingServer.force_draw()
			var scene=root.get_texture().get_image()
			check(scene.save_png(out+"etna-landscape.png")==OK,"Actual geographic Etna landscape capture")
			if not legacy and is_instance_valid(view.etna_detail.skirt):
				view.etna_detail.skirt.visible=false
				for i in 3:await process_frame
				RenderingServer.force_draw();var unstitched=root.get_texture().get_image();view.etna_detail.skirt.visible=true
				var removed=0;var added=0;var panel=view.controls_scroll.get_parent().get_global_rect()
				for y in scene.get_height():
					for x in scene.get_width():
						if panel.has_point(Vector2(x,y)):continue
						var a=unstitched.get_pixel(x,y);var b=scene.get_pixel(x,y)
						var old_sky=a.b>.35 and a.b>a.r*1.4 and a.b>a.g*1.3
						var new_sky=b.b>.35 and b.b>b.r*1.4 and b.b>b.g*1.3
						if old_sky and not new_sky:removed+=1
						if new_sky and not old_sky:added+=1
				check(added==0,"Native edge skirt adds no visible sky cracks")
				landmark["skirtClosedSkyPixels"]=removed;landmark["skirtAddedSkyPixels"]=added
			records.append({"name":"etna-landscape","area":id,"focus":[view.focus.x,view.focus.y,view.focus.z],"distanceRenderUnits":view.distance,"pitch":view.pitch,"yaw":view.yaw,"capture":out+"etna-landscape.png"})
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"mode":"legacy" if legacy else "reference-native-pbr","captures":records,"scope":"Actual original geographic native terrain, matched camera captures, demo PBR asset binding and unchanged saved native files. Visual quality requires inspection and user review; no foliage, original FFT ocean, new fine elevation or live cutover claim."}
	report["landmark"]=landmark;report["material"]=view.surface_material.snapshot()
	report.scope="Native demo PBR material binding, actual original-resolution Etna geometry, edge/query checks, zero-footprint edge skirt and matched camera captures. Source crops preserve original modern DSM samples. Visual quality still requires user review; no full-map art, vegetation, original FFT ocean or campaign live cutover claim."
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true))
	print("REFERENCE_SURFACE_VALIDATION ",JSON.stringify({"passed":report.passed,"checks":checks,"failures":failures}));view.free();quit(0 if failures.is_empty() else 1)
