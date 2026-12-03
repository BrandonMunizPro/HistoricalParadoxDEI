extends Node3D
## Original building system in a private native-view session. No save writes.
const Frame=preload("res://terrain_coordinate_frame.gd")
var view_ref:WeakRef
var system
var sampler
var sites=[]
var resident={"native-detail":{"reveal":1.}}
var coastal_focus=null
var distance:
	get:return view_ref.get_ref().distance*.1
class NativeSampler extends RefCounted:
	var context
	var center=Vector3.ZERO
	func _init(owner):context=owner
	func configure_sampling(site,_presentation=false):center=context.project(site.lon,site.lat)
	func sample(offset):
		var geo=context.unproject(center+Vector3(offset.x,0,offset.y))
		return context.sample_placement_surface(geo.x,geo.y,Callable())
	func coast_candidates(_site,_distance):return []
func configure(view,city="roma"):
	view_ref=weakref(view)
	sites=read_json("data/sites.json").filter(func(site):return site.key==city)
	transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*10.),Vector3(-view.frame.origin_projected_km[0]*10.,0,-view.frame.origin_projected_km[1]*10.))
	sampler=NativeSampler.new(self)
	system=preload("res://settlement_building_system.gd").new(self,sampler,true)
	await system.prepare(get_tree())
	if not view.building_session.is_empty():
		if not system.model.restore(view.building_session):return false
	var id=sites[0].id
	if view.building_plot_anchors.has(id):
		system.sockets[id]=view.building_plot_anchors[id].duplicate()
		for child in system.root.get_children():child.free()
		system.displays.clear();system.plans.clear()
		var compatible=true
		for target in ["agriculture_1","grain_2","grain_3","grain_4"]:
			if not system.plan(id,1,target).valid:compatible=false
		system.plot_allocations[id]={"grainCompatible":compatible,"anchorM":[system.sockets[id][1].x*1000.,system.sockets[id][1].y*1000.],"plotSizeM":[100,100]}
	system.refresh()
	return system.ready
func read_json(path):return JSON.parse_string(FileAccess.get_file_as_string("res://"+path))
func project(lon,lat):
	var p=Frame.project_precise(lon,lat);return Vector3(p[0],0,p[1])
func unproject(point):
	var p=Frame.unproject_precise(point.x,point.z);return Vector2(p.lon,p.lat)
func terrain_publication_revision():return view_ref.get_ref().surface_authority.publication_revision
func sample_placement_surface(lon,lat,_legacy_policy):
	var sample=view_ref.get_ref().surface_authority.sample_surface(lon,lat)
	sample["height"]=sample.elevation_metres*.001 if sample.status=="ready" else NAN
	sample["land"]=sample.status=="ready" and sample.land_or_water=="land"
	return sample
func sample_placement_land(lon,lat,_legacy_policy):return sample_placement_surface(lon,lat,Callable()).land
func elevation(lon,lat):return sample_placement_surface(lon,lat,Callable()).height
func is_land(lon,lat):return sample_placement_surface(lon,lat,Callable()).land
func preserve_session():
	if system!=null and view_ref.get_ref()!=null:
		view_ref.get_ref().building_session=system.model.encode();view_ref.get_ref().building_plot_anchors.merge(system.sockets.duplicate(true),true)
func _process(_delta):
	if system!=null and system.ready:system.tick()
