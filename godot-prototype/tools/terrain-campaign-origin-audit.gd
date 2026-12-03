extends SceneTree
## Actual legacy campaign frame transaction. No native terrain publication.
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func roma_contact_records(node):
	var records=[]
	if node==null:return records
	if node.has_meta("contacts"):records.append_array(node.get_meta("contacts"))
	for child in node.get_children():records.append_array(roma_contact_records(child))
	return records
func displaced_runtime_mesh(original,offset_km):
	var storage=original.get("_surfaces").duplicate(true)
	for item in storage:
		var format=int(item.format);var count=int(item.vertex_count)
		if (format&Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)!=0:return null
		var stride=RenderingServer.mesh_surface_get_format_vertex_stride(format,count);var offset=RenderingServer.mesh_surface_get_format_offset(format,count,Mesh.ARRAY_VERTEX)
		if stride!=12:return null
		var data:PackedByteArray=item.vertex_data.duplicate()
		for i in count:data.encode_float(offset+i*stride+4,data.decode_float(offset+i*stride+4)+offset_km)
		item.vertex_data=data;item.aabb.position.y+=offset_km
	var mesh=ArrayMesh.new();mesh.set("_surfaces",storage);return mesh
func audit_automatic_boundary(world,compositor,stage,roma,classifier,source_version,native_version,output_dir):
	var source=world.resident["roma-local"].node;var original=source.mesh;var terrain=compositor.view.terrain;var point=Vector3(384,0,0);var height=terrain.data.get_height(point)
	var baseline=stage.surface.source_index.sample(Vector3(600,0,0));var first=displaced_runtime_mesh(original,.00001);var newest=displaced_runtime_mesh(original,.00002)
	if first==null or newest==null:return {"completed":false,"reason":"Source fixture layout unsupported"}
	var city=world.settlements.roma_visual
	var blueprint=func():return {"root":world.settlements.nodes.get(roma.id),"contacts":roma_contact_records(world.settlements.nodes.get(roma.id)),"center_floor":city.landscape.enabled,"skirt_mesh":city.terrain_meshes[1].mesh,"wall_mesh":city.landscape.assets[0].mesh,"center":city.center,"source_height":Callable(city,"ground"),"wall_height":city.landscape.settings.wall_height_km}
	var factory=func():return {"boundary":stage.surface,"boundary_stage":stage,"boundary_source":func():return world.resident["roma-local"].node,"blueprint":blueprint,"source_version":source_version,"native_version":native_version,"land":Callable(classifier,"classify"),"hidden":[compositor.actors.root,stage.root,compositor.coast_stage.root],"output_dir":output_dir.path_join("automatic-boundary"),"policy":"focus-window-48"}
	check(compositor.enable_private_contact_requests(factory),"Automatic boundary/contact pipeline retains one source specification")
	var requests=compositor.private_contact_requests
	source.mesh=first;compositor.notify_actor_change("roma-ground","Actual source replacement 10 mm");compositor.advance_private_contact_requests()
	check(requests.running and compositor.private_boundary_restager!=null and compositor.private_boundary_restager.phase=="prepared","Actual stale source starts automatic parent boundary preparation")
	source.mesh=newest;compositor.notify_actor_change("roma-ground","Superseding actual source replacement 20 mm")
	check(requests.serial==2 and requests.pending and compositor.private_boundary_restager.cancelled,"New source geometry supersedes prepared parent while preserving request specification")
	var edited=false;var deadline=Time.get_ticks_msec()+360000
	while requests.running or requests.pending:
		if not edited and requests.serial==2 and compositor.private_restager!=null and compositor.private_restager.busy and compositor.private_restager.phase=="certifying":
			edited=true;terrain.data.set_height(point,height+.25);terrain.data.update_maps(Terrain3DRegion.TYPE_HEIGHT);compositor.view.surface_authority.regions["roma-preview"].terrain_revision+=1
			compositor.notify_actor_change("native-height","Actual native edit supersedes contact capture")
			check(requests.pending and compositor.private_restager.cancelled and requests.serial==3,"Native edit during capture cancels contacts and queues fresh parent regeneration")
		if Time.get_ticks_msec()>deadline:requests.stop()
		await process_frame;RenderingServer.force_draw();compositor.advance_private_contact_requests()
	var edited_snapshot=requests.snapshot()
	check(edited and requests.phase=="ready" and requests.attempts==3 and requests.boundary_attempts==3 and requests.records.size()==3,"Superseded parent and capture drain before one latest combined generation publishes")
	check(requests.records.size()==3 and requests.records[0].worker.phase=="not_started" and not requests.records[1].succeeded and requests.records[2].succeeded,"Stale parent never starts contacts and stale capture never publishes")
	var sample=stage.surface.source_index.sample(Vector3(600,0,0));var shift=sample.height-baseline.height if sample.ready and baseline.ready else INF
	check(shift>.017 and shift<.023 and abs(terrain.data.get_height(point)-height-.25)<.00001 and compositor.private_contacts.current(),"Latest ready generation reflects actual 20 mm source and 25 cm native edits")
	# Restore both actual inputs, then let the same saved loop regenerate them.
	source.mesh=original;terrain.data.set_height(point,height);terrain.data.update_maps(Terrain3DRegion.TYPE_HEIGHT);compositor.view.surface_authority.regions["roma-preview"].terrain_revision+=1
	compositor.notify_actor_change("restore-inputs","Original source/native inputs restored");compositor.advance_private_contact_requests();deadline=Time.get_ticks_msec()+240000
	while requests.running or requests.pending:
		if Time.get_ticks_msec()>deadline:requests.stop()
		await process_frame;RenderingServer.force_draw();compositor.advance_private_contact_requests()
	var final_snapshot=requests.snapshot();var ready=requests.phase=="ready" and compositor.private_contacts.current()
	check(ready and requests.serial==4 and requests.attempts==4 and requests.boundary_attempts==4,"Original inputs automatically regenerate through the same request loop")
	check(source.mesh==original and terrain.data.get_height(point)==height and compositor.actors.sources_current(),"Original mesh identity, height and fresh source actor snapshot restore")
	var generation=compositor.private_contacts.generation
	check(generation==3,"Only edited-latest and restored-latest contact generations publish")
	return {"completed":ready and edited,"editedRequests":edited_snapshot,"finalRequests":final_snapshot,"sourceHeightShiftMetres":shift,"sourceMeshRestored":source.mesh==original,"nativeHeightRestored":terrain.data.get_height(point)==height,"finalGeneration":generation,"eligibleForPublication":false}
func audit_boundary_regeneration(world,compositor,stage,roma,classifier,source_version,native_version,output_dir):
	var source=world.resident["roma-local"].node;var original_mesh=source.mesh;var previous_surface=stage.surface
	var terrain=compositor.view.terrain;var point=Vector3(384,0,0);var original_height=terrain.data.get_height(point)
	var source_sample=previous_surface.source_index.sample(Vector3(600,0,0));var storage=original_mesh.get("_surfaces").duplicate(true)
	for item in storage:
		var format=int(item.format);var count=int(item.vertex_count)
		if (format&Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)!=0:return {"completed":false,"reason":"Compressed source position fixture unsupported"}
		var stride=RenderingServer.mesh_surface_get_format_vertex_stride(format,count);var offset=RenderingServer.mesh_surface_get_format_offset(format,count,Mesh.ARRAY_VERTEX)
		if stride!=12:return {"completed":false,"reason":"Source fixture requires 3D position stride"}
		var data:PackedByteArray=item.vertex_data.duplicate()
		for i in count:data.encode_float(offset+i*stride+4,data.decode_float(offset+i*stride+4)+.00001)
		item.vertex_data=data;item.aabb.position.y+=.00001
	var changed_mesh=ArrayMesh.new();changed_mesh.set("_surfaces",storage);source.mesh=changed_mesh
	compositor.notify_actor_change("roma-ground","Actual temporary source mesh replacement")
	check(not previous_surface.is_ready() and compositor.private_contacts.sample_placement_surface(roma.lon,roma.lat).status=="unavailable","Actual source mesh replacement invalidates old boundary and contacts")
	# First prepare is deliberately cancelled, without replacing the active facade.
	compositor.regenerate_private_boundary(stage,source,native_version,source_version)
	compositor.private_boundary_restager.cancel("Audit cancelled prepared boundary")
	check(not compositor.discard_stage(),"Boundary preparation blocks teardown until its asynchronous checkpoint drains")
	while compositor.private_boundary_restager.busy:await process_frame;RenderingServer.force_draw()
	var cancelled=compositor.private_boundary_restager.snapshot()
	check(cancelled.phase=="cancelled" and stage.surface==previous_surface and not compositor.actors.root.visible,"Cancelled boundary preparation never adopts stale geometry")
	var replaced=await compositor.regenerate_private_boundary(stage,source,native_version,source_version)
	check(replaced and stage.current() and stage.surface!=previous_surface and stage.surface.source_mesh==changed_mesh,"Fresh boundary adopts actual replacement source geometry")
	var shifted=stage.surface.source_index.sample(Vector3(600,0,0));var shift=(shifted.height-source_sample.height) if shifted.ready and source_sample.ready else INF
	check(shift>.008 and shift<.012,"Regenerated legacy query domain reflects the actual 10 mm source displacement")
	var city=world.settlements.roma_visual
	var blueprint=func():return {"root":world.settlements.nodes.get(roma.id),"contacts":roma_contact_records(world.settlements.nodes.get(roma.id)),"center_floor":city.landscape.enabled,"skirt_mesh":city.terrain_meshes[1].mesh,"wall_mesh":city.landscape.assets[0].mesh,"center":city.center,"source_height":Callable(city,"ground"),"wall_height":city.landscape.settings.wall_height_km}
	var factory=func():return {"boundary":stage.surface,"blueprint":blueprint,"source_version":source_version,"native_version":native_version,"land":Callable(classifier,"classify"),"hidden":[compositor.actors.root,stage.root,compositor.coast_stage.root],"output_dir":output_dir.path_join("source-replacement-contacts"),"policy":"focus-window-48"}
	var source_contacts_ready=false;var source_requests={}
	if replaced:
		check(compositor.enable_private_contact_requests(factory),"Fresh boundary reconnects source-notification contact loop")
		compositor.notify_actor_change("roma-ground","Fresh source boundary ready")
		compositor.advance_private_contact_requests()
		while compositor.private_contact_requests.running or compositor.private_contact_requests.pending:
			await process_frame;RenderingServer.force_draw();compositor.advance_private_contact_requests()
		source_requests=compositor.private_contact_requests.snapshot();source_contacts_ready=source_requests.phase=="ready" and compositor.private_contacts.current()
		check(source_contacts_ready,"Actual source replacement completes fresh certified actor/contact rebuild")
	# Retire the new contacts before exercising a real native data edit.
	compositor.notify_actor_change("native-height","Actual in-memory height edit")
	if compositor.private_contact_requests!=null:compositor.private_contact_requests.stop();compositor.private_contact_requests=null
	if compositor.private_restager!=null:compositor.private_restager.close();compositor.private_restager=null
	terrain.data.set_height(point,original_height+.25);terrain.data.update_maps(Terrain3DRegion.TYPE_HEIGHT)
	compositor.view.surface_authority.regions["roma-preview"].terrain_revision+=1
	var native_rebuilt=await compositor.regenerate_private_boundary(stage,source,native_version,source_version)
	check(native_rebuilt and stage.current(),"Actual native height edit regenerates boundary at its new native epoch")
	var terrain_dir=output_dir.path_join("native-height-edit");DirAccess.make_dir_recursive_absolute(terrain_dir)
	var provider=preload("res://terrain_native_triangle_provider.gd").new();var prepared=provider.prepare(terrain,world.terrain_surface_authority.frame,stage.surface.inner,native_version,source_version,Callable(classifier,"classify"),"focus-window-48")
	var proof={"completed":false}
	if prepared:proof=await preload("res://terrain_native_triangle_raster.gd").new().certify(compositor.view,compositor.viewport,provider,[compositor.actors.root,stage.root,compositor.coast_stage.root],terrain_dir)
	check(prepared and proof.get("completed",false) and abs(terrain.data.get_height(point)-original_height-.25)<.00001,"Fresh dense GPU proof includes actual edited native boundary vertex")
	provider.close()
	# Always restore original runtime resources before the final fresh generation.
	source.mesh=original_mesh;terrain.data.set_height(point,original_height);terrain.data.update_maps(Terrain3DRegion.TYPE_HEIGHT)
	compositor.view.surface_authority.regions["roma-preview"].terrain_revision+=1
	var restored_boundary=await compositor.regenerate_private_boundary(stage,source,native_version,source_version)
	check(restored_boundary and stage.current() and source.mesh==original_mesh and terrain.data.get_height(point)==original_height,"Original source mesh identity and native height restore before final boundary rebuild")
	var final_dir=output_dir.path_join("restored-contacts");DirAccess.make_dir_recursive_absolute(final_dir)
	var final_contacts=false
	if restored_boundary:final_contacts=await compositor.restage_private_contacts(stage.surface,blueprint,source_version,native_version,Callable(classifier,"classify"),[compositor.actors.root,stage.root,compositor.coast_stage.root],final_dir,"focus-window-48")
	check(final_contacts and compositor.private_contacts.current() and compositor.actors.sources_current(),"Restored original inputs receive fresh certified contacts and source actor snapshot")
	var generation=compositor.private_contacts.generation
	if compositor.private_restager!=null:check(compositor.private_restager.close(),"Final regenerated boundary releases certified query resources and support ownership")
	compositor.private_restager=null
	return {"completed":replaced and source_contacts_ready and native_rebuilt and proof.get("completed",false) and restored_boundary and final_contacts,"cancelled":cancelled,"sourceHeightShiftMetres":shift,"sourceRequests":source_requests,"nativeEditRaster":proof,"finalGeneration":generation,"sourceMeshRestored":source.mesh==original_mesh,"nativeHeightRestored":terrain.data.get_height(point)==original_height,"finalBoundary":compositor.private_boundary_restager.snapshot(),"eligibleForPublication":false}
func audit_contact_restage(world,compositor,stage,roma,classifier,source_version,native_version,hidden,output_dir,policy):
	var city=world.settlements.roma_visual
	var blueprint=func():return {"root":world.settlements.nodes.get(roma.id),"contacts":roma_contact_records(world.settlements.nodes.get(roma.id)),"center_floor":city.landscape.enabled,"skirt_mesh":city.terrain_meshes[1].mesh,"wall_mesh":city.landscape.assets[0].mesh,"center":city.center,"source_height":Callable(city,"ground"),"wall_height":city.landscape.settings.wall_height_km}
	var cancelled_dir=output_dir.path_join("cancelled-restage");DirAccess.make_dir_recursive_absolute(cancelled_dir)
	compositor.restage_private_contacts(stage.surface,blueprint,source_version,native_version,Callable(classifier,"classify"),hidden,cancelled_dir,policy)
	var requested=false;var deadline=Time.get_ticks_msec()+240000
	while compositor.private_restager.busy:
		if not requested and compositor.private_restager.phase=="certifying":
			requested=true;compositor.cancel_private_restage("Audit cancellation during native raster capture")
			check(not compositor.discard_stage(),"In-flight certification blocks teardown until renderer restoration drains")
		if Time.get_ticks_msec()>deadline:compositor.cancel_private_restage("Restage diagnostic deadline")
		await process_frame;RenderingServer.force_draw()
	var cancellation=compositor.private_restager.snapshot()
	check(requested and cancellation.phase=="cancelled" and compositor.private_contacts.sample_placement_surface(roma.lon,roma.lat).status=="unavailable" and not compositor.actors.root.visible,"Cancelled certification drains without publishing actors or queries")
	var directory=output_dir.path_join("fresh-restage");DirAccess.make_dir_recursive_absolute(directory)
	var previous=compositor.actors.get_instance_id()
	var rebuilt=false;var request_snapshot={}
	if "--contact-requests" in OS.get_cmdline_user_args():
		var specification=func():return {"boundary":stage.surface,"blueprint":blueprint,"source_version":source_version,"native_version":native_version,"land":Callable(classifier,"classify"),"hidden":hidden,"output_dir":output_dir.path_join("contact-requests"),"policy":policy}
		check(compositor.enable_private_contact_requests(specification),"Actual compositor enables opt-in private source-request loop")
		for i in 3:compositor.notify_actor_change("roma","Initial burst "+str(i))
		compositor.advance_private_contact_requests();var requests=compositor.private_contact_requests;var superseded=false;deadline=Time.get_ticks_msec()+300000
		while requests.running or requests.pending:
			if not superseded and compositor.private_restager.busy and compositor.private_restager.phase=="certifying":
				superseded=true
				for i in 3:compositor.notify_actor_change("roma","Superseding burst "+str(i))
				check(requests.attempts==1 and requests.pending and requests.running,"Superseding source burst cancels one running proof without overlapping work")
			if Time.get_ticks_msec()>deadline:requests.stop()
			await process_frame;RenderingServer.force_draw();compositor.advance_private_contact_requests()
		request_snapshot=requests.snapshot()
		check(superseded and requests.serial==6 and requests.attempts==2 and requests.records.size()==2,"Six real compositor notifications coalesce into exactly two restage attempts")
		check(requests.records.size()==2 and not requests.records[0].succeeded and requests.records[0].worker.phase=="cancelled" and requests.records[1].succeeded and requests.records[1].request==6,"Only latest requested generation publishes after stale proof drains")
		rebuilt=requests.phase=="ready" and compositor.private_contacts.current()
	else:rebuilt=await compositor.restage_private_contacts(stage.surface,blueprint,source_version,native_version,Callable(classifier,"classify"),hidden,directory,policy)
	check(rebuilt and compositor.actors.get_instance_id()!=previous and compositor.private_contacts.generation==2,"Worker atomically adopts fresh source actor snapshot and second contact generation")
	if rebuilt:
		check(compositor.private_contacts.current() and compositor.private_contacts.sample_placement_surface(roma.lon,roma.lat).status=="ready","Newly certified generation restores private query readiness")
		check(compositor.private_contacts.grounding.instance_count==121 and compositor.private_contacts.grounding.maximum_height_error()<.001,"Worker prepares all existing Roma floors under unchanged source policy")
		for support in compositor.private_contacts.supports:check(support.current() and support.maximum_height_error()<.001,"Worker prepares actual foundation/wall geometry against fresh composed surface")
		for i in 3:await process_frame;RenderingServer.force_draw()
		check(compositor.viewport.get_texture().get_image().save_png(directory.path_join("fresh-grounded-composed.png"))==OK,"Retain newly restaged full campaign composition")
	return {"cancelled":cancellation,"rebuilt":rebuilt,"worker":compositor.private_restager.snapshot(),"lifecycle":compositor.private_contacts.snapshot(),"requests":request_snapshot,"eligibleForPublication":false}
func audit_focus_window(world,compositor,stage,source,output_dir):
	var terrain=compositor.view.terrain;var camera=terrain.get_camera()
	var retained={"mesh":terrain.mesh_size,"process":terrain.process_mode,"target":terrain.get_clipmap_target(),"camera":camera.global_transform}
	var focus=Node3D.new();focus.name="PrivateVerifiedFocus";compositor.view.add_child(focus)
	terrain.mesh_size=48;terrain.set_clipmap_target(focus);terrain.process_mode=Node.PROCESS_MODE_ALWAYS
	for i in 8:await process_frame;RenderingServer.force_draw()
	terrain.process_mode=Node.PROCESS_MODE_DISABLED
	check(stage.current() and terrain.get_clipmap_target()==focus,"Full campaign private focus anchors original mesh 48 independently of view camera")
	var hidden=[compositor.actors.root,stage.root]
	if compositor.coast_stage!=null:hidden.append(compositor.coast_stage.root)
	var probe=preload("res://terrain_rendered_boundary_probe.gd").new()
	var edge_dir=output_dir.path_join("inner-edge");DirAccess.make_dir_recursive_absolute(edge_dir)
	var edge=await probe.measure(compositor.view,compositor.viewport,world.terrain_surface_authority.frame,source,stage.surface.inner,hidden,edge_dir,Callable(),Callable(stage.surface.index,"sample"))
	check(edge.get("completed",false) and edge.samples==3072 and edge.heightDifferenceMetres.maximum<.001,"Focus mesh 48 actual inner edge matches native-grid collar within 1 mm")
	var result=await audit_triangle_contacts(world,compositor,stage,output_dir,"focus-window-48")
	result["innerRenderedBoundary"]=edge
	terrain.set_clipmap_target(retained.target);terrain.mesh_size=retained.mesh;camera.global_transform=retained.camera;terrain.process_mode=Node.PROCESS_MODE_ALWAYS
	for i in 8:await process_frame;RenderingServer.force_draw()
	terrain.process_mode=retained.process;focus.free()
	var restored=stage.current() and terrain.mesh_size==retained.mesh and terrain.process_mode==retained.process and terrain.get_clipmap_target()==retained.target and terrain.get_camera()==camera and camera.global_transform==retained.camera
	check(restored,"Full campaign focus experiment restores original geometry target, mesh, camera and process mode")
	result["focusStateRestored"]=restored
	FileAccess.open(output_dir.path_join("focus-window-campaign.json"),FileAccess.WRITE).store_string(JSON.stringify(result,"  "))
	return result
func audit_triangle_contacts(world,compositor,stage,output_dir,geometry_policy="frozen-camera-256"):
	var service=world.terrain_surface_authority;var before=service.snapshot().duplicate(true)
	var original_native_queries=stage.surface.native_provider
	var original_boundary_surface=stage.surface
	var source_version=func():return world.native_campaign_actor_revision_status().revision
	var native_version=func():return compositor.view.surface_authority.regions["roma-preview"].terrain_revision
	var mask=preload("res://terrain_candidate_land_mask.gd").new()
	var mask_ready=mask.capture(world.regional_land,world.regional_manifest.bounds,compositor.view.surface_bounds,512.,{"path":"res://data/regional/land.png","sha256":FileAccess.get_sha256("res://data/regional/land.png"),"policySha256":FileAccess.get_sha256("res://world.gd")})
	var classifier=preload("res://terrain_tiber_land_classifier.gd").new();var land_ready=mask_ready and classifier.capture(mask,world.coastal_focus.catalog)
	check(land_ready,"Actual triangle-contact land/coast classification captures source policy")
	var provider=preload("res://terrain_native_triangle_provider.gd").new()
	var prepared=land_ready and provider.prepare(compositor.view.terrain,service.frame,stage.surface.inner,native_version,source_version,Callable(classifier,"classify"),geometry_policy)
	check(prepared,"Actual triangle contact authority prepares against frozen campaign geometry: "+provider.last_error)
	var result={"completed":false,"eligibleForPublication":false}
	if prepared:
		var hidden=[compositor.actors.root,stage.root]
		if compositor.coast_stage!=null:hidden.append(compositor.coast_stage.root)
		var raster=await preload("res://terrain_native_triangle_raster.gd").new().certify(compositor.view,compositor.viewport,provider,hidden,output_dir)
		check(raster.completed and stage.current(),"Full actual campaign interior certifies native triangle height/normal queries: "+JSON.stringify(raster))
		result["raster"]=raster
		if raster.completed:
			check(stage.surface.extend_legacy_query_coverage(Rect2(-1536,-1536,3072,3072)),"Explicit original Roma source query coverage includes unchanged outlying farm")
			check(stage.surface.bind_verified_native(provider,Callable(classifier,"classify")),"Verified native triangles and boundary ring bind as one private query surface")
			var context=preload("res://terrain_contact_candidate.gd").new()
			check(context.configure(service,stage.surface,compositor.view.surface_bounds,source_version,native_version),"Actual private contact context uses certified native/ring/source domains")
			var buildings=world.settlements.building_system;var roma
			for site in world.sites:
				if site.key=="roma":roma=site
			var contacts=[];var accepted=0;var rejected={};var tested=0
			for slot in buildings.displays.get(roma.id,{}):
				for part in buildings.displays[roma.id][slot].get("parts",[]):
					if part.get("domain","land")!="land":continue
					var contact=context.building_contact({"position":part.position,"angle":part.angle,"footprint":part.footprint},roma.lon,roma.lat,buildings.placement_policy);tested+=1
					if contact.valid:accepted+=1
					else:rejected[contact.get("reason","unknown")]=int(rejected.get(contact.get("reason","unknown"),0))+1
					contacts.append({"slot":slot,"mesh":part.mesh,"positionKm":[part.position.x,part.position.y],"valid":contact.valid,"reason":contact.get("reason","")})
			var chain_parts=tested;var roma_origin=world.project(roma.lon,roma.lat)
			var source_contacts=roma_contact_records(world.settlements.nodes.get(roma.id));var prepared_floors=[];var prepared_lows=[]
			for item in source_contacts:
				var position=Vector2(item.center.x-roma_origin.x,item.center.z-roma_origin.z)
				# Preserve Roma's existing conservative square support envelope.
				# Its visible mesh rotation/footprint and geographical position stay
				# unchanged; preserve its center-or-highest support mode +15 cm.
				var contact={"valid":true};var low=INF;var high=-INF;var center_height=0.
				var geo=service.frame.local_to_geo(service.frame.geo_to_local(roma.lon,roma.lat)+Vector3(position.x,0,position.y)*1000.)
				var coverage=context.footprint(geo.lon,geo.lat,Vector2.ONE*item.extent*2000.,0.,5.)
				if coverage.status!="ready":contact={"valid":false,"reason":"candidate_coverage"}
				if contact.valid:
					for offset in [Vector2.ZERO,Vector2(-1,-1)*item.extent,Vector2(1,-1)*item.extent,Vector2.ONE*item.extent,Vector2(-1,1)*item.extent]:
						var point=position+offset;var sample_geo=service.frame.local_to_geo(service.frame.geo_to_local(roma.lon,roma.lat)+Vector3(point.x,0,point.y)*1000.);var sampled=context.sample_placement_surface(sample_geo.lon,sample_geo.lat)
						if sampled.status!="ready" or not sampled.land:contact={"valid":false,"reason":"water_or_invalid_height"};break
						if offset==Vector2.ZERO:center_height=sampled.height
						low=minf(low,sampled.height);high=maxf(high,sampled.height)
					if contact.valid:contact["height"]=center_height if world.settlements.roma_visual.landscape.enabled else high;contact["reliefMetres"]=(high-low)*1000.
				prepared_floors.append(contact.get("height",NAN)*1000.+.15)
				prepared_lows.append(low*1000.)
				tested+=1
				if contact.valid:accepted+=1
				else:rejected[contact.get("reason","unknown")]=int(rejected.get(contact.get("reason","unknown"),0))+1
				contacts.append({"source":"existing-roma-visual-support","positionKm":[position.x,position.y],"footprintKm":[item.footprint.x,item.footprint.y],"angle":item.angle,"valid":contact.valid,"reason":contact.get("reason",""),"floorMode":"center" if world.settlements.roma_visual.landscape.enabled else "maximum_support","reliefMetres":contact.get("reliefMetres",0.),"floorHeightMetres":contact.get("height",0.)*1000.+.15})
			check(tested>0 and accepted>0,"Existing authored Roma land-building footprints are exercised without moving their source positions")
			var private_root=Node3D.new();private_root.visible=false;root.add_child(private_root)
			var farm=preload("res://grain_farm_environment.gd").new();private_root.add_child(farm);context.distance=world.distance
			var anchor=buildings.sockets[roma.id][1]
			farm.setup(context,world.project(roma.lon,roma.lat)+Vector3(anchor.x,0,anchor.y),deg_to_rad(buildings.model.settlements[roma.id].definition.plotYawDegrees[1]),buildings.model.nodes.agriculture_1.landscape.duplicate(true))
			var farm_ready=farm.visible and farm.crops.multimesh.instance_count>0
			check(farm_ready,"Existing authored Roma agriculture plot builds on certified triangle contacts")
			var crop_error=0.;var crop_count=0
			var crop_domains={"native":0,"boundary":0,"legacy":0}
			if farm_ready:
				for i in farm.crops.multimesh.instance_count:
					var crop=farm.crops.multimesh.get_instance_transform(i).origin;var geo=context.unproject(crop)
					var composed=stage.surface.sample_surface(geo.x,geo.y)
					if composed.status!="ready":crop_error=INF;break
					var crop_local=service.frame.geo_to_local(geo.x,geo.y);var domain=stage.surface.owner_local(Vector2(crop_local.x,crop_local.z));crop_domains[domain]+=1
					crop_error=maxf(crop_error,abs(crop.y-(composed.elevation_metres*.001-.00006))*1000.);crop_count+=1
			check(crop_count>0 and crop_error<.001,"All authored private crop buffers retain triangle contact and source offset within 1 mm")
			result.merge({"completed":true,"buildingPartsTested":tested,"buildingPartsAccepted":accepted,"buildingChainParts":chain_parts,"existingRomaVisualParts":source_contacts.size(),"buildingRejections":rejected,"buildingContacts":contacts,"farmReady":farm_ready,"farmCropCount":crop_count,"farmCropDomains":crop_domains,"farmAnchorMetres":[anchor.x*1000.,anchor.y*1000.],"farmCropHeightMaximumMetres":crop_error,"classification":classifier.binding(),"sourcePolicyFootprintsPrepared":rejected.is_empty() and farm_ready,"fullAuthoredContactAcceptance":false},true)
			var grounding=preload("res://terrain_actor_grounding_stage.gd").new()
			var grounded=grounding.prepare(compositor.actors,world.settlements.nodes.get(roma.id),source_contacts,prepared_floors,context) and grounding.commit()
			check(grounded,"All existing Roma supports apply to independent private actor buffers: "+grounding.last_error)
			var grounding_error=grounding.maximum_height_error()
			check(grounded and grounding.instance_count==source_contacts.size() and grounding_error<.001,"Every private Roma building floor agrees with prepared source policy within 1 mm")
			if grounded:
				var supports=[];var support_stats=[]
				if "--roma-support-contacts" in OS.get_cmdline_user_args():
					var city=world.settlements.roma_visual;var mesh_sources={}
					for record in compositor.actors.records.values():
						var source_node=record.source.get_ref()
						if source_node is MeshInstance3D and world.settlements.nodes[roma.id].is_ancestor_of(source_node):mesh_sources[source_node.mesh]=source_node
					var skirt=preload("res://terrain_roma_skirt_stage.gd").new()
					var skirt_source=mesh_sources.get(city.terrain_meshes[1].mesh) if city.terrain_meshes.size()>1 else null
					var skirts_ready=skirt.prepare(grounding,skirt_source,source_contacts,prepared_floors,prepared_lows) and skirt.commit()
					check(skirts_ready and skirt.maximum_height_error()<.001,"All original Roma foundation skirts match grounded floors and low support within 1 mm: "+skirt.last_error)
					if skirts_ready:supports.append(skirt);support_stats.append({"kind":"foundation-skirts","boxes":source_contacts.size(),"vertices":skirt.expected.size(),"maximumHeightErrorMetres":skirt.maximum_height_error()})
					var wall=preload("res://terrain_roma_skirt_stage.gd").new();var wall_source=mesh_sources.get(city.landscape.assets[0].mesh) if city.landscape.enabled and not city.landscape.assets.is_empty() else null
					var wall_ready=wall.prepare_wall(grounding,wall_source,city.center,Callable(city,"ground"),city.landscape.settings.wall_height_km) and wall.commit()
					check(wall_ready and wall.maximum_height_error()<.001,"Existing Roma landscape wall preserves authored height and joins composed terrain within 1 mm: "+wall.last_error)
					if wall_ready:supports.append(wall);support_stats.append({"kind":"landscape-wall","vertices":wall.expected.size(),"maximumHeightErrorMetres":wall.maximum_height_error()})
					check(city.landscape.enabled and not city.terrain_meshes[0].get("show",true),"Landscape roads remain original terrain-shader paint; hidden legacy street mesh is not promoted")
				for i in 3:await process_frame;RenderingServer.force_draw()
				check(grounding.current() and compositor.viewport.get_texture().get_image().save_png(output_dir.path_join("grounded-private-roma.png"))==OK,"Grounded private Roma composition retained while source buffers stay unchanged")
				if geometry_policy=="focus-window-48":
					var terrain=compositor.view.terrain;var camera=terrain.get_camera();var pose=camera.global_transform;var process_mode=terrain.process_mode
					var proofs=[];var baseline_cost=await boundary_geometry_cost(compositor.viewport)
					for position in [Vector3(1100,800,600),Vector3(0,350,400),Vector3(-500,2400,2800)]:
						camera.global_position=position;camera.look_at(Vector3.ZERO);terrain.process_mode=Node.PROCESS_MODE_ALWAYS
						for i in 8:await process_frame;RenderingServer.force_draw()
						terrain.process_mode=Node.PROCESS_MODE_DISABLED
						check(provider.is_ready() and context.current() and grounding.current(),"Campaign focus authority and grounded buildings stay current across camera orbit/zoom "+str(position))
						for support in supports:check(support.current() and support.maximum_height_error()<.001,"Private foundation/wall terrain support remains current after camera movement")
						var pose_dir=output_dir.path_join("view-pose-"+str(proofs.size()));DirAccess.make_dir_recursive_absolute(pose_dir)
						var cost=await boundary_geometry_cost(compositor.viewport)
						var fresh=preload("res://terrain_native_triangle_provider.gd").new()
						var fresh_ready=fresh.prepare(terrain,service.frame,stage.surface.inner,native_version,source_version,Callable(classifier,"classify"),geometry_policy)
						var proof={"completed":false}
						if fresh_ready:proof=await preload("res://terrain_native_triangle_raster.gd").new().certify(compositor.view,compositor.viewport,fresh,hidden,pose_dir)
						check(fresh_ready and proof.get("completed",false) and provider.is_ready() and grounding.maximum_height_error()<.001,"Moved campaign camera independently recertifies all native cells and preserves all building floors")
						var farm_error=0.;var count=0
						if farm_ready:
							for i in farm.crops.multimesh.instance_count:
								var crop=farm.crops.multimesh.get_instance_transform(i).origin;var geo=context.unproject(crop);var sampled=context.sample_placement_surface(geo.x,geo.y)
								if sampled.status!="ready":farm_error=INF;break
								farm_error=maxf(farm_error,abs(crop.y-(sampled.height-.00006))*1000.);count+=1
						check(count==crop_count and farm_error<.001 and context.current(),"Every unchanged authored crop retains composed surface contact after camera movement")
						for i in 3:await process_frame;RenderingServer.force_draw()
						check(compositor.viewport.get_texture().get_image().save_png(pose_dir.path_join("grounded-composed.png"))==OK,"Retain moved-camera full campaign composition")
						proofs.append({"cameraPositionMetres":[position.x,position.y,position.z],"raster":proof,"geometryCost":cost,"buildingFloorMaximumMetres":grounding.maximum_height_error(),"cropCount":count,"cropHeightMaximumMetres":farm_error});fresh.close()
					camera.global_transform=pose;terrain.process_mode=Node.PROCESS_MODE_ALWAYS
					for i in 8:await process_frame;RenderingServer.force_draw()
					terrain.process_mode=process_mode
					check(provider.is_ready() and grounding.current() and camera.global_transform==pose,"Original campaign view restores while focus authority and grounded buildings stay current")
					result["viewCameraProofs"]=proofs;result["baselineFocusGeometryCost"]=baseline_cost
				if "--contact-lifecycle" in OS.get_cmdline_user_args():
					var attached=compositor.adopt_private_contacts(grounding,supports)
					check(attached and compositor.private_contacts.current(),"Actual compositor adopts current Roma contact ownership privately")
					if attached:
						var lifecycle=compositor.private_contacts
						check(lifecycle.sample_placement_surface(roma.lon,roma.lat).status=="ready" and not compositor.ready(),"Owned Roma queries are current without authorizing live publication")
						compositor.notify_actor_change("roma","Private full-campaign lifecycle retirement proof")
						check(lifecycle.phase=="rebuild_required" and lifecycle.sample_placement_surface(roma.lon,roma.lat).status=="unavailable" and not compositor.actors.root.visible,"Source notification retires queries and hides stale private Roma actors")
						check(not grounding.committed and supports.all(func(support):return not support.committed),"Lifecycle restores actual support meshes before building buffers")
						result["privateContactLifecycle"]=lifecycle.snapshot()
						if geometry_policy=="focus-window-48" and "--contact-restage" in OS.get_cmdline_user_args():result["privateContactRestage"]=await audit_contact_restage(world,compositor,stage,roma,classifier,source_version,native_version,hidden,output_dir,geometry_policy)
						if geometry_policy=="focus-window-48" and "--boundary-restage" in OS.get_cmdline_user_args():
							result["privateBoundaryRegeneration"]=await audit_boundary_regeneration(world,compositor,stage,roma,classifier,source_version,native_version,output_dir)
							original_native_queries=stage.surface.native_provider
						if geometry_policy=="focus-window-48" and "--automatic-boundary" in OS.get_cmdline_user_args():
							result["automaticBoundaryRegeneration"]=await audit_automatic_boundary(world,compositor,stage,roma,classifier,source_version,native_version,output_dir)
						check(compositor.detach_private_contacts() and compositor.actors.root.visible,"Contact lifecycle detach restores original private actor visibility")
						if stage.surface!=original_boundary_surface:original_native_queries=stage.surface.native_provider
				for support in supports:
					if support.committed:check(support.rollback(),"Original private support mesh identity restores exactly")
				result["privateSupportGeometry"]={"stages":support_stats,"restored":supports.all(func(support):return not support.committed),"liveAcceptance":false}
				check((not grounding.committed or grounding.rollback()) and compositor.actors.sources_current(),"All private building buffers restore exactly without source mutations")
			result["privateBuildingGrounding"]={"applied":grounded,"instances":grounding.instance_count,"floorHeightMaximumMetres":grounding_error,"restored":not grounding.committed,"liveAcceptance":false}
			private_root.free();context.close()
			if not stage.surface.retained_native_queries.is_empty():stage.surface.restore_native_queries()
			check(stage.surface.native_provider==original_native_queries and stage.current(),"Temporary combined query handoff restores original boundary/native provider")
		check(classifier.source_files_current() and service.snapshot()==before,"Triangle contact audit preserves source policy and live authority")
	provider.close();result["geometryPolicy"]=geometry_policy;result["scope"]="Private authored Roma records on actual campaign native triangles under explicit geometry policy; unsupported footprints remain explicit rejections. No live contact/streaming/publication acceptance."
	FileAccess.open(output_dir.path_join("authored-triangle-contacts.json"),FileAccess.WRITE).store_string(JSON.stringify(result,"  "));print("CAMPAIGN_TRIANGLE_CONTACTS ",JSON.stringify(result));return result
func boundary_geometry_cost(viewport):
	var samples=[]
	for i in 5:
		await process_frame
		var started=Time.get_ticks_usec();RenderingServer.force_draw();samples.append(Time.get_ticks_usec()-started)
	return {"visiblePrimitives":viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME),"visibleDrawCalls":viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),"visibleObjects":viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_OBJECTS_IN_FRAME),"forcedDrawMicroseconds":preload("res://terrain_rendered_boundary_probe.gd").metrics(samples),"scope":"Private full composition submitted geometry counters; forced-draw wall time includes other viewports/driver stalls, not isolated GPU time or accepted production performance"}
func audit_boundary_surface(world,compositor,source,output_dir):
	var frame=world.terrain_surface_authority.frame;var terrain=compositor.view.terrain;var target=terrain.material
	var retained={"override":target.shader_override,"enabled":target.shader_override_enabled,"parameters":target.get("_shader_parameters").duplicate(),"authority":world.terrain_surface_authority.snapshot().duplicate(true)}
	var source_revision=func():return hash(world.native_campaign_actor_revision_status())
	var native_revision=func():return compositor.view.surface_authority.publication_revision
	var provider=preload("res://terrain3d_surface_provider.gd").new(terrain,frame)
	var surface=preload("res://terrain_boundary_surface.gd").new()
	var use_collar="--native-grid-collar" in OS.get_cmdline_user_args()
	var ready=surface.configure(frame,provider,source,Rect2(-384,-384,768,768),Rect2(-512,-512,1024,1024),8.,native_revision,source_revision,Callable(),use_collar)
	check(ready,"Full campaign boundary surface prepares from frozen original source and immutable guard: "+surface.last_error)
	if not ready:surface.close();return {"completed":false,"reason":surface.last_error}
	# Build a fresh source-compatible native shader without the old outer clip.
	# The retained compositor skin is restored before its normal checks resume.
	target.shader_override=null;target.shader_override_enabled=false
	var skin=preload("res://terrain_native_surface_skin.gd").new();var policy=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/actor-material-review.json")).derivedGround
	var skin_ready=skin.configure(frame,source.material_override,target,policy)
	var pixels=Image.create(2,2,false,Image.FORMAT_R8);pixels.fill(Color.WHITE)
	var inner=preload("res://terrain_ground_ownership.gd").new();inner.configure(frame,surface.inner,pixels)
	var transition_ready=skin_ready and skin.enable_material_transition(inner,128.)
	check(transition_ready,"Full campaign private native material transition recenters on the inner boundary")
	var stage=preload("res://terrain_boundary_stage.gd").new();var committed=transition_ready and stage.prepare(surface,compositor.view,target) and stage.commit()
	check(committed,"Full campaign boundary renderer composition commits privately: "+stage.last_error)
	var result={"completed":false,"eligibleForPublication":false}
	if committed:
		# Existing reviewed compatibility actors already supply the entire legacy
		# exterior with the same outer clipping. Avoid a duplicate Roma exterior.
		stage.legacy.visible=false;stage.poll()
		for i in 8:await process_frame;RenderingServer.force_draw()
		check(stage.current(),"Full campaign stage remains current with live source material bindings")
		var image=compositor.viewport.get_texture().get_image()
		check(image.save_png(output_dir.path_join("boundary-composed.png"))==OK,"Full campaign boundary composition image retained")
		var default_cost=await boundary_geometry_cost(compositor.viewport)
		check(default_cost is Dictionary and default_cost.get("visiblePrimitives",0)>0 and default_cost.get("visibleDrawCalls",0)>0,"Default composition geometry counters are available and nonzero")
		var hidden=[compositor.actors.root,stage.root]
		if compositor.coast_stage!=null:hidden.append(compositor.coast_stage.root)
		var probe=preload("res://terrain_rendered_boundary_probe.gd").new()
		var directory=output_dir.path_join("boundary-inner-default");DirAccess.make_dir_recursive_absolute(directory)
		var measurement=await probe.measure(compositor.view,compositor.viewport,frame,source,surface.inner,hidden,directory,Callable(),Callable(surface.index,"sample"))
		check(measurement.get("completed",false) and measurement.samples==3072,"Actual default native LOD versus ring inner edge is measured at 3072 positions")
		check(stage.current(),"Inner boundary measurement restores composed shader and node visibility")
		result={"completed":measurement.get("completed",false),"surface":surface.snapshot(),"innerRenderedBoundary":measurement,"nativeMaterialTransitionRectMetres":[-384,-384,768,768],"materialWidthMetres":128.,"sourceCameraDistanceKm":source.material_override.get_shader_parameter("camera_distance"),"legacyExterior":"existing reviewed compatibility actors; duplicate Roma clone hidden","visualAcceptance":false,"eligibleForPublication":false,"scope":"Frozen full campaign private composition and default LOD/ring inner-edge measurement. No separate-mesh outer coverage, contact, streaming or visual acceptance."}
		result["defaultGeometryCost"]=default_cost
		if "--boundary-surface-lod-sweep" in OS.get_cmdline_user_args():
			var original_size=terrain.mesh_size;var original_process=terrain.process_mode;var original_camera=terrain.get_camera();var camera_pose=original_camera.global_transform;var original_height=terrain.data.get_surface_height(Vector3.ZERO);var sweep=[]
			for size in [128,256]:
				var started=Time.get_ticks_usec();terrain.mesh_size=size;terrain.process_mode=Node.PROCESS_MODE_ALWAYS
				for i in 8:await process_frame;RenderingServer.force_draw()
				terrain.process_mode=original_process
				var rebuild_usec=Time.get_ticks_usec()-started
				check(stage.current() and terrain.get_camera()==original_camera and original_camera.global_transform==camera_pose,"Inner LOD experiment retains original ring/material/camera at size "+str(size))
				var cost=await boundary_geometry_cost(compositor.viewport)
				check(cost is Dictionary and cost.get("visiblePrimitives",0)>0 and cost.get("visibleDrawCalls",0)>0,"Experimental composition geometry counters are available at size "+str(size))
				var size_dir=output_dir.path_join("boundary-inner-mesh-"+str(size));DirAccess.make_dir_recursive_absolute(size_dir)
				var composed=compositor.viewport.get_texture().get_image();check(composed.save_png(size_dir.path_join("composed.png"))==OK,"Retain inner LOD composition at size "+str(size))
				var measured=await probe.measure(compositor.view,compositor.viewport,frame,source,surface.inner,hidden,size_dir,Callable(),Callable(surface.index,"sample"))
				check(measured.get("completed",false) and measured.samples==3072 and measured.binding.meshSize==size,"Inner LOD raster measurement completes at size "+str(size))
				check(stage.current() and terrain.data.get_surface_height(Vector3.ZERO)==original_height,"Inner LOD measurement preserves ring/source/immutable data at size "+str(size))
				if use_collar and size==256:
					var blend_dir=size_dir.path_join("collar-to-blend");DirAccess.make_dir_recursive_absolute(blend_dir)
					var transition_reference=func(point):
						var value=surface.index.sample(point)
						var outward=Vector3(signf(point.x),0,0) if abs(point.x)>abs(point.z) else Vector3(0,0,signf(point.z))
						var outside=surface.index.sample(point+outward*.01)
						if not value.ready or not outside.ready:return {"ready":false}
						value.geometricNormal=outside.geometricNormal;return value
					var blend=await probe.measure(compositor.view,compositor.viewport,frame,source,surface.inner.grow(8.),hidden,blend_dir,Callable(),transition_reference)
					check(blend.get("completed",false) and blend.samples==3136 and stage.current(),"Collar-to-blend boundary captures actual height/transition-side normals and restores stage")
					result["collarToBlendBoundary"]=blend
					if "--native-triangle-contacts" in OS.get_cmdline_user_args():
						var contacts_dir=size_dir.path_join("triangle-contacts");DirAccess.make_dir_recursive_absolute(contacts_dir)
						result["authoredTriangleContacts"]=await audit_triangle_contacts(world,compositor,stage,contacts_dir)
				sweep.append({"meshSize":size,"geometryCost":cost,"rebuildAndEightFramesMicroseconds":rebuild_usec,"measurement":measured});print("BOUNDARY_INNER_LOD_EXPERIMENT ",JSON.stringify(sweep.back()))
			terrain.mesh_size=original_size;terrain.process_mode=Node.PROCESS_MODE_ALWAYS
			for i in 8:await process_frame;RenderingServer.force_draw()
			terrain.process_mode=original_process
			check(stage.current() and terrain.mesh_size==original_size and terrain.process_mode==original_process and terrain.get_camera()==original_camera and original_camera.global_transform==camera_pose and terrain.data.get_surface_height(Vector3.ZERO)==original_height,"Inner LOD sweep restores original geometry/process/camera and preserves immutable data")
			result["innerLodExperiments"]=sweep;result["restoredMeshSize"]=terrain.mesh_size
		if use_collar and "--campaign-focus-window" in OS.get_cmdline_user_args():
			var focus_dir=output_dir.path_join("focus-window-48");DirAccess.make_dir_recursive_absolute(focus_dir)
			result["focusWindowCampaign"]=await audit_focus_window(world,compositor,stage,source,focus_dir)
	stage.close();surface.close()
	target.shader_override=retained.override;target.shader_override_enabled=retained.enabled;target.set("_shader_parameters",retained.parameters)
	for i in 3:await process_frame;RenderingServer.force_draw()
	var restored=target.shader_override==retained.override and target.shader_override_enabled==retained.enabled and target.get("_shader_parameters")==retained.parameters and compositor.surface_skin.current() and world.terrain_surface_authority.snapshot()==retained.authority
	check(restored,"Full campaign boundary experiment restores complete prior native skin/parameters and unchanged live authority")
	result["restored"]=restored
	FileAccess.open(output_dir.path_join("boundary-composition.json"),FileAccess.WRITE).store_string(JSON.stringify(result,"  "));print("BOUNDARY_CAMPAIGN_COMPOSITION ",JSON.stringify(result));return result
func settle(world):
	var deadline=Time.get_ticks_msec()+240000;var stable=0
	while Time.get_ticks_msec()<deadline:
		await process_frame
		RenderingServer.force_draw()
		stable=stable+1 if world.is_settled() else 0
		if stable>=6:return true
	print("CAMPAIGN_SETTLE_TIMEOUT ",JSON.stringify({"processing":world.is_processing(),"processMode":world.process_mode,"pendingReason":world.detail_loading.pending_reason(),"terrainQueue":world.queue.size(),"sceneryBusy":world.scenery.busy,"sceneryPending":world.scenery.pending_cells(),"settlementsReady":world.settlements.is_ready(),"riversBuilding":world.river_building,"owners":world.native_campaign_actor_revision_status()}))
	return false
func heights(world):
	var result={}
	for site in world.sites:result[site.id]=world.elevation(site.lon,site.lat)
	return result
func native_crops_match(terrain,mesh_id,records,context):
	var expected=[];var buckets={};var seen={}
	for record in records:
		var sample=context.service.sample_surface(record.lon,record.lat)
		if sample.status!="ready":return false
		var point=context.service.frame.geo_to_local(record.lon,record.lat,sample.elevation_metres+record.height_offset_m)
		var key=Vector2i(floori(point.x),floori(point.z))
		if not buckets.has(key):buckets[key]=[]
		buckets[key].append(expected.size())
		expected.append(Transform3D(Basis(Vector3.UP,record.yaw).scaled(record.scale),point))
	for region in terrain.data.get_regions_active():
		var location=region.get_location();var offset=Vector3(location.x,0,location.y)*terrain.region_size*terrain.vertex_spacing
		for cell in region.instances.get(mesh_id,{}).values():
			for transform in cell[0]:
				var point=transform.origin+offset;var key=Vector2i(floori(point.x),floori(point.z));var found=false
				for dx in [-1,0,1]:
					for dz in [-1,0,1]:
						for index in buckets.get(key+Vector2i(dx,dz),[]):
							if not seen.has(index) and point.distance_to(expected[index].origin)<=.002 and transform.basis.is_equal_approx(expected[index].basis):
								seen[index]=true;found=true;break
						if found:break
					if found:break
				if not found:return false
	return seen.size()==records.size() and context.current()
func run():
	if DisplayServer.get_name()=="headless" or "--building-test-no-save" not in OS.get_cmdline_user_args():
		printerr("Campaign origin audit requires desktop GPU and disabled saving");quit(2);return
	var include_coast="--include-coast" in OS.get_cmdline_user_args()
	var world=load("res://world.tscn").instantiate()
	# GPU audit windows can receive ordinary desktop input while source producers
	# settle. Use the existing automation lock; scripted camera tests still run.
	world.automation_input_locked=true
	if include_coast:world.startup_preparation_requested=true
	root.add_child(world);world.capture_done=true
	var deadline=Time.get_ticks_msec()+90000
	while world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame;RenderingServer.force_draw()
	if world.detail_loading.covering:push_error("Campaign startup timeout");world.free();quit(1);return
	var shoreline_view="--shore-view" in OS.get_cmdline_user_args()
	world.select_site("ostia" if shoreline_view else "roma");world.focus=world.goal_focus;world.distance=1.5;world.goal_distance=1.5
	if shoreline_view:world.focus=Vector2(12.235,41.75);world.goal_focus=world.focus;world.distance=3.;world.goal_distance=3.
	world.queue_tiles()
	var initial_settled=await settle(world)
	check(initial_settled,"Actual Roma source settles before frame preparation")
	if not initial_settled:world.free();quit(1);return
	var compositor=world.create_native_campaign_viewport()
	if compositor==null:world.free();quit(1);return
	var service=world.terrain_surface_authority;var original=service.frame
	var before=heights(world);var camera_transform=world.camera.global_transform
	var camera_size=world.camera.size;var camera_fov=world.camera.fov
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/roma/manifest.json"))
	var prepared=compositor.prepare_legacy_origin(data.originLonLat[0],data.originLonLat[1])
	check(prepared,"Actual campaign commits the legacy-only Roma frame: "+compositor.last_error)
	var prepared_id=service.frame.frame_id();var prepared_revision=service.frame.origin_revision
	check(world.camera.global_transform==camera_transform and world.camera.size==camera_size and world.camera.fov==camera_fov,"Frame commit preserves the original campaign camera")
	check(not world.camera.get_viewport().disable_3d and not compositor.active and compositor.update_driver==null,"Original rendering remains available with no native driver")
	var rebased_settled=await settle(world)
	check(rebased_settled,"Actual producers settle after origin invalidation")
	if not rebased_settled:world.free();quit(1);return
	var after=heights(world);var max_error=0.
	for id in before:
		check(is_finite(before[id]) and is_finite(after[id]),"Finite legacy height for "+str(id))
		max_error=max(max_error,abs(before[id]-after[id])*1000.)
	check(max_error<=0.001,"All campaign anchor heights survive frame preparation within 1 mm")
	if max_error>.001:print("CAMPAIGN_ANCHOR_HEIGHT_DRIFT ",JSON.stringify({"before":before,"after":after,"maximumMetres":max_error,"focus":str(world.focus),"goalFocus":str(world.goal_focus),"distance":world.distance,"resident":world.resident.keys()}))
	var owners=world.native_campaign_actor_revision_status()
	check(owners.get("ready",false),"Diagnostic producer revisions settle after the real frame change")
	check(world.native_campaign_actor_revision()==-1,"Diagnostic readiness still cannot authorize production native updates")
	check(service.regions.is_empty() and service.staged.is_empty(),"Frame preparation publishes no regions")
	# Stage only an isolated renderer snapshot. Contacts, coverage and land/water
	# are unvalidated, so consumer readiness must remain explicitly false.
	var surface_binding={}
	if "--use-guard-bundle" in OS.get_cmdline_user_args():
		var bundle_path=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d/region-candidates/roma-guard-v2/bundle-v1/bundle.json").simplify_path()
		surface_binding={"candidateBundlePath":bundle_path,"candidateBundleSha256":FileAccess.get_sha256(bundle_path)}
	var selected_sources=world.native_campaign_actor_sources()
	var include_ocean="--include-ocean" in OS.get_cmdline_user_args()
	var include_ground="--include-ground" in OS.get_cmdline_user_args()
	var material_transition="--material-transition" in OS.get_cmdline_user_args()
	var rendered_boundary="--rendered-boundary" in OS.get_cmdline_user_args()
	if "--native-triangle-contacts" in OS.get_cmdline_user_args() and "--native-grid-collar" not in OS.get_cmdline_user_args():printerr("Triangle contact audit requires private collar");world.free();quit(2);return
	if "--native-grid-collar" in OS.get_cmdline_user_args() and "--boundary-surface-lod-sweep" not in OS.get_cmdline_user_args():printerr("Campaign collar experiment requires the private boundary LOD sweep");world.free();quit(2);return
	if "--boundary-surface-lod-sweep" in OS.get_cmdline_user_args() and "--boundary-surface" not in OS.get_cmdline_user_args():printerr("Inner LOD sweep requires private boundary surface");world.free();quit(2);return
	if "--boundary-surface" in OS.get_cmdline_user_args() and (not rendered_boundary or not include_coast):printerr("Boundary composition requires rendered-boundary and full coast startup");world.free();quit(2);return
	if rendered_boundary and not material_transition:printerr("Rendered boundary audit requires material transition and live source preflight");world.free();quit(2);return
	var surface_source=world.base_material
	if material_transition:
		var source_ready=include_ground and not shoreline_view and world.resident.has("roma-local") and world.tiles.has("roma-local")
		check(source_ready,"Material transition diagnostic requires the actual visible Roma source tile and ground staging")
		if not source_ready:world.free();quit(1);return
		var tile=world.resident["roma-local"];var bounds=world.tiles["roma-local"].bounds
		for point in [Vector2(-512,-512),Vector2(512,-512),Vector2(-512,512),Vector2(512,512)]:
			var geo=service.frame.local_to_geo(Vector3(point.x,0,point.y))
			var inside=geo.lon>=bounds.west and geo.lon<=bounds.east and geo.lat>=bounds.south and geo.lat<=bounds.north
			check(inside,"Actual material-transition corner lies inside the visible source tile")
			if not inside:world.free();quit(1);return
		surface_source=tile.node.material_override
		var distance_current=is_equal_approx(surface_source.get_shader_parameter("camera_distance"),world.distance)
		check(distance_current,"Source transition material carries actual camera distance rather than template defaults")
		if not distance_current:world.free();quit(1);return
	var ground_sources={}
	var hydrology_sources={}
	var refined_coast_sources={}
	if include_coast:
		refined_coast_sources=world.native_campaign_refined_coast_sources()
		check(refined_coast_sources!=null,"Actual refined beach/surf source census exists")
		if refined_coast_sources==null:world.free();quit(1);return
		selected_sources.merge(refined_coast_sources)
	if "--include-hydrology" in OS.get_cmdline_user_args():
		hydrology_sources=world.native_campaign_hydrology_sources()
		check(hydrology_sources!=null,"Actual campaign hydrology source census is complete and settled")
		if hydrology_sources==null:world.free();quit(1);return
		selected_sources.merge(hydrology_sources)
	if include_ground:
		ground_sources={"legacy-ground-context":world.context_node,"legacy-ground-regional":world.regional_node}
		var ground_seen={world.context_node.get_instance_id():true,world.regional_node.get_instance_id():true}
		for id in world.resident:
			var source=world.resident[id].node
			if ground_seen.has(source.get_instance_id()):continue
			ground_seen[source.get_instance_id()]=true;ground_sources["legacy-ground/"+str(id)]=source
		selected_sources.merge(ground_sources)
	if include_ocean:
		selected_sources["ocean-background"]=world.baseline_water_node
		selected_sources["ocean-patch"]=world.ocean_renderer.patch
	var staged=compositor.stage("res://terrain3d_roma.tscn",selected_sources,"private-origin-audit-roma",surface_binding,Callable(),func():return false)
	check(staged,"Actual campaign stages private Roma terrain and actors in the shared frame: "+compositor.last_error)
	var staged_snapshot={}
	var candidate_sample={}
	var classified_contact={}
	var classification_binding={}
	var derived_classification_binding={}
	var private_environments={}
	var ground_binding={}
	var hydrology_binding={}
	var coast_binding={}
	var capture_binding={}
	if staged:
		if not surface_binding.is_empty():check(compositor.view.terrain.data.get_regions_active().size()==9,"Actual campaign privately stages the verified nine-region guard bundle")
		staged_snapshot=compositor.actors.snapshot()
		check(compositor.actors.sources_current(),"Staged actual campaign actors retain a fresh source snapshot")
		if include_coast:
			check(world.coastal_focus.baseline_ready and world.coastal_focus.baseline.ready,"Actual coast audit uses initialized full-startup baseline, not null bindings")
			check(compositor.stage_coast_baseline(world.coastal_focus.baseline),"Actual fixed coastline begins dedicated immutable staging: "+compositor.last_error)
			var coast_deadline=Time.get_ticks_msec()+600000
			var next_coast_progress=Time.get_ticks_msec()+30000
			var source_viewport=world.camera.get_viewport();var source_disabled=source_viewport.disable_3d
			# Instance readback needs live buffers, not expensive repeated source
			# world drawing. Keep producers and resource identity active, then
			# restore drawing before all camera, composition and parity checks.
			source_viewport.disable_3d=true
			while compositor.coast_stage!=null and compositor.coast_stage.phase=="capture" and Time.get_ticks_msec()<coast_deadline:
				if not compositor.advance_coast_staging():break
				await process_frame
				RenderingServer.force_draw()
				if Time.get_ticks_msec()>=next_coast_progress:
					print("CAMPAIGN_COAST_PROGRESS ",JSON.stringify(compositor.coast_stage.snapshot()));next_coast_progress=Time.get_ticks_msec()+30000
			source_viewport.disable_3d=source_disabled
			check(not source_viewport.disable_3d,"Original source renderer resumes after immutable coast-buffer readback")
			check(compositor.coast_stage!=null and compositor.coast_stage.phase=="ready" and compositor.coast_stage.current(),"All actual fixed-coast chunks verify GPU/file identity and stage in the native frame")
			if compositor.coast_stage!=null:
				coast_binding=compositor.coast_stage.snapshot()
				check(coast_binding.instances==world.coastal_focus.baseline.metrics.instances and coast_binding.chunks==world.coastal_focus.baseline.nodes.size() and coast_binding.copiedInstanceBufferBytes==0,"Full original coastline census survives without duplicate instance uploads")
			check(compositor.actors.sync_shader_uniforms(),"General staged shader clocks reconcile after bounded coastline preparation")
			var refined_surfaces=0;var refined_vertices=0
			for group in refined_coast_sources:
				var source=refined_coast_sources[group];var material=compositor.actors.materials.cache.get(source.material_override.get_instance_id())
				check(material!=null and material!=source.material_override and material.get_shader_parameter("focus_coast_distance")==source.material_override.get_shader_parameter("focus_coast_distance"),"Refined coast retains independent material and original distance field: "+group)
				if source.mesh==null:continue
				var copy=compositor.actors.meshes.get(source.mesh.get_instance_id())
				check(copy!=null and copy!=source.mesh and copy.get_surface_count()==source.mesh.get_surface_count(),"Refined coastline geometry is independently retained: "+group)
				if copy==null:continue
				for surface in source.mesh.get_surface_count():
					var packed_source=RenderingServer.mesh_get_surface(source.mesh.get_rid(),surface);var packed_copy=RenderingServer.mesh_get_surface(copy.get_rid(),surface)
					check(packed_source.get("vertex_data")==packed_copy.get("vertex_data") and packed_source.get("attribute_data")==packed_copy.get("attribute_data") and packed_source.get("index_data")==packed_copy.get("index_data"),"Refined coast vertices/style/UV/index data preserve source bytes: "+group)
					refined_surfaces+=1;refined_vertices+=packed_source.vertex_count
			coast_binding["refinedSurfaces"]=refined_surfaces;coast_binding["refinedVertices"]=refined_vertices
			if shoreline_view:check(refined_surfaces==2 and refined_vertices>0,"Visible-shoreline route requires initialized beach and surf geometry")
		if not hydrology_sources.is_empty():
			var surfaces=0;var vertices=0
			for group in hydrology_sources:
				var mesh=hydrology_sources[group].mesh;var copy=compositor.actors.meshes.get(mesh.get_instance_id())
				check(copy is ArrayMesh and copy.get_rid()!=mesh.get_rid() and copy.get_surface_count()==mesh.get_surface_count(),"Actual water geometry has independent native surface storage: "+group)
				if copy==null:continue
				for index in mesh.get_surface_count():
					var packed_source=RenderingServer.mesh_get_surface(mesh.get_rid(),index);var packed_copy=RenderingServer.mesh_get_surface(copy.get_rid(),index)
					check(packed_source.get("vertex_data")==packed_copy.get("vertex_data") and packed_source.get("attribute_data")==packed_copy.get("attribute_data") and packed_source.get("index_data")==packed_copy.get("index_data") and packed_source.primitive==packed_copy.primitive,"Actual lake/river surface preserves byte-exact source geometry and topology: "+group)
					surfaces+=1;vertices+=packed_source.vertex_count
			hydrology_binding={"privateOnly":true,"eligibleForPublication":false,"groups":hydrology_sources.keys(),"surfaces":surfaces,"vertices":vertices,"productionOwnerCoverageAccepted":false}
		if include_ground:
			var pixels=Image.create(16,16,false,Image.FORMAT_R8);pixels.fill(Color.WHITE)
			var source_code=world.base_material.shader.code
			check(compositor.stage_ground_ownership(Rect2(-512,-512,1024,1024),pixels,ground_sources.keys()),"Actual campaign uses reusable complementary ground staging: "+compositor.last_error)
			if compositor.ground_stage==null:world.free();quit(1);return
			check(compositor.stage_surface_skin(surface_source),"Actual pilot terrain retains reviewed source water/exclusion/political rules: "+compositor.last_error)
			if compositor.surface_skin==null:world.free();quit(1);return
			if material_transition:check(compositor.stage_material_transition(128.),"Actual native ownership stages a 128 m source-material transition: "+compositor.last_error)
			var ownership=compositor.ground_stage.ownership
			for source in ground_sources.values():
				var material=compositor.actors.materials.cache.get(source.material_override.get_instance_id())
				check(material!=null and "migration_native_owns" in material.shader.code and material.get_shader_parameter("migration_ground_ownership")==ownership.texture,"Actual legacy ground retains its reviewed complementary ownership binding")
			var native_material=compositor.view.terrain.material
			check(world.base_material.get_shader_parameter("roma_landscape_mask")!=null and world.base_material.get_shader_parameter("roma_landscape_rect").z>0. and native_material.get_shader_param("roma_landscape_mask")==world.base_material.get_shader_parameter("roma_landscape_mask") and native_material.get_shader_param("roma_landscape_rect")==world.base_material.get_shader_parameter("roma_landscape_rect"),"Actual native terrain retains initialized source Roma road/ground mask and geographic bounds")
			check(ownership.current() and native_material.get_shader_param("migration_ground_ownership")==ownership.texture,"Actual native terrain binds the same immutable geographic ground ownership")
			check(world.base_material.shader.code==source_code and not world.camera.get_viewport().disable_3d,"Ground staging preserves original source shader and renderer")
			check(compositor.stage_lighting(world.scene_environment,world.sun),"Actual native view stages original campaign environment and sun: "+compositor.last_error)
			if compositor.lighting==null:world.free();quit(1);return
			var light=compositor.lighting
			check(light.current() and light.target_environment.environment!=world.scene_environment and light.target_sun!=world.sun,"Actual lighting remains independent and bound to the shared frame")
			check(light.target_sun.global_basis.is_equal_approx(world.sun.global_basis) and light.target_sun.light_energy==world.sun.light_energy and is_equal_approx(light.target_sun.directional_shadow_max_distance,world.sun.directional_shadow_max_distance*1000.),"Actual campaign sun orientation/energy/shadow range survive metre conversion")
			check(is_equal_approx(light.target_environment.environment.fog_depth_end,world.scene_environment.fog_depth_end*1000.) and is_equal_approx(light.target_environment.environment.ssao_radius,world.scene_environment.ssao_radius*1000.) and light.target_environment.environment.tonemap_exposure==world.scene_environment.tonemap_exposure,"Actual campaign fog/contact occlusion/exposure survive metre conversion")
			check(world.scene_environment.fog_mode==Environment.FOG_MODE_DEPTH and light.target_environment.environment.fog_density==world.scene_environment.fog_density,"Actual depth fog retains dimensionless maximum opacity")
			compositor.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
			for index in 8:
				await process_frame
				compositor.actors.sync_shader_uniforms()
			check(compositor.actors.sync_shader_uniforms(),"Private staged animation reconciles after awaited ground rendering without replacing geometry")
			check(ownership.current() and native_material.get_shader_param("migration_ground_ownership")==ownership.texture,"Animation reconciliation preserves native ground ownership")
			# Compare one coherent frozen source frame. The source world remains the
			# original renderer; pausing processing does not hide either viewport.
			var previous_process_mode=world.process_mode;world.process_mode=Node.PROCESS_MODE_DISABLED
			check(compositor.lighting.sync(),"Paired capture synchronizes the frozen campaign lighting")
			var plan=compositor.actors.plan_incremental(compositor.sources)
			check(not plan.is_empty() and compositor.actors.commit_incremental(plan),"Private image capture reconciles current actor visibility/transforms and shader values")
			check(compositor.camera_bridge.sync(world.camera,compositor.view.camera),"Private image capture uses the exact current source camera pose")
			if compositor.coast_stage!=null:check(compositor.coast_stage.sync_uniforms(),"Private image capture reconciles the dedicated coast material")
			RenderingServer.force_draw()
			var private_image=compositor.viewport.get_texture().get_image();var source_image=world.camera.get_viewport().get_texture().get_image()
			# Isolate the paint contribution in this exact frozen native scene.
			# Change only the private shader uniform, then restore from source.
			var original_paint_rect=native_material.get_shader_param("roma_landscape_rect")
			var original_native_height=compositor.view.terrain.data.get_height(Vector3.ZERO)
			native_material.set_shader_param("roma_landscape_rect",Vector4.ZERO)
			for index in 3:await process_frame
			RenderingServer.force_draw()
			var unpainted_image=compositor.viewport.get_texture().get_image()
			check(compositor.surface_skin.sync_uniforms() and native_material.get_shader_param("roma_landscape_rect")==original_paint_rect,"Private paint comparison restores original source binding")
			for index in 3:await process_frame
			RenderingServer.force_draw()
			private_image=compositor.viewport.get_texture().get_image()
			var unblended_image:Image
			if material_transition:
				native_material.set_shader_param("migration_material_width_m",0.)
				for index in 3:await process_frame
				RenderingServer.force_draw()
				unblended_image=compositor.viewport.get_texture().get_image()
				check(compositor.surface_skin.sync_uniforms() and native_material.get_shader_param("migration_material_width_m")==128.,"Frozen material comparison restores the configured geographic transition")
				for index in 3:await process_frame
				RenderingServer.force_draw()
				private_image=compositor.viewport.get_texture().get_image()
				check(compositor.view.terrain.data.get_height(Vector3.ZERO)==original_native_height and ownership.current(),"Material transition leaves actual native height and complementary ownership unchanged")
			var changed_pixels=0;var paint_error=0.
			for y in private_image.get_height():
				for x in private_image.get_width():
					var a=private_image.get_pixel(x,y);var b=unpainted_image.get_pixel(x,y);var error=max(abs(a.r-b.r),max(abs(a.g-b.g),abs(a.b-b.b)))
					paint_error+=error
					if error>1./255.:changed_pixels+=1
			check(changed_pixels>0 and compositor.view.terrain.data.get_height(Vector3.ZERO)==original_native_height,"Actual source paint contributes visible native markings without changing terrain height")
			check(compositor.actors.sources_current(),"Paired image capture retains a fresh frozen source snapshot")
			var capture_dir=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d/campaign-audits/run-%d-%d-%d"%[int(Time.get_unix_time_from_system()),OS.get_process_id(),Time.get_ticks_usec()]).simplify_path()
			check(not DirAccess.dir_exists_absolute(capture_dir) and DirAccess.make_dir_recursive_absolute(capture_dir)==OK,"New immutable run image directory creates")
			check(private_image.save_png(capture_dir.path_join("native.png"))==OK and source_image.save_png(capture_dir.path_join("source.png"))==OK,"Paired native/source images are retained for this exact run")
			check(unpainted_image.save_png(capture_dir.path_join("native-without-paint.png"))==OK,"Frozen native comparison without source paint is retained")
			if material_transition:check(unblended_image.save_png(capture_dir.path_join("native-without-material-transition.png"))==OK,"Frozen native material transition comparison is retained")
			check(private_image.save_png("res://evidence/terrain3d/campaign-ground-ownership.png")==OK,"Actual private campaign ground ownership render captured")
			capture_binding={"path":capture_dir,"sourceProcessFrozen":true,"sourceRendererRetained":not world.camera.get_viewport().disable_3d,"sourceCameraMirrored":true,"visualAcceptance":false}
			capture_binding["sourceTerrainPaint"]={"changedPixels":changed_pixels,"meanMaxChannelContribution":paint_error/float(private_image.get_width()*private_image.get_height()),"nativeHeightUnchanged":true,"sourceBindingRestored":true}
			capture_binding["materialTransition"]={"enabled":material_transition,"widthMetres":128. if material_transition else 0.,"solidRectangleOnly":true,"heightOrContactAcceptance":false}
			if rendered_boundary:
				var probe=preload("res://terrain_rendered_boundary_probe.gd").new();var hidden=[compositor.actors.root]
				if compositor.coast_stage!=null:hidden.append(compositor.coast_stage.root)
				var authority_before_probe=service.snapshot().duplicate(true)
				var boundary=await probe.measure(compositor.view,compositor.viewport,service.frame,world.resident["roma-local"].node,ownership.rect,hidden,capture_dir,Callable(world,"elevation"))
				check(boundary.get("completed",false),"Actual native GPU boundary measurement versus source triangles completes: "+JSON.stringify(boundary))
				check(compositor.surface_skin.current() and ownership.current() and service.snapshot()==authority_before_probe,"Boundary measurement restores native shader/ownership and leaves live authority unchanged")
				capture_binding["renderedBoundary"]=boundary
				print("RENDERED_BOUNDARY_MEASUREMENT ",JSON.stringify(boundary))
				if "--boundary-lod-sweep" in OS.get_cmdline_user_args():
					var terrain=compositor.view.terrain;var original_mesh_size=terrain.mesh_size;var original_terrain_process=terrain.process_mode;var height_before_sweep=terrain.data.get_surface_height(Vector3.ZERO);var sweep=[]
					for mesh_size in [128,256]:
						terrain.mesh_size=mesh_size;terrain.process_mode=Node.PROCESS_MODE_ALWAYS
						for index in 8:await process_frame;RenderingServer.force_draw()
						terrain.process_mode=original_terrain_process
						var sweep_dir=capture_dir.path_join("mesh-size-"+str(mesh_size));DirAccess.make_dir_recursive_absolute(sweep_dir)
						var measured=await probe.measure(compositor.view,compositor.viewport,service.frame,world.resident["roma-local"].node,ownership.rect,hidden,sweep_dir,Callable(world,"elevation"))
						check(measured.get("completed",false) and terrain.mesh_size==mesh_size,"Private rendered-boundary experiment completes at mesh size "+str(mesh_size))
						sweep.append({"meshSize":mesh_size,"measurement":measured});print("RENDERED_BOUNDARY_LOD_EXPERIMENT ",JSON.stringify(sweep.back()))
					terrain.mesh_size=original_mesh_size;terrain.process_mode=Node.PROCESS_MODE_ALWAYS
					for index in 8:await process_frame;RenderingServer.force_draw()
					terrain.process_mode=original_terrain_process
					check(terrain.mesh_size==original_mesh_size and terrain.data.get_surface_height(Vector3.ZERO)==height_before_sweep and compositor.surface_skin.current() and ownership.current() and service.snapshot()==authority_before_probe,"LOD experiments restore original geometry setting and retain immutable height/authority state")
					capture_binding["renderedBoundaryLodExperiments"]=sweep
			if "--boundary-surface" in OS.get_cmdline_user_args():capture_binding["boundaryComposition"]=await audit_boundary_surface(world,compositor,world.resident["roma-local"].node,capture_dir)
			world.process_mode=previous_process_mode
			check(ownership.current(),"Actual rendering retains the explicit ground ownership binding")
			ground_binding=compositor.ground_stage.snapshot();ground_binding["sourceShaderUnchanged"]=world.base_material.shader.code==source_code
			ground_binding["sourceSurfaceCompatibilityCurrent"]=compositor.surface_skin.current()
			ground_binding["sourceSurfaceCompatibilityScope"]="Tiber pilot render masks and political tint; native height/contact and visual seams unaccepted"
			if material_transition:ground_binding["materialTransition"]={"widthMetres":128.,"sourceGroup":"legacy-ground/roma-local","sourceCameraDistanceKm":surface_source.get_shader_parameter("camera_distance"),"templateCameraDistanceKm":world.base_material.get_shader_parameter("camera_distance"),"sourceTileContainsOwnershipCorners":true,"fullVisualAcceptance":false}
			ground_binding["sourceLighting"]={"current":light.current(),"independentEnvironment":true,"sunEnergy":light.target_sun.light_energy,"shadowRangeMetres":light.target_sun.directional_shadow_max_distance,"fogEndMetres":light.target_environment.environment.fog_depth_end,"ssaoRadiusMetres":light.target_environment.environment.ssao_radius,"pixelParityAccepted":false}
		if include_ocean:
			var ocean=world.ocean_renderer
			check(ocean.gpu_ready,"Actual campaign FFT is initialized before private ocean staging")
			for source_material in ocean.materials:
				var converted=compositor.actors.materials.cache.get(source_material.get_instance_id())
				check(converted!=null and converted!=source_material and converted.shader!=source_material.shader,"Actual campaign ocean receives a separate converted material")
				if converted==null:continue
				for key in ["fft_displacement","fft_previous_displacement","fft_normal","fft_previous_normal","regional_land","global_land","regional_ocean","global_ocean","focus_coast_distance","coast_baseline_segments","coast_baseline_pages","coast_baseline_cells","coast_baseline_indices"]:
					check(converted.get_shader_parameter(key)==source_material.get_shader_parameter(key),"Actual ocean preserves source texture/baseline identity: "+key)
					if include_coast and key.begins_with("coast_baseline_"):check(source_material.get_shader_parameter(key)!=null,"Full-startup ocean baseline binding is initialized: "+key)
				check(converted.get_shader_parameter("water_time")==source_material.get_shader_parameter("water_time") and converted.get_shader_parameter("patch_center")==source_material.get_shader_parameter("patch_center"),"Actual ocean retains source clock and geographic patch center")
		check(compositor.staged_frame_id==service.frame.frame_id(),"Private renderer snapshot uses the committed campaign frame")
		check(not compositor.ready(),"Unknown native contacts and land/water keep the staged view ineligible")
		check(not compositor.active and service.regions.is_empty() and not world.camera.get_viewport().disable_3d,"Private staging leaves the live renderer and regional authority intact")
		var candidate=preload("res://terrain_contact_candidate.gd").new()
		var live_before=service.snapshot().duplicate(true)
		var source_version=func():return world.native_campaign_actor_revision_status().revision
		var terrain_version=func():return compositor.view.surface_authority.regions["roma-preview"].terrain_revision if is_instance_valid(compositor.view) else -1
		check(candidate.configure(service,service.providers["private-origin-audit-roma"],compositor.view.surface_bounds,source_version,terrain_version),"Actual native candidate binds the diagnostic source and height-edit revisions")
		candidate_sample=candidate.sample_placement_surface(data.originLonLat[0],data.originLonLat[1])
		check(candidate_sample.status=="ready" and candidate_sample.land_or_water=="unknown" and not candidate_sample.land,"Actual saved Roma candidate exposes native height while retaining unknown land")
		check(candidate.footprint(data.originLonLat[0],data.originLonLat[1],Vector2(20,20)).status!="ready","Actual unknown-land candidate cannot certify foundation coverage")
		check(service.snapshot()==live_before,"Native candidate queries do not mutate the live authority")
		candidate.close()
		var mask=preload("res://terrain_candidate_land_mask.gd").new()
		var mask_ready=mask.capture(world.regional_land,world.regional_manifest.bounds,compositor.view.surface_bounds,512.,{"path":"res://data/regional/land.png","sha256":FileAccess.get_sha256("res://data/regional/land.png"),"policySha256":FileAccess.get_sha256("res://world.gd")})
		check(mask_ready,"Actual campaign mask yields a private source-bound classification snapshot")
		if mask_ready:
			classification_binding=mask.binding()
			var land_classifier=preload("res://terrain_tiber_land_classifier.gd").new()
			check(land_classifier.capture(mask,world.coastal_focus.catalog),"Native candidate captures the actual source coastal-clearance policy independently")
			derived_classification_binding=land_classifier.binding()
			var classified_provider=preload("res://terrain3d_surface_provider.gd").new(compositor.view.terrain,service.frame,Callable(land_classifier,"classify"))
			var classified=preload("res://terrain_contact_candidate.gd").new()
			var classified_source=func():return source_version.call() if mask.matches_source(world.regional_land) else -1
			check(classified.configure(service,classified_provider,compositor.view.surface_bounds,classified_source,terrain_version),"Classified native context binds without changing live provider selection")
			var sample=classified.sample_placement_surface(data.originLonLat[0],data.originLonLat[1])
			check(sample.status=="ready" and sample.land==world.is_land(data.originLonLat[0],data.originLonLat[1]),"Native classification matches the actual campaign source mask at Roma")
			classified_contact=classified.building_contact({"position":Vector2.ZERO,"angle":.2,"footprint":Vector2(.02,.01)},data.originLonLat[0],data.originLonLat[1],{"sampleSpacingM":5.,"maxReliefM":10.,"maxGrade":.5})
			check(classified_contact.valid,"Existing foundation planner prepares a bounded native Roma diagnostic contact")
			var private_root=Node3D.new();private_root.visible=false;root.add_child(private_root)
			var buildings=world.settlements.building_system;var roma
			for site in world.sites:
				if site.key=="roma":roma=site
			var anchor=buildings.sockets[roma.id][1]
			var farm=preload("res://grain_farm_environment.gd").new();private_root.add_child(farm)
			classified.distance=world.distance
			farm.setup(classified,world.project(roma.lon,roma.lat)+Vector3(anchor.x,0,anchor.y),deg_to_rad(buildings.model.settlements[roma.id].definition.plotYawDegrees[1]),buildings.model.nodes.agriculture_1.landscape.duplicate(true))
			check(farm.visible and farm.crops.multimesh.instance_count>0,"Authored agriculture template prepares private farm meshes and crop buffers at the existing Roma plot")
			var crop=farm.crops.multimesh.get_instance_transform(0).origin;var crop_geo=classified.unproject(crop)
			check(abs(crop.y-(classified.elevation(crop_geo.x,crop_geo.y)-.00006))<.000001,"Actual candidate crop buffer retains native terrain contact and original offset")
			private_environments["farm"]={"templateId":"agriculture_1","settlementId":roma.id,"slot":1,"statistics":farm.statistics.duplicate(true),"contactCurrent":classified.current()}
			# Native crop batch uses the preserved metre-space wheat asset and the
			# authored field positions/scales. Only this disposable terrain is edited.
			world.set_process(false)
			var terrain=compositor.view.terrain;terrain.assets=terrain.assets.duplicate(true)
			var mesh_id=terrain.assets.get_mesh_count()
			var crop_asset=ClassDB.instantiate("Terrain3DMeshAsset")
			crop_asset.scene_file=load("res://assets/terrain3d/foliage/grain-wheat.tscn");crop_asset.height_offset=0.;crop_asset.last_lod=0;crop_asset.last_shadow_lod=0;crop_asset.lod0_range=128.
			terrain.assets.set_mesh_asset(mesh_id,crop_asset)
			var foliage=preload("res://terrain3d_foliage_adapter.gd").new(terrain,classified.service,"private-contact-provider")
			check(foliage.register_asset("grain-wheat",mesh_id),"Private classified terrain leases a new native crop slot")
			var crop_records=[]
			for index in farm.crop_points.size():
				var point=farm.crop_points[index];var geo=classified.unproject(point.position)
				crop_records.append({"id":roma.id+"/slot-1/agriculture_1/crop-"+str(index),"asset_id":"grain-wheat","lon":geo.x,"lat":geo.y,"yaw":point.angle,"scale":Vector3.ONE*point.scale,"height_offset_m":-.06})
			check(classified.current() and foliage.replace_batch(roma.id+"/slot-1/agriculture_1",crop_records),"Authored crop positions upload to the private native instancer on classified land")
			compositor.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
			for index in 8:await process_frame
			check(foliage.slot_count(mesh_id)==farm.crop_points.size() and crop_asset.get_instance_count()==farm.crop_points.size(),"Actual native renderer retains every authored crop clump")
			check(native_crops_match(terrain,mesh_id,crop_records,classified),"Every native crop preserves authored position/yaw/scale and native contact within 2 mm")
			check(classified.current(),"Native upload retains the captured source, terrain and classification revisions")
			private_environments["nativeCrops"]={"instances":foliage.snapshot().instances,"sourceCropCount":farm.crop_points.size(),"meshSlot":mesh_id,"sourceFrozenDuringUpload":true}
			check(foliage.release() and foliage.slot_count(mesh_id)==0,"Private native crop owner releases only its staged instances")
			for node_id in buildings.model.nodes:
				var definition=buildings.model.nodes[node_id]
				if not definition.has("district"):continue
				var district=preload("res://roman_district_environment.gd").new();private_root.add_child(district)
				district.setup(classified,world.project(roma.lon,roma.lat),0.,definition.district.duplicate(true))
				check(district.visible and not district.surfaces.is_empty() and district.surfaces[0].node.mesh!=null,"Existing authored district surfaces prepare privately against the classified native candidate")
				private_environments["district"]={"templateId":node_id,"settlementId":roma.id,"statistics":district.statistics.duplicate(true),"contactCurrent":classified.current()}
				break
			check(classified.current() and mask.matches_source(world.regional_land),"Private environment preparation revalidates source mask and captured contact revisions")
			check(land_classifier.source_files_current(),"Source coastal policy/index/segment fingerprints remain valid before private handoff")
			private_root.free()
			world.set_process(true)
			check(service.snapshot()==live_before,"Classified candidate and foundation queries leave live authority unchanged")
			classified.close()
		compositor.discard_stage()
		check(not is_instance_valid(compositor.view) and not service.providers["private-origin-audit-roma"].is_ready(),"Discard frees staged resources and leaves the immutable provider ID unavailable")
	check(prepared and compositor.restore_legacy_origin(),"Actual campaign restores its prior legacy origin")
	check(service.frame.origin_lon==original.origin_lon and service.frame.origin_lat==original.origin_lat and service.frame.origin_revision>prepared_revision,"Restoration keeps monotonic frame revisions")
	check(await settle(world),"Actual producers settle after origin restoration")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"sites":world.sites.size(),"research":world.research.size(),"preparedFrame":prepared_id,"restoredFrame":service.frame.frame_id(),"maxAnchorHeightErrorMetres":max_error,"diagnosticOwners":owners,"privateActorSnapshot":staged_snapshot,"candidateSurfaceBinding":surface_binding,"privateCandidateSample":candidate_sample,"classificationBinding":classification_binding,"derivedClassificationBinding":derived_classification_binding,"classifiedDiagnosticContact":classified_contact,"privateAuthoredEnvironments":private_environments,"nativeContactsAccepted":false,"scope":"Actual Roma legacy-only shared-origin commit, producer settling, private terrain/actor staging with contacts explicitly unready, discard and monotonic restoration. No native publication, live owner-coverage acceptance or save writes."}
	report["privateGroundOwnership"]=ground_binding
	report["privateHydrology"]=hydrology_binding
	report["privateCoastline"]=coast_binding
	report["fullStartupPreparationRequested"]=include_coast
	report["shorelineView"]=shoreline_view
	report["pairedCapture"]=capture_binding
	if shoreline_view:report["scope"]="Actual full-startup shoreline view near Ostia with Roma shared frame/guard data, private renderer/coast/water staging, frozen paired capture and origin restoration. Terrain near Ostia remains legacy geometry; no accepted coastal Terrain3D region, publication or save writes."
	FileAccess.open("res://evidence/terrain3d/campaign-origin-audit.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("CAMPAIGN_ORIGIN_AUDIT ",JSON.stringify(report));world.queue_free()
	for index in 20:await process_frame
	quit(0 if failures.is_empty() else 1)
