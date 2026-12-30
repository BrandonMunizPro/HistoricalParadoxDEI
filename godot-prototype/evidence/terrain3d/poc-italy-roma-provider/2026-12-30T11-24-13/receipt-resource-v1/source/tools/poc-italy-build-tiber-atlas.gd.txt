extends SceneTree
## Compose disjoint source ROIs into shared native cells, without another owner.
const OUT="res://data/terrain3d/poc-italy/tiber-shared-v1/"
const OSTIA="res://data/terrain3d/poc-italy/ostia-shared-v2/manifest.json"
const ROMA="res://data/terrain3d/poc-italy/roma-shared-v1/manifest.json"
func _initialize():call_deferred("run")
func make_terrain(directory=""):
	var t=Terrain3D.new();t.visible=false;t.collision_mode=0;t.free_editor_textures=false;t.region_size=2048;t.vertex_spacing=16.;t.material=Terrain3DMaterial.new();t.assets=Terrain3DAssets.new()
	if not directory.is_empty():t.data_directory=directory
	root.add_child(t)
	if t.data.get_region_count()==0:t.region_size=2048
	t.vertex_spacing=16.;return t
func input_maps(m,hashes):
	var result={}
	for name in m.nativeHashes:
		var path=m.nativeDirectory+"/"+name;assert(FileAccess.get_sha256(path)==m.nativeHashes[name]);hashes[path]=m.nativeHashes[name];var region=load(path);var maps=[]
		for image in [region.get_height_map(),region.get_control_map(),region.get_color_map()]:
			var copy=image.duplicate()
			if copy.is_compressed():copy.decompress()
			maps.append(copy)
		result[region.location]=maps
	return result
func run():
	if FileAccess.file_exists(OUT+"manifest.json"):push_error("Retain completed Tiber atlas");quit(1);return
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	if "--verify-staged" in OS.get_cmdline_user_args():verify();return
	if FileAccess.file_exists(OUT+"stage.json"):push_error("Cold verify staged Tiber atlas or choose a new revision");quit(1);return
	var a=JSON.parse_string(FileAccess.get_file_as_string(OSTIA));var b=JSON.parse_string(FileAccess.get_file_as_string(ROMA));assert(a.frameOriginLonLat==b.frameOriginLonLat and a.nativeRegionSize==2048 and b.nativeRegionSize==2048 and a.spacingMetres==16. and b.spacingMetres==16.)
	var sources={OSTIA:FileAccess.get_sha256(OSTIA),ROMA:FileAccess.get_sha256(ROMA),"res://tools/poc-italy-build-tiber-atlas.gd":FileAccess.get_sha256("res://tools/poc-italy-build-tiber-atlas.gd")};var maps=input_maps(a,sources);var addition=input_maps(b,sources)
	var source_a=Rect2(a.startMetres[0],a.startMetres[1],a.imageSize[0]*16.,a.imageSize[1]*16.);var source_b=Rect2(b.startMetres[0],b.startMetres[1],b.imageSize[0]*16.,b.imageSize[1]*16.);assert(not source_a.intersects(source_b))
	var low=Vector2i(99999,99999);var high=-low
	for loc in addition:
		var origin=Vector2(loc)*32768.;var overlap=Rect2(origin,Vector2.ONE*32768.).intersection(source_b)
		if not overlap.has_area():continue
		if not maps.has(loc):
			maps[loc]=[]
			for image in addition[loc]:
				var blank=Image.create(2048,2048,false,image.get_format());blank.fill(Color(1,1,1,.5) if image.get_format()==Image.FORMAT_RGBA8 else Color(0,0,0));maps[loc].append(blank)
		var roi=Rect2i(Vector2i((overlap.position-origin)/16.),Vector2i(overlap.size/16.))
		for channel in 3:maps[loc][channel].blit_rect(addition[loc][channel],roi,roi.position)
	for loc in maps:low=low.min(loc);high=high.max(loc)
	var shape=high-low+Vector2i.ONE;assert(maps.size()<=4 and shape.x*shape.y<=4)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"));var target=make_terrain();var checks=[]
	for loc in maps:
		var region=Terrain3DRegion.new();region.region_size=2048;region.location=loc;var images:Array[Image]=[maps[loc][0],maps[loc][1],maps[loc][2]];region.set_maps(images);target.data.add_region(region,false)
		for y in range(64,2048,128):
			for x in range(64,2048,128):
				checks.append([loc.x,loc.y,x,y,maps[loc][0].get_pixel(x,y).r,Terrain3DUtil.as_uint(maps[loc][1].get_pixel(x,y).r)])
	target.data.update_maps();target.data.save_directory(OUT+"regions")
	var ar=a.ownershipRectMetres;var br=b.ownershipRectMetres;var rect=Rect2(ar[0],ar[1],ar[2],ar[3]).merge(Rect2(br[0],br[1],br[2],br[3]))
	var stage={"schemaVersion":1,"id":"italy-tiber-shared-atlas-v1","status":"staged_for_cold_verification","frameOriginLonLat":a.frameOriginLonLat,"metresPerRenderUnit":1.,"spacingMetres":16.,"nativeRegionSize":2048,"nativeDirectory":OUT+"regions","nativeRegionCount":maps.size(),"windowOrigin":[low.x,low.y],"windowShape":[shape.x,shape.y],"selectionRectMetres":[rect.position.x,rect.position.y,rect.size.x,rect.size.y],"members":[{"id":"ostia","manifest":OSTIA,"ownershipRectMetres":ar},{"id":"roma","manifest":ROMA,"ownershipRectMetres":br}],"sources":sources,"verificationSamples":checks,"maximumNativeResident":4,"regionCutover":false,"wholeItalyImplemented":false,"scope":"Disjoint immutable Ostia/Roma support ROIs composed in the same two shared native cells. No overlapping region duplication or second terrain owner. Each original authoritative detail field remains separate. Not active original-boot integration or Italy approval."}
	FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"source"));FileAccess.open(OUT+"source/poc-italy-build-tiber-atlas.gd.txt",FileAccess.WRITE).store_buffer(FileAccess.get_file_as_bytes("res://tools/poc-italy-build-tiber-atlas.gd"))
	print("POC_TIBER_ATLAS_STAGED cells=",maps.size()," shape=",shape," checks=",checks.size());target.free();camera.free();quit()
func verify():
	var m=JSON.parse_string(FileAccess.get_file_as_string(OUT+"stage.json"))
	for path in m.sources:assert(FileAccess.get_sha256(path)==m.sources[path])
	var target=make_terrain(m.nativeDirectory);var maximum=0.
	for p in m.verificationSamples:
		var region=target.data.get_region(Vector2i(p[0],p[1]));assert(region!=null);maximum=maxf(maximum,absf(region.get_height_map().get_pixel(p[2],p[3]).r-p[4]));assert(Terrain3DUtil.as_uint(region.get_control_map().get_pixel(p[2],p[3]).r)==int(p[5]))
	assert(maximum<.00001);m.importChecks=m.verificationSamples.size();m.maximumImportErrorMetres=maximum;m.erase("verificationSamples");m.nativeHashes={}
	for name in DirAccess.get_files_at(m.nativeDirectory):
		if name.ends_with(".res"):m.nativeHashes[name]=FileAccess.get_sha256(m.nativeDirectory+"/"+name)
	m.status="cold_verified_shared_source_composition";FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(m,"  ",true,true));print("POC_TIBER_ATLAS_COLD checks=",m.importChecks," error_metres=",maximum);target.free();quit()
