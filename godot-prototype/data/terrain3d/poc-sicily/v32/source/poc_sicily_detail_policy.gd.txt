extends RefCounted
## Geographic residency, independent of camera zoom. Retain overlap and avoid
## window thrashing while the focus remains safely inside the current 2x2 patch.
const EMPTY=Vector2i(99999,99999)
static func window_origin(dataset,point,previous=EMPTY):
	var span=dataset.size*dataset.spacing;var low=Vector2i(99999,99999);var high=-low
	for loc in dataset.maps:low=low.min(loc);high=high.max(loc)
	if previous!=EMPTY:
		var safe=Rect2(Vector2(previous)*span+Vector2.ONE*span*.25,Vector2.ONE*span*1.5)
		if safe.has_point(Vector2(point.x,point.z)):return previous
	var wanted=Vector2i(floori(point.x/span-.5),floori(point.z/span-.5))
	return Vector2i(clampi(wanted.x,low.x,maxi(low.x,high.x-1)),clampi(wanted.y,low.y,maxi(low.y,high.y-1)))
static func cells(dataset,origin):
	var result:Array[Vector2i]=[]
	for y in 2:
		for x in 2:
			var loc=origin+Vector2i(x,y)
			if dataset.maps.has(loc):result.append(loc)
	return result
static func choose(datasets,point,active=-1,previous=EMPTY):
	for index in datasets.size():
		var dataset=datasets[index]
		if not dataset.rect.has_point(Vector2(point.x,point.z)):continue
		var origin=window_origin(dataset,point,previous if index==active else EMPTY)
		if not cells(dataset,origin).is_empty():return {"index":index,"window":origin}
	return {"index":-1,"window":EMPTY}
