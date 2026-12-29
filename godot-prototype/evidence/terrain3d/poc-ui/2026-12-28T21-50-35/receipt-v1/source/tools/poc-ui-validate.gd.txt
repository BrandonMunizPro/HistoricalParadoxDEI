extends SceneTree
var world
var ui
var failures=[]
var checks=0
var boot
var render_drained=false
func render_fence():call_deferred("mark_render_drained")
func mark_render_drained():render_drained=true
func _initialize():call_deferred("run")
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func run():
	var source_hashes={}
	for file in ["tools/poc-ui-validate.gd","world.tscn",preload("res://poc_sicily_plugin.gd").RUNTIME.trim_prefix("res://")]:source_hashes[file]=FileAccess.get_sha256("res://"+file)
	boot=load("res://campaign_boot.tscn").instantiate();root.add_child(boot)
	var boot_deadline=Time.get_ticks_msec()+180000
	while Time.get_ticks_msec()<boot_deadline:
		await process_frame;world=boot.get_node_or_null("CampaignWorld")
		if world!=null and world.get("poc_sicily")!=null and world.poc_sicily.native_ready:break
	check(world!=null and world.poc_sicily!=null and world.poc_sicily.native_ready,"Actual original POC Sicily plugin boot for UI regression")
	if world==null or world.poc_sicily==null or not world.poc_sicily.native_ready:quit(1);return
	world.capture_done=true;world.settlements.building_system.autosave=false
	ui=world.campaign_ui
	var loading_started=Time.get_ticks_msec()
	while world.detail_loading!=null and world.detail_loading.covering and Time.get_ticks_msec()-loading_started<360000:await process_frame
	check(world.detail_loading==null or not world.detail_loading.covering,"Startup screen releases before UI input checks")
	if world.detail_loading!=null and world.detail_loading.covering:
		push_error("Campaign UI validation timed out waiting for startup readiness");quit(1);return
	for i in 4:await process_frame
	check(world.sites.size()==35,"Approved sites retained")
	check(world.research.size()==687,"Research retained")
	check(ui.top.get_child(0).mouse_filter==Control.MOUSE_FILTER_IGNORE,"Sculptural header decoration cannot intercept input")
	ui.reduced_motion=true
	var click=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true;click.position=ui.top_pull.get_global_rect().get_center()
	root.push_input(click,true);await process_frame
	click=click.duplicate();click.pressed=false;root.push_input(click,true);await process_frame
	check(world.selected=="","Pull-tab pointer input does not select map locations")
	check(ui.top_collapsed and not ui.bottom_collapsed and not ui.top.visible and ui.hud.visible,"Header collapses independently")
	ui.bottom_pull.pressed.emit()
	check(ui.top_collapsed and ui.bottom_collapsed and not ui.hud.visible,"Both chrome regions collapse")
	check(ui.top_pull.visible and ui.bottom_pull.visible,"Both decorative pull tabs remain accessible")
	check(not ui.obscures_marker(Vector2(700,70)),"Collapsed header releases map space")
	ui.top_pull.pressed.emit()
	check(not ui.top_collapsed and ui.bottom_collapsed and ui.top.visible,"Header expands without expanding HUD")
	ui.bottom_pull.pressed.emit()
	check(not ui.bottom_collapsed and ui.hud.visible,"Bottom HUD expands again")
	ui.reduced_motion=false
	for name in ui.SECTIONS:
		ui.nav[name].pressed.emit()
		check(ui.active_section==name and ui.panel.visible,"Navigation opens "+name)
		for tab in ui.tab_row.get_children():
			tab.pressed.emit();check(ui.active_tab==tab.text,"Tab selected "+tab.text)
		check(ui.content.get_child_count()>0,"Panel content exists")
	world.select_site("roma");check(ui.selected_site.name=="Roma" and world.selected=="roma","Settlement selection connected")
	check(world.goal_focus.distance_to(Vector2(world.sites[0].lon,world.sites[0].lat))<.0001,"Canonical camera focus retained")
	ui.select_tab("Future systems")
	# Construction moved to the Buildings tab; these five remain future systems.
	check(ui.content.get_child_count()==5,"All current unimplemented settlement systems labelled")
	ui.open_panel("Military");ui.nav.Military.grab_focus()
	ui.show_menu();await process_frame
	check(is_instance_valid(ui.modal) and ui.blocks_camera(),"Modal blocks camera")
	var controls=[];ui.collect_focus(ui.modal,controls)
	var labels=controls.filter(func(control):return control is Button).map(func(control):return control.text)
	check(labels.has("Continue") and labels.has("Settings") and labels.has("Artwork & licenses"),"Original campaign/menu/settings/credits controls remain available")
	for prefix in ["New Campaign","Load","Save","Exit"]:
		var actions=ui.modal_box.get_children().filter(func(control):return control is Button and control.text.begins_with(prefix))
		check(actions.size()==1 and actions[0].disabled,"Original unsupported action remains disabled: "+prefix)
	var tab_event=InputEventKey.new();tab_event.pressed=true;tab_event.keycode=KEY_TAB
	ui._input(tab_event);check(ui.modal.is_ancestor_of(root.gui_get_focus_owner()),"Modal focus trapped")
	var orbit=InputEventMouseMotion.new();orbit.button_mask=MOUSE_BUTTON_MASK_RIGHT;orbit.relative=Vector2(20,0)
	var yaw_before=world.yaw;world._unhandled_input(orbit);check(world.yaw==yaw_before,"Modal rejects map orbit")
	var escape=InputEventKey.new();escape.pressed=true;escape.keycode=KEY_ESCAPE
	ui._input(escape);check(not is_instance_valid(ui.modal) and ui.panel.visible,"Escape closes modal before panel")
	check(root.gui_get_focus_owner()==ui.nav.Military,"Focus restored")
	ui._input(escape);check(not ui.panel.visible,"Escape closes panel")
	world._unhandled_input(orbit);check(world.yaw!=yaw_before,"Map orbit works outside panels")
	ui.show_settings();ui.reduced_motion=true;ui.close_modal()
	ui.activate("Diplomacy");check(is_instance_valid(ui.modal),"Diplomacy dialog opens");ui.close_modal()
	ui.activate("Decisions");check(is_instance_valid(ui.modal),"Decisions dialog opens");ui.close_modal()
	ui.open_panel("Provinces");ui.select_tab("Settlements")
	var search=ui.content.get_child(1);var results=ui.content.get_child(2)
	check(results.get_child_count()==35,"Empty search lists every approved site")
	search.text="roma";search.text_changed.emit("roma");check(results.get_child_count()==1,"Search filters canonical names")
	search.text_changed.emit("no such settlement");check(results.get_child(0) is Label,"Search empty state")
	search.text="";search.text_changed.emit("")
	for i in 30:await process_frame
	var scrolling=ui.content.get_parent();scrolling.scroll_vertical=100;await process_frame
	check(scrolling.scroll_vertical>0,"Management panel content scrolls")
	scrolling.scroll_vertical=0
	var output="res://evidence/terrain3d/poc-ui/"+Time.get_datetime_string_from_system().replace(":","-");DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(output+"/desktop.png")
		root.content_scale_size=Vector2i(1000,700);root.size=Vector2i(1000,700);ui.layout()
		for i in 10:await process_frame
		for key in ui.nav_icons:
			check(ui.nav[key].get_global_rect().encloses(ui.nav_icons[key].get_global_rect()),"HUD icon remains inside navigation cell: "+key)
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(output+"/small.png")
		ui.show_settings()
		for i in 10:await process_frame
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(output+"/modal-small.png")
		ui.close_modal()
		check(ui.panel.size.x<root.get_visible_rect().size.x,"Small viewport retains visible map")
		var panel_height=ui.panel.size.y
		ui.set_chrome_collapsed(true,true);ui.set_chrome_collapsed(false,true)
		check(ui.panel.size.y>panel_height,"Collapsing bars releases panel space")
		ui.set_chrome_collapsed(true,false);ui.set_chrome_collapsed(false,false)
	ui.close_panel()
	ui.reduced_motion=false;ui.open_panel("Military");ui.show_dialog("Focus check","Temporary validation dialog");ui.close_modal()
	check(ui.panel.modulate.a==1.,"Interrupted panel animation remains visible")
	ui.reduced_motion=true;ui.open_panel("Provinces");ui.select_tab("Settlements")
	for i in 4:await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(output+"/small.png")
	var model_before=world.settlements.building_system.model.encode()
	var map_camera=world.camera.get_instance_id()
	var catana=world.sites.filter(func(site):return site.key=="catana")[0]
	ui.inspect_slot(world.settlements.building_system,catana,0)
	for i in 15:await process_frame
	var inspection
	for child in ui.modal_box.get_children():
		if child.get_script()!=null and child.get_script().resource_path=="res://ui/slot_inspection.gd":inspection=child
	check(inspection!=null,"Original district inspection opens inside native Sicily POC")
	if inspection!=null:
		check(inspection.camera.current and inspection.viewport!=root and inspection.viewport.get_world_3d()!=world.get_world_3d(),"Original inspection retains its separate world and camera")
		check(world.poc_sicily.render_space.geometry.all(func(ref):var node=ref.get_ref();return node==null or node.get_viewport()==root),"Map adapter excludes original inspection viewport geometry")
		inspection.toggle_catalog()
		for i in 15:await process_frame
		check(not inspection.preview_id.is_empty(),"Original Roman art catalog still selects a preview")
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(output+"/inspection.png")
	ui.close_modal()
	check(world.camera.get_instance_id()==map_camera and world.camera.current,"Returning from inspection retains original map camera")
	check(world.settlements.building_system.model.encode()==model_before,"Read-only inspection preserves original development state")
	world.jump("overview");world.focus=world.goal_focus;world.distance=world.goal_distance;world.queue_tiles()
	ui.close_panel();root.content_scale_size=Vector2i(1920,1080);root.size=Vector2i(1920,1080);ui.layout()
	var cleanup_start=Time.get_ticks_msec()
	for i in 30000:
		await process_frame
		if i>90 and world.is_settled():break
		if Time.get_ticks_msec()-cleanup_start>30000:break
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(output+"/campaign.png")
		var terrain=world.poc_sicily.coarse;var frame=world.poc_sicily.frame;var proxy=world.poc_sicily.proxy_camera.global_position
		var span=terrain.ocean_mesh_size*pow(2.,terrain.ocean_mesh_lods-2)*terrain.ocean_vertex_spacing
		print("POC_OVERVIEW_WATER_COVERAGE camera=",proxy," size=",terrain.ocean_mesh_size," spacing=",terrain.ocean_vertex_spacing," lods=",terrain.ocean_mesh_lods," conservativeRadius=",span)
		for lon in [12.,15.8]:
			for lat in [36.4,38.35]:
				var point=frame.geo_to_local(lon,lat)
				check(Vector2(point.x-proxy.x,point.z-proxy.z).length()<span,"Native water still covers Sicily in distant original-POC view")
		root.content_scale_size=Vector2i(1672,941);root.size=Vector2i(1672,941);ui.layout()
		for i in 8:await process_frame
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(output+"/reference-size.png")
		ui.reduced_motion=false;ui.toggle_top();ui.toggle_bottom();ui.toggle_top();ui.toggle_top()
		await create_timer(.35).timeout
		check(ui.top_collapsed and ui.bottom_collapsed and not ui.top.visible and not ui.hud.visible,"Rapid independent collapse animations settle")
		await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(output+"/both-collapsed.png")
	for file in source_hashes:check(source_hashes[file]==FileAccess.get_sha256("res://"+file),"UI verification source stayed unchanged: "+file)
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"sites":world.sites.size(),"research":world.research.size(),"sourceHashes":source_hashes,"runtimeManifest":world.poc_sicily.RUNTIME,"scope":"Actual original POC with native Sicily plugin; existing UI regression. Regional visual/contact/navigation completion remains separate."}
	world.set_process(false);await world.poc_sicily.shutdown();world.distance=9999.;world.queue.clear()
	while world.scenery.busy or world.river_building or world.settlements.busy or world.settlements.building_system.preparing or world.settlements.visual_pipeline.busy or world.settlements.visual_pipeline.preparing:await process_frame
	boot.free();await process_frame;await process_frame
	RenderingServer.call_on_render_thread(render_fence)
	while not render_drained:await process_frame
	for i in 30:await process_frame
	FileAccess.open(output+"/validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("CAMPAIGN_UI_VALIDATION ","PASS" if failures.is_empty() else failures)
	quit(0 if failures.is_empty() else 1)
