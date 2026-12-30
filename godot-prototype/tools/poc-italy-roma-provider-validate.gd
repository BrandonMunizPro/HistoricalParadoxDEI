extends "res://tools/campaign-native-owner-validate.gd"
class WorldFixture:
	extends RefCounted
	var regional_land
	var terrain_surface_authority
class AtlasFixture:
	extends RefCounted
	var selected=true
	func active():return selected
class HostFixture:
	extends RefCounted
	var frame
	var world
	var land_texture
	var fine
	var native_ready=true
	var closing=false
	var active=0
	var datasets=[{"romaSharedAtlas":true}]
	var italy=AtlasFixture.new()
func _initialize():call_deferred("run")
func run():
	out="res://evidence/terrain3d/poc-italy-roma-provider/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	var host=HostFixture.new();host.frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854);host.world=WorldFixture.new();host.world.regional_land=Image.load_from_file("res://data/regional/land.png");host.land_texture=ImageTexture.create_from_image(host.world.regional_land)
	host.world.terrain_surface_authority=preload("res://poc_surface_authority.gd").new(host.frame)
	host.fine=Terrain3D.new();host.fine.visible=false;host.fine.collision_mode=0;host.fine.free_editor_textures=false;host.fine.data_directory="res://data/terrain3d/poc-italy/tiber-shared-v1/regions";host.fine.vertex_spacing=16.;root.add_child(host.fine)
	var provider=preload("res://poc_italy_roma.gd").new(host);var service=host.world.terrain_surface_authority
	check(not provider.active() and not provider.owns(12.491258,41.889977),"Prepared Roma provider stays inactive until committed")
	check(provider.register(),"Resource fixture commits a disjoint development candidate without approval publication")
	check(host.fine.data.get_region_count()==2,"Roma uses the same two-cell native atlas")
	var atlas=preload("res://poc_italy_tiber_atlas.gd").dataset()
	if not atlas is Dictionary:
		check(false,"Prepared atlas dataset initializes");host.fine.free();camera.free();finish({"entry":"resource-only-roma-provider-fixture","initializationFailed":true});return
	check(atlas.maps.size()==2 and atlas.windowShape==Vector2i(2,1) and atlas.fixedWindowOrigin==Vector2i(-9,-14),"Prepared dataset retains the two-cell fixed native window")
	check(atlas.selectionRects.size()==2 and not atlas.selectionRects[0].intersects(atlas.selectionRects[1]),"Atlas selection retains separate physical Ostia/Roma footprints")
	check(atlas.selectionRects[1]==provider.source.rect and atlas.romaSharedAtlas,"Prepared dataset points to the qualified original Roma footprint")
	check(atlas.rect.encloses(atlas.selectionRects[0]) and atlas.rect.encloses(atlas.selectionRects[1]),"Atlas bounds contain both disjoint original source footprints")
	var maximum=0.;var geographic_maximum=0.;var samples=0
	for y in 20:
		for x in 20:
			var lon=lerpf(12.461258,12.521258,(x+.37)/20.);var lat=lerpf(41.864977,41.914977,(y+.61)/20.);var result=service.sample_surface(lon,lat,true)
			check(result.status=="ready" and result.provider==provider.ID,"Shared authority selects original Roma provider on resident atlas")
			if result.status!="ready":continue
			maximum=maxf(maximum,absf(result.elevation_metres-provider.source.height_at(host.frame.geo_to_local(lon,lat))));geographic_maximum=maxf(geographic_maximum,absf(result.elevation_metres-provider.source.height_geo(lon,lat)));samples+=1
			check(result.normal_local.is_finite() and absf(result.normal_local.length()-1.)<.0001,"Shared Roma placement normal is finite and normalized")
	check(maximum<.001 and samples==400,"Shared source authority retains original Roma heights")
	# Vector3 native metre coordinates at this shared origin quantize X/Z by
	# approximately 0.016/0.031 m. Keep a separate centimetre height bound
	# on that geographic round trip instead of claiming exact geo precision.
	check(geographic_maximum<.01,"Native-coordinate round trip stays within one centimetre of geographic source height")
	check(not provider.owns(12.235,41.75),"Roma provider cannot claim Ostia")
	host.italy.selected=false;check(not provider.active() and not provider.owns(12.491258,41.889977),"Atlas eviction retires Roma ownership")
	host.italy.selected=true;host.datasets[0].romaSharedAtlas=false;check(not provider.active(),"Ordinary Ostia dataset does not activate prepared Roma")
	host.datasets[0].romaSharedAtlas=true;host.closing=true;check(not provider.is_ready(),"Closing shared owner makes Roma unavailable")
	check(service.regions.is_empty() and not service.snapshot().regionalImplementationApproved,"Fixture does not publish an approved campaign region")
	var hashes={}
	for file in ["res://tools/poc-italy-roma-provider-validate.gd","res://tools/campaign-native-owner-validate.gd","res://poc_italy_tiber_atlas.gd","res://poc_italy_roma.gd","res://poc_italy_roma.gdshaderinc","res://poc_italy_local_source.gd","res://data/terrain3d/poc-italy/roma-source-v1/manifest.json","res://data/terrain3d/poc-italy/tiber-shared-v1/manifest.json"]:hashes[file]=FileAccess.get_sha256(file)
	for path in ["res://data/terrain3d/poc-italy/roma-source-v1/manifest.json","res://data/terrain3d/poc-italy/tiber-shared-v1/manifest.json"]:
		var m=JSON.parse_string(FileAccess.get_file_as_string(path))
		for file in m.sources:hashes[file]=FileAccess.get_sha256(file)
		if m.has("nativeHashes"):
			for name in m.nativeHashes:var file=m.nativeDirectory+"/"+name;hashes[file]=FileAccess.get_sha256(file)
	host.fine.free();camera.free();service.providers.clear();provider=null
	finish({"entry":"resource-only-roma-provider-fixture","sourceHashes":hashes,"samples":samples,"maximumSourceDifferenceMetres":maximum,"maximumGeographicRoundTripDifferenceMetres":geographic_maximum,"scope":"Resource-only provider lifecycle and original-source authority on cold two-cell native atlas. Not active original-boot Roma geometry, original features, visual quality, whole Italy or approval."})
