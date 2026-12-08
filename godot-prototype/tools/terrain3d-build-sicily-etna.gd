extends SceneTree
const OUT="res://data/terrain3d/sicily-native/etna-v2/"
const SOURCE="res://data/terrain3d/landmarks/etna-v1/source/manifest.json"
const PARENT="res://data/terrain3d/sicily-native/sicily-v2/manifest.json"
var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854)
func _initialize():call_deferred("run")
func terrain(directory,spacing):
	var node=Terrain3D.new();node.vertex_spacing=spacing;node.collision_mode=0;node.free_editor_textures=false;node.data_directory=directory;root.add_child(node)
	if node.data.get_regions_active().is_empty():node.region_size=512
	node.visible=false;return node
func run():
	if FileAccess.file_exists(OUT+"manifest.json"):push_error("Retain completed Sicily Etna native terrain");quit(1);return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"))
	if "--verify-staged" in OS.get_cmdline_user_args():
		var stage=JSON.parse_string(FileAccess.get_file_as_string(OUT+"stage.json"));var node=terrain(OUT+"regions",25.)
		var maximum=0.
		for point in stage.verificationSamples:maximum=maxf(maximum,absf(node.data.get_surface_height(Vector3(point[0],0,point[1]))-point[2]))
		assert(maximum<.002,"Cold native Etna height changed")
		stage["nativeHashes"]={}
		for name in DirAccess.get_files_at(OUT+"regions"):
			if name.ends_with(".res"):stage.nativeHashes[name]=FileAccess.get_sha256(OUT+"regions/"+name)
		assert(stage.nativeHashes.size()==4)
		stage["importChecks"]=stage.verificationSamples.size();stage["maximumImportErrorMetres"]=maximum;stage.erase("verificationSamples")
		FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("SICILY_ETNA_COLD_VERIFIED checks=",stage.importChecks," maximumErrorMetres=",maximum);node.free();quit();return
	if FileAccess.file_exists(OUT+"stage.json"):push_error("Cold verify staged Etna; do not overwrite it");quit(1);return
	var source=JSON.parse_string(FileAccess.get_file_as_string(SOURCE));var layers=[];var inputs={SOURCE:FileAccess.get_sha256(SOURCE),PARENT:FileAccess.get_sha256(PARENT)}
	for entry in source.layers:
		assert(FileAccess.get_sha256(entry.path)==entry.sha256)
		inputs[entry.path]=entry.sha256;layers.append({"entry":entry,"values":FileAccess.get_file_as_bytes(entry.path).to_float32_array()})
	# Stitch the adjacent original point lattices before interpolation. Treating
	# each COG crop independently leaves a one-cell fallback trench at 15E.
	var left=layers[0];var right=layers[1];var joined=PackedFloat32Array();var width=int(left.entry.width+right.entry.width)
	assert(left.entry.height==right.entry.height and absf(left.entry.firstSampleLonLat[0]+left.entry.width*left.entry.pixelStepLonLat[0]-right.entry.firstSampleLonLat[0])<1e-10)
	joined.resize(width*int(left.entry.height))
	for y in int(left.entry.height):
		for x in int(left.entry.width):joined[y*width+x]=left["values"][y*int(left.entry.width)+x]
		for x in int(right.entry.width):joined[y*width+int(left.entry.width)+x]=right["values"][y*int(right.entry.width)+x]
	var combined=left.entry.duplicate(true);combined.width=width;layers=[{"entry":combined,"values":joined}]
	var parent=terrain("res://data/terrain3d/sicily-native/sicily-v2/regions",100.)
	var heights=Image.create(1024,1024,false,Image.FORMAT_RF);var control=Image.create(1024,1024,false,Image.FORMAT_RF)
	control.fill(Color(Terrain3DUtil.as_float(Terrain3DUtil.enc_auto(true)),0,0))
	var samples=[];var fallback=0;var minimum=INF;var maximum=-INF
	for y in 1024:
		for x in 1024:
			var point=Vector3(-38400+x*25.,0,y*25.);var geo=frame.local_to_geo(point)
			var value=parent.data.get_surface_height(point);var raw=NAN;var source_weight=0.
			for layer in layers:
				var d=layer.entry;var px=(geo.lon-d.firstSampleLonLat[0])/d.pixelStepLonLat[0];var py=(geo.lat-d.firstSampleLonLat[1])/d.pixelStepLonLat[1]
				if px<0. or py<0. or px>=d.width-1 or py>=d.height-1:continue
				var ix=int(px);var iy=int(py);var w=int(d.width);var values=layer["values"]
				raw=lerpf(lerpf(values[iy*w+ix],values[iy*w+ix+1],px-ix),lerpf(values[(iy+1)*w+ix],values[(iy+1)*w+ix+1],px-ix),py-iy)*1.5
				# Adjacent tile seam at 15E is not a source-coverage edge.
				var west=14.839722222222223;var east=15.160277777777779
				source_weight=smoothstep(0.,1000.,minf(minf((geo.lon-west)*88000.,(east-geo.lon)*88000.),minf((geo.lat-37.57972222222222)*111000.,(37.92027777777778-geo.lat)*111000.)));break
			if is_finite(raw):
				var edge=minf(minf(x,1023-x),minf(y,1023-y))*25.
				value=lerpf(value,raw,smoothstep(0.,1000.,edge)*source_weight)
			else:fallback+=1
			heights.set_pixel(x,y,Color(value,0,0));minimum=minf(minimum,value);maximum=maxf(maximum,value)
			if x%31==0 and y%31==0:samples.append([point.x,point.z,value])
		if y%64==0:print("SICILY_ETNA_BUILD row=",y);await process_frame
	var node=terrain(OUT+"regions",25.);var maps:Array[Image]=[heights,control,null];node.data.import_images(maps,Vector3(-38400,0,0));node.data.save_directory(OUT+"regions")
	var stage={"id":"etna","frameOriginLonLat":[15.305,37.854],"metresPerRenderUnit":1.,"spacingMetres":25.,"nativeRegionSize":512,"imageSize":[1024,1024],"startMetres":[-38400,0],"nativeDirectory":OUT+"regions","heightPresentationScale":1.5,"heightRangeMetres":[minimum,maximum],"sourceFallbackVertices":fallback,"edgeBlendMetres":1000.,"verificationSamples":samples,"sources":inputs,"regionCutover":false,"scope":"Existing original Copernicus GLO-30 Etna source, interpolated to a metre-native 25 m grid. Existing 1.5 height presentation, 1 km source/perimeter blending to the actual native Sicily parent. No source coastline changes, new source download or campaign publication."}
	FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("SICILY_ETNA_STAGED maximumHeight=",maximum," fallback=",fallback);node.free();parent.free();quit()
