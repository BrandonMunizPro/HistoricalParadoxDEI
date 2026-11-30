extends SceneTree
## Actual legacy campaign frame transaction. No native terrain publication.
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func settle(world):
	var deadline=Time.get_ticks_msec()+90000;var stable=0
	while Time.get_ticks_msec()<deadline:
		await process_frame
		stable=stable+1 if world.is_settled() else 0
		if stable>=6:return true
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
	var world=load("res://world.tscn").instantiate();root.add_child(world);world.capture_done=true
	var deadline=Time.get_ticks_msec()+90000
	while world.detail_loading.covering and Time.get_ticks_msec()<deadline:await process_frame
	if world.detail_loading.covering:push_error("Campaign startup timeout");world.free();quit(1);return
	world.select_site("roma");world.focus=world.goal_focus;world.distance=1.5;world.goal_distance=1.5;world.queue_tiles()
	check(await settle(world),"Actual Roma source settles before frame preparation")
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
	check(await settle(world),"Actual producers settle after origin invalidation")
	var after=heights(world);var max_error=0.
	for id in before:
		check(is_finite(before[id]) and is_finite(after[id]),"Finite legacy height for "+str(id))
		max_error=max(max_error,abs(before[id]-after[id])*1000.)
	check(max_error<=0.001,"All campaign anchor heights survive frame preparation within 1 mm")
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
	var ground_sources={}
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
	if staged:
		if not surface_binding.is_empty():check(compositor.view.terrain.data.get_regions_active().size()==9,"Actual campaign privately stages the verified nine-region guard bundle")
		staged_snapshot=compositor.actors.snapshot()
		check(compositor.actors.sources_current(),"Staged actual campaign actors retain a fresh source snapshot")
		if include_ground:
			var ownership=preload("res://terrain_ground_ownership.gd").new()
			var pixels=Image.create(16,16,false,Image.FORMAT_R8);pixels.fill(Color.WHITE)
			check(ownership.configure(service.frame,Rect2(-512,-512,1024,1024),pixels),"Actual campaign prepares an explicit private native-ground ownership rectangle")
			var shaders={};var materials={};var source_code=world.base_material.shader.code
			for source in ground_sources.values():
				var material=compositor.actors.materials.cache.get(source.material_override.get_instance_id())
				check(material!=null,"Actual campaign ground material retains a reviewed private conversion")
				if material==null:continue
				if materials.has(material.get_instance_id()):continue
				materials[material.get_instance_id()]=true
				var shader_id=material.shader.get_instance_id()
				if not shaders.has(shader_id):
					var patched=Shader.new();patched.code=ownership.patch_shader(material.shader.code,false);shaders[shader_id]=patched
				material.shader=shaders[shader_id]
				check(ownership.bind(material),"Actual legacy ground copy binds complementary native ownership")
			var native_material=compositor.view.terrain.material
			var native_shader=Shader.new();native_shader.code=ownership.patch_shader(RenderingServer.shader_get_code(native_material.get_shader_rid()),true)
			native_material.shader_override=native_shader;native_material.shader_override_enabled=true
			check(ownership.bind(native_material) and ownership.current(),"Actual native terrain binds the same immutable geographic ground ownership")
			check(world.base_material.shader.code==source_code and not world.camera.get_viewport().disable_3d,"Ground staging preserves original source shader and renderer")
			compositor.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
			for index in 8:await process_frame
			check(compositor.viewport.get_texture().get_image().save_png("res://evidence/terrain3d/campaign-ground-ownership.png")==OK,"Actual private campaign ground ownership render captured")
			check(ownership.current(),"Actual rendering retains the explicit ground ownership binding")
			ground_binding={"privateOnly":true,"eligibleForPublication":false,"legacyGroundRoots":ground_sources.size(),"legacyGroundShaderVariants":shaders.size(),"nativeLocalRectMetres":[-512,-512,1024,1024],"sourceShaderUnchanged":world.base_material.shader.code==source_code}
		if include_ocean:
			var ocean=world.ocean_renderer
			check(ocean.gpu_ready,"Actual campaign FFT is initialized before private ocean staging")
			for source_material in ocean.materials:
				var converted=compositor.actors.materials.cache.get(source_material.get_instance_id())
				check(converted!=null and converted!=source_material and converted.shader!=source_material.shader,"Actual campaign ocean receives a separate converted material")
				if converted==null:continue
				for key in ["fft_displacement","fft_previous_displacement","fft_normal","fft_previous_normal","regional_land","global_land","regional_ocean","global_ocean","focus_coast_distance","coast_baseline_segments","coast_baseline_pages","coast_baseline_cells","coast_baseline_indices"]:
					check(converted.get_shader_parameter(key)==source_material.get_shader_parameter(key),"Actual ocean preserves source texture/baseline identity: "+key)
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
	FileAccess.open("res://evidence/terrain3d/campaign-origin-audit.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("CAMPAIGN_ORIGIN_AUDIT ",JSON.stringify(report));world.queue_free()
	for index in 20:await process_frame
	quit(0 if failures.is_empty() else 1)
