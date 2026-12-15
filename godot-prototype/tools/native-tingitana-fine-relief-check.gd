extends "res://tools/native-aegean-source-check.gd"
const OUT="res://evidence/terrain3d/native-tingitana/fine-relief-validation-v1.json"
class FineView:
	extends RefCounted
	var patches=[]
	var patch_nodes=[]
	var frame
var failures=[]
var checks=0
func check(ok,message):
	checks+=1
	if not ok:failures.append(message)
func inland_relief_checks(view):
	var result=[]
	for index in [3]:
		var m=view.patches[index];var source=JSON.parse_string(FileAccess.get_file_as_string(m.nativeDirectory.trim_suffix("regions")+"source/manifest.json"));var layers=[]
		for meta in source.layers:
			check(FileAccess.get_sha256(meta.path)==meta.sha256,"Independent original inland DEM hash retained")
			layers.append({"meta":meta,"values":FileAccess.get_file_as_bytes(meta.path).to_float32_array()})
		var step=source.layers[0].pixelStepLonLat;var west=INF;var east=-INF;var north=-INF;var south=INF
		for layer in layers:
			var meta=layer.meta;west=minf(west,meta.firstSampleLonLat[0]);east=maxf(east,meta.firstSampleLonLat[0]+(meta.width-1)*step[0]);north=maxf(north,meta.firstSampleLonLat[1]);south=minf(south,meta.firstSampleLonLat[1]+(meta.height-1)*step[1])
		var w=roundi((east-west)/step[0])+1;var h=roundi((south-north)/step[1])+1;var values=PackedFloat32Array();values.resize(w*h);values.fill(NAN)
		for layer in layers:
			var meta=layer.meta;var row=roundi((meta.firstSampleLonLat[1]-north)/step[1]);var col=roundi((meta.firstSampleLonLat[0]-west)/step[0])
			for y in int(meta.height):
				for x in int(meta.width):values[(row+y)*w+col+x]=layer.values[y*int(meta.width)+x]
		var maximum=0.;var samples=0
		for y in range(100,int(m.imageSize[1])-100,61):
			for x in range(100,int(m.imageSize[0])-100,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var g=view.frame.local_to_geo(p);var px=(g.lon-west)/step[0];var py=(g.lat-north)/step[1];var col=int(px);var row=int(py);var u=px-col;var v=py-row
				check(col>=0 and row>=0 and col+1<w and row+1<h,"Independent relief probe lies inside original point lattice")
				var expected=maxf(5.5,1.5*lerpf(lerpf(values[row*w+col],values[row*w+col+1],u),lerpf(values[(row+1)*w+col],values[(row+1)*w+col+1],u),v));maximum=maxf(maximum,absf(expected-view.patch_nodes[index].data.get_surface_height(p)));samples+=1
		check(samples>4000 and maximum<.002,"Actual native inland relief matches independently sampled original DEM")
		result.append({"id":m.id,"samples":samples,"maximumDifferenceMetres":maximum,"sourceLayers":layers.size()})
	return result

func run():
	assert(not FileAccess.file_exists(OUT),"Preserve completed relief proof")
	var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/tingitana-volubilis-relief-v1/manifest.json"));var t=Terrain3D.new();t.vertex_spacing=8.;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=m.nativeDirectory;root.add_child(t)
	var view=FineView.new();view.patches=[null,null,null,m];view.patch_nodes=[null,null,null,t];view.frame=preload("res://terrain_coordinate_frame.gd").new(-5.8,34.7)
	var result=inland_relief_checks(view)
	var output={"passed":failures.is_empty(),"checks":checks,"failures":failures,"inlandRelief":result,"scope":"Independent retained original point-lattice interpolation sampled against cold actual native Volubilis data, away from parent transition; no GPU/viewer/campaign claim."}
	FileAccess.open(OUT,FileAccess.WRITE).store_string(JSON.stringify(output,"  ",true,true));print("TINGITANA_FINE_RELIEF ",JSON.stringify(output));t.free();quit(0 if failures.is_empty() else 1)
