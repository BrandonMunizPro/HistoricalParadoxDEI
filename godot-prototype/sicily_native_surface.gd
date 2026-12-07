extends RefCounted
var view_ref:WeakRef
var frame
func _init(view,coordinates):view_ref=weakref(view);frame=coordinates
func is_ready():
	var view=view_ref.get_ref()
	return view!=null and is_instance_valid(view.terrain) and is_instance_valid(view.parent_terrain)
func can_use_frame(candidate):return candidate.frame_id()==frame.frame_id()
func sample_surface(lon,lat,include_normal=false):
	if not is_ready():return {"status":"unavailable"}
	var view=view_ref.get_ref();var p=frame.geo_to_local(lon,lat)
	var t=view.terrain if view.fine_active and view.fine_rect.has_point(Vector2(p.x,p.z)) else view.parent_terrain
	if not t.data.has_regionp(p):return {"status":"out_of_coverage"}
	var h=t.data.get_surface_height(p)
	if not is_finite(h):return {"status":"unavailable"}
	return {"status":"ready","elevation_metres":h,"normal_local":t.data.get_normal(p) if include_normal else null,"land_or_water":"land" if h>=0. else "water"}
func sample_water_surface(_lon,_lat):return {"status":"ready","elevation_metres":0.,"nominalSeaLevel":true,"scope":"Native ocean waves are rendered; this is the nominal sea datum, not a wave-crest contact certificate."}
