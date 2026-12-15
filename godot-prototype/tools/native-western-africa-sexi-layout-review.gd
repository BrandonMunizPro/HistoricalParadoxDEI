extends "res://tools/native-aegean-source-check.gd"
const OUT="res://evidence/terrain3d/native-hispania-south/sexi-review-1/"
var checks=0
var failures=[]
func check(ok,message):
	checks+=1
	if not ok:failures.append(message);push_error(message)
func read(p):return JSON.parse_string(FileAccess.get_file_as_string(p))
func make_layout(view,record):
	# Execute the original layout/foundation functions with only the shared
	# native land/height accessors supplied; preserve seeds, offsets and basis.
	var script=GDScript.new();var code="extends Node3D\nconst RADIUS=6371.0088\nconst ORIGIN=Vector2(13.5,41.5)\nvar view\nvar town_records=[]\nvar town_root\nvar house_count=0\nvar rejected_houses=0\nvar town_counts={}\nfunc native_view():return view\nfunc read_json(p):return JSON.parse_string(FileAccess.get_file_as_string(\"res://\"+p))\nfunc is_land(lon,lat):\n\tvar s=view.surface_authority.sample_surface(lon,lat)\n\treturn s.status==\"ready\" and s.land_or_water==\"land\"\nfunc elevation(lon,lat):return view.surface_authority.sample_surface(lon,lat).elevation_metres*.001\n"
	for name in ["project","unproject"]:code+=function_source("res://world.gd",name)
	for name in ["build_towns","make_instances"]:code+=function_source("res://sicily_native_detail_world.gd",name)
	# Reuse the previously verified native contact conversion without editing it.
	code+="var terrain_surface_authority\nvar details_error=\"\"\n"+function_source("res://native_tingitana_details.gd","conform_town_contacts")
	script.source_code=code;check(script.reload()==OK,"Original layout functions and accepted native contact pass compile")
	var layout=script.new();layout.view=view;layout.terrain_surface_authority=view.surface_authority;layout.town_records=[record];layout.town_root=Node3D.new();layout.add_child(layout.town_root);layout.transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*1000.),Vector3(-view.frame.origin_projected_km[0]*1000.,0.,-view.frame.origin_projected_km[1]*1000.));view.add_child(layout);layout.build_towns();layout.conform_town_contacts();check(layout.details_error.is_empty(),"Original eligible Sexi footprints have native fine land");return layout
func run():
	assert(not FileAccess.file_exists(OUT+"validation.json"),"Retain completed Sexi evidence");DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT));root.size=Vector2i(1600,900)
	var view=preload("res://tools/native-western-africa-sexi-audit-view.gd").new();root.add_child(view);check(view.native_ready,"Isolated source-native fine geometry initializes")
	if not view.native_ready:quit(1);return
	var record=read("res://data/settlement-presentation.json").records.filter(func(r):return r.name=="Sexi")[0];var p=view.frame.geo_to_local(record.lon,record.lat);var sample=view.surface_authority.sample_surface(record.lon,record.lat);var fine=view.patch_nodes[0];var m=view.patches[0]
	check(sample.status=="ready" and sample.land_or_water=="land" and sample.elevation_metres>0. and view.native_terrain_at(p)==fine,"Unchanged original Sexi coordinate resolves to actual fine native land")
	check(fine.vertex_spacing==8. and fine.transform==Transform3D.IDENTITY and fine.data.get_regions_active().size()==4,"Four real fine native regions use identity metre geometry")
	check(view.surface_authority.providers.size()==1 and view.surface_authority.regions.is_empty(),"Audit layout uses one private authority without publication")
	var rings=read(m.nativeDirectory.trim_suffix("regions")+"coast/rings.json").rings;var mask=FileAccess.get_file_as_bytes(m.nativeDirectory.trim_suffix("regions")+"coast/land.r8");var compared=0;var mismatches=0
	for y in range(100,3996,61):
		for x in range(100,3996,53):
			var point=Vector3(m.startMetres[0]+x*8.,0,m.startMetres[1]+y*8.);var actual=fine.data.get_surface_height(point)
			if absf(actual)<.1:continue
			if (actual>=0.)!=(mask[y*4096+x]>127):mismatches+=1
			compared+=1
	check(compared>4000 and mismatches==0 and rings.size()==1,"Actual fine coast agrees with retained complete original closed mask")
	var layout=make_layout(view,record);check(layout.town_records==[record] and layout.house_count>0,"Complete original Sexi record and seeded layout retained")
	var contacts=0;var maximum=0.;var minimum=INF
	for town in layout.town_root.get_children():
		check(town.get_meta("source_record")==record,"Original complete identity/status attached to actual houses")
		if town.get_child_count()==0:continue
		var houses=town.get_child(0);var supports=town.get_child(1)
		for i in houses.multimesh.instance_count:
			var h=houses.global_transform*houses.multimesh.get_instance_transform(i);var foundation=supports.global_transform*supports.multimesh.get_instance_transform(i);var high=-INF;var low=INF
			for corner in [Vector3.ZERO,Vector3(-.56,0,-.57),Vector3(.56,0,-.57),Vector3(-.56,0,.57),Vector3(.56,0,.57)]:
				var point=h*corner;var g=view.frame.local_to_geo(point);var s=view.surface_authority.sample_surface(g.lon,g.lat);check(s.status=="ready" and s.land_or_water=="land","Actual native house footprint remains land");high=maxf(high,s.elevation_metres);low=minf(low,s.elevation_metres);contacts+=1
			maximum=maxf(maximum,absf(high-h.origin.y));minimum=minf(minimum,low-foundation.origin.y+foundation.basis.y.length()*.5);check(absf(foundation.origin.y+foundation.basis.y.length()*.5-h.origin.y)<.002,"Actual foundation top meets original house base")
	check(contacts>0 and maximum<.002 and minimum>=-.002,"Actual native Sexi houses and foundations conform to fine terrain")
	for i in 30:await process_frame
	RenderingServer.force_draw();check(root.get_texture().get_image().save_png(OUT+"sexi-original-coordinate-native-fine-layout.png")==OK,"Actual Sexi fine ground/original layout/plugin ocean capture")
	check(fine.ocean_enabled and not view.parent_terrain.ocean_enabled,"Close original coast activates only its fine plugin ocean")
	var result={"passed":failures.is_empty(),"checks":checks,"failures":failures,"record":record,"originalCoordinate":[record.lon,record.lat],"nativeFineAnchorHeightMetres":sample.elevation_metres,"coarseParentAnchorHeightMetres":-2.5445189476013184,"fineCoverage":{"samples":compared,"mismatches":mismatches,"closedRings":rings.size()},"originalLayoutHouses":layout.house_count,"originalLayoutRejectedFootprints":layout.rejected_houses,"nativeFootprintContacts":contacts,"maximumHouseBaseHeightErrorMetres":maximum,"minimumFoundationSupportMetres":minimum,"regionCutover":false,"regionalViewerImplemented":false,"scope":"Actual source-supported fine Sexi coast and original seeded eligible layout in an isolated evidence harness. Original complete record/status/coordinate retained. Shared native authority and plugin ocean; no complete southern Hispania viewer, menu, gameplay or campaign publication."}
	FileAccess.open(OUT+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("SEXI_NATIVE_LAYOUT_REVIEW ",JSON.stringify(result));await view.prepare_close();view.free();quit(0 if failures.is_empty() else 1)
