extends RefCounted
const Placement=preload("res://terrain_placement_bridge.gd")
const InstanceSource=preload("res://terrain_instance_source.gd")
var actor_revision=preload("res://terrain_campaign_owner_revision.gd").new()
func source_revision():return actor_revision.revision()
var surface_revision=0
## Original interpretive regional vegetation. Suitability is not ancient land-cover evidence.
var world
var roots={}
var local_roots={}
var meshes=[]
var coarse_meshes=[]
var arid_rocks=[]
var busy=false
var tree_count=0
var habitat=preload("res://habitat.gd")
var rock_material: StandardMaterial3D
var settings
var quality=preload("res://vegetation_quality.gd").new()
var tree_mesh_count=24
var prebaking=false
var cache_signature=""
var skip_cache=false
var cache_hits=0
var cache_writes=0
var coarse_visible_km=190.
var coarse_prefetch_km=360.
var local_prefetch_km=360.
var local_release_km=420.
var release_grace_ms=12000
var buffer_packer=preload("res://scenery_buffers.gd")
var reveal_seconds=.85
var was_hidden=false
var startup_pins={}
var building_id=""
var building_local=false
var sampling_regions=[]
var local_cache_capacity=36
func regions_for(bounds):
	var result=[]
	if world.get("eastern_surfaces")==null:return result
	# Includes all neighbouring height/footprint probes as well as the cell.
	for surface in world.eastern_surfaces:
		var b=surface.manifest.bounds
		if b.east>=bounds.west-.2 and b.west<=bounds.east+.2 and b.north>=bounds.south-.2 and b.south<=bounds.north+.2:result.append(surface)
	return result
func pin_startup_cells():
	for group in [roots,local_roots]:
		for id in group:
			if group[id].get_meta("ready",false):startup_pins[id]=true
var work_profile={"maxChunkMs":0.0,"maxUploadMs":0.0,"cellsBuilt":0,"cancelled":0,"generationCpuMs":0.0,"uploadCpuMs":0.0,"generationYieldFrames":0,"candidates":0,"skippedHidden":0,"hiddenTicks":0}

func coarse_visible(distance):
	return distance>float(settings.scenery.coarse_transition_km[0]) and distance<coarse_visible_km

func expected_cells():
	var cells={}
	if prebaking:return cells
	if world.distance<local_prefetch_km:
		var center=Vector2i(floori(world.focus.x/.05),floori(world.focus.y/.05))
		for dy in [-1,0,1]:
			for dx in [-1,0,1]:
				var c=center+Vector2i(dx,dy)
				cells["local|%d|%d" % [c.x,c.y]]=true
	if not coarse_visible(world.distance):return cells
	if not world.contains(world.regional_manifest.bounds,world.focus.x,world.focus.y):
		for dy in [-1,0,1]:
			for dx in [-1,0,1]:cells["global|%d|%d" % [floori(world.focus.x)+dx,floori(world.focus.y)+dy]]=false
	else:
		for id in world.resident:
			if world.resident[id].descriptor.get("romaDetail",false):continue
			if world.resident[id].descriptor.kind=="regional":cells[id]=false
	return cells

func pending_cells():
	var pending=[]
	var expected=expected_cells()
	for id in expected:
		var group=local_roots if expected[id] else roots
		if not group.has(id) or not group[id].get_meta("ready",false):pending.append(id)
	return pending

func visible_pending_cells():
	# Prefetch work may continue in the background. Only work that can actually
	# contribute to this view prevents the loading screen from opening.
	var pending=[]
	if world.political_map!=null and world.political_map.weight_at(world.distance)>=1.:return pending
	var expected=expected_cells()
	for id in expected:
		if expected[id] and world.distance>=37.:continue
		var group=local_roots if expected[id] else roots
		if not group.has(id) or not group[id].get_meta("ready",false) or group[id].get_meta("reveal",0.)<.999:pending.append(id)
	return pending

func is_ready():
	if busy or not pending_cells().is_empty():return false
	var expected=expected_cells()
	for id in expected:
		var group=local_roots if expected[id] else roots
		if group.has(id) and group[id].get_meta("reveal",0.)<1.:return false
	return true

func _init(owner):
	world=owner
	settings=world.presentation.settings
	skip_cache=OS.get_cmdline_user_args().has("--scenery-skip-cache")
	var signature=["scenery-placement-cache-1",JSON.stringify(settings.scenery)]
	signature.append("coast-baseline="+str(OS.get_cmdline_user_args().has("--coast-baseline")))
	for path in ["coastal_focus.gd","world_coast.gd","coast_catalog.gd","data/world-coasts/manifest.json","data/coastal-focus/pellaro.json","data/coastal-focus/distance.bin","data/coastal-focus/coverage.bin"]:
		signature.append(FileAccess.get_sha256("res://"+path) if FileAccess.file_exists("res://"+path) else "missing")
	for path in ["regional_scenery.gd","northern_italy_world.gd","anatolia_surface.gd","data/anatolia/source-metres.bin","data/anatolia/land.png","eastern_surface.gd","data/levant/source-metres.bin","data/levant/land.png","data/levant/hydrology-supplement.json","data/egypt/source-metres.bin","data/egypt/land.png","data/sites.json","data/environment-presentation.json","habitat.gd","data/global/manifest.json"]:
		signature.append(FileAccess.get_sha256("res://"+path) if FileAccess.file_exists("res://"+path) else "missing")
	cache_signature="|".join(signature).sha256_text().substr(0,20)
	for path in ["data/eastern-regions.json","data/egypt/alluvium.png"]:
		if FileAccess.file_exists("res://"+path):cache_signature=(cache_signature+FileAccess.get_sha256("res://"+path)).sha256_text().substr(0,20)
	var factory=preload("res://canopy_assets.gd").new()
	for species in 6:
		for variant in 4:meshes.append(factory.build(species,variant))
	for species in 6:
		for variant in 4:coarse_meshes.append(factory.build(species,variant,true))
	for material in [meshes[0].surface_get_material(0),meshes[0].surface_get_material(1)]:
		var transition=settings.scenery.coarse_transition_km
		material.set_shader_parameter("coarse_transition_km",Vector2(transition[0],transition[1]))
		var local_transition=settings.scenery.local_transition_km
		material.set_shader_parameter("local_transition_km",Vector2(local_transition[0],local_transition[1]))
	rock_material=StandardMaterial3D.new()
	rock_material.albedo_color=Color("c0baa5")
	rock_material.albedo_texture=world.base_material.get_shader_parameter("quality_rock")
	rock_material.roughness=.98
	rock_material.vertex_color_use_as_albedo=true
	for variant in 4:
		var rock=boulder(variant);meshes.append(rock);coarse_meshes.append(rock)
		var arrays=rock.surface_get_arrays(0);var indices=PackedInt32Array()
		for i in range(0,arrays[Mesh.ARRAY_VERTEX].size(),3):indices.append_array(PackedInt32Array([i,i+2,i+1]))
		arrays[Mesh.ARRAY_INDEX]=indices
		var normals=arrays[Mesh.ARRAY_NORMAL]
		for i in normals.size():normals[i]=-normals[i]
		arrays[Mesh.ARRAY_NORMAL]=normals
		var solid=ArrayMesh.new();solid.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays);solid.surface_set_material(0,rock_material)
		arid_rocks.append(solid)
		meshes[24+variant]=solid;coarse_meshes[24+variant]=solid

func record_generation_chunk(begin):
	var elapsed=(Time.get_ticks_usec()-begin)/1000.0
	work_profile.maxChunkMs=max(work_profile.maxChunkMs,elapsed)
	work_profile.generationCpuMs+=elapsed

func boulder(variant):
	# Closed, original fractured outcrop: sloped planes rather than round pebbles.
	var rings=[]
	for level in 3:
		var ring=[]
		for side in 7:
			var angle=TAU*side/7
			var radius=(.007+variant*.001)*(1.0+.22*sin(side*3.7+variant))
			var taper=[1.0,1.05,.48][level]
			ring.append(Vector3(cos(angle)*radius*taper+level*.0015,[-.002,.004,.012][level]+sin(side*2.3+variant)*.0015,sin(angle)*radius*taper))
		rings.append(ring)
	var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for level in 2:
		for side in 7:
			var next=(side+1)%7
			for p in [rings[level][side],rings[level+1][side],rings[level][next],rings[level][next],rings[level+1][side],rings[level+1][next]]:
				surface.set_uv(Vector2(p.x,p.z)*65);surface.add_vertex(p)
	for side in 7:
		var next=(side+1)%7
		for p in [Vector3(0,-.003,0),rings[0][side],rings[0][next],Vector3(.003,.012,0),rings[2][next],rings[2][side]]:
			surface.set_uv(Vector2(p.x,p.z)*65);surface.add_vertex(p)
	surface.generate_normals();surface.set_material(rock_material)
	return surface.commit()

func tree_mesh(species):
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bark=Color("655642")
	cone(surface,Vector3(0,.009,0),.0018,.018,bark,6,.0012)
	if species==0:
		for item in [[Vector3(0,.024,0),.012,.018],[Vector3(-.007,.020,.003),.009,.013],[Vector3(.006,.021,-.004),.010,.015]]:
			cone(surface,item[0],item[1],item[2],Color("425d35"),7,item[1]*.37)
	elif species==1:
		for j in 3:cone(surface,Vector3(0,.017+j*.009,0),.013-j*.003,.020,Color("284b3c"),7,0.0)
	else:
		cone(surface,Vector3(0,.026,0),.0055,.038,Color("3b5031"),7,.001)
	surface.generate_normals()
	var material=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.vertex_color_is_srgb=true
	material.roughness=1
	material.metallic_specular=0
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	surface.set_material(material)
	return surface.commit()

func cone(surface,center,radius,height,color,sides,top):
	for i in sides:
		var a=TAU*i/sides;var b=TAU*(i+1)/sides
		var p=center+Vector3(cos(a)*radius,-height*.5,sin(a)*radius)
		var q=center+Vector3(cos(b)*radius,-height*.5,sin(b)*radius)
		var r=center+Vector3(cos(a)*top,height*.5,sin(a)*top)
		var s=center+Vector3(cos(b)*top,height*.5,sin(b)*top)
		surface.set_color(color.lightened(.035*cos(a)))
		for v in [p,r,q,q,r,s]:surface.add_vertex(v)

func tick():
	sync_surface_revision()
	quality.update(world.distance,world.water_time)
	for material in [meshes[0].surface_get_material(0),meshes[0].surface_get_material(1)]:material.set_shader_parameter("camera_distance",world.distance)
	if prebaking:return
	var hidden=world.distance>=coarse_visible_km
	if hidden:
		work_profile.hiddenTicks+=1
		if not was_hidden:work_profile.skippedHidden+=1
		was_hidden=true
	else:was_hidden=false
	var global_keys=[]
	if not world.contains(world.regional_manifest.bounds,world.focus.x,world.focus.y) and world.distance<coarse_prefetch_km:
		for offset in [Vector2i(0,0),Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1),Vector2i(-1,-1),Vector2i(1,-1),Vector2i(-1,1),Vector2i(1,1)]:
			global_keys.append("global|%d|%d" % [floori(world.focus.x)+offset.x,floori(world.focus.y)+offset.y])
	for id in roots.keys():
		var keep=(id in global_keys) if id.begins_with("global|") else world.resident.has(id)
		if keep:roots[id].set_meta("last_used",Time.get_ticks_msec())
		var pinned=startup_pins.has(id) and roots.size()<=18
		if (world.distance>=440. or roots.size()>18) and not keep and not pinned:actor_revision.retire(roots[id]);roots.erase(id);startup_pins.erase(id)
	for id in roots:
		var active=(id in global_keys) if id.begins_with("global|") else world.resident.has(id)
		actor_revision.set_property(roots[id],"visible",active and roots[id].get_meta("ready",false) and world.distance>settings.scenery.coarse_transition_km[0] and world.distance<190)
		update_reveal(roots[id])
	var local_keys=[]
	var cell=Vector2i(floori(world.focus.x/.05),floori(world.focus.y/.05))
	if world.distance<local_prefetch_km:
		for offset in [Vector2i(0,0),Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1),Vector2i(-1,-1),Vector2i(1,-1),Vector2i(-1,1),Vector2i(1,1)]:
			var c=cell+offset
			local_keys.append("local|%d|%d" % [c.x,c.y])
	for id in local_roots.keys():
		if id in local_keys:local_roots[id].set_meta("last_used",Time.get_ticks_msec())
		var pinned=startup_pins.has(id) and local_roots.size()<=local_cache_capacity
		# Bounded resident cache: a zoom out or a short visit elsewhere should
		# not throw away already-prepared close foliage after only 12 seconds.
		if (world.distance>=local_release_km or local_roots.size()>local_cache_capacity) and not id in local_keys and not pinned:
			actor_revision.retire(local_roots[id])
			local_roots.erase(id);startup_pins.erase(id)
	for id in local_roots:
		var ready=local_roots[id].get_meta("ready",false)
		if id in local_keys and ready and world.distance<37.:local_roots[id].set_meta("was_visible",true)
		actor_revision.set_property(local_roots[id],"visible",(id in local_keys or local_roots[id].get_meta("was_visible",false)) and ready and world.distance<37.)
		update_reveal(local_roots[id])
	var close_waiting=false
	if world.distance<37.:
		for id in local_keys:
			if not local_roots.has(id) or not local_roots[id].get_meta("ready",false):close_waiting=true;break
	if busy and not building_local and close_waiting:
		# Let the current coroutine notice its cancelled root before starting a
		# new job. Never clear busy while an older generation can still resume.
		if roots.has(building_id):actor_revision.retire(roots[building_id]);roots.erase(building_id)
	if prebaking or busy or world.distance>=coarse_prefetch_km or not world.queue.is_empty():return
	# All placements must use settled terrain, including close cells.
	for id in world.resident:
		if world.resident[id].reveal<1:return
	# Prepare focused detail, then the focused coarse cell. Never let eight
	# off-screen coarse neighbours delay the first close vegetation.
	var jobs=[]
	if world.distance<80.:
		jobs.append_array(local_keys);jobs.append_array(global_keys)
	else:
		if not local_keys.is_empty():jobs.append(local_keys[0])
		jobs.append_array(global_keys);jobs.append_array(local_keys)
	for id in jobs:
		var local=id.begins_with("local|")
		var group=local_roots if local else roots
		if group.has(id):continue
		var split=id.split("|");var step=.05 if local else 1.
		var lon=float(split[1])*step;var lat=float(split[2])*step
		build(id,{"west":lon,"east":lon+step,"south":lat,"north":lat+step},local)
		return
	for id in world.resident:
		if world.resident[id].descriptor.kind!="regional" or roots.has(id):continue
		build(id)
		return

func build(id,local_bounds={},is_local=false):
	actor_revision.begin()
	await _build_owned(id,local_bounds,is_local)
	actor_revision.end()
func _build_owned(id,local_bounds={},is_local=false):
	busy=true
	building_id=id;building_local=is_local
	var root=Node3D.new()
	root.visible=false;root.set_meta("ready",false);root.set_meta("last_used",Time.get_ticks_msec())
	world.vegetation_root.add_child(root)
	if is_local:local_roots[id]=root
	else:roots[id]=root
	var b=local_bounds if not local_bounds.is_empty() else world.tiles[id].bounds
	sampling_regions=regions_for(b)
	var sparse_arid=world.presentation.north_africa((b.west+b.east)*.5,(b.south+b.north)*.5)>.5
	var arid=settings.north_africa
	var cached=read_cache(id)
	if cached!=null:
		cache_hits+=1
		if prebaking:
			write_cache(id,cached);root.set_meta("ready",true);root.set_meta("plants",cached.plants);root.set_meta("rocks",cached.rocks);busy=false;return
		await upload_batches(id,root,b,is_local,sparse_arid,cached.batches,cached.colours,cached.customs,cached.plants,cached.rocks)
		return
	var rng=RandomNumberGenerator.new()
	rng.seed=abs(id.hash())+278
	var batches=[]
	var colours=[]
	var customs=[]
	for i in meshes.size():batches.append([]);colours.append([]);customs.append([])
	var accepted=0
	var plants=0;var rocks=0
	var tuning=settings.scenery
	var chunk_begin=Time.get_ticks_usec()
	for i in int(tuning.attempts):
		# Footprint/terrain checks vary in cost. Retain the candidate-count cap,
		# and yield earlier when the measured CPU slice reaches its time budget.
		# GPU-bound low-FPS views otherwise get only 4 ms of generation work per
		# slow frame, stretching a small CPU job into many seconds of wall time.
		var loading_budget=12. if world.detail_loading!=null and world.detail_loading.covering else clamp(world.get_process_delta_time()*500.,maxf(8.,float(tuning.generation_budget_ms)),12.)
		if i%int(tuning.yield_every)==0 or (i%8==0 and (Time.get_ticks_usec()-chunk_begin)/1000.0>=loading_budget):
			record_generation_chunk(chunk_begin)
			work_profile.generationYieldFrames+=1
			await world.get_tree().process_frame
			chunk_begin=Time.get_ticks_usec()
		var group=local_roots if is_local else roots
		if not is_instance_valid(root) or not group.has(id) or group[id]!=root:
			work_profile.cancelled+=1;busy=false;return
		var lon=rng.randf_range(b.west,b.east);var lat=rng.randf_range(b.south,b.north)
		work_profile.candidates+=1
		if not ground_land(lon,lat):continue
		var p=world.project(lon,lat)
		# Roma-only transition from the bounded authored hinterland into native cells.
		# Stable habitat noise avoids consuming RNG or changing other regions.
		if world.settlements!=null and world.settlements.roma_enabled and world.settlements.roma_visual.landscape.enabled:
			var c=world.settlements.roma_visual.center
			var radius=Vector2(p.x-c.x,p.z-c.z).length()
			if radius<1.6:
				if world.settlements.roma_visual.landscape.in_field(p-c) or habitat.noise(Vector2(p.x,p.z)*31)>smoothstep(.42,1.6,radius):continue
		if world.presentation.is_clear(Vector2(p.x,p.z)):continue
		var climate=world.presentation.climate(lon,lat,sampling_regions)
		var weights=world.presentation.weights(lat,climate)
		var africa=world.presentation.north_africa(lon,lat)
		var wet=world.presentation.fertile_plain(climate,0.0)
		# Reject empty habitat before expensive rendered-terrain height queries.
		var density=0.0;var rock_rate=0.0
		for family in 4:
			density+=weights[family]*settings.families[family].density
			rock_rate+=weights[family]*settings.families[family].rock_rate
		var woodland=smoothstep(.25,.65,habitat.cover(Vector2(p.x,p.z),climate.g,climate.b,0))
		var plant_rate=min(.92,woodland*density*(tuning.local_density if is_local else tuning.coarse_density))
		var choice=rng.randf()
		if africa>0:
			plant_rate*=lerp(1.0,lerp(arid.dry_plant_multiplier,1.0,wet),africa)
			rock_rate*=lerp(1.0,arid.loose_rock_multiplier,africa)
			rock_rate*=lerp(1.0,smoothstep(.43,.74,habitat.noise(Vector2(p.x,p.z)*.35)),africa)
		if choice>=plant_rate+rock_rate:continue
		if climate.a>.02 and world.presentation.over_river(Vector2(p.x,p.z),lon,lat):continue
		var is_rock=choice>=plant_rate
		if is_rock and africa>.5 and wet>.35:continue
		if not is_local and not is_rock:
			var footprint=arid.footprint_km if sparse_arid else tuning.coarse_footprint_km
			if world.presentation.is_clear(Vector2(p.x,p.z),footprint):continue
			if climate.a>.02 and world.presentation.over_river(Vector2(p.x,p.z),lon,lat,footprint):continue
			var coast_clear=true
			for direction in [Vector2(1,0),Vector2(-1,0),Vector2(0,1),Vector2(0,-1),Vector2(.707,.707),Vector2(-.707,.707),Vector2(.707,-.707),Vector2(-.707,-.707)]:
				var offset=world.unproject(p+Vector3(direction.x*footprint,0,direction.y*footprint))
				if not ground_land(offset.x,offset.y):coast_clear=false;break
			if not coast_clear:continue
		var h=ground_height(lon,lat)
		if not is_finite(h):continue
		if h<.003 or h>12.0:continue
		p.y=h
		var species=0;var size=1.0
		if not is_rock:
			if rng.randf()>1-smoothstep(1.8,2.7,h/1.5):continue
			var gradient_x=(ground_height(lon+.001,lat)-h)/(.111195*max(.3,cos(deg_to_rad(lat))))
			var gradient_z=(ground_height(lon,lat+.001)-h)/.111195
			if not is_finite(gradient_x) or not is_finite(gradient_z):continue
			var slope=1.0-1.0/sqrt(1.0+gradient_x*gradient_x+gradient_z*gradient_z)
			if rng.randf()>1-smoothstep(.15,.38,slope):continue
			var pick=rng.randf();var family=0
			while family<3 and pick>weights[family]:pick-=weights[family];family+=1
			size=rng.randf_range(settings.families[family].scale[0],settings.families[family].scale[1])
			if family==1:species=1 if h/1.5>1.1 or lat>50 else 3
			elif family==2:species=4
			elif family==3:species=5 if lat<36 and climate.b>.3 and rng.randf()<.65 else 3
			else:species=1 if h/1.5>1.4 else (2 if rng.randf()<.12 else 0)
			if rng.randf()<.20:size*=.5
			# Deliberate campaign-diorama canopy scale, not a measured tree height.
			size*=tuning.local_tree_scale if is_local else tuning.coarse_tree_scale
			if species==5 and is_local:size*=.65
			if africa>.5:
				species=5 if wet>.4 and climate.a>.08 and h<.45 else 4
				size*=arid.local_plant_scale if is_local else arid.coarse_plant_scale
			plants+=1
		else:
			species=6;size=rng.randf_range(.6,1.8);rocks+=1
			if africa>.5:
				# Fewer, larger outcrops only where existing height/slope supports them.
				var gx=(ground_height(lon+.001,lat)-h)/(.111195*max(.3,cos(deg_to_rad(lat))))
				var gz=(ground_height(lon,lat+.001)-h)/.111195
				if not is_finite(gx) or not is_finite(gz):rocks-=1;continue
				if h<.25 and gx*gx+gz*gz<.002:
					rocks-=1;continue
				size*=2.5
		var dimensions=Vector3(size,size*rng.randf_range(.85,1.2),size)
		if is_rock:dimensions*=Vector3(1.4,.55,.85)
		var basis=Basis(Vector3.UP,rng.randf()*TAU).scaled(dimensions)
		var custom=Color(1 if not is_local and not is_rock else 0,1 if is_local and not is_rock else 0,0,0)
		if not is_local and not is_rock:
			# Shear the stand's footprint onto the actual rendered tangent plane.
			# Each instance origin and all geographical terrain remain unchanged.
			var gx=world.unproject(p+Vector3(.1,0,0));var gz=world.unproject(p+Vector3(0,0,.1))
			var gradient=Vector3((ground_height(gx.x,gx.y)-h)/.1,0,(ground_height(gz.x,gz.y)-h)/.1)
			if not gradient.is_finite():plants-=1;continue
			custom.b=basis.x.dot(gradient)/dimensions.y;custom.a=basis.z.dot(gradient)/dimensions.y
		var variant=rng.randi_range(0,3)
		batches[species*4+variant].append(Transform3D(basis,p))
		var tint=Color(1,1,1)
		if is_rock:tint=Color(1.0-weights.y*.12,1.0-weights.z*.12,1.0-weights.z*.26)
		colours[species*4+variant].append(tint)
		customs[species*4+variant].append(custom)
		accepted+=1
		if accepted>=int(tuning.max_instances_per_cell):break
	record_generation_chunk(chunk_begin)
	write_cache(id,{"signature":cache_signature,"batches":batches,"colours":colours,"customs":customs,"plants":plants,"rocks":rocks})
	if prebaking:
		root.set_meta("ready",true);root.set_meta("plants",plants);root.set_meta("rocks",rocks);busy=false;return
	await upload_batches(id,root,b,is_local,sparse_arid,batches,colours,customs,plants,rocks)

func upload_batches(id,root,b,is_local,sparse_arid,batches,colours,customs,plants,rocks):
	actor_revision.begin()
	await _upload_batches_owned(id,root,b,is_local,sparse_arid,batches,colours,customs,plants,rocks)
	actor_revision.end()
func _upload_batches_owned(id,root,b,is_local,sparse_arid,batches,colours,customs,plants,rocks):
	var tuning=settings.scenery
	# Only packing immutable value arrays runs off-thread. GPU/scene work stays here.
	var worker=Thread.new()
	var started=worker.start(buffer_packer.pack.bind(batches,colours,customs))
	var buffers
	if started==OK:
		while worker.is_alive():await world.get_tree().process_frame
		buffers=worker.wait_to_finish()
	else:buffers=buffer_packer.pack(batches,colours,customs)
	var group=local_roots if is_local else roots
	if not is_instance_valid(root) or not group.has(id) or group[id]!=root:
		work_profile.cancelled+=1;busy=false;return
	var upload_begin=Time.get_ticks_usec()
	for species in meshes.size():
		if batches[species].is_empty():continue
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.use_custom_data=true
		mm.mesh=meshes[species] if is_local or sparse_arid else coarse_meshes[species]
		if quality.contains((b.west+b.east)*.5,(b.south+b.north)*.5):
			var asset_index=quality.regional_index(species,(b.west+b.east)*.5,(b.south+b.north)*.5)
			var replacement=quality.mesh_for(asset_index,not is_local and not sparse_arid)
			if replacement!=null:mm.mesh=replacement
		if sparse_arid and species>=tree_mesh_count:mm.mesh=arid_rocks[species-tree_mesh_count]
		mm.instance_count=batches[species].size()
		if not InstanceSource.publish(mm,buffers[species]):
			work_profile.cancelled+=1;busy=false;push_error("Invalid regional scenery instance upload");return
		var node=MultiMeshInstance3D.new()
		node.multimesh=mm
		if not is_local:node.extra_cull_margin=tuning.coarse_footprint_km
		node.visibility_range_end=tuning.local_visibility_km if is_local else tuning.coarse_visibility_km
		node.visibility_range_end_margin=tuning.local_fade_km if is_local else tuning.coarse_fade_km
		node.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if is_local else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(node)
		tree_count+=mm.instance_count
	root.set_meta("ready",true)
	root.set_meta("ready_at",Time.get_ticks_msec());root.set_meta("reveal",0.)
	root.set_meta("plants",plants);root.set_meta("rocks",rocks)
	work_profile.maxUploadMs=max(work_profile.maxUploadMs,(Time.get_ticks_usec()-upload_begin)/1000.0)
	work_profile.uploadCpuMs+=(Time.get_ticks_usec()-upload_begin)/1000.0
	work_profile.cellsBuilt+=1
	busy=false
	print("REGIONAL_SCENERY_READY ",id," asset_variants=28 plants=",plants," rocks=",rocks)

func ground_height(lon,lat):
	return Placement.height(world,lon,lat,Callable(self,"legacy_ground_sample").bind(lon,lat))
func ground_land(lon,lat):
	return Placement.land(world,lon,lat,Callable(self,"legacy_ground_land").bind(lon,lat))
func legacy_ground_land(lon,lat):return world.is_land(lon,lat,sampling_regions)
func legacy_ground_sample(lon,lat):
	var height=world.scenery_elevation(lon,lat,sampling_regions) if world.has_method("scenery_elevation") else world.elevation(lon,lat)
	return {"height":height}
func sync_surface_revision():
	var current=Placement.revision(world)
	if current==surface_revision:return
	surface_revision=current;startup_pins.clear()
	actor_revision.changed()
	# Discard both ready cells and in-flight roots. Existing coroutine ownership
	# checks then cancel generation/upload before it can attach stale transforms.
	for group in [roots,local_roots]:
		for node in group.values():
			node.visible=false;actor_revision.retire(node)
		group.clear()

func cache_file(id,published=false):
	return ("res://data/scenery-cache/" if published else "user://scenery-cache/")+cache_signature+"/"+id.replace("|","_")+".bin"

func read_cache(id):
	if skip_cache or Placement.revision(world)!=0:return null
	for published in [true,false]:
		var path=cache_file(id,published)
		if not FileAccess.file_exists(path):continue
		var f=FileAccess.open(path,FileAccess.READ);var payload=f.get_var(false)
		if not payload is Dictionary or payload.get("signature","")!=cache_signature:continue
		if payload.batches.size()!=meshes.size() or payload.colours.size()!=meshes.size() or payload.customs.size()!=meshes.size():continue
		return payload
	return null

func write_cache(id,payload):
	if skip_cache or Placement.revision(world)!=0:return
	var path=cache_file(id,prebaking)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if f!=null:
		f.store_var(payload);f.close();DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path));cache_writes+=1

func update_reveal(root):
	if not root.get_meta("ready",false):return
	var reveal=clamp(float(Time.get_ticks_msec()-int(root.get_meta("ready_at",Time.get_ticks_msec())))/(reveal_seconds*1000.),0.,1.)
	root.set_meta("reveal",reveal)
	for child in root.get_children():
		if child is GeometryInstance3D:
			child.set_meta("scenery_reveal",reveal)
			if child.multimesh.mesh.surface_get_material(0) is ShaderMaterial:child.set_instance_shader_parameter("scenery_reveal",reveal)
			actor_revision.set_property(child,"transparency",1.-(1.-smoothstep(0.,.45,world.political_map.blend))*reveal)

func resident_composition():
	var result={"plants":0,"rocks":0,"paletteVariants":meshes.size()}
	for group in [roots,local_roots]:
		for node in group.values():
			result.plants+=int(node.get_meta("plants",0));result.rocks+=int(node.get_meta("rocks",0))
	return result

func resident_vegetation():return resident_composition().plants

func resident_instances():
	var count=0
	for group in [roots,local_roots]:
		for node in group.values():
			for child in node.get_children():count+=child.multimesh.instance_count
	return count
