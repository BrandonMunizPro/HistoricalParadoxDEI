extends "res://northern_italy_world.gd"
## The original POC world, original live nodes and original simulation/UI.
var poc_in_place=false
var poc_sicily
var catana_contact_groups={}
var catana_contacts=[]
func river_view_signature():return super.river_view_signature()+"/poc-terrain/"+str(terrain_publication_revision())
func box_at(parent,pos,size,mat,angle=0.0):
	super.box_at(parent,pos,size,mat,angle)
	if not poc_in_place or parent!=city_root:return
	var key=str(mat.get_instance_id());var geo=unproject(pos)
	if not catana_contact_groups.has(key):catana_contact_groups[key]=[]
	catana_contact_groups[key].append({"geo":geo,"transform":city_batches[key].transforms[-1],"offset":pos.y-elevation(geo.x,geo.y)})
func _build_catana_owned():
	catana_contact_groups.clear();catana_contacts.clear()
	super._build_catana_owned()
	if not poc_in_place:return
	for node in city_root.get_children():
		if not node is MultiMeshInstance3D:continue
		var key=str(node.multimesh.mesh.material.get_instance_id())
		if catana_contact_groups.has(key):catana_contacts.append({"node":weakref(node),"instances":catana_contact_groups[key]})
	catana_contact_groups.clear()
func recontact_catana():
	# Retain the original nodes, meshes, instance identities, authored dimensions
	# and terrace offsets when the shared native fine surface changes underneath.
	actor_revision.begin()
	for group in catana_contacts:
		var node=group.node.get_ref()
		if node==null:continue
		for i in group.instances.size():
			var item=group.instances[i];var sample=terrain_surface_authority.sample_surface(item.geo.x,item.geo.y)
			if sample.status!="ready":continue
			var pose=item.transform;pose.origin.y=sample.elevation_metres*.001+item.offset
			node.multimesh.set_instance_transform(i,pose)
	actor_revision.end()
func _ready():
	var parent=get_parent()
	poc_in_place=parent!=null and parent.get_script()!=null and parent.get_script().resource_path=="res://campaign_boot.gd" and not OS.get_cmdline_user_args().has("--poc-plugin-baseline")
	super._ready()
	if poc_in_place:
		poc_sicily=preload("res://poc_sicily_plugin.gd").new();poc_sicily.name="SicilyPluginIntegration";add_child(poc_sicily);poc_sicily.configure(self)
func initialize_terrain_surface_service():
	if not poc_in_place:super.initialize_terrain_surface_service();return
	if terrain_surface_authority!=null:return
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854)
	terrain_surface_authority=preload("res://poc_surface_authority.gd").new(frame)
	terrain_surface_authority.register_provider("campaign-legacy-v1",preload("res://terrain_legacy_provider.gd").new(Callable(self,"legacy_surface_elevation")),true)
	terrain_migration_registry=preload("res://terrain_migration_registry.gd").new(terrain_surface_authority)
func is_land(lon,lat,local_surfaces=null):
	if poc_sicily!=null and poc_sicily.native_ready and poc_sicily.owns_ground(lon,lat):
		var sample=terrain_surface_authority.sample_surface(lon,lat)
		return sample.status=="ready" and sample.land_or_water=="land"
	return super.is_land(lon,lat,local_surfaces)
func is_settled():return super.is_settled() and (poc_sicily==null or poc_sicily.native_ready)
