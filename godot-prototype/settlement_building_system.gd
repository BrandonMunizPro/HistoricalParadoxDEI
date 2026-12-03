extends RefCounted
var actor_revision=preload("res://terrain_campaign_owner_revision.gd").new()
func source_revision():return -1 if preparing else actor_revision.revision()
## Live building-display adapter, owned by SettlementPopulation. No extra streamer.
const Model=preload("res://settlement_building_model.gd")
const Composer=preload("res://settlement_visual_composition.gd")
const Contact=preload("res://settlement_composition.gd")
const ART="res://assets/settlement-buildings/"
const SAVE="user://settlement-development-v1.json"
const Placement=preload("res://terrain_placement_bridge.gd")
var surface_revision=0
var world
var sampler
var model
var root:Node3D
var assets={}
var far_assets={}
var roman_resources={}
var sites={}
var sockets={}
var harbors={}
var displays={}
var plans={}
var reservations={}
var plot_overlay
var plot_overlay_id=""
var plot_overlay_index=-1
var plot_allocations={}
var active=true
var ready=false
var preparing=false
var dirty=true
var autosave=true
var placement_policy={"sampleSpacingM":5.,"maxGrade":.14,"maxReliefM":1.2,"clearanceM":4.}
var stats={"authoredMeshes":0,"groups":0,"instances":0,"landscapeDraws":0,"preparationMs":0,"rebuildMs":0.,"planCalls":0,"planCpuMs":0.,"maxPlanMs":0.,"rejections":{},"saveError":""}
func _init(owner,placement_sampler,private_session=false):
	world=owner;sampler=placement_sampler
	active=not OS.get_cmdline_user_args().has("--no-building-chains") and not OS.get_cmdline_user_args().has("--settlement-visual-slice")
	model=Model.new(world.read_json("data/settlement-building-chains.json"))
	for site in world.sites:
		if model.settlements.has(site.id):sites[site.id]=site
	root=Node3D.new();root.name="SettlementBuildingDisplays";world.add_child(root)
	world.set_meta("settlement_building_system",self)
	autosave=not private_session and not OS.get_cmdline_user_args().has("--building-test-no-save")
	if active and autosave and FileAccess.file_exists(SAVE):
		if not model.restore(FileAccess.get_file_as_string(SAVE)):stats.saveError=model.last_error
	model.changed.connect(state_changed)
func state_changed():
	dirty=true;plans.clear()
	for key in reservations.keys():
		var identity=key.split(":");var slot=model.slot_at(identity[0],int(identity[1]))
		if slot.is_empty() or (slot.node!=identity[2] and slot.queue.get("target","")!=identity[2]):reservations.erase(key)
	if not autosave:return
	var file=FileAccess.open(SAVE+".tmp",FileAccess.WRITE)
	if file==null:stats.saveError="Cannot write development save";return
	file.store_string(model.encode());file.close()
	var error=DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE+".tmp"),ProjectSettings.globalize_path(SAVE))
	stats.saveError="" if error==OK else "Cannot replace development save"
func prepare(tree):
	if not active or ready or preparing:return
	preparing=true;var started=Time.get_ticks_msec()
	for record in world.read_json("assets/settlement-buildings/geometry-manifest.json"):
		assets[record.name]=load(ART+record.name+".res")
	for record in world.read_json("assets/grain-farms/manifest.json").modules:
		assets[record.name]=load(record.near);far_assets[record.name]=load(record.far)
	for record in world.read_json("assets/roman-buildings/manifest.json").modules:
		# Catalog previews load their own scenes. Do not make every campaign pay
		# for unused visual studies during world startup.
		roman_resources[record.name]=record
	stats.authoredMeshes=assets.size()
	for id in sites:
		sampler.configure_sampling(sites[id],true);sockets[id]=[]
		var settlement=model.settlements[id]
		for i in settlement.slots.size():
			var anchor=settlement.definition.plotAnchorsM[i]
			sockets[id].append(Vector2(anchor[0],anchor[1])*.001)
		await allocate_grain_plot(id,tree)
		if settlement.definition.coastal:
			var state={"portLevel":1,"coastal":true,"fortificationLevel":0}
			var profile={"harborSearchM":5000,"assetPrefix":"roman_italic."}
			harbors[id]=Composer.harbor(state,profile,sampler.coast_candidates(sites[id],5000),Callable(sampler,"sample"),[],[],placement_policy)
		await tree.process_frame
	preparing=false;ready=true;stats.preparationMs=Time.get_ticks_msec()-started
	refresh();print("BUILDING_CHAINS_READY ",JSON.stringify(stats))
func allocated_bounds(id,index,anchor):
	var definition=model.settlements[id].definition;var yaw=deg_to_rad(definition.plotYawDegrees[index])
	var half=Vector2(definition.plotSizeM[0],definition.plotSizeM[1])*.0005
	var extent=Vector2(abs(cos(yaw))*half.x+abs(sin(yaw))*half.y,abs(sin(yaw))*half.x+abs(cos(yaw))*half.y)
	return Rect2(anchor-extent,extent*2.)
func allocate_grain_plot(id,tree):
	# Reserve the entire upgrade family's space on terrain once. Individual
	# buildings still ground independently; the farm does not migrate on upgrade.
	var preferred=sockets[id][1];var chunk=Time.get_ticks_usec();var chosen=false
	for attempt in 192:
		if Time.get_ticks_usec()-chunk>2500:await tree.process_frame;chunk=Time.get_ticks_usec()
		var candidate=preferred+Vector2(cos(attempt*2.39996),sin(attempt*2.39996))*.055*sqrt(float(attempt))
		# The legacy neutral core occupies roughly 330m from its anchor. Keep
		# the entire 100m farm plot outside it, including its corner radius.
		if candidate.length()<(.36 if model.settlements[id].definition.major else .41):continue
		var bounds=allocated_bounds(id,1,candidate).grow(.008);var conflict=false
		for index in sockets[id].size():
			if index==1 or model.slot_context(model.settlements[id],index)=="shore":continue
			if bounds.intersects(allocated_bounds(id,index,sockets[id][index])):conflict=true;break
		if conflict:continue
		var valid=true
		for point in [bounds.position,bounds.end,Vector2(bounds.end.x,bounds.position.y),Vector2(bounds.position.x,bounds.end.y)]:
			if not sampler.sample(point).land:valid=false;break
		if not valid:continue
		for node_id in ["agriculture_1","grain_2","grain_3","grain_4"]:
			var node=model.nodes[node_id]
			for part in node.display:
				if not transform_part(id,1,node,part,candidate).valid:valid=false;break
			if not valid:break
		if valid:
			sockets[id][1]=candidate;chosen=true;break
	plot_allocations[id]={"grainCompatible":chosen,"anchorM":[sockets[id][1].x*1000,sockets[id][1].y*1000],"plotSizeM":[100,100]}
func load_building_mesh(mesh_name):
	if not assets.has(mesh_name) and roman_resources.has(mesh_name):
		assets[mesh_name]=load(roman_resources[mesh_name].near)
		far_assets[mesh_name]=load(roman_resources[mesh_name].far)
		stats.authoredMeshes=assets.size()
	return assets.get(mesh_name)
func transform_part(id,index,node,part,anchor):
	var offset=Vector2(part.offsetM[0],part.offsetM[1])*.001
	var plot_yaw=deg_to_rad(model.settlements[id].definition.plotYawDegrees[index])
	var position=anchor+Composer.rotate(offset,plot_yaw);var angle=deg_to_rad(part.yawDegrees)+plot_yaw
	if node.context=="shore":
		var harbor=harbors.get(id,{})
		if not harbor.get("valid",false):return {"valid":false,"reason":"No validated shoreline and land approach"}
		position=harbor.shore+harbor.tangent*offset.x+harbor.water*offset.y
		angle=deg_to_rad(part.yawDegrees)+atan2(harbor.water.x,harbor.water.y)
	var mesh=load_building_mesh(part.mesh)
	if mesh==null:return {"valid":false,"reason":"Building mesh is unavailable"}
	var bounds=mesh.get_aabb();var footprint=Vector2(bounds.size.x,bounds.size.z)
	var record={"position":position,"angle":angle,"footprint":footprint}
	var ground={"valid":true,"low":-.004}
	if part.mesh!="dock":ground=Contact.contact(record,Callable(sampler,"sample"),placement_policy)
	if not ground.valid:return ground
	var center=world.project(sites[id].lon,sites[id].lat);var basis=Basis(Vector3.UP,angle)
	var origin=center+Vector3(position.x,ground.low,position.y)-basis*Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)
	return {"valid":true,"mesh":part.mesh,"transform":Transform3D(basis,origin),"bounds":Contact.bounds(record).grow(.004),"position":position,"worldCenter":center+Vector3(position.x,0,position.y),"footprint":footprint,"angle":angle,"baseOffset":-bounds.position.y,"domain":"water" if part.mesh=="dock" else "land"}
func plot_contains(id,index,point,shore=false):
	if shore:
		var harbor=harbors.get(id,{})
		if not harbor.get("valid",false):return false
		var offset=point-harbor.shore;var local=Vector2(offset.dot(harbor.tangent),offset.dot(harbor.water))
		return Rect2(Vector2(-.075,-.080),Vector2(.1,.1)).grow(.00001).has_point(local)
	var record=model.settlements[id].definition;var local=Composer.rotate(point-sockets[id][index],-deg_to_rad(record.plotYawDegrees[index]))
	var half=Vector2(record.plotSizeM[0],record.plotSizeM[1])*.0005
	return Rect2(-half,half*2.).grow(.00001).has_point(local)
func landscape_fits(id,index,node,anchor):
	if not node.has("landscape"):return true
	var yaw=deg_to_rad(model.settlements[id].definition.plotYawDegrees[index])
	var landscape=node.landscape;var areas=landscape.fields.duplicate();areas.append(landscape.yard);areas.append({"centerM":[0,0],"sizeM":[94,94]})
	var r=landscape.threshing.radiusM;areas.append({"centerM":landscape.threshing.centerM,"sizeM":[r*2,r*2]})
	for area in areas:
		var center=Vector2(area.centerM[0],area.centerM[1])*.001;var size=Vector2(area.sizeM[0],area.sizeM[1])*.001
		for corner in [Vector2(-.5,-.5),Vector2(.5,-.5),Vector2(.5,.5),Vector2(-.5,.5)]:
			var point=anchor+Composer.rotate(center+Composer.rotate(corner*size,deg_to_rad(area.get("rotationDegrees",0.))),yaw)
			if not plot_contains(id,index,point):return false
	return true
func plan(id,index,node_id):
	var key=id+":"+str(index)+":"+node_id
	if plans.has(key):return plans[key]
	var started=Time.get_ticks_usec();stats.planCalls+=1
	sampler.configure_sampling(sites[id],true);var node=model.nodes[node_id];var anchor=displays.get(id,{}).get(index,{}).get("anchor",sockets[id][index]);var result={"valid":false,"reason":"No valid terrain socket","parts":[]}
	var occupied=[]
	for prior in displays.get(id,{}):
		if prior==index:continue
		for part in displays[id][prior].get("parts",[]):occupied.append(part.bounds)
	var attempts=1 if node.context=="shore" else 81
	for attempt in attempts:
		# Search the actual terrain around the district, rather than accepting
		# an unsafe foundation or rejecting an entire hilly city after 67 metres.
		var spread=.0007
		var point=anchor+Vector2(cos(attempt*2.39996),sin(attempt*2.39996))*spread*sqrt(float(attempt))
		if not landscape_fits(id,index,node,point):result.reason="Landscape exceeds allocated slot plot";continue
		var parts=[];var valid=true
		for part in node.display:
			var placed=transform_part(id,index,node,part,point)
			if not placed.valid:valid=false;result.reason=placed.get("reason","Terrain unavailable");break
			for corner in [Vector2(-.5,-.5),Vector2(.5,-.5),Vector2(.5,.5),Vector2(-.5,.5)]:
				if not plot_contains(id,index,placed.position+Composer.rotate(corner*placed.footprint,placed.angle),node.context=="shore"):valid=false;result.reason="Building exceeds allocated slot plot";break
			if not valid:break
			for reserved in occupied:
				if placed.bounds.intersects(reserved):valid=false;result.reason="District overlaps an occupied socket";break
			if not valid:break
			parts.append(placed)
		if valid:
			result={"valid":true,"reason":"","parts":parts,"anchor":point};break
	plans[key]=result
	var elapsed=(Time.get_ticks_usec()-started)/1000.;stats.planCpuMs+=elapsed;stats.maxPlanMs=max(stats.maxPlanMs,elapsed)
	return result
func reason(id,index,node_id):
	if not active:return "Settlement building system unavailable"
	if not ready:return "Preparing building assets and terrain sockets"
	var error=model.availability(id,index,node_id)
	if error!="":return error
	if index==1 and model.nodes[node_id].has("landscape") and not plot_allocations.get(id,{}).get("grainCompatible",false):return "No terrain-compatible plot for the full grain chain"
	return plan(id,index,node_id).reason
func construct(id,index,node_id):
	var error=reason(id,index,node_id)
	if error!="":model.last_error=error;return false
	var reserved=plan(id,index,node_id)
	if not model.construct(id,index,node_id):return false
	reservations[id+":"+str(index)+":"+node_id]=reserved
	return true
func refresh():
	actor_revision.begin()
	_refresh_owned()
	actor_revision.end()
func _refresh_owned():
	if not ready:return
	var started=Time.get_ticks_usec();stats.groups=0;stats.instances=0;stats.landscapeDraws=0
	for id in sites:
		if not displays.has(id):displays[id]={}
		for slot in model.settlements[id].slots:
			var previous=displays[id].get(slot.index,{})
			if previous.get("building","")==slot.node:continue
			if slot.node=="":
				if previous.get("node")!=null:actor_revision.retire(previous.node)
				displays[id].erase(slot.index);continue
			var reservation=id+":"+str(slot.index)+":"+slot.node
			var result=reservations.get(reservation)
			if result==null:result=plan(id,slot.index,slot.node)
			if not result.valid:
				stats.rejections[id+":"+str(slot.index)]=result.reason
				print("BUILDING_DISPLAY_REJECTED ",sites[id].key," ",slot.node," ",result.reason);continue
			var container=Node3D.new();container.name="Building_"+slot.node;root.add_child(container)
			var groups={};var rendered_groups=[]
			for part in result.parts:
				if not groups.has(part.mesh):groups[part.mesh]=[]
				groups[part.mesh].append(part)
			for mesh_name in groups:
				var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=assets[mesh_name];mm.instance_count=groups[mesh_name].size()
				for i in mm.instance_count:mm.set_instance_transform(i,groups[mesh_name][i].transform)
				var child=MultiMeshInstance3D.new();child.multimesh=mm;container.add_child(child)
				var published=[]
				for part in groups[mesh_name]:published.append(part.transform)
				rendered_groups.append({"node":child,"parts":groups[mesh_name],"publishedTransforms":published})
			var point=world.project(sites[id].lon,sites[id].lat);var anchor=result.get("anchor",Vector2.ZERO)
			if model.nodes[slot.node].context=="shore":anchor=harbors[id].shore
			var environment=null
			if model.nodes[slot.node].has("landscape"):
				environment=preload("res://grain_farm_environment.gd").new();container.add_child(environment)
				environment.setup(world,point+Vector3(anchor.x,0,anchor.y),deg_to_rad(model.settlements[id].definition.plotYawDegrees[slot.index]),model.nodes[slot.node].landscape,actor_revision)
			elif model.nodes[slot.node].has("district"):
				environment=preload("res://roman_district_environment.gd").new();container.add_child(environment)
				environment.setup(world,point+Vector3(anchor.x,0,anchor.y),deg_to_rad(model.settlements[id].definition.plotYawDegrees[slot.index]),model.nodes[slot.node].district,actor_revision)
			var label=Label3D.new();label.text=model.nodes[slot.node].name;label.billboard=BaseMaterial3D.BILLBOARD_ENABLED;label.font_size=24;label.pixel_size=.00006
			var geo=world.unproject(point+Vector3(anchor.x,0,anchor.y));label.position=point+Vector3(anchor.x,world.elevation(geo.x,geo.y)+.025,anchor.y);container.add_child(label)
			displays[id][slot.index]={"building":slot.node,"node":container,"parts":result.parts,"groups":rendered_groups,"label":label,"anchor":anchor,"environment":environment}
			if previous.get("node")!=null:actor_revision.retire(previous.node)
			reservations.erase(reservation)
			stats.rejections.erase(id+":"+str(slot.index))
		for display in displays[id].values():
			if display.get("environment")!=null:display.environment.update_surface()
			stats.instances+=display.parts.size()
			stats.groups+=display.groups.size()
			if display.get("environment")!=null:stats.landscapeDraws+=display.environment.statistics.surfaceDraws+display.environment.fence_nodes.size()
	dirty=false;stats.rebuildMs=(Time.get_ticks_usec()-started)/1000.
func rendered_floor(part):
	if part.domain=="water":return -.004
	if world.has_method("guard_native_footprint"):
		var guarded=world.guard_native_footprint(part.worldCenter,part.footprint,-part.angle)
		if guarded.status!="legacy":return guarded.minimum_metres*.001 if guarded.status=="ready" else NAN
	var low=INF;var center=part.worldCenter
	for offset in [Vector2.ZERO,Vector2(-.5,-.5),Vector2(.5,-.5),Vector2(.5,.5),Vector2(-.5,.5)]:
		var local=Composer.rotate(offset*part.footprint,part.angle)
		var point=center+Vector3(local.x,0,local.y);var geo=world.unproject(point)
		var height=Placement.height(world,geo.x,geo.y,Callable(self,"legacy_floor_sample").bind(point))
		if not is_finite(height):return NAN
		low=min(low,height)
	return low
func legacy_floor_sample(point):
	var geo=world.unproject(point);var height=world.elevation(geo.x,geo.y)
	if world.coastal_focus!=null:
		var coast=sampler.placement_coast_sample(geo,Vector2(point.x,point.z))
		if coast!=null:height=world.coastal_focus.profile_sample_height(coast)
	return {"height":height}
func sync_surface_revision():
	var current=Placement.revision(world)
	if current==surface_revision:return
	surface_revision=current;plans.clear();dirty=true
func tick():
	sync_surface_revision()
	if not active:return
	if not ready:
		if not preparing:prepare(world.get_tree())
		return
	if dirty:refresh()
	for id in displays:
		for display in displays[id].values():
			if display.get("environment")!=null:display.environment.update_surface()
			# Terrain detail/reveal can change after startup. Follow the rendered
			# surface without rebuilding buildings or waiting for a camera reload.
			for group in display.groups:
				if far_assets.has(group.parts[0].mesh):actor_revision.set_property(group.node.multimesh,"mesh",far_assets[group.parts[0].mesh] if world.distance>=3. else assets[group.parts[0].mesh])
				var surface_ready=true
				for i in group.parts.size():
					var part=group.parts[i];var transform=part.transform
					var floor_height=rendered_floor(part)
					if not is_finite(floor_height):surface_ready=false;break
					transform.origin.y=floor_height+part.baseOffset
					if group.publishedTransforms[i]!=transform:
						actor_revision.changed();group.node.multimesh.set_instance_transform(i,transform);group.publishedTransforms[i]=transform
				group.node.set_meta("surface_ready",surface_ready)
			for child in display.node.get_children():
				if child is MultiMeshInstance3D:
					actor_revision.set_property(child,"visible",world.distance<80. and child.get_meta("surface_ready",true))
					actor_revision.set_property(child,"cast_shadow",GeometryInstance3D.SHADOW_CASTING_SETTING_ON if world.distance<3 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
			var port=model.nodes[display.building].context=="shore"
			actor_revision.set_property(display.label,"visible",(world.distance<25. or port) and not display.parts.is_empty())
			actor_revision.set_property(display.label,"text","Harbor" if port and world.distance>=25. else model.nodes[display.building].name)
			actor_revision.set_property(display.label,"pixel_size",max(.00004,world.distance*.00010) if port and world.distance>=25. else clamp(world.distance*.00004,.00004,.0008))
func focus_slot(id,index):
	var anchor=displays.get(id,{}).get(index,{}).get("anchor",sockets[id][index]);var site=sites[id]
	var point=world.project(site.lon,site.lat)+Vector3(anchor.x,0,anchor.y)
	world.focus=world.unproject(point);world.goal_focus=world.focus;world.distance=.20;world.goal_distance=.20;world.pitch=42.;world.yaw=0.;world.queue_tiles()
	world.set_meta("settlement_inspection",{"focus":world.focus})
func leave_inspection():
	if world.has_meta("settlement_inspection"):world.remove_meta("settlement_inspection")
	world.goal_distance=max(3.,float(world.visual_settings.camera.minimum_distance_km))
func plot_corners(id,index):
	var result=[];var record=model.settlements[id].definition
	if model.slot_context(model.settlements[id],index)=="shore" and harbors.get(id,{}).get("valid",false):
		var harbor=harbors[id]
		for q in [Vector2(-.075,-.080),Vector2(.025,-.080),Vector2(.025,.020),Vector2(-.075,.020)]:result.append(harbor.shore+harbor.tangent*q.x+harbor.water*q.y)
	else:
		for q in [Vector2(-.05,-.05),Vector2(.05,-.05),Vector2(.05,.05),Vector2(-.05,.05)]:result.append(sockets[id][index]+Composer.rotate(q,deg_to_rad(record.plotYawDegrees[index])))
	return result
func show_plots(id,index):
	actor_revision.begin()
	_show_plots_owned(id,index)
	actor_revision.end()
func _show_plots_owned(id,index):
	if not ready:return
	if is_instance_valid(plot_overlay):
		actor_revision.retire(plot_overlay);plot_overlay=null
		if plot_overlay_id==id and plot_overlay_index==index:plot_overlay_id="";plot_overlay_index=-1;return
	plot_overlay_id=id;plot_overlay_index=index
	var material=StandardMaterial3D.new();material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;material.vertex_color_use_as_albedo=true;material.no_depth_test=true
	var mesh=ImmediateMesh.new();mesh.surface_begin(Mesh.PRIMITIVE_LINES,material);var center=world.project(sites[id].lon,sites[id].lat)
	for slot in model.settlements[id].slots:
		var corners=plot_corners(id,slot.index);var color=Color("eec85c") if slot.index==index else (Color("a96955") if slot.locked else Color("d5c4a1"))
		for edge in 4:
			var a=corners[edge];var b=corners[(edge+1)%4]
			for i in 20:
				for point in [a.lerp(b,float(i)/20.),a.lerp(b,float(i+1)/20.)]:
					var position=center+Vector3(point.x,0,point.y);var geo=world.unproject(position);position.y=world.elevation(geo.x,geo.y)+.001
					mesh.surface_set_color(color);mesh.surface_add_vertex(position)
	mesh.surface_end();plot_overlay=MeshInstance3D.new();plot_overlay.mesh=mesh;plot_overlay.name="AllocatedSettlementPlots";root.add_child(plot_overlay)
