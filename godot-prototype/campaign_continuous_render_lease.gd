extends RefCounted
## Suppress only the covered original 3D presentation and new scenery jobs.
## The campaign camera/UI/simulation, existing producers and caches keep running.
var world_ref:WeakRef
var scenery_ref:WeakRef
var active=false
var previous_visibility=true
var previous_prefetch=0.
var acquisitions=0
func _init(world):world_ref=weakref(world)
func acquire():
	if active:return
	var world=world_ref.get_ref()
	if world==null:return
	previous_visibility=world.visible;world.visible=false
	if world.scenery!=null:
		scenery_ref=weakref(world.scenery);previous_prefetch=world.scenery.coarse_prefetch_km
		# This only stops tick() from starting another job. Do not use prebaking:
		# that flag changes cache destinations for an already-running producer.
		world.scenery.coarse_prefetch_km=0.
	active=true;acquisitions+=1
func release():
	if not active:return
	var world=world_ref.get_ref()
	if world!=null and not world.visible:world.visible=previous_visibility
	var scenery=scenery_ref.get_ref() if scenery_ref!=null else null
	if scenery!=null and scenery.coarse_prefetch_km==0.:scenery.coarse_prefetch_km=previous_prefetch
	active=false;scenery_ref=null
func snapshot():return {"active":active,"acquisitions":acquisitions,"scope":"Original 3D visibility and new scenery scheduling only; camera/UI/simulation are never paused"}
