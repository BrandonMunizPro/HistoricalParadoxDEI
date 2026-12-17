extends "res://detail_loading.gd"
## The reference scene is not a second landscape to warm behind the native map.
var renderer_ref:WeakRef
func _process(_delta):
	if startup_complete or renderer_ref==null:return
	var renderer=renderer_ref.get_ref()
	if renderer==null or renderer.closing:return
	var ready=false
	if renderer.presented and is_instance_valid(renderer.view):ready=renderer.view.detail_world.visible_detail_ready()
	elif renderer.base_presented and not renderer.busy and (world.distance>120. or renderer.select_area(world.focus,renderer.area_id).is_empty()):ready=renderer.base_view.base_ready
	if not ready:
		stable_frames=0;message.text="Preparing the landscape";detail.text="Terrain, forests and coastal detail";return
	stable_frames+=1;message.text="Finishing the campaign view";detail.text="Warming rendered detail"
	if stable_frames<6:return
	var elapsed=Time.get_ticks_msec()-began
	metrics.blockedMs=elapsed;metrics.releases.append({"ms":elapsed,"distance":world.distance,"focus":[world.focus.x,world.focus.y],"owner":"native"})
	metrics.visiblePendingAtRelease=0;preparation_started=true;preparation_done=true
	startup_complete=true;covering=false;screen.hide();set_process(false);set_process_input(false)
	print("NATIVE_VIEW_REVEALED ms=",elapsed," reference_renderer=false")
