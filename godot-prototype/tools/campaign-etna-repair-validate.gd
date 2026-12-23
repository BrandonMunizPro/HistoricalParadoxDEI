extends "res://tools/campaign-etna-perimeter-validate.gd"
const OLD_FINE="res://evidence/terrain3d/etna-perimeter/2026-12-22T18-07-29/fine-shader.txt"
func save_material(material):
	var params={}
	for key in material.get("_shader_parameters"):
		var value=material.get_shader_param(key)
		if value!=null:params[key]=value
	return {"shader":material.shader_override,"params":params}
func set_shader(material,shader,params):
	material.shader_override=shader
	for key in params:material.set_shader_param(key,params[key])
func tagged(code,color):
	var start=code.find("void fragment()");var open=code.find("{",start);var at=open+1;var depth=1
	while depth>0:
		if code[at]=="{":depth+=1
		elif code[at]=="}":depth-=1
		at+=1
	var shader=Shader.new();shader.code=code.substr(0,at-1)+"ALBEDO="+color+";EMISSION="+color+";"+code.substr(at-1);return shader
func ground_color(c):
	# MSAA blends the red parent and green fine surfaces to yellow at their
	# common boundary; that mixture is covered ground too, not a new hole.
	return maxf(c.r,c.g)>.35 and maxf(c.r,c.g)>c.b*2.
func pixels(controller,samples,image):
	var count=0;var misses=[];var camera=controller.native_camera
	for item in samples:
		var direction=Vector3(0,0,1 if item.side==0 else -1) if item.side<2 else Vector3(1 if item.side==2 else -1,0,0)
		for offset in [-80.,80.]:
			var p=Vector3(item.x,0,item.z)+direction*offset
			var ground=controller.fine_stream.terrain if controller.fine_stream.owns(p) else controller.coarse_stream.terrain
			p.y=ground.data.get_surface_height(p)
			if not is_finite(p.y) or camera.is_position_behind(p):continue
			var screen=Vector2i(camera.unproject_position(p))
			if screen.x<70 or screen.x>=1595 or screen.y<140 or screen.y>=770:continue
			count+=1;var found=false
			for y in range(screen.y-3,screen.y+4):
				for x in range(screen.x-3,screen.x+4):
					var c=image.get_pixel(x,y)
					if ground_color(c):found=true
			if not found:misses.append({"side":item.side,"offset":offset,"screen":[screen.x,screen.y]})
	return {"tested":count,"misses":misses}
func ready(controller):
	var deadline=Time.get_ticks_msec()+120000
	while Time.get_ticks_msec()<deadline:
		await process_frame
		if controller.presented and not controller.busy and controller.area_id=="sicily" and controller.fine_stream.active>=0 and controller.fine_stream.datasets[controller.fine_stream.active].manifest.id=="etna" and controller.fine_stream.worker==null and controller.fine_stream.mask!=null and controller.view.detail_world.visible_detail_ready():return true
	return false
func inspect(controller,world,result):
	var stream=controller.fine_stream;var fine=stream.terrain;var parent=controller.coarse_stream.terrain;var d=stream.datasets[stream.active]
	var ids=[fine.get_instance_id(),parent.get_instance_id(),controller.native_camera.get_instance_id()]
	check(fine.data.get_region_count()==4,"All four Etna tiles retained inside bounded window")
	for region in fine.data.get_regions_active():
		check(region.get_height_map().get_data()==d.maps[region.location].height.get_data(),"Original height bytes intact: "+str(region.location))
		check(region.get_control_map().get_data()==d.maps[region.location].control.get_data(),"Original control bytes intact: "+str(region.location))
	check(RenderingServer.material_get_param(fine.material.get_material_rid(),"shared_parent_heights")==parent.data.get_height_maps_rid(),"Fine support aliases the actual resident parent GPU height array")
	var max_edge=0.;var max_authority=0.
	for item in result.edgeSamples:
		if item.delta!=null:max_edge=maxf(max_edge,absf(item.delta))
		# Stay one metre inside half-open ownership edges; exact border round trips
		# can legitimately choose the other owner at floating-point precision.
		var p=Vector3(clampf(item.x,d.rect.position.x+1.,d.rect.end.x-1.),0,clampf(item.z,d.rect.position.y+1.,d.rect.end.y-1.))
		var geo=controller.view.frame.local_to_geo(p);var sample=controller.sample_surface(geo.lon,geo.lat)
		var ground=fine if stream.owns(p) else parent
		check(sample.status=="ready","Perimeter shared authority available")
		if sample.status=="ready":max_authority=maxf(max_authority,absf(sample.elevation_metres-ground.data.get_surface_height(p)))
	check(max_edge<2.,"Authored outer fine/parent blend stays within two metres")
	check(max_authority<.05,"Native query remains on actual fine/coarse ground at perimeter")
	result["maximumEdgeDeltaMetres"]=max_edge;result["maximumAuthorityErrorMetres"]=max_authority
	# Independent GPU negative control: same data/camera/clipping with the old
	# boundary-culling vertex code must expose gaps; the corrected code must not.
	controller.set_process(false);world.set_process(false);controller.view.detail_world.visible=false;controller.features.labels.visible=false
	var original_parent=save_material(parent.material);var original_fine=save_material(fine.material)
	set_shader(parent.material,tagged(original_parent.shader.code,"vec3(1,0,0)"),original_parent.params)
	var negative=tagged(FileAccess.get_file_as_string(OLD_FINE),"vec3(0,1,0)")
	set_shader(fine.material,negative,original_fine.params)
	for i in 4:await process_frame
	RenderingServer.force_draw();var image=root.get_texture().get_image();image.save_png(out+"gpu-negative-control.png")
	var before=pixels(controller,result.edgeSamples,image);var negative_image=image
	set_shader(fine.material,tagged(original_fine.shader.code,"vec3(0,1,0)"),original_fine.params)
	preload("res://campaign_fine_support.gd").bind(fine,parent)
	for i in 4:await process_frame
	RenderingServer.force_draw();image=root.get_texture().get_image();image.save_png(out+"gpu-supported.png")
	var after=pixels(controller,result.edgeSamples,image)
	# The holes can be narrower than the projected point's neighbourhood. Scan
	# exact GPU pixels as well: old background must become native ground, and
	# no previously covered terrain may become a new hole.
	var repaired=0;var introduced=0
	for y in range(140,770):
		for x in range(70,1595):
			var was_ground=ground_color(negative_image.get_pixel(x,y));var is_ground=ground_color(image.get_pixel(x,y))
			if not was_ground and is_ground:repaired+=1
			if was_ground and not is_ground:introduced+=1
	check(repaired>500 and introduced==0,"GPU negative control confirms repaired gap pixels with no new exposed pixels")
	check(after.tested>=80 and after.tested==before.tested and after.misses.is_empty(),"Same projected perimeter witnesses show native ground after support fix")
	result["gpuGapPixels"]={"repaired":repaired,"introduced":introduced}
	result["gpuNegativeControl"]=before;result["gpuSupported"]=after
	set_shader(parent.material,original_parent.shader,original_parent.params);set_shader(fine.material,original_fine.shader,original_fine.params)
	preload("res://campaign_fine_support.gd").bind(fine,parent)
	controller.view.detail_world.visible=true;controller.features.labels.visible=true;world.set_process(true);controller.set_process(true)
	var rect=d.rect;var visits=[]
	for side in 4:
		var p=rect.get_center()
		if side<2:p.y=rect.position.y+1000. if side==0 else rect.end.y-1000.
		else:p.x=rect.position.x+1000. if side==2 else rect.end.x-1000.
		var geo=controller.view.frame.local_to_geo(Vector3(p.x,0,p.y));world.comparison_camera={}
		preload("res://campaign_terrain_review.gd").apply(world,{"id":"edge-"+str(side),"pose":[geo.lon,geo.lat,14.,48.,[180.,0.,270.,90.][side]]})
		check(await ready(controller),"Closer perimeter side ready: "+str(side))
		for i in 15:await process_frame
		check(fine.data.get_region_count()==4,"Perimeter travel retains complete Etna source")
		check(not world.visible and not world.camera.current,"Perimeter travel stays native only")
		shot("edge-"+str(side));visits.append({"side":side,"lon":geo.lon,"lat":geo.lat,"distanceKm":14.,"grid":str(stream.grid)})
	for angle in [[8.,90.],[35.,0.],[48.,90.],[70.,180.],[25.,270.]]:
		world.comparison_camera={};preload("res://campaign_terrain_review.gd").apply(world,{"id":"orbit","pose":[15.11,37.7,22.,angle[0],angle[1]]})
		check(await ready(controller),"Etna orbit ready: "+str(angle))
		for i in 8:await process_frame
		check([fine.get_instance_id(),parent.get_instance_id(),controller.native_camera.get_instance_id()]==ids,"Orbit retains camera and fine/coarse owners")
		check(not world.visible and not world.camera.current,"Orbit cannot restore original rendering")
		shot("orbit-"+str(int(angle[0]))+"-"+str(int(angle[1])))
	result["perimeterVisits"]=visits;result["finalController"]=controller.snapshot();result["scope"]="Etna repair: source bytes, shared authority, matched camera GPU gap negative control, four closer perimeter sides and five orbit poses. Regional coastline/material visual parity and full gameplay contact remain open."
