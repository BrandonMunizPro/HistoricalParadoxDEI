extends VBoxContainer
## Read-only asset view. Campaign placement and development remain authoritative.
var ui
var system
var site={}
var selected=0
var capacity=4
var configured=false
var viewport:SubViewport
var stage:Node3D
var camera:Camera3D
var composition:Node3D
var heading:Label
var details:Label
var orbit=.0
var zoom=1.
var asset_center=Vector3(0,.001,0)
var framing_scale=1.
var preview_id=""
var building_nodes={}
var catalog_row:HBoxContainer
var category_picker:OptionButton
var asset_picker:OptionButton
var catalog_families=[]
var catalog_ids=[]

func setup(owner,buildings,record,index=0):
	ui=owner;system=buildings;site=record;selected=index
	configured=system!=null and system.model.settlements.has(site.id)
	if configured:capacity=system.model.settlements[site.id].slots.size()
	else:
		for start in ui.world.read_json("data/settlement-identity-starts.json").settlements:
			if start.settlementId==site.id:capacity=4 if start.class=="minor" else 8
	selected=clampi(selected,0,capacity-1)
	var navigation=HBoxContainer.new();add_child(navigation)
	ui.button(navigation,"Previous slot",change_slot.bind(-1))
	ui.button(navigation,"Next slot",change_slot.bind(1))
	ui.button(navigation,"Reset view",reset_view)
	ui.button(navigation,"Return to settlement",ui.close_modal)
	building_nodes=system.model.nodes if system!=null else {}
	if building_nodes.is_empty():
		for node in ui.world.read_json("data/settlement-building-chains.json").nodes:building_nodes[node.id]=node
	ui.button(self,"Browse Roman building visuals / return to selected slot",toggle_catalog)
	catalog_row=HBoxContainer.new();catalog_row.visible=false;add_child(catalog_row)
	category_picker=OptionButton.new();asset_picker=OptionButton.new();asset_picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	asset_picker.clip_text=true;catalog_row.add_child(category_picker);catalog_row.add_child(asset_picker)
	for node in building_nodes.values():
		if node.get("catalog","")=="rome" and not node.family in catalog_families:catalog_families.append(node.family)
	catalog_families.sort()
	for family in catalog_families:category_picker.add_item(str(family).replace("_"," ").capitalize())
	category_picker.item_selected.connect(select_category);asset_picker.item_selected.connect(select_asset)
	heading=ui.label(self, "",true)
	var surface=SubViewportContainer.new();surface.stretch=true
	surface.custom_minimum_size=Vector2(0,560);surface.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	surface.mouse_filter=Control.MOUSE_FILTER_STOP;add_child(surface)
	viewport=SubViewport.new();viewport.own_world_3d=true;viewport.size=Vector2i(900,440)
	viewport.msaa_3d=Viewport.MSAA_4X
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;surface.add_child(viewport)
	stage=Node3D.new();viewport.add_child(stage)
	var environment=Environment.new();environment.background_mode=Environment.BG_COLOR
	environment.background_color=Color("aca38a");environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color=Color("c8c8b9");environment.ambient_light_energy=.40
	environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	var light_world=WorldEnvironment.new();light_world.environment=environment;stage.add_child(light_world)
	var sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-48,-30,0);sun.light_energy=1.1
	sun.light_color=Color("fff1db");sun.shadow_enabled=true;sun.directional_shadow_max_distance=.8
	sun.shadow_bias=.002;stage.add_child(sun)
	camera=Camera3D.new();camera.near=.0001;camera.far=2.;camera.fov=42.;stage.add_child(camera)
	# Handle gestures on the parent without forwarding them to campaign navigation.
	surface.mouse_filter=Control.MOUSE_FILTER_STOP;surface.gui_input.connect(view_input)
	ui.label(self,"Drag to rotate · Wheel to zoom")
	details=ui.label(self,"")
	if configured:system.model.changed.connect(refresh)
	refresh()

func change_slot(delta):
	selected=posmod(selected+delta,capacity);preview_id="";catalog_row.visible=false;refresh()

func toggle_catalog():
	catalog_row.visible=not catalog_row.visible
	if catalog_row.visible and not catalog_families.is_empty():select_category(category_picker.selected)
	else:preview_id="";refresh()

func select_category(index):
	catalog_ids=[];asset_picker.clear()
	for node in building_nodes.values():
		if node.get("catalog","")=="rome" and node.family==catalog_families[index]:
			catalog_ids.append(node.id);asset_picker.add_item(node.name)
	if not catalog_ids.is_empty():asset_picker.select(0);select_asset(0)

func select_asset(index):
	preview_id=catalog_ids[index];refresh()

func reset_view():
	orbit=0.;zoom=1.;update_camera()

func update_camera():
	camera.position=asset_center+(Vector3(.082,.079,.095)*zoom*framing_scale).rotated(Vector3.UP,orbit)
	camera.look_at(asset_center)

func view_input(event):
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		orbit-=event.relative.x*.01;update_camera();accept_event()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:zoom=clampf(zoom*.9,.6,2.);update_camera();accept_event()
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:zoom=clampf(zoom/ .9,.6,2.);update_camera();accept_event()

func refresh():
	if is_instance_valid(composition):stage.remove_child(composition);composition.queue_free()
	composition=Node3D.new();stage.add_child(composition)
	asset_center=Vector3(0,.001,0);framing_scale=1.
	var slot={"node":"","locked":false,"queue":{}}
	if configured:slot=system.model.slot_at(site.id,selected)
	var node=system.model.nodes.get(slot.node,{}) if configured else {}
	if preview_id!="":node=building_nodes[preview_id]
	heading.text=site.name+" · Slot %d / %d · "%[selected+1,capacity]+node.get("name","Locked plot" if slot.locked else "Empty plot")
	if preview_id!="":heading.text="ROMAN ASSET PREVIEW · "+node.name
	var lines=[]
	if preview_id!="":lines.append("Catalog preview only — this does not construct or assign a building to "+site.name+". Perks and historical availability are awaiting review.")
	elif not configured:lines.append("Building data has not been configured for this settlement. These are preview slots; no buildings or effects are assigned.")
	elif slot.locked:lines.append("Expand the settlement to unlock this plot.")
	elif node.is_empty():lines.append("No completed building in this slot.")
	if not node.is_empty():
		lines.append("%s · Tier %d"%[str(node.family).capitalize(),node.tier])
		var effects=[]
		for key in node.effects:effects.append(str(key).capitalize()+" "+("+" if node.effects[key]>=0 else "")+str(node.effects[key]))
		lines.append(" · ".join(effects))
		build_asset(node)
		if node.get("display",[]).is_empty():lines.append("This building has no authored inspection asset yet.")
	if preview_id=="" and not slot.queue.is_empty():
		lines.append("Under construction: %s · %d turns remaining"%[system.model.nodes[slot.queue.target].name,slot.queue.remaining])
		lines.append("The completed building remains visible until construction finishes.")
	if node.is_empty() or (not node.has("landscape") and not node.has("district")):add_ground(node.get("context","")=="shore")
	details.text="\n".join(lines)
	update_camera()

func build_asset(node):
	if node.has("scene") and ResourceLoader.exists(node.scene):
		composition.add_child(load(node.scene).instantiate());return
	# Shared display definition supports every building family, not just farms.
	var combined=AABB();var first=true
	for part in node.get("display",[]):
		var path="res://assets/settlement-buildings/"+part.mesh+".res"
		if not ResourceLoader.exists(path):continue
		var child=MeshInstance3D.new();child.mesh=load(path)
		var bounds=child.mesh.get_aabb();var basis=Basis(Vector3.UP,deg_to_rad(part.yawDegrees))
		child.transform=Transform3D(basis,Vector3(part.offsetM[0],0,part.offsetM[1])*.001-basis*Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z))
		composition.add_child(child)
		var placed=child.transform*bounds
		combined=placed if first else combined.merge(placed);first=false
	if not first:
		asset_center=combined.get_center()
		framing_scale=clampf(maxf(combined.size.x,maxf(combined.size.z,combined.size.y*1.5))/.1,.5,3.)

func add_ground(shore=false):
	var ground=MeshInstance3D.new();var mesh=BoxMesh.new();mesh.size=Vector3(.12,.001,.12);ground.mesh=mesh
	ground.position=Vector3(0,-.001,0);var material=StandardMaterial3D.new()
	material.albedo_color=Color("597f88") if shore else Color("8f8a60");material.roughness=1.
	ground.material_override=material;composition.add_child(ground)
