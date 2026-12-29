extends SceneTree
const Policy=preload("res://poc_sicily_detail_policy.gd")
func _initialize():
	var maps={}
	for y in range(-3,4):
		for x in range(-3,4):maps[Vector2i(x,y)]=true
	var dataset={"size":1024,"spacing":25.,"rect":Rect2(-76800,-76800,179200,179200),"maps":maps}
	var start=Policy.choose([dataset],Vector3.ZERO)
	assert(start.index==0 and Policy.cells(dataset,start.window).size()==4)
	var span=25600.
	# Crossing the old half-cell trigger does not thrash a still-covered window.
	for x in [span*.499,span*.501,span*.60]:
		var next=Policy.choose([dataset],Vector3(x,0,0),0,start.window)
		assert(next.window==start.window)
	var moved=Policy.choose([dataset],Vector3(span*.80,0,0),0,start.window)
	assert(moved.window!=start.window)
	var overlap=0
	for cell in Policy.cells(dataset,start.window):
		if Policy.cells(dataset,moved.window).has(cell):overlap+=1
	assert(overlap==2 and Policy.cells(dataset,moved.window).size()==4)
	var sparse=dataset.duplicate();sparse.maps={Vector2i(0,0):true}
	assert(Policy.cells(sparse,Policy.choose([sparse],Vector3.ZERO).window).size()==1)
	assert(Policy.choose([dataset],Vector3(1000000,0,0)).index==-1)
	var plugin=preload("res://poc_sicily_plugin.gd").new();plugin.datasets=[dataset];plugin.world={"distance":0.}
	for distance in [.65,11.99,12.01,39.99,40.01,119.99,120.01,299.99,300.01,2800.,8500.,30000.]:
		plugin.world.distance=distance
		assert(plugin.select_dataset(Vector3.ZERO)==0)
	plugin.free()
	print("POC_DETAIL_POLICY PASS bounded 2x2 residency, retained overlap, hysteresis, sparse coverage and outside rejection")
	quit()
