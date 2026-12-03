extends SceneTree
## Cold, private real-Roma geometry test. Never installs a campaign provider.
const Boundary=preload("res://terrain_boundary_surface.gd")
const Probe=preload("res://terrain_rendered_boundary_probe.gd")
var checks=0
var failures=[]
var versions={"native":1,"source":1}
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func ownership_raster(surface):
	var own=preload("res://terrain_boundary_ownership.gd").new();check(own.configure(surface),"Three-domain GPU ownership binds current surface")
	var viewport=SubViewport.new();viewport.own_world_3d=true;viewport.size=Vector2i(1100,1100);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;viewport.use_debanding=false;root.add_child(viewport)
	var neutral=Environment.new();neutral.background_mode=Environment.BG_COLOR;neutral.background_color=Color.WHITE;neutral.tonemap_mode=Environment.TONE_MAPPER_LINEAR
	var camera=Camera3D.new();viewport.add_child(camera);camera.environment=neutral;camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=1100.;camera.far=4000.;camera.position=Vector3(.5,2000,.5);camera.look_at(Vector3(.5,0,.5),Vector3.FORWARD);camera.make_current()
	var arrays=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=PackedVector3Array([Vector3(-600,0,-600),Vector3(600,0,-600),Vector3(-600,0,600),Vector3(600,0,600)]);arrays[Mesh.ARRAY_INDEX]=PackedInt32Array([0,2,1,1,2,3]);var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var instance=MeshInstance3D.new();instance.mesh=mesh;viewport.add_child(instance)
	var samples=[]
	for z in range(-544,545,8):
		for x in range(-544,545,8):samples.append(Vector2i(x,z))
	for edge in [-513,-512,-511,-385,-384,-383,383,384,385,511,512,513]:
		for along in range(-544,545,8):samples.append(Vector2i(edge,along));samples.append(Vector2i(along,edge))
	var mismatches=0;var edge_roundoff=0;var examples=[];var coverage={};var probe=Probe.new()
	var owner_counts=PackedInt32Array();owner_counts.resize(samples.size())
	for domain in ["legacy","boundary","native"]:
		var code="""shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
varying vec3 world_pos;
varying vec3 v_vertex;
void vertex(){world_pos=VERTEX*.001;v_vertex=VERTEX;}
void fragment(){ALBEDO=vec3(0.);}
"""
		var material=ShaderMaterial.new();material.shader=Shader.new();material.shader.code=own.patch(code,domain);own.bind(material);instance.material_override=material
		var image=await probe.capture(viewport);var count=0
		for sample_index in samples.size():
			var point=samples[sample_index]
			var drawn=image.get_pixel(point.x+549,point.y+549).r<.5;var expected=surface.owner_local(Vector2(point))==domain
			if drawn:count+=1;owner_counts[sample_index]+=1
			if drawn!=expected:
				var exact_edge=point.x in [-512,-384,384,512] or point.y in [-512,-384,384,512]
				if exact_edge:edge_roundoff+=1
				else:mismatches+=1
				if examples.size()<8:examples.append({"domain":domain,"point":[point.x,point.y],"drawn":drawn,"expected":expected})
		coverage[domain]=count
	check(mismatches==0,"GPU ownership matches CPU away from exact mathematical edges")
	var gaps=0;var overlaps=0
	for count in owner_counts:
		if count==0:gaps+=1
		elif count>1:overlaps+=1
	check(gaps==0 and overlaps==0,"Each sampled position has exactly one renderer owner")
	check(own.patch(code_for_rejection(),"native").is_empty(),"Ownership rejects shaders without explicit coordinate contract")
	viewport.free();return {"positions":samples.size(),"domainComparisons":samples.size()*3,"offEdgeMismatches":mismatches,"exactEdgeRoundoffDisagreements":edge_roundoff,"gaps":gaps,"overlaps":overlaps,"examples":examples,"coverage":coverage,"scope":"Flat synthetic geometry isolates clipping. Exact-edge interpolation roundoff reported separately; not rendered campaign seam acceptance"}
func code_for_rejection():return "shader_type spatial;void vertex(){}void fragment(){}"
func staging(surface,view):
	var Stage=preload("res://terrain_boundary_stage.gd")
	var parent=Node3D.new();view.add_child(parent)
	var target=view.terrain.material;var original_shader=target.shader_override;var original_enabled=target.shader_override_enabled;var original_parameters=target.get("_shader_parameters").duplicate()
	var original_source=surface.source_material.shader;var original_source_code=surface.source_code
	var stage=Stage.new();check(stage.prepare(surface,parent,target),"Private three-renderer composition prepares: "+stage.last_error)
	check(parent.get_child_count()==0 and target.shader_override==original_shader,"Preparation leaves renderer untouched")
	check(stage.commit() and stage.current() and stage.poll(),"Prepared exterior/ring/native ownership commits and synchronizes")
	var ring_code=stage.ring.material_override.shader.code;var original_fragment=original_source_code.substr(original_source_code.find("void fragment()"))
	var patched_fragment=ring_code.substr(ring_code.find("void fragment()"));var clip="\n if(migration_boundary_owner(migration_boundary_position.xz)!=1)discard;\n"
	check(patched_fragment.replace(clip,"")==original_fragment,"Ring fragment retains exact reviewed source response apart from ownership discard")
	var marker=Image.create(2,2,false,Image.FORMAT_RGBA8);marker.fill(Color(.2,.3,.4));var texture=ImageTexture.create_from_image(marker)
	var prior=surface.source_material.get_shader_parameter("roma_landscape_mask")
	surface.source_material.set_shader_parameter("roma_landscape_mask",texture);stage.poll()
	check(stage.ring.material_override.get_shader_parameter("roma_landscape_mask")==texture and stage.legacy.material_override.get_shader_parameter("roma_landscape_mask")==texture,"Current source art-mask resource propagates to both private materials")
	surface.source_material.set_shader_parameter("roma_landscape_mask",prior);stage.poll()
	for i in 4:await process_frame;RenderingServer.force_draw()
	stage.close();await process_frame
	check(target.shader_override==original_shader and target.shader_override_enabled==original_enabled and target.get("_shader_parameters")==original_parameters and parent.get_child_count()==0,"Explicit rollback restores native override, all parameters and private nodes")
	stage=Stage.new();check(stage.prepare(surface,parent,target) and stage.commit(),"Fresh private stage can replace a closed stage")
	versions.native+=1
	check(not stage.poll() and stage.closed and not stage.active,"Dependency mutation closes committed stage before another render")
	versions.native-=1;await process_frame
	check(target.shader_override==original_shader and target.shader_override_enabled==original_enabled and target.get("_shader_parameters")==original_parameters and parent.get_child_count()==0,"Stale stage restores retained native renderer")
	stage=Stage.new();check(stage.prepare(surface,parent,target),"Prepare independent failed-commit experiment")
	versions.source+=1
	check(not stage.commit() and target.shader_override==original_shader and parent.get_child_count()==0,"Stale preparation rejects commit without partial renderer changes")
	versions.source-=1;stage.close()
	stage=Stage.new();check(stage.prepare(surface,parent,target) and stage.commit(),"Automatic invalidation experiment commits privately")
	stage.ring.position.x=1.
	for i in 3:await process_frame
	check(stage.closed and not stage.active and parent.get_child_count()==0 and target.shader_override==original_shader and target.get("_shader_parameters")==original_parameters,"Per-frame monitor detects ring transform mutation and automatically restores renderer")
	check(surface.source_material.shader==original_source and surface.source_material.shader.code==original_source_code and surface.is_ready(),"Composition and rollback preserve original source and reusable ring surface")
	parent.free()
func raster(surface):
	var viewport=SubViewport.new();viewport.own_world_3d=true;viewport.size=Vector2i(1024,1024);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;viewport.use_debanding=false;root.add_child(viewport)
	var neutral=Environment.new();neutral.background_mode=Environment.BG_COLOR;neutral.background_color=Color.WHITE;neutral.tonemap_mode=Environment.TONE_MAPPER_LINEAR;neutral.tonemap_exposure=1.
	var camera=Camera3D.new();viewport.add_child(camera);camera.environment=neutral;camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=1024.;camera.near=.5;camera.far=8192.;camera.position=Vector3(0,2048,0);camera.look_at(Vector3.ZERO,Vector3.FORWARD);camera.make_current()
	var instance=MeshInstance3D.new();instance.mesh=surface.mesh;viewport.add_child(instance)
	var material=ShaderMaterial.new();material.shader=Shader.new();material.shader.code=Probe.instrument("""shader_type spatial;
render_mode skip_vertex_transform,cull_disabled;
varying vec3 v_vertex;
varying vec3 boundary_normal;
void vertex(){
 v_vertex=VERTEX;boundary_normal=NORMAL;vec3 displacement=vec3(0.);
 VERTEX=(VIEW_MATRIX*vec4(v_vertex + displacement, 1.0)).xyz;
 NORMAL=(VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
}
void fragment(){vec3 w_normal = normalize(boundary_normal);}
""",true);instance.material_override=material
	var output=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d/boundary-surface-rasters/run-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]).simplify_path();DirAccess.make_dir_recursive_absolute(output)
	var images=[];var probe=Probe.new()
	for mode in 3:
		material.set_shader_parameter("migration_probe_mode",mode);var image=await probe.capture(viewport,100 if mode==0 else 0);images.append(image);check(image.save_png(output.path_join("ring-"+str(mode)+".png"))==OK,"Retain private boundary raster mode "+str(mode))
	var heights=[];var base=[];var geometric=[];var missing=0;var clear=0
	for y in range(2,1022,4):
		for x in range(2,1022,4):
			var point=Vector3(float(x)-511.5,0,float(y)-511.5);var value=surface.sample_local(point,true)
			if not value.ready:
				if Probe.code24(images[0],x,y)==16777215:clear+=1
				else:missing+=1
				continue
			var height=Probe.height(images[0],x,y);var normal=Probe.normal(images[2],x,y)
			if not is_finite(height) or not normal.is_finite():missing+=1;continue
			heights.append(abs(height-value.height));base.append(rad_to_deg(normal.angle_to(value.baseNormal)))
			# Fragment derivatives use a 2x2 quad: compare only quads contained
			# entirely in one triangle, away from the ring's internal edges.
			var same=value.minimumBarycentric>.01
			for delta in [Vector3(1,0,0),Vector3(0,0,1),Vector3(1,0,1)]:
				var neighbor=surface.sample_local(point+delta,true)
				if not neighbor.ready or neighbor.triangle!=value.triangle or neighbor.minimumBarycentric<=.01:same=false
			if same:
				var measured=Probe.normal(images[1],x,y)
				if not measured.is_finite():missing+=1
				else:geometric.append(rad_to_deg(measured.angle_to(value.geometricNormal)))
	var result={"heightMetres":Probe.metrics(heights),"baseNormalDegrees":Probe.metrics(base),"geometricNormalDegrees":Probe.metrics(geometric),"missing":missing,"clearInteriorSamples":clear,"output":output}
	check(missing==0 and heights.size()>20000 and geometric.size()>1000 and clear>30000,"Private raster covers ring and leaves native interior clear")
	check(result.heightMetres.get("maximum",INF)<.001,"Boundary GPU raster agrees with shared triangle queries within 1 mm")
	check(result.baseNormalDegrees.get("maximum",INF)<.1 and result.geometricNormalDegrees.get("maximum",INF)<.1,"Boundary GPU base/geometric normals agree within 0.1 degrees")
	viewport.free();return result
func run():
	if DisplayServer.get_name()=="headless" or not OS.get_cmdline_user_args().has("--building-test-no-save"):printerr("Boundary audit requires GPU and disabled saving");quit(2);return
	var current=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/terrain3d/campaign-origin-audit.json"))
	var binding=current.pairedCapture.renderedBoundary.binding
	var frame=preload("res://terrain_coordinate_frame.gd").new(binding.frame.originLonLat[0],binding.frame.originLonLat[1])
	var descriptor=JSON.parse_string(FileAccess.get_file_as_string("res://data/roma-terrain.json"))
	var reader=load("res://world.gd").new();reader.mesh_cache_building=true
	var source=MeshInstance3D.new();source.mesh=reader.mesh_from_file(descriptor.mesh,"res://data/regional/roma-local.parent");root.add_child(source);source.visible=false
	var material=ShaderMaterial.new();material.shader=Shader.new();material.shader.code=preload("res://terrain_campaign_ground_shader.gd").decorate(FileAccess.get_file_as_string("res://terrain.gdshader"),preload("res://cartography_rollout.gd").new());source.material_override=material
	var bounds=descriptor.bounds;material.set_shader_parameter("tile_bounds",Vector4(bounds.west,bounds.south,bounds.east,bounds.north));material.set_shader_parameter("neighbors",Vector4.ONE);material.set_shader_parameter("reveal",1.)
	check(material.shader.code.sha256_text()==binding.sourceShaderSha256,"Cold source reproduces measured campaign shader binding")
	var viewport=SubViewport.new();viewport.own_world_3d=true;root.add_child(viewport)
	var view=load("res://terrain3d_roma.tscn").instantiate();var bundle=current.candidateSurfaceBinding
	check(view.prepare_candidate_bundle(bundle.candidateBundlePath,bundle.candidateBundleSha256),"Immutable measured guard configures before initialization")
	viewport.add_child(view);view.set_process(false)
	for child in view.get_children():
		if child is CanvasLayer or child is Label3D:child.visible=false
	for i in 4:await process_frame
	var native=preload("res://terrain3d_surface_provider.gd").new(view.terrain,frame)
	var inner=Rect2(-384,-384,768,768);var outer=Rect2(-512,-512,1024,1024)
	var surface=Boundary.new()
	check(surface.configure(frame,native,source,inner,outer,8.,func():return versions.native,func():return versions.source,Callable(),"--native-grid-collar" in OS.get_cmdline_user_args()),"Private ring builds against original Roma mesh and native guard: "+surface.last_error)
	if not surface.is_ready():surface.close();viewport.free();source.free();reader.free();finish({});return
	var snapshot=surface.snapshot();var missing=0;var outer_error=0.;var inner_error=0.;var outer_normal=0.;var inner_normal=0.;var samples=0
	var inside=Boundary.corners(inner);var outside=Boundary.corners(outer)
	for edge in 4:
		var a=inside[edge];var b=inside[(edge+1)%4];var c=outside[edge];var d=outside[(edge+1)%4]
		for i in 2049:
			var t=float(i)/2048.;var p=c.lerp(d,t);var point=Vector3(p.x,0,p.y);var ring=surface.sample_local(point,true);var legacy=surface.source_index.sample(point)
			if not ring.ready or not legacy.ready:missing+=1;continue
			outer_error=maxf(outer_error,abs(ring.height-legacy.height));outer_normal=maxf(outer_normal,rad_to_deg(ring.baseNormal.angle_to(legacy.baseNormal)))
			p=a.lerp(b,t);point=Vector3(p.x,0,p.y);ring=surface.sample_local(point,true)
			var at=t*96.;var cell=mini(floori(at),95);var weight=at-cell
			var n0=a.lerp(b,float(cell)/96.);var n1=a.lerp(b,float(cell+1)/96.)
			var v0=surface._native(Vector3(n0.x,0,n0.y));var v1=surface._native(Vector3(n1.x,0,n1.y))
			if not ring.ready or not v0.ready or not v1.ready:missing+=1;continue
			inner_error=maxf(inner_error,abs(ring.height-lerp(v0.height,v1.height,weight)))
			inner_normal=maxf(inner_normal,rad_to_deg(ring.baseNormal.angle_to(v0.baseNormal.lerp(v1.baseNormal,weight).normalized())))
			samples+=1
	check(missing==0 and samples==8196,"All 8196 paired inner/outer boundary samples are covered")
	check(outer_error<.001,"Original legacy triangle edge joins ring within 1 mm")
	check(inner_error<.001,"Native 8 m edge vertices join ring within 1 mm")
	check(outer_normal<.05 and inner_normal<.05,"Interpolated base normals join both edges within 0.05 degrees")
	var arrays=surface.mesh.surface_get_arrays(0);var mesh_error=0.;var mesh_normals=0.
	check(arrays[Mesh.ARRAY_INDEX]==surface.index.indices,"Rendered mesh and query index have identical topology")
	for i in surface.index.vertices.size():
		mesh_error=maxf(mesh_error,arrays[Mesh.ARRAY_VERTEX][i].distance_to(surface.index.vertices[i]));mesh_normals=maxf(mesh_normals,rad_to_deg(arrays[Mesh.ARRAY_NORMAL][i].angle_to(surface.index.normals[i])))
	check(mesh_error<.001 and mesh_normals<.05,"ArrayMesh roundtrip preserves queried vertices and base normals")
	var centroids=0;var centroid_error=0.;var centroid_normal=0.
	for i in range(0,surface.index.indices.size(),3):
		var a=surface.index.vertices[surface.index.indices[i]];var b=surface.index.vertices[surface.index.indices[i+1]];var c=surface.index.vertices[surface.index.indices[i+2]];var point=(a+b+c)/3.;var value=surface.sample_local(point,true)
		if not value.ready:missing+=1;continue
		centroids+=1;centroid_error=maxf(centroid_error,abs(value.height-point.y));centroid_normal=maxf(centroid_normal,rad_to_deg(value.geometricNormal.angle_to((b-a).cross(c-a).normalized())))
	check(missing==0 and centroids==surface.index.indices.size()/3,"Every ring triangle centroid has query coverage")
	check(centroid_error<.001 and centroid_normal<.05,"Queried height and geometric normal agree with each triangle plane")
	var raster_result=await raster(surface)
	var ownership_result=await ownership_raster(surface)
	await staging(surface,view)
	check(surface.owner_local(Vector2(-512,-512))=="boundary" and surface.owner_local(Vector2(512,0))=="legacy" and surface.owner_local(Vector2(-384,-384))=="native" and surface.owner_local(Vector2(384,0))=="boundary","Three CPU domains use explicit complementary half-open bounds")
	var authority=preload("res://terrain_surface_authority.gd").new(frame)
	check(authority.register_provider("private-boundary",surface,true),"Only a new private authority receives the prototype")
	var geo=frame.local_to_geo(Vector3(-450,0,0));var contact=authority.sample_surface(geo.lon,geo.lat,true)
	check(contact.status=="ready" and contact.provider=="private-boundary" and contact.land_or_water=="unknown","Private authority returns ring height/normal without inventing land classification")
	check(surface.sample_water_surface(geo.lon,geo.lat).status=="unavailable" and not surface.migration_binding().eligibleForPublication,"Water and publication remain explicitly unaccepted")
	var live=preload("res://terrain_surface_authority.gd").new(frame);var live_snapshot=live.snapshot().duplicate(true)
	var context=preload("res://terrain_contact_candidate.gd").new()
	check(context.configure(live,surface,descriptor.bounds,func():return versions.source,func():return versions.native),"Existing contact planner can bind the ring in a separate private context")
	check(context.footprint(geo.lon,geo.lat,Vector2(20,20)).status!="ready","Real ring footprint rejects unknown land classification")
	check(not context.building_contact({"position":Vector2.ZERO,"angle":0.,"footprint":Vector2(.02,.01)},geo.lon,geo.lat,{"sampleSpacingM":5.,"maxReliefM":10.,"maxGrade":.5}).valid,"Existing building contact rejects unclassified real ring terrain")
	context.close();check(live.snapshot()==live_snapshot and live.providers.is_empty(),"Contact preparation leaves the retained authority untouched")
	check(surface.sample_surface(NAN,geo.lat).status=="unavailable" and not surface.can_use_frame(null),"Invalid geographic input and missing frame reject")
	versions.native+=1
	check(not surface.is_ready() and authority.sample_surface(geo.lon,geo.lat,true).status=="unavailable","Native generation change invalidates queries without backend fallback")
	versions.native-=1;versions.source+=1
	check(not surface.is_ready(),"Source generation change invalidates ring")
	versions.source-=1
	check(surface.is_ready() and not surface.can_use_frame(frame.rebased(frame.origin_lon,frame.origin_lat)),"Retained snapshot remains usable only in its exact frame revision")
	material.set_shader_parameter("reveal",.5);check(not surface.is_ready(),"Source vertex deformation change invalidates ring");material.set_shader_parameter("reveal",1.)
	source.material_overlay=StandardMaterial3D.new();check(not surface.is_ready(),"Unreviewed source overlay invalidates ring");source.material_overlay=null
	material.next_pass=StandardMaterial3D.new();check(not surface.is_ready(),"Unreviewed source additional pass invalidates ring");material.next_pass=null
	source.position.x=.001;check(not surface.is_ready(),"Source transform change invalidates ring");source.position.x=0.
	check(surface.is_ready(),"Read-only dependency checks preserve restored source state")
	surface.mesh.emit_changed();check(not surface.is_ready(),"Rendered mesh mutation invalidates retained query geometry")
	surface.close();check(authority.sample_surface(geo.lon,geo.lat).status=="unavailable","Closing private surface invalidates its authority")
	check(source.mesh!=null and source.material_override==material and source.transform==Transform3D.IDENTITY and material.get_shader_parameter("reveal")==1.,"Prototype cleanup preserves original source geometry/material/transform")
	viewport.free();source.free();reader.free()
	finish({"snapshot":snapshot,"pairedEdgeSamples":samples,"triangleCentroids":centroids,"outerHeightMaximumMetres":outer_error,"innerHeightMaximumMetres":inner_error,"outerBaseNormalMaximumDegrees":outer_normal,"innerBaseNormalMaximumDegrees":inner_normal,"meshRoundtripMaximumMetres":mesh_error,"meshRoundtripNormalMaximumDegrees":mesh_normals,"centroidHeightMaximumMetres":centroid_error,"centroidNormalMaximumDegrees":centroid_normal,"raster":raster_result,"ownership":ownership_result,"bundle":bundle})
func finish(measurement):
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"measurement":measurement,"eligibleForPublication":false,"scope":"Cold real-Roma private boundary geometry, neutral GPU raster, synthetic three-domain clipping, reviewed source-fragment preservation and staged renderer rollback. No full campaign seam/visual, accepted footprints, smooth geometric-normal seam, production performance or live campaign adoption."}
	var destination="res://evidence/terrain3d/m0c-boundary-collar.json" if "--native-grid-collar" in OS.get_cmdline_user_args() else "res://evidence/terrain3d/m0c-boundary-surface.json"
	FileAccess.open(destination,FileAccess.WRITE).store_string(JSON.stringify(report,"  "));print("BOUNDARY_SURFACE ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
