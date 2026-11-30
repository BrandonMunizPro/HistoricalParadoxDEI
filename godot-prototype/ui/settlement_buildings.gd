extends VBoxContainer
## Normal campaign-panel building choices. Uses the local development model.
var ui
var system
var settlement_id=""
var selected=1
var message=""
func setup(owner,buildings,id):
	ui=owner;system=buildings;settlement_id=id
	system.model.changed.connect(render);render()
func choose_slot(index):
	selected=index;message="";render()
	ui.inspect_slot(system,system.sites[settlement_id],index)
func action(call):
	if not call.call():message=system.model.last_error
	else:message=""
	render()
func render():
	for child in get_children():remove_child(child);child.queue_free()
	var model=system.model;var settlement=model.settlements[settlement_id]
	var province=model.provinces[settlement.definition.province]
	ui.label(self,"BUILDINGS  ·  "+("City" if settlement.definition.major else "Minor settlement"),true)
	ui.label(self,"Development turn %d  ·  Treasury %d\n%s: growth %d/%d  ·  population surplus %d"%[model.turn,model.treasury,settlement.definition.province.capitalize(),province.growth,model.definition.growthThreshold,province.surplus])
	var output=model.effects(settlement_id);var values=[]
	for key in output:values.append(key.capitalize()+" "+("+" if output[key]>=0 else "")+str(output[key]))
	ui.label(self," · ".join(values))
	ui.label(self,"Development prototype · provisional balance. Development turns advance building work, not campaign warfare.")
	ui.button(self,"Roman building catalog · 3D previews",ui.inspect_slot.bind(system,system.sites[settlement_id],selected,true))
	var grid=GridContainer.new();grid.columns=2;grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL;add_child(grid)
	for slot in settlement.slots:
		var text="Locked — settlement expansion required" if slot.locked else "Empty building slot"
		if slot.node!="":text=model.nodes[slot.node].name
		if model.slot_context(settlement,slot.index)=="shore":text="Harbor · "+text
		if not slot.queue.is_empty():text+="\nBuilding "+model.nodes[slot.queue.target].name+" · %d turns"%slot.queue.remaining
		var button=ui.button(grid,("› " if slot.index==selected else "")+str(slot.index+1)+". "+text,choose_slot.bind(slot.index))
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL;button.custom_minimum_size=Vector2(150,64)
		button.alignment=HORIZONTAL_ALIGNMENT_LEFT;button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var slot=settlement.slots[selected]
	ui.label(self,"Slot %d · 100 × 100 m allocated plot"%(selected+1))
	if message!="":ui.label(self,message,false,Color("a44833"))
	if not slot.queue.is_empty():
		ui.button(self,"Cancel construction · refund %d"%slot.queue.paid,action.bind(func():return model.cancel(settlement_id,selected)))
	elif not slot.locked:
		ui.label(self,"CHOOSE A BUILDING" if slot.node=="" else "UPGRADE OPTIONS",true)
		var context=model.slot_context(settlement,selected);var count=0
		for node in model.nodes.values():
			if node.get("historicalReview","")=="pending":continue
			if slot.node=="" and not node.from.is_empty():continue
			if slot.node!="" and not slot.node in node.from:continue
			if context=="settlement" and node.family!="settlement":continue
			if context!="settlement" and node.family=="settlement":continue
			if (context=="shore")!=(node.context=="shore"):continue
			var error=system.reason(settlement_id,selected,node.id)
			var effects=[]
			for key in node.effects:effects.append(key+" "+str(node.effects[key]))
			var button=ui.button(self,node.name+" · %d · %d turns"%[node.cost,node.turns],action.bind(func():return system.construct(settlement_id,selected,node.id))," · ".join(effects)+("\n"+error if error!="" else ""))
			button.disabled=error!="";count+=1
			if error!="":ui.label(self,error)
		if count==0:ui.label(self,"This building has reached the end of its chain.")
		if selected>0 and slot.node!="":ui.button(self,"Demolish / return harbor to base",action.bind(func():return model.demolish(settlement_id,selected)))
	if system.ready:ui.button(self,"Inspect selected district on map",func():system.focus_slot(settlement_id,selected);render())
	if system.ready:ui.button(self,"Show / hide allocated slot footprints",func():system.show_plots(settlement_id,selected))
	if system.world.has_meta("settlement_inspection"):ui.button(self,"Return to campaign camera",func():system.leave_inspection();render())
	var unlocked=settlement.slots.filter(func(s):return not s.locked).size()
	if unlocked<settlement.slots.size():ui.button(self,"Expand settlement · %d population surplus"%model.definition.expansionCosts[unlocked],action.bind(func():return model.expand(settlement_id)))
	ui.button(self,"Advance development turn",model.advance_turn)
	if system.stats.saveError!="":ui.label(self,"Development save unavailable; changes currently remain in this session.")
