extends "res://tools/campaign-native-owner-validate.gd"
class Host:
	extends RefCounted
	var runtime_manifest={"frameOriginLonLat":[15.305,37.854]}
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854)
func run():
	out="res://evidence/terrain3d/poc-italy-detail/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	var host=Host.new();var field=preload("res://poc_italy_ostia.gd").new(host)
	var path="res://data/terrain3d/native-regions/ostia-native-coast-v2/manifest.json";var m=JSON.parse_string(FileAccess.get_file_as_string(path))
	var source=Terrain3D.new();source.visible=false;source.collision_mode=0;source.free_editor_textures=false;source.material=Terrain3DMaterial.new();source.assets=Terrain3DAssets.new();source.data_directory=m.nativeDirectory;root.add_child(source);source.vertex_spacing=8.
	var offset=Vector2(field.manifest.sourceOffsetMetres[0],field.manifest.sourceOffsetMetres[1]);var r=field.rect
	var maximum=0.;var square=0.;var samples=0;var flips=0;var strong_flips=0
	for y in range(64,16300,128):
		for x in range(64,16300,128):
			for sub in [Vector2(3.,5.),Vector2(8.,8.),Vector2(12.,4.)]:
				var p=Vector3(r.position.x+x+sub.x,0.,r.position.y+y+sub.y);var old=Vector3(p.x-offset.x,0.,p.z-offset.y)
				var a=source.data.get_surface_height(old);var b=field.height_at(p)
				check(is_finite(a) and is_finite(b),"Lossless field covers original native sample")
				var error=absf(a-b);maximum=maxf(maximum,error);square+=error*error;samples+=1
				if (a>=0.)!=(b>=0.):
					flips+=1
					if absf(a)>=1. and absf(b)>=1.:strong_flips+=1
		if y%1024==64:await process_frame
	check(samples>40000,"Lossless source comparison covers sub-cell positions")
	check(maximum<=.25,"Shared-frame precision remains within 25 cm of original native surface")
	check(strong_flips==0,"Lossless detail does not materially change sampled land/water classification")
	var hashes={path:FileAccess.get_sha256(path)}
	for file in [preload("res://poc_italy_ostia.gd").DETAIL,"res://poc_italy_ostia.gd","res://poc_italy_detail.gdshaderinc","res://tools/poc-italy-detail-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	for item in [m,field.detail]:
		for file in item.get("sources",{}):hashes[file]=FileAccess.get_sha256(file)
	for name in m.nativeHashes:
		var file=m.nativeDirectory+"/"+name;check(FileAccess.get_sha256(file)==m.nativeHashes[name],"Original native map hash retained");hashes[file]=m.nativeHashes[name]
	var report={"entry":"resource-only lossless detail qualification","samples":samples,"maximumHeightDifferenceMetres":maximum,"rmsHeightDifferenceMetres":sqrt(square/maxi(samples,1)),"landWaterDifferences":flips,"landWaterDifferencesBeyondOneMetre":strong_flips,"sourceHashes":hashes,"scope":"CPU native donor vs shared lossless 8 m detail field at sub-cell positions. Reports floating-point frame translation differences; not GPU pixel visibility, whole-Italy completion or user approval."}
	source.free();await process_frame;finish(report)
