extends "res://tools/reset-profile.gd"
var failures=[]
var views=[]
var system
func check(value,message):
	if not value:failures.append(message);push_error(message)
func frames(count):
	for i in count:await process_frame;RenderingServer.force_draw()
func capture(name,id,index,distance):
	system.focus_slot(id,index);world.distance=distance;world.goal_distance=distance
	await frames(12)
	var before=Time.get_ticks_usec();var times=[]
	for i in 24:
		await process_frame;RenderingServer.force_draw();var now=Time.get_ticks_usec();times.append((now-before)/1000.);before=now
	var file=name+".png";check(root.get_texture().get_image().save_png(output+"/"+file)==OK,"Capture "+name)
	views.append({"name":name,"screenshot":file,"distanceKm":world.distance,"frames":statistics(times),"drawCalls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)})
func run():
	output="res://evidence/grain-farms/campaign";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	root.mode=Window.MODE_WINDOWED;root.size=Vector2i(1440,900)
	var start=Time.get_ticks_msec();world=load("res://world.tscn").instantiate();world.startup_preparation_requested=true;root.add_child(world)
	world.capture_done=true;world.automation_input_locked=true;system=world.settlements.building_system
	while world.detail_loading.covering and Time.get_ticks_msec()-start<240000:await process_frame;RenderingServer.force_draw()
	check(system.ready and not world.detail_loading.covering,"Normal startup completes with farm assets")
	if not system.ready or world.detail_loading.covering:
		FileAccess.open(output+"/runtime.json",FileAccess.WRITE).store_string(JSON.stringify({"passed":false,"failures":failures,"views":[],"startupMs":Time.get_ticks_msec()-start,"method":"Normal startup timed out before farm validation; previous captures are not evidence for this revision."},"  "))
		quit(1);return
	var startup=Time.get_ticks_msec()-start;var roma=""
	for id in system.sites:
		if system.sites[id].key=="roma":roma=id
	check(system.model.settlements[roma].slots.size()==8,"Rome uses eight slots")
	for id in system.model.settlements:
		if not system.model.settlements[id].definition.major:check(system.model.settlements[id].slots.size()==4,"Minor settlement keeps four slots")
	world.campaign_ui.close_panel()
	var levels=["agriculture_1","grain_2","grain_3","grain_4"]
	for i in 4:
		var node=levels[i];var reason=system.reason(roma,1,node);check(reason=="","Grain stage buildable in its bounded plot: "+node+" "+reason)
		if reason!="":break
		check(system.construct(roma,1,node),"Queue stage "+node)
		for j in int(system.model.nodes[node].turns):system.model.advance_turn()
		await frames(2)
		var display=system.displays.get(roma,{}).get(1,{})
		check(display.get("building","")==node,"Completed stage renders "+node)
		if display.get("environment")!=null:check(display.environment.statistics.fields==i+3,"Stage has its own crop field layout")
		await capture("roma-grain-"+str(i+1),roma,1,.22)
		for part in display.get("parts",[]):
			for corner in [Vector2(-.5,-.5),Vector2(.5,-.5),Vector2(.5,.5),Vector2(-.5,.5)]:check(system.plot_contains(roma,1,part.position+system.Composer.rotate(corner*part.footprint,part.angle)),"Building stays inside owned plot")
	if system.model.settlements[roma].slots[1].node=="grain_4":
		system.show_plots(roma,1);await capture("roma-grain-4-footprints",roma,1,.65)
		system.show_plots(roma,1);await capture("roma-grain-4-regional",roma,1,4.)
		world.campaign_ui.show_settlement(system.sites[roma]);world.campaign_ui.select_tab("Buildings");await capture("rome-eight-slots-ui",roma,1,.8)
	var ostia=""
	for id in system.sites:
		if system.sites[id].key=="ostia":ostia=id
	world.campaign_ui.close_panel()
	for i in 4:
		var node=levels[i];var budget_turns=0
		while system.model.treasury<system.model.nodes[node].cost and budget_turns<30:system.model.advance_turn();budget_turns+=1
		var reason=system.reason(ostia,1,node);check(reason=="","Minor-settlement grain stage buildable: "+node+" "+reason)
		if reason!="":break
		system.construct(ostia,1,node)
		for j in int(system.model.nodes[node].turns):system.model.advance_turn()
		await frames(2)
		check(system.displays.get(ostia,{}).get(1,{}).get("building","")==node,"Minor settlement renders "+node)
		await capture("ostia-grain-"+str(i+1),ostia,1,.22)
		for proxy in world.settlements.nodes.values():
			if proxy.get_meta("roma_lod","")=="" and proxy.get_meta("neapolis_lod","")=="":check(float(proxy.get_meta("footprint",1.))<=1.,"Overview proxies shrink before close-up inspection")
	world.campaign_ui.show_settlement(system.sites[ostia]);world.campaign_ui.select_tab("Buildings");await capture("ostia-four-slots-ui",ostia,1,.8)
	var saved=system.model.encode();var copy=system.Model.new(system.model.definition)
	check(copy.restore(saved) and copy.encode()==saved,"Eight-slot / grain-IV state round trips")
	var report={"passed":failures.is_empty(),"failures":failures,"startupMs":startup,"views":views,"stats":system.stats,"plotAllocations":system.plot_allocations,"method":"Native GPU normal-world startup, no user-save writes. Four sequential farm stages, identical close camera, plot bounds and actual terrain grounding. Forced-draw process-frame intervals are not normal-game FPS."}
	FileAccess.open(output+"/runtime.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("GRAIN_CAMPAIGN_RUNTIME ","PASS" if failures.is_empty() else failures);quit(0 if failures.is_empty() else 1)
