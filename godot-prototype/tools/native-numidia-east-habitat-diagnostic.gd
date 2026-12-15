extends SceneTree
func _initialize():call_deferred("run")
func run():
	var frame=preload("res://terrain_coordinate_frame.gd").new(7.6,35.7);var habitat=preload("res://native_numidia_east_habitat.gd").new();var results=[]
	for name in ["calama-relief-v1","thubursicum-relief-v1","hippo-regius-coast-v1","numidia-east-lake-v2"]:
		var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/"+name+"/manifest.json"));var t=Terrain3D.new();t.vertex_spacing=8.;t.collision_mode=0;t.data_directory=m.nativeDirectory;root.add_child(t);var shore=load(m.shoreType).get_image();var samples=0;var maximum=0.;var witnesses=[]
		for y in range(100,int(m.imageSize[1])-100,61):
			for x in range(100,int(m.imageSize[0])-100,53):
				var p=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var h=t.data.get_surface_height(p)
				if h<0.:continue
				if h<12. and t.data.get_control_base_id(p)==1 and shore.get_pixel(x,y).r>.5:continue
				var g=frame.local_to_geo(p);var wet=habitat.wet(g);var blend=t.data.get_control_blend(p);var error=absf(blend-wet);maximum=maxf(maximum,error);samples+=1
				if error>1./255. and witnesses.size()<8:witnesses.append({"x":x,"y":y,"local":[p.x,p.z],"geo":g,"height":h,"blend":blend,"originalWet":wet,"base":t.data.get_control_base_id(p),"overlay":t.data.get_control_overlay_id(p),"auto":t.data.get_control_auto(p),"shore":shore.get_pixel(x,y).r})
		results.append({"id":m.id,"samples":samples,"maximum":maximum,"witnesses":witnesses});t.free()
	var out="res://evidence/terrain3d/native-numidia-east/habitat-diagnostic-v1.json";assert(not FileAccess.file_exists(out));FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(results,"  ",true,true));print("EASTERN_NUMIDIA_HABITAT_DIAGNOSTIC ",JSON.stringify(results));quit()
