extends "res://tools/terrain3d-build-region-coast.gd"
## Original inland relief pocket: no coastal profiles or shoreline invention.
var habitat_blends:PackedByteArray
func siwa_controls(x,y,height):return Terrain3DUtil.enc_base(0 if height>120. else 1)|Terrain3DUtil.enc_overlay(2)|Terrain3DUtil.enc_blend(int(habitat_blends[y*int(config.imageSize[0])+x]))
func run():
	assert(not FileAccess.file_exists(OUT+"manifest.json"),"Retain completed native interiors")
	if "--verify-staged" in OS.get_cmdline_user_args():
		var stage=read(OUT+"stage.json");var native=terrain(stage.nativeDirectory,8.);var maximum=0.
		for p in stage.verificationSamples:
			var h=native.data.get_surface_height(Vector3(p[0],0,p[1]));assert(is_finite(h));maximum=maxf(maximum,absf(h-p[2]))
		assert(maximum<.002);stage.importChecks=stage.verificationSamples.size();stage.maximumImportErrorMetres=maximum;stage.erase("verificationSamples");stage.nativeHashes={}
		for name in DirAccess.get_files_at(stage.nativeDirectory):
			if name.ends_with(".res"):stage.nativeHashes[name]=FileAccess.get_sha256(stage.nativeDirectory+"/"+name)
		assert(stage.nativeHashes.size()==int(stage.imageSize[0]/stage.nativeRegionSize)*int(stage.imageSize[1]/stage.nativeRegionSize));stage.status="cold_verified_native_interior"
		FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("NATIVE_INTERIOR_COLD checks=",stage.importChecks," max=",maximum);native.free();nearest_helper.free();quit();return
	assert(not FileAccess.file_exists(OUT+"stage.json"))
	habitat_blends=FileAccess.get_file_as_bytes("res://../.runtime/terrain3d/"+config.id+"-wet.r8");assert(habitat_blends.size()==int(config.imageSize[0])*int(config.imageSize[1]))
	var source=read(SOURCE);var join=join_dem(source);assert(FileAccess.get_sha256(config_path)==source.configSha256)
	var mask_meta=read(OUT+"coast/manifest.json");var mask=FileAccess.get_file_as_bytes(OUT+"coast/land.r8");assert(FileAccess.get_sha256(OUT+"coast/land.r8")==mask_meta.maskSha256)
	var start=Vector2(config.startMetres[0],config.startMetres[1]);var width=int(config.imageSize[0]);var height=int(config.imageSize[1]);var parent_meta=read(PARENT);var parent=terrain(parent_meta.nativeDirectory,100.)
	var heights=Image.create(width,height,false,Image.FORMAT_RF);var controls=Image.create(width,height,false,Image.FORMAT_RF);var auto=Terrain3DUtil.as_float(Terrain3DUtil.enc_auto(true));var checks=[];var low=INF;var high=-INF;var land_count=0
	for y in height:
		for x in width:
			assert(mask[y*width+x]>127,"The bounded original southern Egypt interior must be land; do not invent a coast")
			var p=Vector3(start.x+x*8.,0,start.y+y*8.);var h=relief(frame.local_to_geo(p));assert(is_finite(h),"Original points must cover the whole inland pocket");h=maxf(1.,h)
			var edge=minf(minf(x,width-1-x),minf(y,height-1-y))*8.;
			if edge<500.:h=lerpf(parent.data.get_surface_height(p),h,smoothstep(0.,500.,edge))
			heights.set_pixel(x,y,Color(h,0,0));controls.set_pixel(x,y,Color(Terrain3DUtil.as_float(siwa_controls(x,y,h)),0,0));low=minf(low,h);high=maxf(high,h);land_count+=1
			if x%63==0 and y%63==0:checks.append([p.x,p.z,h])
		if y%128==0:print("NATIVE_INTERIOR_BUILD row=",y,"/",height);await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"));var native=terrain(OUT+"regions",8.);var maps:Array[Image]=[heights,controls,null];native.data.import_images(maps,Vector3(start.x,0,start.y));native.data.save_directory(OUT+"regions")
	var sources={config_path:FileAccess.get_sha256(config_path),PARENT:FileAccess.get_sha256(PARENT),SOURCE:FileAccess.get_sha256(SOURCE),OUT+"coast/manifest.json":FileAccess.get_sha256(OUT+"coast/manifest.json"),OUT+"coast/rings.json":FileAccess.get_sha256(OUT+"coast/rings.json"),OUT+"coast/land.r8":FileAccess.get_sha256(OUT+"coast/land.r8"),"res://data/world-coasts/manifest.json":FileAccess.get_sha256("res://data/world-coasts/manifest.json")}
	sources["res://data/egypt/alluvium.png"]=FileAccess.get_sha256("res://data/egypt/alluvium.png");sources["res://data/egypt/alluvium-rules.json"]=FileAccess.get_sha256("res://data/egypt/alluvium-rules.json")
	for path in ["res://data/africa_cyrenaica/oases.png","res://native_africa_habitat.gd","res://native_siwa_habitat.gd","res://data/africa-regions.json"]:sources[path]=FileAccess.get_sha256(path)
	sources["res://tools/terrain3d-siwa-east-fine-habitat.mjs"]=FileAccess.get_sha256("res://tools/terrain3d-siwa-east-fine-habitat.mjs")
	for layer in source.layers:sources[layer.path]=layer.sha256
	var stage={"schemaVersion":1,"id":config.id,"frameOriginLonLat":config.frameOriginLonLat,"metresPerRenderUnit":1.,"spacingMetres":8.,"nativeRegionSize":config.nativeRegionSize,"imageSize":[width,height],"startMetres":[start.x,start.y],"ownershipRectMetres":[start.x+16.,start.y+16.,(width-4)*8.,(height-4)*8.],"nativeDirectory":OUT+"regions","sources":sources,"verificationSamples":checks,"landPixels":land_count,"heightRangeMetres":[low,high],"sourceFallbacks":0,"sourceJoin":join,"regionCutover":false,"scope":"Actual metre-native inland geometry interpolating original GLO-30 at 8 m, original closed land coverage, 1.5 presentation and 500 m parent edge blend. No coastal grading, invented shore, measured 8 m detail or campaign publication."}
	FileAccess.open(OUT+"stage.json",FileAccess.WRITE).store_string(JSON.stringify(stage,"  ",true,true));print("NATIVE_INTERIOR_STAGED height=",[low,high]);native.free();parent.free();nearest_helper.free();quit()
