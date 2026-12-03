extends RefCounted
## Private contact ownership. Fresh certified stages must be supplied after retirement.
var grounding
var supports=[]
var context
var phase="idle"
var generation=0
var reason=""
var trace=[]
var root_ref:WeakRef
var original_visible=true
func current():
	if phase!="active" or grounding==null or not grounding.current():return false
	for support in supports:
		if not support.current():return false
	return true
func publish(floors,meshes:Array):
	if phase not in ["idle","rebuild_required"] or (grounding!=null and grounding.committed):reason="Previous contact ownership must retire first";return false
	if not floors.current() or not floors.context.current():reason="Fresh current contact stages required";return false
	for support in meshes:
		if support.grounding!=floors or not support.current():reason="Support stages must share current floor ownership";return false
	var root=floors.actors.root
	if root_ref==null or root_ref.get_ref()!=root:root_ref=weakref(root);original_visible=root.visible
	grounding=floors;supports=meshes.duplicate();context=floors.context;generation+=1;phase="active";reason="";root.visible=original_visible;trace.append("published:"+str(generation));return true
func sample_placement_surface(lon,lat):
	if not current():return {"status":"unavailable","reason":"Private contacts require rebuild","height":NAN,"land":false}
	return context.sample_placement_surface(lon,lat)
func retire(why="source changed"):
	if phase in ["idle","rebuild_required"]:return true
	phase="retiring";reason=why
	# Close queries before touching meshes, including when context is already stale.
	context.close();trace.append("queries-retired")
	var root=root_ref.get_ref()
	if root!=null:root.visible=false
	for i in range(supports.size()-1,-1,-1):
		if not supports[i].committed:continue
		if not supports[i].rollback():phase="restore_failed";reason=supports[i].last_error;return false
		trace.append("support-restored:"+str(i))
	if grounding.committed:
		if not grounding.rollback():phase="restore_failed";reason=grounding.last_error;return false
		trace.append("floors-restored")
	phase="rebuild_required";return true
func poll():
	if current():return true
	if phase=="active":retire("Contact source, terrain, frame or private actor changed")
	return false
func detach():
	if not retire("Private contacts detached"):return false
	var root=root_ref.get_ref() if root_ref!=null else null
	if root!=null:root.visible=original_visible
	phase="closed";return true
func snapshot():return {"phase":phase,"generation":generation,"current":current(),"reason":reason,"trace":trace.duplicate(),"eligibleForPublication":false}
