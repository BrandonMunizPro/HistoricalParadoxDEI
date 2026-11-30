extends RefCounted
## Explicit root/producer census. This does not discover unregistered writers.
var generation=0
var signature=[]
var previous={}
func sample(selected,registered,obligations=[]):
	var blockers=obligations.duplicate();var next=[];var owners={}
	if not selected is Dictionary or selected.is_empty():return {"ready":false,"revision":-1,"generation":generation,"blockers":["Actor source census unavailable"],"owners":{}}
	var keys=selected.keys();keys.sort()
	for group in keys:
		var root=selected[group]
		if not registered.has(group) or not root is Node3D or not is_instance_valid(root) or root.is_queued_for_deletion() or registered[group].get("root")!=root:blockers.append("Unregistered or unavailable actor root: "+group);continue
		next.append([group,root.get_instance_id()])
		var producers=registered[group].get("producers",{})
		if producers.is_empty():blockers.append("No explicit producers for "+group)
		var names=producers.keys();names.sort()
		for name in names:
			var callback=producers[name];var value=callback.call() if callback is Callable and callback.is_valid() else -1
			var id=str(callback.get_object_id())+"/"+name if callback is Callable else name
			if not value is int or value<0:blockers.append("Owner unavailable: "+name);continue
			if previous.has(id) and value<previous[id]:blockers.append("Owner revision regressed: "+name);continue
			previous[id]=value;owners[name]=value;next.append([group,name,id,value])
	if next!=signature:generation+=1;signature=next
	return {"ready":blockers.is_empty(),"revision":generation if blockers.is_empty() else -1,"generation":generation,"blockers":blockers,"owners":owners,"groups":keys}
