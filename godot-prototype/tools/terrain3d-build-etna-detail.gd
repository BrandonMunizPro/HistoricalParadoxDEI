extends SceneTree
const OUT="res://data/terrain3d/landmarks/etna-v1/"
const Frame=preload("res://terrain_coordinate_frame.gd")
var layers=[]
var verify_staged=false
func _initialize():call_deferred("run")
func read(path):return JSON.parse_string(FileAccess.get_file_as_string(path))
func source_height(lon,lat):
	# Fetch four samples from a common geographic lattice across the source-tile
	# boundary; never independently clamp each tile at 15 degrees longitude.
	var first=layers[0].firstSampleLonLat;var step=layers[0].pixelStepLonLat
	var px=(lon-first[0])/step[0];var py=(lat-first[1])/step[1]
	var x=floori(px);var y=floori(py);var values=[]
	for offset in [Vector2i.ZERO,Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)]:
		var slon=first[0]+(x+offset.x)*step[0];var slat=first[1]+(y+offset.y)*step[1];var value=NAN
		for layer in layers:
			var ix=roundi((slon-layer.firstSampleLonLat[0])/layer.pixelStepLonLat[0]);var iy=roundi((slat-layer.firstSampleLonLat[1])/layer.pixelStepLonLat[1])
			if ix>=0 and iy>=0 and ix<layer.width and iy<layer.height:value=layer.values[iy*int(layer.width)+ix];break
		if not is_finite(value):return NAN
		values.append(value)
	return lerpf(lerpf(values[0],values[1],px-x),lerpf(values[2],values[3],px-x),py-y)*1.5
func run():
	verify_staged="--verify-staged" in OS.get_cmdline_user_args()
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	if FileAccess.file_exists(OUT+"manifest.json"):push_error("Etna derivative exists; retain it or use a new revision");quit(1);return
	var source=read(OUT+"source/manifest.json")
	for layer in source.layers:
		assert(FileAccess.get_sha256(layer.path)==layer.sha256,"Source bytes changed")
		layer.values=FileAccess.get_file_as_bytes(layer.path).to_float32_array();layers.append(layer)
	var frame=Frame.new(13.8,37.0)
	var center=frame.geo_to_local(15.,37.75)/100.;var spacing=.25
	camera.position=center+Vector3(0,200,200)
	var start=Vector2(floorf((center.x-64.)/128.)*128.,floorf((center.z-64.)/128.)*128.)
	var width=int(ceilf((center.x+64.-start.x)/128.))*512;var height=int(ceilf((center.z+64.-start.y)/128.))*512
	var parent=Terrain3D.new();parent.region_size=256;parent.vertex_spacing=4.;parent.collision_mode=0;parent.free_editor_textures=false;parent.data_directory="res://data/terrain3d/world-areas/v2/sicily/regions"
	parent.material=Terrain3DMaterial.new();parent.material.world_background=0;root.add_child(parent);parent.visible=false
	for i in 3:await process_frame
	var image=Image.create(width,height,false,Image.FORMAT_RF);var maximum_delta=0.;var fallback_vertices=0
	var source_west=layers[0].firstSampleLonLat[0]+layers[0].pixelStepLonLat[0]
	var source_east=layers[1].firstSampleLonLat[0]+(layers[1].width-2)*layers[1].pixelStepLonLat[0]
	var source_north=layers[0].firstSampleLonLat[1]+layers[0].pixelStepLonLat[1]
	var source_south=layers[0].firstSampleLonLat[1]+(layers[0].height-2)*layers[0].pixelStepLonLat[1]
	for z in height:
		for x in width:
			var point=Vector3(start.x+x*spacing,0,start.y+z*spacing);var geo=frame.local_to_geo(point*100.)
			var raw=source_height(geo.lon,geo.lat)/100.;var baseline=parent.data.get_surface_height(point)
			if not is_finite(raw):raw=baseline;fallback_vertices+=1
			var edge=maxf(0.,minf(minf(x,width-1-x),minf(z,height-1-z))-1.)*25.
			var source_edge=minf(minf(geo.lon-source_west,source_east-geo.lon)*cos(deg_to_rad(geo.lat)),minf(source_north-geo.lat,geo.lat-source_south))*111195.
			image.set_pixel(x,z,Color(lerpf(baseline,raw,smoothstep(0.,1000.,edge)*smoothstep(0.,1000.,source_edge)),0,0))
			maximum_delta=maxf(maximum_delta,absf(raw-baseline)*100.)
		if z%16==0:await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"))
	var terrain=Terrain3D.new();terrain.region_size=512;terrain.vertex_spacing=spacing;terrain.collision_mode=0;terrain.free_editor_textures=false;terrain.data_directory=OUT+"regions"
	terrain.material=Terrain3DMaterial.new();terrain.material.world_background=0;root.add_child(terrain);terrain.visible=false
	terrain.mesh_lods=10;terrain.mesh_size=64;terrain.set_camera(camera)
	# Region resizing requires initialized native data; setting it on a detached
	# node is ignored by this installed version. This new directory is empty.
	if not verify_staged:terrain.region_size=512
	assert(terrain.region_size==512,"Native detail region-size setup failed")
	if verify_staged:
		terrain.visible=true
		for i in 3:await process_frame
		print("ETNA_COLD_REGIONS ",terrain.data.get_regions_active().size())
	if not verify_staged:
		var maps:Array[Image]=[image,null,null];terrain.data.import_images(maps,Vector3(start.x,0,start.y));terrain.data.save_directory(OUT+"regions")
		print("ETNA_NATIVE_STAGED: cold-verify in a new process with --verify-staged before writing the manifest")
		terrain.free();parent.free();quit();return
	var hashes={}
	for file in DirAccess.get_files_at(OUT+"regions"):
		if file.ends_with(".res"):hashes[file]=FileAccess.get_sha256(OUT+"regions/"+file)
	var region_span=512.*spacing
	var region_low=Vector2i(floori(start.x/region_span),floori(start.y/region_span))
	var region_high=Vector2i(ceili((start.x+width*spacing)/region_span),ceili((start.y+height*spacing)/region_span))
	var expected_count=(region_high.x-region_low.x)*(region_high.y-region_low.y)
	if hashes.size()!=expected_count:push_error("Etna native import region coverage mismatch");terrain.free();parent.free();quit(1);return
	var maximum_import_error=0.;var import_checks=0;var worst_import_sample={}
	for z in range(0,height,17):
		for x in range(0,width,17):
			var actual=terrain.data.get_surface_height(Vector3(start.x+x*spacing,0,start.y+z*spacing))
			if x==0 and z==0:print("ETNA_SAMPLE_ZERO ",JSON.stringify({"position":str(Vector3(start.x,0,start.y)),"rawHeight":terrain.data.get_height(Vector3(start.x,0,start.y)),"surfaceHeight":actual,"spacing":spacing}))
			if not is_finite(actual):push_error("Native Etna import has a hole");terrain.free();parent.free();quit(1);return
			var error=absf(actual-image.get_pixel(x,z).r)*100.
			if error>maximum_import_error:maximum_import_error=error;worst_import_sample={"pixel":[x,z],"actual":actual,"expected":image.get_pixel(x,z).r}
			import_checks+=1
	print("ETNA_IMPORT_CHECK ",JSON.stringify({"checks":import_checks,"maximumErrorMetres":maximum_import_error,"regionSize":terrain.region_size,"spacing":terrain.vertex_spacing,"worstSample":worst_import_sample}))
	if maximum_import_error>.002:push_error("Native Etna sample positions changed during import");terrain.free();parent.free();quit(1);return
	var report={"schemaVersion":1,"id":"etna","area":"sicily","regionCutover":false,"frameOriginLonLat":[13.8,37.0],"focusLonLat":[15.,37.75],"metresPerRenderUnit":100.,"heightPresentationScale":1.5,"spacingRenderUnits":spacing,"effectiveSpacingMetres":25.,"sourceResolution":"Original Copernicus GLO-30 samples, approximately 25 m east-west / 31 m north-south at Etna","startRenderUnits":[start.x,start.y],"imageSize":[width,height],"nativeDirectory":OUT+"regions","nativeHashes":hashes,"sourceManifest":OUT+"source/manifest.json","sourceManifestSha256":FileAccess.get_sha256(OUT+"source/manifest.json"),"parentManifest":"res://data/terrain3d/world-areas/v2/sicily/manifest.json","parentManifestSha256":FileAccess.get_sha256("res://data/terrain3d/world-areas/v2/sicily/manifest.json"),"edgeBlendMetres":1000.,"maximumSourceVsParentMetres":maximum_delta,"scope":"Original-resolution modern DSM geographic landmark patch; existing 1.5 height presentation and 1 km perimeter blend to the accepted regional parent. No settlement promotion, source-save adoption or live cutover."}
	report["nativeRegionSize"]=512
	report["sourceFallbackVertices"]=fallback_vertices;report["sourceCoverageEdgeBlendMetres"]=1000.
	report["importChecks"]=import_checks;report["maximumImportErrorMetres"]=maximum_import_error
	FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true))
	print("ETNA_NATIVE_DETAIL_BUILT ",JSON.stringify({"tiles":hashes.size(),"imageSize":[width,height],"maximumParentDifferenceMetres":maximum_delta}));terrain.free();parent.free();quit()
