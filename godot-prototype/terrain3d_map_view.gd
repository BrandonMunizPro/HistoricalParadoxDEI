extends Node3D
## Metre-based terrain preview, independent of kilometre campaign rendering.
signal return_requested
const CoordinateFrame=preload("res://terrain_coordinate_frame.gd")
const SurfaceAuthority=preload("res://terrain_surface_authority.gd")
const NativeSurface=preload("res://terrain3d_surface_provider.gd")
@export var reference_mode=false
var camera:Camera3D
var focus=Vector3.ZERO
var distance=2100.
var yaw=25.
var pitch=48.
var terrain
var surface_authority
var surface_bounds={}
var candidate_bundle
var last_bundle_error=""
func prepare_candidate_bundle(path,expected_sha256):
	if is_inside_tree() or reference_mode or candidate_bundle!=null:last_bundle_error="Candidate data must be configured once before entering the tree";return false
	var bundle=preload("res://terrain_candidate_bundle.gd").new()
	if not bundle.load_private(path,expected_sha256):last_bundle_error=bundle.last_error;return false
	var node=get_node_or_null("Terrain3D")
	if node==null or node.is_inside_tree():last_bundle_error="Detached native terrain child required";return false
	# Keep the scene's existing spacing; native region sizing is discovered on
	# cold load. Its public resize operation is unsafe before initialization.
	if node.vertex_spacing!=8.:last_bundle_error="Candidate requires the existing 8 m geographic scene";return false
	# Native material/asset managers carry per-terrain runtime state. Keep a
	# concurrently open stock preview independent from the private candidate.
	node.material=node.material.duplicate(true)
	node.assets=node.assets.duplicate(true)
	node.data_directory=bundle.data_directory
	candidate_bundle=bundle;last_bundle_error="";return true
func _ready():
	terrain=get_node("Terrain3D")
	if not reference_mode:configure_surface_authority()
	if reference_mode:focus=Vector3(512,0,-1600);distance=950.;yaw=30.
	camera=Camera3D.new();camera.near=.5;camera.far=20000.;add_child(camera);camera.current=true;terrain.set_camera(camera)
	focus.y=ground_height(focus)
	if not is_finite(focus.y):focus.y=50.
	var environment=WorldEnvironment.new();var settings=Environment.new()
	settings.background_mode=Environment.BG_SKY
	var sky=Sky.new();var sky_material=ProceduralSkyMaterial.new();sky.sky_material=sky_material;settings.sky=sky
	settings.ambient_light_source=Environment.AMBIENT_SOURCE_SKY;settings.ambient_light_energy=.55
	settings.tonemap_mode=Environment.TONE_MAPPER_FILMIC;settings.ssao_enabled=true
	environment.environment=settings;add_child(environment)
	var sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-42,-30,0);sun.light_energy=1.15;sun.light_color=Color("fff0dc");sun.shadow_enabled=true;sun.directional_shadow_max_distance=6000.;add_child(sun)
	var marker=Label3D.new();marker.text="UPSTREAM REFERENCE" if reference_mode else "ROMA";marker.position=focus+Vector3(0,25,0);marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED;marker.pixel_size=.5;marker.font_size=40;add_child(marker)
	marker.visible=not reference_mode
	var canvas=CanvasLayer.new();add_child(canvas)
	var panel=PanelContainer.new();panel.position=Vector2(20,20);canvas.add_child(panel)
	var box=VBoxContainer.new();panel.add_child(box)
	var title=Label.new();title.text=("TERRAIN3D · UPSTREAM DEMO\nReference landscape · not campaign geography" if reference_mode else "TERRAIN3D · ROMA\nExisting geographic height data · editable terrain preview")+"\nWASD / arrows: pan · right drag: orbit · wheel: zoom";box.add_child(title)
	var reset=Button.new();reset.text="Reset view";reset.pressed.connect(reset_view);box.add_child(reset)
	var close=Button.new();close.text="Return to campaign";close.pressed.connect(leave);box.add_child(close)
	update_camera()
func reset_view():
	focus=Vector3(512,0,-1600) if reference_mode else Vector3.ZERO
	var height=ground_height(focus)
	if is_finite(height):focus.y=height
	distance=950. if reference_mode else 2100.;yaw=30. if reference_mode else 25.;pitch=48.
func configure_surface_authority():
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/roma/manifest.json"))
	var coordinates=CoordinateFrame.new(manifest.originLonLat[0],manifest.originLonLat[1])
	if candidate_bundle!=null:
		coordinates=candidate_bundle.frame
		manifest["sourceSha256"]=candidate_bundle.manifest.sourceSignature
	surface_authority=SurfaceAuthority.new(coordinates)
	surface_bounds={"west":180.,"south":90.,"east":-180.,"north":-90.}
	for x in [-2048.,2048.]:
		for z in [-2048.,2048.]:
			var geo=coordinates.local_to_geo(Vector3(x,0,z))
			surface_bounds.west=minf(surface_bounds.west,geo.lon);surface_bounds.east=maxf(surface_bounds.east,geo.lon)
			surface_bounds.south=minf(surface_bounds.south,geo.lat);surface_bounds.north=maxf(surface_bounds.north,geo.lat)
	if candidate_bundle!=null:surface_bounds=candidate_bundle.surface_bounds.duplicate(true)
	# Diagnostic fixture publication only; this is not the campaign registry.
	surface_authority.register_provider("roma-preview-v1",NativeSurface.new(terrain,coordinates))
	surface_authority.stage_region("roma-preview",surface_bounds,"roma-preview-v1",1,manifest.sourceSha256)
	if not surface_authority.publish_region("roma-preview",func():return true,true):push_error(surface_authority.last_error)
	terrain.data.height_maps_changed.connect(surface_height_changed)
	# Control-map holes also change the physical surface/consumer readiness.
	terrain.data.control_maps_changed.connect(surface_height_changed)
func surface_height_changed():
	var revision=surface_authority.regions["roma-preview"].terrain_revision+1
	surface_authority.invalidate_region("roma-preview",revision,surface_bounds)
	var height=ground_height(focus)
	if is_finite(height):focus.y=height
func ground_height(point):
	# The upstream reference is fictional and has no geographic mapping.
	if reference_mode:return terrain.data.get_height(point)
	var geo=surface_authority.frame.local_to_geo(point)
	var sample=surface_authority.sample_surface(geo.lon,geo.lat)
	return sample.elevation_metres if sample.status=="ready" else NAN
func leave():
	if return_requested.get_connections().is_empty():get_tree().quit()
	else:return_requested.emit()
func update_camera():
	var direction=Vector3(0,sin(deg_to_rad(pitch)),cos(deg_to_rad(pitch))).rotated(Vector3.UP,deg_to_rad(yaw))
	camera.position=focus+direction*distance;camera.look_at(focus)
func _process(delta):
	var input=Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if input!=Vector2.ZERO:
		var shift=Vector3(input.x,0,input.y).rotated(Vector3.UP,deg_to_rad(yaw))*distance*.6*delta
		focus.x=clampf(focus.x+shift.x,16. if reference_mode else -1800.,1008. if reference_mode else 1800.)
		focus.z=clampf(focus.z+shift.z,-2032. if reference_mode else -1800.,1008. if reference_mode else 1800.)
		var height=ground_height(focus)
		if is_finite(height):focus.y=height
	update_camera()
func _unhandled_input(event):
	if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:leave();get_viewport().set_input_as_handled()
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		yaw-=event.relative.x*.25;pitch=clampf(pitch+event.relative.y*.2,15.,85.);get_viewport().set_input_as_handled()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:distance=clampf(distance*.85,60.,6000.);get_viewport().set_input_as_handled()
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:distance=clampf(distance/.85,60.,6000.);get_viewport().set_input_as_handled()
