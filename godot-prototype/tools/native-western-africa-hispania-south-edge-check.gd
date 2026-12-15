extends "res://tools/native-western-maghreb-source-check.gd"
const EDGE_OUT="res://evidence/terrain3d/native-hispania-south/source-edge-validation-v1.json"
func run():
	assert(not FileAccess.file_exists(EDGE_OUT),"Retain completed edge proof")
	var frame=preload("res://terrain_coordinate_frame.gd").new(-4.8,38.2);var m=JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain3d/native-regions/hispania-south-parent-v1/manifest.json"));var t=native_terrain(m.nativeDirectory);var owner=OriginalOwner.new();var west=setup_original("africa_maghreb_west",owner);load_original(west);var samples=0;var selected=0;var dry=0;var mismatches=0;var maximum=0.;var threshold=0
	for y in range(4032,4096):
		for x in range(0,512):
			var p=Vector3(-204800.+x*100.,0,-204800.+y*100.);var geo=frame.local_to_geo(p);var g=Vector2(geo.lon,geo.lat);var weight=west.weight(g);samples+=1
			if absf(weight-.001)<.00001:threshold+=1;continue
			if weight<=.001:continue
			selected+=1;var land=west.land_at({"x":geo.lon,"y":geo.lat});var h=t.data.get_surface_height(p)
			if not is_finite(h) or land!=(h>=0.):mismatches+=1
			if land:dry+=1;maximum=maxf(maximum,absf(maxf(1.,west.elevation(g,0.,true)*1000.)-h))
	var passed=samples==32768 and selected>1000 and mismatches==0 and maximum<.25
	var result={"passed":passed,"samples":samples,"originalWestAfricanSelections":selected,"originalWestAfricanLandSamples":dry,"maskMismatches":mismatches,"maximumOriginalReliefDifferenceMetres":maximum,"nearScopeThresholdSkipped":threshold,"scope":"Independent original west-African function/mask proof over the parent southwest corner missed by the coarse regional audit lattice. Original Vector2 scope precision retained; near-threshold cases reported separately. No viewer or campaign claim."}
	FileAccess.open(EDGE_OUT,FileAccess.WRITE).store_string(JSON.stringify(result,"  ",true,true));print("HISPANIA_SOUTH_EDGE ",JSON.stringify(result));t.free();west.world=null;quit(0 if passed else 1)
