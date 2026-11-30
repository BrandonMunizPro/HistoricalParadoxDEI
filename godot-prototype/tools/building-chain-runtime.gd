extends "res://tools/reset-profile.gd"
## Exercises the normal-game feature; only disables writing the user's local save.
var failures=[]
var system
var views=[]
func check(value,message):
	if not value:failures.append(message);push_error(message)
func pause_frames(count):
	for i in count:
		await process_frame
		RenderingServer.force_draw()
func snapshot(name,id,index,distance=.20):
	system.focus_slot(id,index);world.distance=distance;world.goal_distance=distance
	await pause_frames(16)
	var samples=[];var before=Time.get_ticks_usec()
	for i in 30:
		await process_frame;RenderingServer.force_draw()
		var now=Time.get_ticks_usec();samples.append((now-before)/1000.);before=now
	var file=name+".png";check(root.get_texture().get_image().save_png(output+"/"+file)==OK,"Capture "+name)
	views.append({"name":name,"screenshot":file,"frames":statistics(samples),"drawCalls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"videoBytes":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)})
func turns(count):
	for i in count:system.model.advance_turn()
	await pause_frames(2)
func find_button(parent,prefix):
	if parent is Button and parent.text.begins_with(prefix):return parent
	for child in parent.get_children():
		var found=find_button(child,prefix)
		if found!=null:return found
	return null
func run():
	output="res://evidence/settlement-building-chains";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	root.mode=Window.MODE_WINDOWED;root.size=Vector2i(1440,900)
	var started=Time.get_ticks_msec()
	world=load("res://world.tscn").instantiate();world.startup_preparation_requested=true;root.add_child(world)
	world.capture_done=true;world.automation_input_locked=true
	system=world.settlements.building_system
	check(system.active,"Building chains enabled without feature opt-in")
	check(not system.autosave,"Test does not alter user's development save")
	while world.detail_loading.covering and Time.get_ticks_msec()-started<240000:
		await process_frame;RenderingServer.force_draw()
	check(system.ready and not world.detail_loading.covering,"Normal startup prepares authored building assets and sockets")
	var startup=Time.get_ticks_msec()-started
	var roma="";var ostia=""
	for id in system.sites:
		if system.sites[id].key=="roma":roma=id
		if system.sites[id].key=="ostia":ostia=id
	world.campaign_ui.show_settlement(system.sites[roma]);world.campaign_ui.select_tab("Buildings")
	await snapshot("normal-buildings-panel",roma,1,.8)
	var farm=find_button(world.campaign_ui.content,"Grain farm I")
	check(farm!=null and not farm.disabled,"Normal building panel offers a buildable farm")
	if farm!=null and not farm.disabled:farm.pressed.emit()
	check(system.model.settlements[roma].slots[1].queue.get("target","")=="agriculture_1","Actual UI choice queues the farm")
	var advance=find_button(world.campaign_ui.content,"Advance development turn")
	check(advance!=null,"Normal panel exposes development turn")
	if advance!=null:advance.pressed.emit()
	await pause_frames(2)
	check(system.displays.get(roma,{}).get(1,{}).get("building","")=="agriculture_1","Completed UI farm renders authored facility")
	world.campaign_ui.close_panel();await snapshot("roma-farm",roma,1)
	check(system.construct(roma,1,"grain_2"),"Grain branch has valid display placement: "+system.model.last_error)
	await turns(2)
	check(system.displays.get(roma,{}).get(1,{}).get("building","")=="grain_2","Completed grain branch replaces the display")
	await snapshot("roma-grain-farm",roma,1)
	check(system.construct(roma,2,"industry_1"),"Industry has distinct authored placement: "+system.model.last_error)
	await turns(1)
	check(system.displays.get(roma,{}).get(2,{}).get("building","")=="industry_1","Completed industry renders its display")
	await snapshot("roma-industry",roma,2)
	await turns(10)
	check(system.model.expand(roma),"Population surplus expands settlement")
	check(system.construct(roma,3,"religion_1"),"Religious chain has distinct sanctuary placement: "+system.model.last_error)
	await turns(2)
	check(system.displays.get(roma,{}).get(3,{}).get("building","")=="religion_1","Completed sanctuary renders its display")
	await snapshot("roma-sanctuary",roma,3)
	await snapshot("roma-building-districts",roma,0,1.2)
	await snapshot("roma-regional",roma,0,35.)
	await turns(15)
	check(system.model.expand(ostia) and system.model.expand(ostia),"Coastal expansion reaches reserved harbor slot")
	check(system.construct(ostia,3,"port_1"),"Coastline-validated harbor is buildable: "+system.model.last_error)
	await turns(2);await snapshot("ostia-harbor",ostia,3,.25)
	check(system.displays.get(ostia,{}).get(3,{}).get("building","")=="port_1","Port completion renders dock at shoreline")
	var reason=system.reason(ostia,3,"port_trade_2")
	check(reason=="","Trading-port branch terrain available: "+reason)
	if reason=="":system.construct(ostia,3,"port_trade_2");await turns(3)
	await snapshot("ostia-trade-harbor",ostia,3,.4)
	var saved=system.model.encode();var copy=system.Model.new(system.model.definition)
	check(copy.restore(saved) and copy.encode()==saved,"Live state including completed chains serializes exactly")
	FileAccess.open(output+"/runtime.json",FileAccess.WRITE).store_string(JSON.stringify({"passed":failures.is_empty(),"failures":failures,"startupMs":startup,"stats":system.stats,"views":views,"harbors":system.harbors.keys().map(func(id):return {"site":system.sites[id].key,"valid":system.harbors[id].valid,"reason":system.harbors[id].get("reason","")}),"state":JSON.parse_string(saved),"method":"Native GPU, normal feature activation/startup; no user-save writes. Forced draws accommodate window occlusion. 30 process-frame intervals/view; not isolated CPU/GPU timings."},"  "))
	print("BUILDING_CHAIN_RUNTIME ","PASS" if failures.is_empty() else failures);quit(0 if failures.is_empty() else 1)
