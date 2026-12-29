extends RefCounted
## Preserve POC label identities/eligibility using the visible native camera.
var owner
var towns=[]
var active=false
func _init(renderer):owner=renderer
func tick():
	if owner.area_id!="sicily" or not owner.presented:
		for item in towns:item.node.visible=false
		if active:
			for item in owner.features.approved:
				item.node.fixed_size=true;item.node.pixel_size=.001;item.node.font_size=22;item.node.outline_size=5
		active=false;return
	active=true
	if towns.is_empty():
		for record in owner.view.marker_records:
			if record.approved:continue
			var label=Label3D.new();label.text="R "+String.chr(183)+" "+record.name
			label.font_size=34;label.outline_size=8;label.modulate=Color("d6d0b1");label.outline_modulate=Color("243438")
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED;label.no_depth_test=true
			label.set_meta("sourceRecord",record.duplicate(true));owner.features.labels.add_child(label)
			towns.append({"node":label,"record":record})
	var occupied=[];var distance=owner.world.distance;var camera=owner.native_camera
	var size=owner.viewport.size;var ui=owner.world.campaign_ui
	for item in owner.features.approved:
		var label=item.node;var site=item.source.site
		label.fixed_size=false;label.font_size=item.source.label.font_size;label.outline_size=item.source.label.outline_size
		label.outline_modulate=item.source.label.outline_modulate;label.pixel_size=maxf(.0003,distance*.00025)*1000.
		var sample=owner.private_authority.sample_surface(site.lon,site.lat)
		if sample.status!="ready":label.visible=false;continue
		label.position=owner.owner_frame.geo_to_local(site.lon,site.lat,sample.elevation_metres+maxf(15.,distance*2.))
		var focus=owner.owner_frame.geo_to_local(owner.world.focus.x,owner.world.focus.y,owner.world.target.y*1000.)
		var screen=camera.unproject_position(label.position)
		label.visible=(distance>8. or label.position.distance_to(focus)<distance*1200.) and not camera.is_position_behind(label.position)
		label.visible=label.visible and Rect2(Vector2(20,20),Vector2(size)-Vector2(40,40)).has_point(screen) and not ui.obscures_marker(screen)
		if owner.world.political_map!=null:label.visible=label.visible and owner.world.political_map.marker_allowed(site)
		var rect=Rect2(screen-Vector2(38,10),Vector2(90,25))
		for other in occupied:
			if rect.intersects(other):label.visible=false;break
		if label.visible:occupied.append(rect)
	var count=0
	for item in towns:
		var label=item.node;var record=item.record;var sample=owner.private_authority.sample_surface(record.lon,record.lat)
		label.visible=false
		if sample.status!="ready" or sample.land_or_water!="land":continue
		label.position=owner.owner_frame.geo_to_local(record.lon,record.lat,sample.elevation_metres+distance*1.8)
		label.pixel_size=maxf(.0003,distance*.00017)*1000.
		var screen=camera.unproject_position(label.position);var rect=Rect2(screen-Vector2(55,12),Vector2(130,28))
		label.visible=distance<400. and count<24 and not camera.is_position_behind(label.position) and Rect2(Vector2(20,20),Vector2(size)-Vector2(40,40)).has_point(screen) and not ui.obscures_marker(screen)
		if owner.world.political_map!=null:label.visible=label.visible and owner.world.political_map.weight_at(distance)<1.
		for other in occupied:
			if other.intersects(rect):label.visible=false;break
		if label.visible:count+=1;occupied.append(rect)
