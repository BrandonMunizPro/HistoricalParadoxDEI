extends RefCounted
## Private immutable diagnostic artifact. Not a regional migration manifest.
const Mask=preload("res://terrain_candidate_land_mask.gd")
var last_error=""
func reject(reason):last_error=reason;return null
func private_directory(directory):
	var target=ProjectSettings.globalize_path(directory).replace("\\","/").simplify_path().trim_suffix("/")
	var allowed=ProjectSettings.globalize_path("res://").path_join("../.runtime/terrain3d").simplify_path().trim_suffix("/")
	return target if target.to_lower().begins_with(allowed.to_lower()+"/") else ""
func write(directory,mask):
	directory=private_directory(directory)
	if directory=="":return reject("Classification artifacts must stay under workspace .runtime/terrain3d")
	if DirAccess.dir_exists_absolute(directory):return reject("Snapshot directory already exists; refusing to overwrite")
	var image=mask.image_copy()
	if image==null:return reject("Classification snapshot is unprepared")
	if mask.binding().get("path")!="res://data/regional/land.png":return reject("Only identified regional campaign source snapshots are supported")
	if DirAccess.make_dir_recursive_absolute(directory.get_base_dir())!=OK or DirAccess.make_dir_absolute(directory)!=OK:return reject("Cannot exclusively create private snapshot directory")
	var image_path=directory.path_join("classification.png")
	if image.save_png(image_path)!=OK:return reject("Cannot write classification pixels")
	var descriptor={"schemaVersion":1,"cropFileSha256":FileAccess.get_sha256(image_path),"binding":mask.binding(),"privateOnly":true,"eligibleForPublication":false}
	var file=FileAccess.open(directory.path_join("classification.json.tmp"),FileAccess.WRITE)
	if file==null:return reject("Cannot write classification descriptor")
	file.store_string(JSON.stringify(descriptor,"  "));file.close()
	if DirAccess.rename_absolute(directory.path_join("classification.json.tmp"),directory.path_join("classification.json"))!=OK:return reject("Cannot finalize classification descriptor")
	last_error="";return descriptor
func read(directory):
	directory=private_directory(directory)
	if directory=="":return reject("Classification artifacts must stay under workspace .runtime/terrain3d")
	if not FileAccess.file_exists(directory.path_join("classification.json")):return reject("Classification snapshot is incomplete")
	var descriptor=JSON.parse_string(FileAccess.get_file_as_string(directory.path_join("classification.json")))
	if not descriptor is Dictionary or descriptor.get("schemaVersion")!=1 or descriptor.get("privateOnly")!=true or descriptor.get("eligibleForPublication")!=false or not descriptor.get("binding") is Dictionary:return reject("Invalid private classification descriptor")
	var image_path=directory.path_join("classification.png")
	if FileAccess.get_sha256(image_path)!=descriptor.get("cropFileSha256"):return reject("Saved classification image fingerprint changed")
	var binding=descriptor.binding
	if not binding.has_all(["path","sha256","policySha256"]):return reject("Classification provenance missing")
	if binding.path!="res://data/regional/land.png" or binding.get("pixelsPerDegree")!=512.:return reject("Unknown campaign classification source mapping")
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/regional/manifest.json"))
	if not manifest is Dictionary or binding.get("sourceBounds")!=manifest.get("bounds"):return reject("Campaign source bounds changed")
	if FileAccess.get_sha256(binding.path)!=binding.sha256 or FileAccess.get_sha256("res://world.gd")!=binding.policySha256:return reject("Campaign source mask or classification policy changed")
	var image=Image.load_from_file(image_path);var mask=Mask.new()
	if not mask.restore(image,binding):return reject(mask.last_error)
	if not mask.matches_source(Image.load_from_file(binding.path)):return reject("Saved classification crop differs from current campaign pixels")
	last_error="";return mask
