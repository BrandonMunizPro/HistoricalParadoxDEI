extends RefCounted
## Existing mode data is presented inside the native world, without waking the
## reference renderer. Building snapshots are visual only, not contact cutover.
var owner
var labels:Node3D
var approved=[]
var research=[]
var frame_id=""
var water_time=0.
var ocean_materials={}
var water_lod=preload("res://campaign_water_lod.gd").new()
var ground_shaders=0
var actor_job
var actors
var actor_frame=""
var actor_revision=-2
var actor_error=""
var sicily_labels
func _init(renderer):
	owner=renderer;labels=Node3D.new();labels.name="NativeCampaignLabels";owner.viewport.add_child(labels)
	for item in owner.world.markers:
		var label=Label3D.new();label.text=item.label.text;label.billboard=BaseMaterial3D.BILLBOARD_ENABLED;label.no_depth_test=true;label.fixed_size=true;label.pixel_size=.001;label.font_size=22;label.outline_size=5;label.set_meta("sourceId",item.site.id);labels.add_child(label)
		approved.append({"node":label,"source":item})
	sicily_labels=preload("res://campaign_sicily_labels.gd").new(owner)
func shader_code(code,position):
	if "native_mode_adapter" in code:return code
	var declarations="\n// native_mode_adapter\n"+FileAccess.get_file_as_string("res://political_map.gdshaderinc")+"\n"
	code=code.replace("shader_type spatial;","shader_type spatial;"+declarations)
	var pattern=RegEx.new();pattern.compile("ALBEDO\\s*=\\s*sicily_campaign_ground\\([^;]+;")
	var match=pattern.search(code)
	if match!=null:
		var legacy="("+position+".xz*.001+sicily_detail_origin_km)"
		code=code.replace(match.get_string(),match.get_string()+"ALBEDO=mix(ALBEDO,political_land_color(sicily_detail_geo("+legacy+"),"+legacy+"),political_blend);")
	return code
func bind_mesh(material):
	var shader=Shader.new();shader.code=shader_code(material.shader.code,"local_point");material.shader=shader;ground_shaders+=1
func bind_terrain(terrain):
	if not terrain.has_meta("native_modes_bound"):
		var shader=Shader.new();shader.code=shader_code(terrain.material.shader_override.code,"v_vertex");terrain.material.shader_override=shader;terrain.set_meta("native_modes_bound",true);ground_shaders+=1
	var material=terrain.ocean_material
	if material==null or ocean_materials.has(material.get_instance_id()):return
	var code=shader_code(material.shader.code,"v_vertex")
	var water_albedo="ALBEDO = mix(ALBEDO, vec3(0.8), foam_mask);"
	code=code.replace(water_albedo,water_albedo+"ALBEDO=mix(ALBEDO,political_water_color(0.),political_blend);")
	code=code.replace("shader_type spatial;","shader_type spatial;\nuniform float native_water_time=0.;\n")
	var expression=RegEx.new();expression.compile("\\bTIME\\b");code=expression.sub(code,"native_water_time",true)
	var shader=Shader.new();shader.code=code;material.shader=shader;ocean_materials[material.get_instance_id()]=weakref(material)
	water_lod.bind(material)
func bind_region(view):
	for terrain in view.find_children("*","Terrain3D",true,false):bind_terrain(terrain)
func update_research():
	if owner.world.research_enabled and research.is_empty():
		for record in owner.world.research:
			var c=record.get("coordinates",{})
			if c==null or c.get("lon")==null or c.get("lat")==null:continue
			if not owner.world.contains(owner.world.manifest.bounds,c.lon,c.lat):continue
			var label=Label3D.new();label.text="·";label.modulate=Color("9ec8ba");label.billboard=BaseMaterial3D.BILLBOARD_ENABLED;label.no_depth_test=true;label.fixed_size=true;label.pixel_size=.001;label.font_size=18;label.set_meta("sourceRecord",record.duplicate(true));labels.add_child(label)
			research.append({"node":label,"geo":Vector2(c.lon,c.lat)})
		frame_id=""
	for item in research:item.node.visible=owner.world.research_enabled
func pick_site_at(screen):
	if not owner.presented or owner.area_id!="sicily":return false
	var best="";var nearest=26.
	for item in approved:
		var label=item.node
		if not label.visible or owner.native_camera.is_position_behind(label.position):continue
		var distance=owner.native_camera.unproject_position(label.position).distance_to(screen)
		if distance<nearest:nearest=distance;best=item.source.site.key
	if best.is_empty():return false
	owner.world.select_site(best);return true
func tick(delta):
	if owner.closing:return
	if owner.world.water_animation_enabled:water_time+=delta
	for id in ocean_materials.keys():
		var material=ocean_materials[id].get_ref()
		if material==null:ocean_materials.erase(id)
		else:material.set_shader_parameter("native_water_time",water_time)
	# New close-window terrain can publish while the reference UI stays open.
	bind_terrain(owner.base_view.terrain)
	water_lod.update(owner.world.distance)
	owner.base_view.marker_root.visible=false
	if is_instance_valid(owner.view):
		owner.view.marker_root.visible=false
		owner.view.detail_world.inland_water_material.set_shader_parameter("water_time",water_time)
	update_research()
	var changed=frame_id!=owner.owner_frame.frame_id()
	for item in approved:
		var site=item.source.site;var sample=owner.private_authority.sample_surface(site.lon,site.lat)
		item.node.visible=item.source.label.visible and sample.status=="ready"
		if sample.status=="ready":item.node.position=owner.owner_frame.geo_to_local(site.lon,site.lat,sample.elevation_metres+maxf(15.,owner.world.distance*2.))
		item.node.modulate=item.source.label.modulate
	if changed:
		for item in research:
			var sample=owner.private_authority.sample_surface(item.geo.x,item.geo.y)
			if sample.status=="ready":item.node.position=owner.owner_frame.geo_to_local(item.geo.x,item.geo.y,sample.elevation_metres+20.)
		frame_id=owner.owner_frame.frame_id()
	sicily_labels.tick()
	update_buildings()
func update_buildings():
	var system=owner.world.settlements.building_system
	var revision=system.source_revision()
	var next_frame=owner.owner_frame.frame_id()
	if actor_job!=null:
		if next_frame!=actor_frame or not actor_job.current():actor_job.cancel();actor_job=null
		else:
			actor_job.step(16,2000)
			if actor_job.phase=="ready":
				var candidate=actor_job.take();actor_job=null
				if candidate!=null:
					if actors!=null:actors.clear()
					actors=candidate;owner.viewport.add_child(actors.root)
			elif actor_job.phase=="failed":actor_error=actor_job.error;actor_job.cancel();actor_job=null
	if actor_job==null and revision>=0 and (actor_frame!=next_frame or actor_revision!=revision):
		if actors!=null and actor_frame!=next_frame:actors.clear();actors=null
		actor_frame=next_frame;actor_revision=revision
		actor_job=preload("res://terrain_campaign_actor_job.gd").new()
		if not actor_job.begin(owner.owner_frame,{"functional_buildings":system.root},Callable(system,"source_revision")):actor_error=actor_job.error;actor_job.cancel();actor_job=null
	if actors!=null:actors.sync_shader_uniforms()
func snapshot():return {"approvedLabels":approved.size(),"researchLabels":research.size(),"researchEnabled":owner.world.research_enabled,"waterTime":water_time,"groundShaders":ground_shaders,"functionalActorsReady":actors!=null,"actorError":actor_error,"actorJob":actor_job.snapshot() if actor_job!=null else {},"scope":"Native presentation of original mode/model data. Building contact/picking parity is not certified."}
func close():
	if actor_job!=null:actor_job.cancel();actor_job=null
	if actors!=null:actors.clear();actors=null
	if is_instance_valid(labels):labels.free()
