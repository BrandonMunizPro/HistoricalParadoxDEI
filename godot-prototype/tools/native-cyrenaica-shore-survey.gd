extends SceneTree
func _initialize():call_deferred("run")
func run():
	var frame=preload("res://terrain_coordinate_frame.gd").new(22.,32.)
	for id in ["apollonia-cyrene","ptolemais-cyrenaica"]:
		var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/"+id+"-v1/manifest.json"));var t=Terrain3D.new();t.vertex_spacing=8.;t.collision_mode=0;t.data_directory=m.nativeDirectory;root.add_child(t);t.visible=false
		var heights=[];var eligible=0;var rock_controls=0;var examples=[]
		for point in m.coastSamples:
			if point[2]<8. or point[2]>150. or point[4]<800. or point[3]>.4:continue
			for z in range(-64,65,8):
				for x in range(-64,65,8):
					var p=Vector3(point[0]+x,0,point[1]+z);var h=t.data.get_surface_height(p);heights.append(h)
					if h>=16. and h<=120.:
						eligible+=1
						if examples.size()<3:examples.append({"point":[p.x,p.z],"height":h,"base":t.data.get_control_base_id(p),"geo":frame.local_to_geo(p)})
						if t.data.get_control_base_id(p)!=1:rock_controls+=1
		print("CYRENAICA_ROCK_SURVEY ",JSON.stringify({"id":id,"minimum":heights.min(),"maximum":heights.max(),"eligibleHeight":eligible,"rockControls":rock_controls,"examples":examples}));t.free()
	quit()
