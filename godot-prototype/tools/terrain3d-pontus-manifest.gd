extends SceneTree
const PARENT="res://data/terrain3d/native-regions/pontus-v1/manifest.json"
const OUT="res://data/terrain3d/native-regions/pontus-presentation-v1/manifest.json"
const CATALOG="res://data/terrain3d/continuous-base/detail-pontus-v1.json"
func _initialize():call_deferred("run")
func read(path):return JSON.parse_string(FileAccess.get_file_as_string(path))
func bind(sources,path):
	var text=path.get_extension() in ["gd","gdshader","gdshaderinc","json","tres","tscn"]
	sources[path]={"sha256":FileAccess.get_file_as_string(path).replace("\r\n","\n").sha256_text() if text else FileAccess.get_sha256(path),"encoding":"utf8-lf" if text else "raw"}
func inside(frame,p):
	var point=frame.legacy_to_local(Vector3(p[0],p[1],p[2]));return Rect2(-307200,-204800,614400,409600).has_point(Vector2(point.x,point.z))
func run():
	var frame=preload("res://terrain_coordinate_frame.gd").new(34.,41.2);var settlements=[]
	# The campaign projection rotates geographic envelopes this far east.
	# Guard every route-grid point against actual native sample edges.
	for iy in 29:
		for ix in 126:
			var p=frame.geo_to_local(30.75+ix*.05,40.8+iy*.05)
			assert(Rect2(-307000,-204600,613900,409100).has_point(Vector2(p.x,p.z)),"Route must stay inside native samples")
	for record in read("res://data/settlement-presentation.json").records:
		var p=frame.geo_to_local(record.lon,record.lat)
		if Rect2(-307200,-204800,614400,409600).has_point(Vector2(p.x,p.z)):settlements.append(record)
	# Execute the original read-only correction path without entering its scene.
	# This preserves corrected single rings, original hole topology and supplements.
	var original=preload("res://northern_italy_world.gd").new();var lakes=[];var levels=original.read_json("data/regional/lake-levels.json")
	for lake in original.read_json("data/lakes.json"):
		var selected=false
		for p in lake.vertices:
			if inside(frame,p):selected=true;break
		if not selected:continue
		var record=lake.duplicate(true)
		for p in record.vertices:p[1]=levels.get(str(lake.id),p[1])
		lakes.append(record)
	var rivers=original.read_json("data/hydrology.json").rivers.filter(func(r):
		var lines=r.geometry.coordinates if r.geometry.type=="MultiLineString" else [r.geometry.coordinates]
		for line in lines:
			for p in line:
				var point=frame.geo_to_local(p[0],p[1])
				if Rect2(-307200,-204800,614400,409600).has_point(Vector2(point.x,point.z)):return true
		return false)
	original.free()
	print("PONTUS_FEATURE_CENSUS ",JSON.stringify({"settlements":settlements.map(func(r):return r.name),"lakes":lakes.map(func(l):return l.id),"rivers":rivers.size()}))
	if "--census-only" in OS.get_cmdline_user_args():quit();return
	if FileAccess.file_exists(OUT) or FileAccess.file_exists(CATALOG):push_error("Retain completed manifests; use a new revision");quit(1);return
	assert(read(PARENT).status=="cold_verified_native_parent")
	var sources={}
	for path in read("res://data/terrain3d/sicily-native/detail-v6/manifest.json").sources:bind(sources,path)
	for path in [PARENT,"res://native_pontus_map.gd","res://native_pontus_details.gd","res://native_pontus.tscn","res://native_south_details.gd","res://native_region_map.gd","res://world.gd","res://northern_italy_world.gd","res://tools/terrain3d-build-pontus-parent.gd","res://tools/terrain3d-pontus-manifest.gd","res://data/lakes.json","res://data/regional/lake-levels.json","res://data/northern-italy-reference/lake-rings.json","res://data/hydrology.json","res://data/settlement-presentation.json"]:bind(sources,path)
	if FileAccess.file_exists("res://data/levant/hydrology-supplement.json"):bind(sources,"res://data/levant/hydrology-supplement.json")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT.get_base_dir()))
	FileAccess.open(OUT,FileAccess.WRITE).store_string(JSON.stringify({"schemaVersion":1,"status":"native_regional_presentation","regionCutover":false,"frameOriginLonLat":[34.,41.2],"metresPerRenderUnit":1,"settlements":settlements,"lakes":lakes,"rivers":rivers,"sources":sources,"scope":"Original island/central/Pontic/Anatolian regional regrid, complete original records/rivers and actual original corrected lake triangles/levels. No invented lake bed or fine shore/contact/gameplay certification."},"  ",true,true))
	var bindings={}
	for path in [PARENT,OUT,"res://native_pontus_map.gd","res://native_pontus_details.gd","res://native_pontus.tscn"]:bindings[path]=FileAccess.get_sha256(path)
	FileAccess.open(CATALOG,FileAccess.WRITE).store_string(JSON.stringify({"schemaVersion":1,"regionCutover":false,"records":[{"id":"pontus","scene":"res://native_pontus.tscn","parentManifest":PARENT,"originLonLat":[34.,41.2],"bounds":[30.75,40.8,6.25,1.4]}],"sources":bindings,"scope":"New northern Anatolian/Black Sea geographic route; prior catalogs remain unchanged. No live-region or fine seam/contact declaration."},"  ",true,true));quit()
