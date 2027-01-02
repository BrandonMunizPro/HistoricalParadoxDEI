extends "res://tools/campaign-native-owner-validate.gd"
class DataFixture:
	extends RefCounted
	var resident=true
	func has_regionp(_p):return resident
class FineFixture:
	extends RefCounted
	var data=DataFixture.new()
class ItalyFixture:
	extends RefCounted
	var enabled=true
	func active():return enabled
class HostFixture:
	extends RefCounted
	var world=null
	var land_texture=null
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854)
	var fine=FineFixture.new()
	var italy=ItalyFixture.new()
	var active=0
	var closing=false
	var native_ready=true
	var datasets=[]
func run():
	out="res://evidence/terrain3d/poc-aricia-provider/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var host=HostFixture.new();var atlas=preload("res://poc_italy_tiber_aricia_atlas.gd").dataset();host.datasets=[atlas];var provider=preload("res://poc_italy_aricia.gd").new(host);var policy=preload("res://poc_sicily_detail_policy.gd");var original=preload("res://poc_italy_frontier.gd").new(host.frame,provider.source.rect)
	var r=provider.source.rect;var anchor=host.frame.local_to_geo(Vector3(r.get_center().x,0.,r.get_center().y))
	check(provider.sample_surface(anchor.lon,anchor.lat).status=="out_of_coverage","Prepared Aricia cannot own anything before explicit activation")
	provider.commit();var maximum=0.;var water=0
	for y in 32:
		for x in 32:
			var p=Vector3(lerpf(r.position.x,r.end.x,(x+.37)/32.),0.,lerpf(r.position.y,r.end.y,(y+.61)/32.));var geo=host.frame.local_to_geo(p);var sample=provider.sample_surface(geo.lon,geo.lat,true);var expected=original.source_height(geo.lon,geo.lat)
			maximum=maxf(maximum,absf(sample.elevation_metres-expected));check(sample.status=="ready" and absf(sample.elevation_metres-expected)<.001,"Prepared provider retains exact original source at shared geographic query")
			check(sample.land_or_water==("land" if original.source_land(geo.lon,geo.lat) else "water"),"Prepared provider retains original lake/land classification")
			if sample.land_or_water=="water":water+=1
			check(sample.normal_local.is_finite() and absf(sample.normal_local.length()-1.)<.0001,"Prepared source contact normal is finite and normalized")
	check(water>0,"Qualification includes original Alban lake-mask samples without replacing their levels")
	for rect in atlas.selectionRects:
		var center=rect.get_center();var point=Vector3(center.x,0.,center.y);var choice=policy.choose([atlas],point)
		check(choice.index==0 and choice.window==Vector2i(-9,-14),"All three separate original footprints select the same fixed atlas")
		check(policy.cells(atlas,choice.window)==[Vector2i(-9,-14),Vector2i(-8,-14),Vector2i(-7,-14)],"All footprints share exactly three native cell identities")
	check(atlas.maps.size()==3 and atlas.windowShape.x*atlas.windowShape.y<=4,"Prepared atlas remains below the existing four-cell budget")
	host.fine.data.resident=false;check(provider.sample_surface(anchor.lon,anchor.lat).status=="out_of_coverage","Unresident native support cannot claim Aricia authority");host.fine.data.resident=true
	host.italy.enabled=false;check(not provider.active(),"Inactive atlas cannot claim Aricia authority");host.italy.enabled=true
	host.closing=true;check(not provider.active(),"Closing owner cannot claim Aricia authority");host.closing=false
	var hashes={}
	for file in ["res://poc_italy_aricia.gd","res://poc_italy_parent_source.gd","res://poc_italy_tiber_aricia_atlas.gd","res://poc_sicily_detail_policy.gd","res://poc_italy_frontier.gd","res://tools/poc-aricia-provider-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	for path in [provider.PATH,"res://data/terrain3d/poc-italy/aricia-shared-v1/manifest.json",preload("res://poc_italy_tiber_aricia_atlas.gd").PATH]:
		hashes[path]=FileAccess.get_sha256(path);var m=JSON.parse_string(FileAccess.get_file_as_string(path))
		for file in m.sources:check(FileAccess.get_sha256(file)==m.sources[file],"Prepared source/atlas dependency unchanged: "+file);hashes[file]=m.sources[file]
		for name in m.get("nativeHashes",{}):
			var file=m.nativeDirectory+"/"+name;check(FileAccess.get_sha256(file)==m.nativeHashes[name],"Cold-verified native support retained");hashes[file]=m.nativeHashes[name]
	provider.host=null;finish({"entry":"resource-only-prepared-aricia-provider-and-three-cell-atlas","sourceHashes":hashes,"maximumOriginalHeightErrorMetres":maximum,"waterMaskSamples":water,"scope":"Prepared source provider and three-cell loader: original geographic triangle heights/land mask, contact normals, activation/residency/closing guards and shared bounded selection. Existing lake water geometry/levels remain required. Not active V49, original-boot rendering, GPU dispatch/cutouts, region completion or approval."})
