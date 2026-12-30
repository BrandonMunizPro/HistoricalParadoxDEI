extends "res://tools/campaign-native-owner-validate.gd"
const TARGET="res://data/terrain3d/poc-italy/ostia-shared-v2/manifest.json"
const SOURCE="res://data/terrain3d/native-regions/ostia-native-coast-v2/manifest.json"
func terrain(manifest,size):
	var t=Terrain3D.new();t.visible=false;t.collision_mode=0;t.free_editor_textures=false;t.material=Terrain3DMaterial.new();t.assets=Terrain3DAssets.new();t.data_directory=manifest.nativeDirectory
	root.add_child(t);t.vertex_spacing=manifest.spacingMetres
	check(t.region_size==size,"Cold resource uses recorded native region size")
	return t
func run():
	out="res://evidence/terrain3d/poc-italy-resampling/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	var m=JSON.parse_string(FileAccess.get_file_as_string(TARGET));var s=JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
	var target=terrain(m,2048);var source=terrain(s,1024);var offset=Vector2(m.sourceOffsetMetres[0],m.sourceOffsetMetres[1]);var r=m.ownershipRectMetres
	var errors=[];var differences=0;var strong_differences=0;var coastal_max=0.;var maximum=0.;var total_square=0.;var samples=0;var shore_samples=0
	for y in range(64,16300,128):
		for x in range(64,16300,128):
			# Include quarter- and half-cell positions, not only target vertices.
			for sub in [Vector2(3.,5.),Vector2(8.,8.),Vector2(12.,4.)]:
				var point=Vector3(r[0]+x+sub.x,0.,r[1]+y+sub.y);var old=Vector3(point.x-offset.x,0.,point.z-offset.y)
				var a=source.data.get_surface_height(old);var b=target.data.get_surface_height(point)
				check(is_finite(a) and is_finite(b),"Both cold native samplers cover the comparison point")
				if not is_finite(a) or not is_finite(b):continue
				var error=absf(a-b);errors.append(error);maximum=maxf(maximum,error);total_square+=error*error;samples+=1
				if absf(a)<20.:coastal_max=maxf(coastal_max,error);shore_samples+=1
				if (a>=0.)!=(b>=0.):
					differences+=1
					if absf(a)>=1. and absf(b)>=1.:strong_differences+=1
		if y%1024==64:await process_frame
	errors.sort();check(samples>40000 and shore_samples>0,"Comparison covers interior interpolation and shoreline elevations")
	check(strong_differences==0,"Resampling does not flip sampled land/water where both surfaces are at least 1 m from sea level")
	var hashes={TARGET:FileAccess.get_sha256(TARGET),SOURCE:FileAccess.get_sha256(SOURCE),"res://tools/poc-italy-ostia-resample-validate.gd":FileAccess.get_sha256("res://tools/poc-italy-ostia-resample-validate.gd")}
	for item in [m,s]:
		for name in item.nativeHashes:
			var path=item.nativeDirectory+"/"+name;check(FileAccess.get_sha256(path)==item.nativeHashes[name],"Recorded cold native region hash matches");hashes[path]=item.nativeHashes[name]
	var report={"entry":"resource-only native sampler comparison","sourceHashes":hashes,"samples":samples,"maximumHeightDifferenceMetres":maximum,"rmsHeightDifferenceMetres":sqrt(total_square/maxi(samples,1)),"p95HeightDifferenceMetres":errors[int(errors.size()*.95)] if not errors.is_empty() else null,"coastalSamples":shore_samples,"coastalMaximumHeightDifferenceMetres":coastal_max,"landWaterDifferences":differences,"landWaterDifferencesBeyondOneMetre":strong_differences,"scope":"Resource-only comparison of 16 m resampling against 8 m donor at interior sub-cell positions. Reports approximation error and sampled sign changes. No original game boot, actual pixel visibility, seam, visual acceptance or whole-Italy completion claim."}
	target.free();source.free();await process_frame;finish(report)
