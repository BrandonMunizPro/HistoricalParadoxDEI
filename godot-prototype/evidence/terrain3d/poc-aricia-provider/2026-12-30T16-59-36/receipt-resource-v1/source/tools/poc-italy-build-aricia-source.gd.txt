extends SceneTree
## Package the qualified original source; no optional terrain replacement.
const OUT="res://data/terrain3d/poc-italy/aricia-source-v1/"
const QUALIFICATION="res://evidence/terrain3d/poc-aricia-source/2026-12-30T16-44-39/validation.json"
func _initialize():call_deferred("run")
func run():
	if FileAccess.file_exists(OUT+"manifest.json"):push_error("Retain immutable Aricia source package");quit(1);return
	var proof=JSON.parse_string(FileAccess.get_file_as_string(QUALIFICATION));assert(proof.passed and proof.checks==8205 and proof.failures.is_empty())
	var d=proof.details;var sources={QUALIFICATION:FileAccess.get_sha256(QUALIFICATION)}
	for file in d.sourceHashes:assert(FileAccess.get_sha256(file)==d.sourceHashes[file]);sources[file]=d.sourceHashes[file]
	var parent_path=preload("res://poc_italy_frontier.gd").PATH;var parent=JSON.parse_string(FileAccess.get_file_as_string(parent_path));var shading_path="res://data/terrain3d/poc-italy/ostia-frontier-shading-v1/manifest.json";var shading=JSON.parse_string(FileAccess.get_file_as_string(shading_path))
	assert(parent.coldBytesEqual and shading.coldBytesEqual and parent.sourceTile.id=="N41E12" and d.sourceTile==parent.sourceTile)
	for file in [parent_path,shading_path,parent.heightTexture,shading.normalTexture,"res://data/lakes.json","res://data/regional/lake-levels.json","res://inland_water.gdshader","res://tools/poc-italy-build-aricia-source.gd"]:sources[file]=FileAccess.get_sha256(file)
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854);var r=d.ownershipRectMetres;var rect=Rect2(r[0],r[1],r[2],r[3]);var bounds={"west":180.,"east":-180.,"south":90.,"north":-90.}
	for x in [rect.position.x,rect.end.x]:
		for z in [rect.position.y,rect.end.y]:
			var g=frame.local_to_geo(Vector3(x,0,z));bounds.west=minf(bounds.west,g.lon);bounds.east=maxf(bounds.east,g.lon);bounds.south=minf(bounds.south,g.lat);bounds.north=maxf(bounds.north,g.lat)
	var m={"schemaVersion":1,"id":"aricia-original-poc-source-v1","status":"cold_verified_original_poc_parent_source","frameOriginLonLat":[15.305,37.854],"sourceTile":parent.sourceTile,"heightTexture":parent.heightTexture,"normalTexture":shading.normalTexture,"sourceLand":parent.sourceLand,"ownershipRectMetres":r,"bounds":bounds,"vertexCount":16641,"coldBytesEqual":true,"maximumOriginalSamplerErrorMetres":d.maximumOriginalSamplerErrorMetres,"anchorElevationMetres":d.anchorElevationMetres,"waterMaskSamples":d.waterMaskSamples,"inlandWaterAuthority":"original world.inland_lake_node mesh and original regional lake levels","originalLandMaskCutoutRequired":true,"sources":sources,"wholeItalyImplemented":false,"userApproved":false,"scope":"Prepared ordinary original N41E12 Aricia source, original normals/land mask and retained actual-boot anchor. Existing Alban lake geometry/levels remain authoritative and require their original terrain cutouts. Not native support, active integration, rendered feature/lake acceptance, completion or approval."}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"source"));FileAccess.open(OUT+"source/poc-italy-build-aricia-source.gd.txt",FileAccess.WRITE).store_buffer(FileAccess.get_file_as_bytes("res://tools/poc-italy-build-aricia-source.gd"));FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(m,"  ",true,true));print("ARICIA_SOURCE_PREPARED original_anchor_metres=",d.anchorElevationMetres," source_error_metres=",d.maximumOriginalSamplerErrorMetres," lake_mask_samples=",d.waterMaskSamples);quit()
