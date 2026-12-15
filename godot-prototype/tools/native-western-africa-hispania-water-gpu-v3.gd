extends SceneTree
const OUT="res://evidence/terrain3d/native-hispania-south/water-review-3/"
var failures=[]
var checks=0
func _initialize():call_deferred("run")
func check(ok,message):
	checks+=1
	if not ok:failures.append(message);push_error(message)
func read(p):return JSON.parse_string(FileAccess.get_file_as_string(p))
func diagnostic(code,atlas):
	code=code.replace("render_mode cull_disabled, shadows_disabled;","render_mode cull_disabled, shadows_disabled, unshaded, fog_disabled;")
	if atlas:code=code.replace("world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;","world_pos=vec3(UV2.x,0.,UV2.y);")
	var end=code.rfind("}");return code.substr(0,end)+("if(COLOR.r<.5)discard;" if atlas else "")+"ALBEDO=vec3(1.,0.,1.);EMISSION=vec3(0.);BACKLIGHT=vec3(0.);\n"+code.substr(end)
func shader_material(code,atlas):
	var material=ShaderMaterial.new();var shader=Shader.new();shader.code=diagnostic(code,atlas);material.shader=shader
	material.set_shader_parameter("hispania_reservoir_mask",ImageTexture.create_from_image(Image.load_from_file("res://data/hispania/reservoir-mask.png")))
	var history=read("res://data/africa_nubia/historical-water.json");var b=history.bounds
	material.set_shader_parameter("africa_reservoir_mask",ImageTexture.create_from_image(Image.load_from_file("res://data/africa_nubia/reservoir-mask.png")));material.set_shader_parameter("africa_reservoir_rect",Vector4(b.west,b.south,b.east-b.west,b.north-b.south));return material
func quad(mesh,x,y,z,legacy,raw):
	for p in [Vector2(x,y),Vector2(x+1,y),Vector2(x+1,y+1),Vector2(x,y),Vector2(x+1,y+1),Vector2(x,y+1)]:
		mesh.surface_set_color(Color.WHITE if raw else Color.BLACK);mesh.surface_set_uv2(Vector2(legacy[0],legacy[1]));mesh.surface_add_vertex(Vector3(p.x,p.y,z))
func draw_image(viewport,path):
	for i in 8:await process_frame
	RenderingServer.force_draw();var image=viewport.get_texture().get_image();check(image.save_png(path)==OK,"Actual GPU capture "+path);return image
func tagged(c):return c.r>.5 and c.g<.1 and c.b>.5
func boundary_distance(p,lake):
	var nearest=INF
	for ring in lake.ringsMetres:
		for i in ring.size():
			var a=Vector2(ring[i][0],ring[i][1]);var c=ring[(i+1)%ring.size()];var d=Vector2(c[0],c[1])-a;var u=clampf((p-a).dot(d)/maxf(.000001,d.length_squared()),0.,1.);nearest=minf(nearest,p.distance_to(a+u*d))
	return nearest
func original_reference(lake,samples):
	var world=load("res://world.tscn").instantiate();world.automation_input_locked=true;root.add_child(world);world.capture_done=true
	var frame=preload("res://terrain_coordinate_frame.gd").new(-4.8,38.2);var b=lake.boundsMetres;var best=-INF;var center=Vector3.ZERO
	for s in samples:
		if s.lake!=lake.id or not s.nativeHeightAllowsWater:continue
		var p=Vector2(s.localMetres[0],s.localMetres[1]);var margin=minf(boundary_distance(p,lake),s.maskTexelBoundaryDistanceMetres)
		if margin>best:best=margin;center=Vector3(p.x,0,p.y)
	check(best>20.,"Source-proven positive narrow-rim witness exists")
	var geo=frame.local_to_geo(center);world.focus=Vector2(geo.lon,geo.lat);world.goal_focus=world.focus;world.distance=4.;world.goal_distance=world.distance;world.queue_tiles()
	var deadline=Time.get_ticks_msec()+180000;var stable=0
	while Time.get_ticks_msec()<deadline:
		await process_frame;stable=stable+1 if world.is_settled() else 0
		if stable>=6:break
	check(stable>=6,"Actual original source-water terrain settles: "+lake.id);world.set_process(false)
	while world.scenery.busy or world.river_building or world.settlements.busy:await process_frame
	for child in world.get_children():
		if child is CanvasLayer or child is Control:child.hide()
	world.marker_root.hide();world.vegetation_root.hide();world.city_root.hide();world.settlements.root.hide()
	for group in [world.scenery.roots,world.scenery.local_roots]:
		for node in group.values():node.hide()
	var target=world.project(geo.lon,geo.lat);target.y=lake.waterLevelMetres*.001;var camera=world.camera;camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.keep_aspect=Camera3D.KEEP_HEIGHT;camera.size=4.;camera.near=.01;camera.far=100.;camera.position=target+Vector3(0,30,0);camera.look_at(target,Vector3(0,0,-1))
	await draw_image(root,OUT+lake.id+"-original-reference.png")
	var original=world.inland_water_material.shader.code;var variants=preload("res://terrain_inland_water_shader.gd").variants();check(variants.any(func(s):return s.replace("\r\n","\n")==original.replace("\r\n","\n")),"Actual original material matches a reviewed original shader variant")
	FileAccess.open(OUT+lake.id+"-original-shader.gdshader",FileAccess.WRITE).store_string(original)
	var shader=Shader.new();shader.code=diagnostic(original,false);world.inland_water_material.shader=shader
	var image=await draw_image(root,OUT+lake.id+"-original-water-diagnostic.png");var tested=0;var differences=0;var visible=0;var guarded=0;var witnesses=[];var footprint=camera.size*1000./root.size.y
	for s in samples:
		if s.lake!=lake.id or not s.rawTriangle:continue
		var p=Vector2(s.localMetres[0],s.localMetres[1]);var screen=camera.unproject_position(Vector3(s.legacyXZ[0],s.waterLevelMetres*.001,s.legacyXZ[1]));var logical=root.get_visible_rect().size;var pixel=Vector2i(floori(screen.x*image.get_width()/logical.x),floori(screen.y*image.get_height()/logical.y))
		if pixel.x<0 or pixel.y<0 or pixel.x>=image.get_width() or pixel.y>=image.get_height():continue
		if boundary_distance(p,lake)<footprint*1.5 or s.maskTexelBoundaryDistanceMetres<footprint*1.5:guarded+=1;continue
		var actual=tagged(image.get_pixelv(pixel));tested+=1
		if actual:visible+=1
		if actual!=s.nativeHeightAllowsWater:
			differences+=1
			if witnesses.size()<12:witnesses.append({"pixel":[pixel.x,pixel.y],"localMetres":s.localMetres,"actualOriginalWaterVisible":actual,"nativeMaskHeightCandidate":s.nativeHeightAllowsWater,"sourceHeightMetres":s.originalSourceHeightMetres,"nativeHeightMetres":s.coldNativeHeightMetres,"waterLevelMetres":s.waterLevelMetres})
	check(tested>0 and visible>0,"Actual original terrain/water has positive guarded interior probes: "+lake.id);world.free();for i in 6:await process_frame
	return {"id":lake.id,"logicalViewportSize":[root.get_visible_rect().size.x,root.get_visible_rect().size.y],"captureSize":[image.get_width(),image.get_height()],"positiveWitnessMarginMetres":best,"orthographicHeightKilometres":4.,"interiorSamples":tested,"actualOriginalVisibleWaterSamples":visible,"nativeQueryCandidateDifferences":differences,"pixelAndMaskBoundaryGuardSamples":guarded,"witnesses":witnesses,"candidateMatchesOriginalAtAllTestedInteriorSamples":differences==0}
func run():
	assert(not FileAccess.file_exists(OUT+"validation.json"),"Retain completed GPU proof");DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT));root.size=Vector2i(1280,720)
	var data=read("res://evidence/terrain3d/native-hispania-south/water-samples-v1.json");check(data.passed,"Independent water sample audit passed");var samples=data.samples;var cols=128;var rows=ceili(float(samples.size())/cols)
	var viewport=SubViewport.new();viewport.size=Vector2i(cols*8,rows*8);viewport.own_world_3d=true;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
	var environment=WorldEnvironment.new();var settings=Environment.new();settings.background_mode=Environment.BG_COLOR;settings.background_color=Color.BLACK;environment.environment=settings;viewport.add_child(environment)
	var camera=Camera3D.new();camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=rows;camera.near=.1;camera.far=200.;camera.position=Vector3(cols*.5,rows*.5,100);viewport.add_child(camera);camera.current=true
	var mesh=ImmediateMesh.new();mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in samples.size():quad(mesh,i%cols,i/cols,0.,samples[i].legacyXZ,samples[i].rawTriangle)
	mesh.surface_end();var node=MeshInstance3D.new();node.mesh=mesh;viewport.add_child(node)
	var base=FileAccess.get_file_as_string("res://inland_water.gdshader");var bounds=read("res://data/hispania/manifest.json").bounds;var code=preload("res://terrain_inland_water_shader.gd").hispania(preload("res://terrain_inland_water_shader.gd").africa(base),bounds)
	FileAccess.open(OUT+"original-mask-variant.gdshader",FileAccess.WRITE).store_string(code)
	var results=[]
	for mode in ["raw-control","original-mask","native-depth"]:
		node.material_override=shader_material(base if mode=="raw-control" else code,true);var occluder:MeshInstance3D=null
		if mode=="native-depth":
			var ground=ImmediateMesh.new();ground.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in samples.size():quad(ground,i%cols,i/cols,1. if samples[i].coldNativeHeightMetres>=samples[i].waterLevelMetres else -1.,samples[i].legacyXZ,true)
			ground.surface_end();occluder=MeshInstance3D.new();occluder.mesh=ground;var material=StandardMaterial3D.new();material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;material.albedo_color=Color.BLACK;material.cull_mode=BaseMaterial3D.CULL_DISABLED;occluder.material_override=material;viewport.add_child(occluder)
		var image=await draw_image(viewport,OUT+mode+"-atlas.png");var compared=0;var errors=0;var guarded=0;var guard_errors=0
		for i in samples.size():
			var s=samples[i];var pixel=camera.unproject_position(Vector3(i%cols+.5,i/cols+.5,0));var actual=tagged(image.get_pixel(floori(pixel.x),floori(pixel.y)));var expected=s.rawTriangle if mode=="raw-control" else s.rawTriangle and not s.originalMaskHidden if mode=="original-mask" else s.nativeHeightAllowsWater
			if mode!="raw-control" and s.maskTexelBoundaryDistanceMetres<10.:
				guarded+=1
				if actual!=expected:guard_errors+=1
				continue
			compared+=1
			if actual!=expected:errors+=1
		check(compared>5000 and errors==0,"Actual original shader/controlled depth cohort agrees away from mask boundary: "+mode);results.append({"mode":mode,"compared":compared,"mismatches":errors,"maskBoundaryGuardSamples":guarded,"guardedMismatches":guard_errors})
		if occluder!=null:occluder.free()
	viewport.free();var water=read("res://data/terrain3d/native-regions/hispania-south-parent-v1/lakes.json");var references=[]
	for lake in water.lakes:references.append(await original_reference(lake,samples))
	var parity=references.all(func(r):return r.candidateMatchesOriginalAtAllTestedInteriorSamples)
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"atlas":results,"actualOriginalReferences":references,"originalVisibilityParityAtTestedInteriorSamples":parity,"waterProviderReady":false,"viewerImplemented":false,"regionCutover":false,"scope":"Actual reviewed original water shader mask executed over point atlas, controlled native-height depth cohorts and actual original campaign terrain/lake diagnostic captures. Atlas geometry is not a regional viewer. Actual original visibility mismatches remain an explicit provider gate; no bed grading, whole-polygon wet/dry classification or campaign publication."}
	FileAccess.open(OUT+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("HISPANIA_WATER_GPU ",JSON.stringify(result));quit(0 if failures.is_empty() else 1)
