extends SceneTree
const Inspector=preload("res://ui/slot_inspection.gd")
const CampaignUI=preload("res://ui/campaign_ui.gd")
const Model=preload("res://settlement_building_model.gd")
class TestWorld extends Node:
	func read_json(path):return JSON.parse_string(FileAccess.get_file_as_string("res://"+path))
class TestUI extends RefCounted:
	var world
	func label(parent,text,_heading=false):
		var node=Label.new();node.text=text;node.modulate=preload("res://ui/campaign_theme.gd").PAPER
		node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;parent.add_child(node);return node
	func button(parent,text,action):
		var node=Button.new();node.text=text;node.pressed.connect(action);parent.add_child(node);return node
	func close_modal():pass
class TestSystem extends RefCounted:
	var model
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var world=TestWorld.new();root.add_child(world)
	var ui=TestUI.new();ui.world=world
	var system=TestSystem.new();system.model=Model.new(world.read_json("data/settlement-building-chains.json"))
	var sites=world.read_json("data/sites.json")
	var original=system.model.encode()
	for site in sites:
		var view=Inspector.new();root.add_child(view);view.setup(ui,system,site)
		check(view.viewport.own_world_3d,"Inspection lighting is isolated at "+site.key)
		check(view.composition.get_child_count()>0,"Empty/core slot has a visible plot at "+site.key)
		view.change_slot(-1);check(view.selected==view.capacity-1,"Previous wraps at "+site.key)
		view.change_slot(1);check(view.selected==0,"Next wraps at "+site.key)
		view.free()
	check(system.model.encode()==original,"Inspecting all sites does not mutate development state")
	var site=sites.filter(func(s):return s.key=="roma")[0]
	var slot=system.model.slot_at(site.id,1)
	var view=Inspector.new();root.add_child(view);view.setup(ui,system,site,1)
	var before_catalog=system.model.encode()
	view.toggle_catalog()
	check(view.preview_id!="" and view.heading.text.begins_with("ROMAN ASSET PREVIEW"),"Catalog selection is explicitly labeled as preview")
	var family=view.catalog_families.find("religion");view.category_picker.select(family);view.select_category(family)
	check(view.catalog_ids.size()==72,"All eighteen deity chains have four browsable stages")
	view.select_asset(view.catalog_ids.size()-1)
	check(view.composition.get_child(0).get_meta("roman_catalog_id")==view.preview_id,"Catalog loads selected native 3D composition")
	check(system.model.encode()==before_catalog,"Browsing catalog does not assign buildings, spend funds or save state")
	view.toggle_catalog()
	for node in system.model.nodes.values():
		slot.node=node.id;system.model.changed.emit()
		check(view.heading.text.contains(node.name),"Live selected building label: "+node.id)
		check(view.composition.get_child_count()>0,"Asset/plot exists for family: "+node.id)
	slot.node="agriculture_1";slot.queue={"target":"grain_2","remaining":2,"paid":450};system.model.changed.emit()
	check(view.heading.text.contains(system.model.nodes.agriculture_1.name),"Construction retains completed predecessor")
	check(view.details.text.contains("2 turns remaining"),"Construction remaining turns follow live model")
	slot.node="grain_2";slot.queue={};system.model.changed.emit()
	check(view.composition.get_child(0).get_meta("grain_level")==2,"Completed upgrade displays matching farm scene")
	view.orbit=1.;view.zoom=1.5;view.reset_view()
	check(view.orbit==0. and view.zoom==1.,"Reset restores gallery framing")
	view.free()
	if OS.get_cmdline_user_args().has("--capture"):await capture(ui,system,site)
	world.free()
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures}
	FileAccess.open("res://evidence/slot-inspection-validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("SLOT_INSPECTION_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)

func capture(ui,system,site):
	root.size=Vector2i(1280,900)
	var panel=PanelContainer.new();panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.theme=preload("res://ui/campaign_theme.gd").make_theme();root.add_child(panel)
	panel.add_theme_stylebox_override("panel",preload("res://ui/campaign_theme.gd").frame(preload("res://ui/campaign_theme.gd").STONE,preload("res://ui/campaign_theme.gd").BRONZE,20))
	var margin=MarginContainer.new()
	for side in ["left","top","right","bottom"]:margin.add_theme_constant_override("margin_"+side,32)
	panel.add_child(margin)
	var view=Inspector.new();margin.add_child(view);view.setup(ui,system,site,1)
	await process_frame
	var surface=view.viewport.get_parent()
	var pointer=surface.get_global_rect().get_center()
	var down=InputEventMouseButton.new();down.button_index=MOUSE_BUTTON_LEFT;down.pressed=true;down.position=pointer;root.push_input(down)
	var drag=InputEventMouseMotion.new();drag.position=pointer+Vector2(20,0);drag.relative=Vector2(20,0);drag.button_mask=MOUSE_BUTTON_MASK_LEFT;root.push_input(drag)
	check(view.orbit!=0.,"Mouse drag reaches inspection orbit through viewport container")
	var up=InputEventMouseButton.new();up.button_index=MOUSE_BUTTON_LEFT;up.position=drag.position;root.push_input(up)
	var wheel=InputEventMouseButton.new();wheel.button_index=MOUSE_BUTTON_WHEEL_UP;wheel.pressed=true;wheel.position=pointer;root.push_input(wheel)
	check(view.zoom<1.,"Mouse wheel zooms inspection through viewport container")
	view.reset_view()
	var output="res://evidence/slot-inspection";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	for node_id in ["agriculture_1","grain_2","grain_3","grain_4","religion_1","","rome_temple_jupiter_4","rome_temple_vesta_4","rome_fountain_4","rome_armorer_4"]:
		if node_id.begins_with("rome_"):
			view.catalog_row.visible=true
			var family_index=view.catalog_families.find(system.model.nodes[node_id].family)
			view.category_picker.select(family_index);view.select_category(family_index)
			var asset_index=view.catalog_ids.find(node_id);view.asset_picker.select(asset_index);view.select_asset(asset_index)
		else:system.model.slot_at(site.id,1).node=node_id;view.preview_id="";system.model.changed.emit()
		for frame in 8:await process_frame;RenderingServer.force_draw()
		check(root.get_texture().get_image().save_png(output+"/"+(node_id if node_id!="" else "empty")+".png")==OK,"Saved rendered inspection: "+node_id)
	panel.free()
