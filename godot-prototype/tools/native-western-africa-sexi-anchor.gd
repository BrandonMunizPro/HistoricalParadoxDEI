extends SceneTree
func _initialize():call_deferred("run")
func run():
	var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/hispania-south-sexi-coast-v1/manifest.json"));var frame=preload("res://terrain_coordinate_frame.gd").new(-4.8,38.2);var p=frame.geo_to_local(-3.69,36.73);var t=Terrain3D.new();t.vertex_spacing=8.;t.collision_mode=0;t.free_editor_textures=false;t.data_directory=m.nativeDirectory;root.add_child(t)
	var h=t.data.get_surface_height(p);var result={"fineHeightMetres":h,"originalCoordinate":[-3.69,36.73],"localMetres":[p.x,p.z],"nativeRegions":t.data.get_regions_active().size(),"parentHeightBeforeDetailMetres":-2.5445189476013184,"regionCutover":false}
	print("SEXI_ANCHOR ",JSON.stringify(result));t.free();quit(0 if is_finite(h) and h>0. else 1)
