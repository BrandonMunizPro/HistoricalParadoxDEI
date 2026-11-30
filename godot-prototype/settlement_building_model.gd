extends RefCounted
## Mutable local development state. Research/site records remain immutable.
signal changed
var definition={}
var nodes={}
var settlements={}
var provinces={}
var treasury=0
var turn=0
var last_error=""
func _init(data):
	definition=data
	for node in data.nodes:nodes[node.id]=node
	treasury=int(data.startingTreasury)
	for record in data.settlements:
		var slots=[]
		for i in int(record.capacity):slots.append({"index":i,"node":"","queue":{},"locked":i>=record.unlocked})
		for initial in record.initial:slots[initial.slot].node=initial.node
		# Coastal ports have their own reserved socket; other slots remain flexible.
		settlements[record.id]={"definition":record,"slots":slots}
		if not provinces.has(record.province):provinces[record.province]={"growth":0,"surplus":0}
func slot_context(settlement,index):
	if index==0:return "settlement"
	if settlement.definition.coastal and index==settlement.slots.size()-1:return "shore"
	return "land"
func reject(reason):last_error=reason;return false
func slot_at(id,index):
	if not settlements.has(id) or not index is int or index<0 or index>=settlements[id].slots.size():return {}
	return settlements[id].slots[index]
func exclusion_group(node):return node.get("exclusiveGroup",node.family)
func availability(id,index,node_id):
	var slot=slot_at(id,index)
	if slot.is_empty() or not nodes.has(node_id):return "Unknown building or slot"
	var settlement=settlements[id];var node=nodes[node_id];var context=slot_context(settlement,index)
	if slot.locked:return "Expand the settlement to unlock this slot"
	if not slot.queue.is_empty():return "Construction is already queued in this slot"
	if node.culture!=settlement.definition.culture:return "Different architectural culture"
	if node.has("eligibleClass") and node.eligibleClass!=("major" if settlement.definition.major else "minor"):return "Requires a "+node.eligibleClass+" settlement"
	if node.has("allowedPoliticalStatuses") and not settlement.definition.get("politicalStatus","") in node.allowedPoliticalStatuses:return "Requires an established eligible relationship with Rome"
	if node.fromBce<278 or node.toBce>278:return "Unavailable in 278 BCE"
	if context=="settlement" and node.family!="settlement":return "Reserved settlement centre"
	if context!="settlement" and node.family=="settlement":return "Requires settlement-centre slot"
	if context=="shore" and node.context!="shore":return "Reserved harbor slot"
	if context!="shore" and node.context=="shore":return "Requires a coastal harbor slot"
	if node.family=="agriculture" and not settlement.definition.cultivable:return "Requires cultivable hinterland"
	for resource in node.get("requirements",{}).get("resources",[]):
		if not resource in settlement.definition.get("resources",[]):return "Requires evidenced resource: "+resource
	for technology in node.get("requirements",{}).get("technologies",[]):
		if not technology in settlement.definition.get("technologies",[]):return "Requires technology: "+technology
	if node.get("recruitmentSource","")=="allied" and settlement.definition.get("alliedRecruitmentSources",[]).is_empty():return "Requires an established allied recruitment source"
	if node.get("historicalReview","")=="pending":return "Visual study available in the Roman catalog; historical availability is awaiting review"
	if slot.node=="" and not node.from.is_empty():return "Requires an earlier building"
	if slot.node!="" and not slot.node in node.from:return "Not an allowed upgrade from this building"
	for other in settlement.slots:
		if other.index==index:continue
		for existing in [other.node,other.queue.get("target","")]:
			if nodes.has(existing) and exclusion_group(nodes[existing])==exclusion_group(node):return "This building family already occupies another slot"
	if treasury<node.cost:return "Insufficient development treasury"
	return ""
func construct(id,index,node_id):
	last_error=availability(id,index,node_id)
	if last_error!="":return false
	var node=nodes[node_id];var slot=slot_at(id,index)
	treasury-=int(node.cost);slot.queue={"target":node_id,"remaining":int(node.turns),"paid":int(node.cost)}
	changed.emit();return true
func cancel(id,index):
	var slot=slot_at(id,index)
	if slot.is_empty() or slot.queue.is_empty():return reject("No construction to cancel")
	treasury+=int(slot.queue.paid);slot.queue={};last_error="";changed.emit();return true
func demolish(id,index):
	var slot=slot_at(id,index)
	if slot.is_empty() or index==0:return reject("The settlement centre cannot be demolished")
	if not slot.queue.is_empty():return reject("Cancel the queued construction first")
	if slot.node=="":return reject("Slot is already empty")
	if nodes[slot.node].family=="port" and nodes[slot.node].tier==1:return reject("Base harbor facilities cannot be demolished")
	slot.node="port_1" if nodes[slot.node].family=="port" else "";last_error="";changed.emit();return true
func effects(id):
	var result={}
	if not settlements.has(id):return result
	for slot in settlements[id].slots:
		if slot.node=="":continue
		for key in nodes[slot.node].effects:result[key]=result.get(key,0)+nodes[slot.node].effects[key]
	return result
func expand(id):
	if not settlements.has(id):return reject("Unknown settlement")
	var settlement=settlements[id];var unlocked=settlement.slots.filter(func(s):return not s.locked).size()
	if unlocked>=settlement.slots.size():return reject("Settlement is at maximum slot capacity")
	var cost=int(definition.expansionCosts[unlocked]);var province=provinces[settlement.definition.province]
	if province.surplus<cost:return reject("Requires %d provincial population surplus"%cost)
	province.surplus-=cost;settlement.slots[unlocked].locked=false;last_error="";changed.emit();return true
func advance_turn():
	turn+=1
	# Completed structures produce effects once per turn. New construction starts
	# contributing next turn, so completion order cannot change this turn's income.
	for id in settlements:
		var output=effects(id);treasury+=int(output.get("income",0))
		provinces[settlements[id].definition.province].growth+=int(output.get("growth",0))
	for province in provinces.values():
		while province.growth>=definition.growthThreshold:province.growth-=int(definition.growthThreshold);province.surplus+=1
	for settlement in settlements.values():
		for slot in settlement.slots:
			if slot.queue.is_empty():continue
			slot.queue.remaining-=1
			if slot.queue.remaining<=0:slot.node=slot.queue.target;slot.queue={}
	last_error="";changed.emit()
func encode():
	var records={}
	for id in settlements:records[id]=settlements[id].slots.duplicate(true)
	return JSON.stringify({"version":1,"turn":turn,"treasury":treasury,"provinces":provinces,"settlements":records})
func restore(text):
	var raw=JSON.parse_string(text)
	if not raw is Dictionary or raw.get("version")!=1:return reject("Incompatible development save")
	for key in ["turn","treasury"]:
		var value=raw.get(key,-1)
		if not (value is int or value is float) or not is_finite(value) or value<0 or value!=int(value):return reject("Invalid development counters")
	if not raw.get("settlements") is Dictionary or not raw.get("provinces") is Dictionary:return reject("Missing development state")
	# Validate atomically in a separate model; malformed files cannot partially apply.
	var candidate=get_script().new(definition);candidate.treasury=2147483647
	for id in settlements:
		var slots=raw.settlements.get(id)
		# Earlier local development saves used six city slots. Append two locked
		# slots; preserve completed buildings, queued work and all counters.
		if slots is Array and slots.size()==6 and settlements[id].definition.major and settlements[id].slots.size()==8:
			slots=slots.duplicate(true)
			for i in range(6,8):slots.append({"index":i,"node":"","queue":{},"locked":true})
		if not slots is Array or slots.size()!=settlements[id].slots.size():return reject("Invalid saved capacity")
		var locked=false
		for i in slots.size():
			var slot=slots[i]
			if not slot is Dictionary or slot.get("index")!=i or not slot.get("locked") is bool or not slot.get("node") is String or not slot.get("queue") is Dictionary:return reject("Invalid saved slot")
			if slot.locked:locked=true
			elif locked:return reject("Non-contiguous unlocked slots")
			if slot.locked and (slot.node!="" or not slot.queue.is_empty()):return reject("Locked slot contains a building")
			if slot.node!="":
				if not nodes.has(slot.node):return reject("Unknown saved building")
				var expected=slot_context(settlements[id],i);var node=nodes[slot.node]
				if (expected=="settlement")!=(node.family=="settlement") or (expected=="shore")!=(node.context=="shore"):return reject("Saved slot context mismatch")
				for prior in range(i):
					if slots[prior].node!="" and exclusion_group(nodes[slots[prior].node])==exclusion_group(node):return reject("Duplicate saved family")
			candidate.settlements[id].slots[i]={"index":i,"node":slot.node,"queue":{},"locked":slot.locked}
		if slots[0].locked or slots[0].node=="":return reject("Missing settlement centre")
		for i in slots.size():
			var queue=slots[i].queue
			if queue.is_empty():continue
			if not nodes.has(queue.get("target","")):return reject("Unknown queued building")
			var node=nodes[queue.target]
			var remaining=queue.get("remaining",-1)
			if not (remaining is int or remaining is float) or remaining!=int(remaining) or remaining<1 or remaining>node.turns or queue.get("paid")!=node.cost:return reject("Invalid queued work")
			if candidate.availability(id,i,queue.target)!="":return reject("Invalid saved upgrade")
			candidate.settlements[id].slots[i].queue={"target":queue.target,"remaining":int(queue.remaining),"paid":int(queue.paid)}
	for key in provinces:
		var province=raw.provinces.get(key)
		if not province is Dictionary:return reject("Missing province")
		for field in ["growth","surplus"]:
			var value=province.get(field,-1)
			if not (value is int or value is float) or not is_finite(value) or value!=int(value) or value<0:return reject("Invalid growth")
		if province.growth>=definition.growthThreshold:return reject("Unnormalized growth")
	settlements=candidate.settlements
	for key in provinces:provinces[key]={"growth":int(raw.provinces[key].growth),"surplus":int(raw.provinces[key].surplus)}
	treasury=int(raw.treasury);turn=int(raw.turn)
	last_error="";changed.emit();return true
