extends SceneTree
## Compose the next prepared footprint into the existing owner, never another one.
const OUT="res://data/terrain3d/poc-italy/tiber-shared-v2/"
const PREVIOUS="res://data/terrain3d/poc-italy/tiber-shared-v1/manifest.json"
const ARICIA="res://data/terrain3d/poc-italy/aricia-shared-v1/manifest.json"
func _initialize():call_deferred("run")
func terrain(directory=""):
	var t=Terrain3D.new();t.visible=false;t.collision_mode=0;t.free_editor_textures=false;t.region_size=2048;t.vertex_spacing=16.;t.material=Terrain3DMaterial.new();t.assets=Terrain3DAssets.new()
	if not directory.is_empty():t.data_directory=directory
	root.add_child(t)
	if t.data.get_region_count()==0:t.region_size=2048
	t.vertex_spacing=16.;return t
func maps_for(m,hashes):
	var maps={}
	for name in m.nativeHashes:
		var file=m.nativeDirectory+"/"+name;assert(FileAccess.get_sha256(file)==m.nativeHashes[name]);hashes[file]=m.nativeHashes[name];var region=load(file);var channels=[]
		for source in [region.get_height_map(),region.get_control_map(),region.get_color_map()]:
			var image=source.duplicate()
			if image.is_compressed():image.decompress()
			channels.append(image)
		maps[region.location]=channels
	return maps
func run():
	if FileAccess.file_exists(OUT+"manifest.json"):push_error("Retain completed Tiber/Aricia atlas");quit(1);return
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	if "--verify-staged" in OS.get_cmdline_user_args():verify();return
	if FileAccess.file_exists(OUT+"stage.json"):push_error("Cold verify staged atlas or choose a new revision");quit(1);return
	var a=JSON.parse_string(FileAccess.get_file_as_string(PREVIOUS));var b=JSON.parse_string(FileAccess.get_file_as_string(ARICIA));assert(a.status=="cold_verified_shared_source_composition" and b.status=="cold_verified_original_poc_shared_frame" and a.frameOriginLonLat==b.frameOriginLonLat and a.nativeRegionSize==2048 and b.nativeRegionSize==2048 and a.spacingMetres==16. and b.spacingMetres==16.)
	var hashes={PREVIOUS:FileAccess.get_sha256(PREVIOUS),ARICIA:FileAccess.get_sha256(ARICIA),"res://tools/poc-italy-build-tiber-aricia-atlas.gd":FileAccess.get_sha256("res://tools/poc-italy-build-tiber-aricia-atlas.gd")};var maps=maps_for(a,hashes);var addition=maps_for(b,hashes)
	var source_rect=Rect2(b.startMetres[0],b.startMetres[1],b.imageSize[0]*16.,b.imageSize[1]*16.)
	for member in a.members:
		var original=JSON.parse_string(FileAccess.get_file_as_string(member.manifest));hashes[member.manifest]=FileAccess.get_sha256(member.manifest)
		var original_rect=Rect2(original.startMetres[0],original.startMetres[1],original.imageSize[0]*16.,original.imageSize[1]*16.);assert(not source_rect.intersects(original_rect),"Original support footprints must remain disjoint")
	for loc in addition:
		var origin=Vector2(loc)*32768.;var overlap=Rect2(origin,Vector2.ONE*32768.).intersection(source_rect)
		if not overlap.has_area():continue
		if not maps.has(loc):
			maps[loc]=[]
			for image in addition[loc]:
				var blank=Image.create(2048,2048,false,image.get_format());blank.fill(Color(1,1,1,.5) if image.get_format()==Image.FORMAT_RGBA8 else Color(0,0,0));maps[loc].append(blank)
		var roi=Rect2i(Vector2i((overlap.position-origin)/16.),Vector2i(overlap.size/16.))
		for channel in 3:maps[loc][channel].blit_rect(addition[loc][channel],roi,roi.position)
	assert(maps.size()==3 and maps.has(Vector2i(-9,-14)) and maps.has(Vector2i(-8,-14)) and maps.has(Vector2i(-7,-14)))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"));var t=terrain();var checks=[]
	for loc in maps:
		var region=Terrain3DRegion.new();region.region_size=2048;region.location=loc;var channels:Array[Image]=[maps[loc][0],maps[loc][1],maps[loc][2]];region.set_maps(channels);t.data.add_region(region,false)
		for y in range(64,2048,128):
			for x in range(64,2048,128):checks.append([loc.x,loc.y,x,y,maps[loc][0].get_pixel(x,y).r,Terrain3DUtil.as_uint(maps[loc][1].get_pixel(x,y).r)])
	t.data.update_maps();t.data.save_directory(OUT+"regions");var members=a.members.duplicate(true);members.append({"id":"aricia","manifest":ARICIA,"ownershipRectMetres":b.ownershipRectMetres});var r=a.selectionRectMetres;var q=b.ownershipRectMetres;var rect=Rect2(r[0],r[1],r[2],r[3]).merge(Rect2(q[0],q[1],q[2],q[3]))
	var stage={"schemaVersion":1,"id":"italy-tiber-shared-atlas-v2","status":"staged_for_cold_verification","frameOriginLonLat":a.frameOriginLonLat,"metresPerRenderUnit":1.,"spacingMetres":16.,"nativeRegionSize":2048,"nativeDirectory":OUT+"regions","nativeRegionCount":3,"windowOrigin":[-9,-14],"windowShape":[3,1],"selectionRectMetres":[rect.position.x,rect.position.y,rect.size.x,rect.size.y],"members":members,"sources":hashes,"verificationSamples":checks,"maximumNativeResident":4,"regionCutover":false,"wholeItalyImplemented":false,"userApproved":false,"scope":"Prepared disjoint Ostia/Roma/Aricia source support in one three-cell row. Same bounded fine owner; separate original authoritative fields and inland lake cutouts/levels remain required. Not active original-boot integration, rendered feature/lake quality, completion or approval."}
	FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"source"));FileAccess.open(OUT+"source/poc-italy-build-tiber-aricia-atlas.gd.txt",FileAccess.WRITE).store_buffer(FileAccess.get_file_as_bytes("res://tools/poc-italy-build-tiber-aricia-atlas.gd"));print("TIBER_ARICIA_ATLAS_STAGED cells=3 checks=",checks.size());t.free();camera.free();quit()
func verify():
	var m=JSON.parse_string(FileAccess.get_file_as_string(OUT+"stage.json"))
	for file in m.sources:assert(FileAccess.get_sha256(file)==m.sources[file])
	var t=terrain(m.nativeDirectory);var maximum=0.
	for p in m.verificationSamples:
		var region=t.data.get_region(Vector2i(p[0],p[1]));assert(region!=null);maximum=maxf(maximum,absf(region.get_height_map().get_pixel(p[2],p[3]).r-p[4]));assert(Terrain3DUtil.as_uint(region.get_control_map().get_pixel(p[2],p[3]).r)==int(p[5]))
	assert(maximum<.00001);m.importChecks=m.verificationSamples.size();m.maximumImportErrorMetres=maximum;m.erase("verificationSamples");m.nativeHashes={}
	for name in DirAccess.get_files_at(m.nativeDirectory):
		if name.ends_with(".res"):m.nativeHashes[name]=FileAccess.get_sha256(m.nativeDirectory+"/"+name)
	m.status="cold_verified_shared_source_composition";FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(m,"  ",true,true));print("TIBER_ARICIA_ATLAS_COLD checks=",m.importChecks," error_metres=",maximum);t.free();quit()
