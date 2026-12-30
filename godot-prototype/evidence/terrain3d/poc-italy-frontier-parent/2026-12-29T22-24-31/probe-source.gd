extends "res://tools/campaign-native-owner-validate.gd"
## Resource-only comparison to decide the next terrain-frontier repair.
class Host:
	extends RefCounted
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854)
	var runtime_manifest={"frameOriginLonLat":[15.305,37.854]}
func _initialize():call_deferred("run")
func run():
	out="res://evidence/terrain3d/poc-italy-frontier-parent/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var runtime=preload("res://poc_sicily_plugin.gd").RUNTIME;var current=JSON.parse_string(FileAccess.get_file_as_string(runtime));var hashes={}
	for file in current.bindings:hashes[file]=FileAccess.get_sha256(file)
	var path="res://data/terrain3d/native-regions/italy_central-v1/manifest.json";var manifest=JSON.parse_string(FileAccess.get_file_as_string(path));hashes[path]=FileAccess.get_sha256(path)
	for file in ["res://tools/poc-italy-frontier-parent-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	for file in manifest.nativeHashes:
		var full=manifest.nativeDirectory+"/"+file;hashes[full]=FileAccess.get_sha256(full);check(hashes[full]==manifest.nativeHashes[file],"Parent donor bytes match: "+file)
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	var parent=Terrain3D.new();parent.visible=false;parent.collision_mode=0;parent.free_editor_textures=false;parent.region_size=1024;parent.vertex_spacing=100.;parent.material=Terrain3DMaterial.new();parent.assets=Terrain3DAssets.new();parent.data_directory=manifest.nativeDirectory;root.add_child(parent)
	var frame=preload("res://terrain_coordinate_frame.gd").new(manifest.frameOriginLonLat[0],manifest.frameOriginLonLat[1]);var host=Host.new();var italy=preload("res://poc_italy_ostia.gd").new(host);var r=italy.rect;var records=[];var maximum=0.
	for edge in ["west","east","north","south"]:
		var samples=[];var largest=0.;var exposed=0.
		for i in range(1,65):
			var fraction=float(i)/65.;var p=Vector2(r.position.x if edge=="west" else r.end.x,lerpf(r.position.y,r.end.y,fraction)) if edge in ["west","east"] else Vector2(lerpf(r.position.x,r.end.x,fraction),r.position.y if edge=="north" else r.end.y)
			var point=Vector3(p.x,0.,p.y);var geo=host.frame.local_to_geo(point);var native_height=italy.height_at(point);var h=parent.data.get_surface_height(frame.geo_to_local(geo.lon,geo.lat));var difference=absf(native_height-h)
			check(is_finite(h) and is_finite(difference),edge+": finite native-parent boundary comparison")
			largest=maxf(largest,difference)
			if native_height>1. or h>1.:exposed=maxf(exposed,difference)
			samples.append({"geo":[geo.lon,geo.lat],"ostiaMetres":native_height,"parentMetres":h,"gapMetres":difference})
		check(exposed<=1.,edge+": existing native parent agrees on exposed boundary within 1 metre")
		maximum=maxf(maximum,largest);records.append({"edge":edge,"maximumGapMetres":largest,"maximumExposedGapMetres":exposed,"samples":samples});print("POC_ITALY_FRONTIER_PARENT ",edge," gap=",largest," exposed=",exposed)
	for file in hashes:check(FileAccess.get_sha256(file)==hashes[file],"Frontier comparison source unchanged: "+file)
	parent.free();camera.free();italy.host=null
	finish({"entry":"resource-only-native-frontier-parent-comparison","runtimeManifest":runtime,"sourceHashes":hashes,"maximumGapMetres":maximum,"records":records,"scope":"Resource-only comparison of the unchanged Ostia 8 m authoritative field against the existing central-Italy 100 m native parent, 64 positions per edge. Tests the proposed parent join on exposed ground to 1 m; not original-boot integration, rendered continuity, water, whole Italy or approval."})
