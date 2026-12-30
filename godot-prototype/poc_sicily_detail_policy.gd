extends RefCounted
## Geographic residency, independent of camera zoom. Retain overlap and avoid
## window thrashing while the focus remains safely inside the current 2x2 patch.
const EMPTY=Vector2i(99999,99999)
static func footprints(dataset):return dataset.get("selectionRects",[dataset.rect])
static func contains(dataset,point):
	for rect in footprints(dataset):
		if rect.has_point(Vector2(point.x,point.z)):return true
	return false
static func window_shape(dataset):return dataset.get("windowShape",Vector2i(2,2))
static func focus_position(dataset,point,inset=64.):
	var best=Vector2(point.x,point.z);var distance=INF
	for rect in footprints(dataset):
		var inner=rect.grow(-inset);var candidate=Vector2(point.x,point.z).clamp(inner.position,inner.end);var d=Vector2(point.x,point.z).distance_squared_to(candidate)
		if d<distance:distance=d;best=candidate
	return Vector3(best.x,0.,best.y)
static func window_origin(dataset,point,previous=EMPTY):
	if dataset.has("fixedWindowOrigin"):return dataset.fixedWindowOrigin
	var span=dataset.size*dataset.spacing;var low=Vector2i(99999,99999);var high=-low
	for loc in dataset.maps:low=low.min(loc);high=high.max(loc)
	if previous!=EMPTY:
		var safe=Rect2(Vector2(previous)*span+Vector2.ONE*span*.25,Vector2.ONE*span*1.5)
		if safe.has_point(Vector2(point.x,point.z)):return previous
	var wanted=Vector2i(floori(point.x/span-.5),floori(point.z/span-.5))
	return Vector2i(clampi(wanted.x,low.x,maxi(low.x,high.x-1)),clampi(wanted.y,low.y,maxi(low.y,high.y-1)))
static func cells(dataset,origin):
	var result:Array[Vector2i]=[];var shape=window_shape(dataset)
	assert(shape.x>0 and shape.y>0 and shape.x*shape.y<=4,"Shared fine window exceeds resident budget")
	for y in shape.y:
		for x in shape.x:
			var loc=origin+Vector2i(x,y)
			if dataset.maps.has(loc):result.append(loc)
	return result
static func choose(datasets,point,active=-1,previous=EMPTY):
	for index in datasets.size():
		var dataset=datasets[index]
		if not contains(dataset,point):continue
		var origin=window_origin(dataset,point,previous if index==active else EMPTY)
		if not cells(dataset,origin).is_empty():return {"index":index,"window":origin}
	return {"index":-1,"window":EMPTY}
static func intersects_view(dataset,camera):
	if camera==null or not camera.is_inside_tree():return false
	var heights=dataset.get("viewHeightRange",Vector2(-1024.,4096.))
	for r in footprints(dataset):
		var bounds=AABB(Vector3(r.position.x,heights.x,r.position.y),Vector3(r.size.x,heights.y-heights.x,r.size.y));var visible=true
		for plane in camera.get_frustum():
			if plane.is_point_over(bounds.get_support(-plane.normal)):visible=false;break
		if visible:return true
	return false
static func choose_in_view(datasets,point,active=-1,previous=EMPTY,camera=null):
	# Real focus ownership retains precedence. Only explicitly opted-in Italy
	# patches can remain when the focus moves beyond their visible footprint.
	var choice=choose(datasets,point,active,previous)
	if choice.index>=0 or camera==null:return choice
	var candidates=[];var p=Vector2(point.x,point.z)
	for index in datasets.size():
		var dataset=datasets[index]
		if not dataset.get("retainInView",false) or not intersects_view(dataset,camera):continue
		var distance=INF
		for r in footprints(dataset):distance=minf(distance,p.distance_squared_to(p.clamp(r.position,r.end)))
		candidates.append({"index":index,"distance":-1. if index==active else distance})
	candidates.sort_custom(func(a,b):return a.distance<b.distance)
	for candidate in candidates:
		var index=candidate.index;var dataset=datasets[index];var origin=window_origin(dataset,point,previous if index==active else EMPTY)
		if not cells(dataset,origin).is_empty():return {"index":index,"window":origin}
	return choice
