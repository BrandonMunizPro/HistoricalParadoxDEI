extends "res://tools/native-western-maghreb-review.gd"
class FineView:
	extends RefCounted
	var frame
	var patches=[]
	var patch_nodes=[]
func habitat_checks(view):
	var habitat=preload("res://native_western_africa_habitat.gd").new();var authoring=preload("res://tools/native-western-africa-shore-controls.gd").new();var maximum=0.;var samples=0;var authored=0;var authored_error=0.;var witnesses=[]
	for i in 1:
		var m=view.patches[i];var t=view.patch_nodes[i]
		for y in range(100,3996,61):
			for x in range(100,3996,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var h=t.data.get_surface_height(p)
				if h<0. or not authoring.source_land(m,x,y):continue
				if h<12.:
					var expected=authoring.expected(m,view.frame,x,y,h)
					if expected.authored:
						authored+=1;authored_error=maxf(authored_error,absf(t.data.get_control_blend(p)-expected.blend));check(t.data.get_control_base_id(p)==1 and t.data.get_control_overlay_id(p)==2 and not t.data.get_control_auto(p),"Authored sandy source controls preserve explicit IDs")
						if witnesses.size()<8:witnesses.append({"id":m.id,"x":x,"y":y,"distanceMetres":expected.distanceMetres,"rawSand":expected.rawSand,"expectedBlend":expected.blend,"actualBlend":t.data.get_control_blend(p)})
						continue
				maximum=maxf(maximum,absf(t.data.get_control_blend(p)-habitat.wet(view.frame.local_to_geo(p))));samples+=1
				check(not t.data.get_control_auto(p) and t.data.get_control_overlay_id(p)==2,"Original African/Iberian habitat uses explicit native controls")
	authoring.release();check(samples>1000 and maximum<1./255.,"Original ordered African/Iberian habitat agrees with native controls");check(authored_error<.000001,"Original source coast/DEM predicate certifies authored sandy controls")
	return {"samples":samples,"maximumBlendDifference":maximum,"authoredCoastalSamplesSeparate":authored,"maximumAuthoredControlDifference":authored_error,"authoredControlWitnesses":witnesses}
func run():
	var path="res://evidence/terrain3d/native-hispania-south/sexi-habitat-validation-v1.json";assert(not FileAccess.file_exists(path),"Retain completed control proof")
	var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/hispania-south-sexi-coast-v1/manifest.json"));var t=Terrain3D.new();t.vertex_spacing=8.;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=m.nativeDirectory;root.add_child(t)
	var view=FineView.new();view.frame=preload("res://terrain_coordinate_frame.gd").new(-4.8,38.2);view.patches=[m];view.patch_nodes=[t];var controls=habitat_checks(view)
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"controls":controls,"scope":"Independent original Godot African/Iberian habitat and source-authored coast control checks on actual cold Sexi fine terrain. No viewer or campaign publication."};FileAccess.open(path,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("SEXI_HABITAT_CHECK ",JSON.stringify(result));t.free();quit(0 if failures.is_empty() else 1)
