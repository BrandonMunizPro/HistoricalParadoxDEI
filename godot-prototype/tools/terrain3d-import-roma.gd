extends SceneTree
## Creates an editable Terrain3D derivative of the existing geographic samples.
const OUT="res://data/terrain3d/roma/"
const TEX="res://assets/terrain3d/"
const PIXELS=512
const SPACING=8.
var descriptor={}
var heights=PackedFloat32Array()
func _initialize():call_deferred("run")
func sample(lon,lat):
	var b=descriptor.bounds
	var p=Vector2((lon-b.west)/(b.east-b.west)*(descriptor.width-1),(b.north-lat)/(b.north-b.south)*(descriptor.height-1))
	assert(p.x>=0. and p.y>=0. and p.x<descriptor.width-1 and p.y<descriptor.height-1)
	var x=int(p.x);var y=int(p.y);var fx=p.x-x;var fy=p.y-y;var w=int(descriptor.width)
	return maxf(1.,lerpf(lerpf(heights[y*w+x],heights[y*w+x+1],fx),lerpf(heights[(y+1)*w+x],heights[(y+1)*w+x+1],fx),fy)*1.5)
func source_image(kind,channel):
	var image=load("res://assets/landscape-quality/"+kind+"-"+channel+".res").get_image()
	if image.is_compressed():assert(image.decompress()==OK)
	image.convert(Image.FORMAT_RGBA8);image.resize(1024,1024,Image.INTERPOLATE_LANCZOS);return image
func normalize_reference_texture(texture,path):
	var image=texture.get_image()
	if image.is_compressed():assert(image.decompress()==OK)
	image.convert(Image.FORMAT_RGBA8);image.resize(1024,1024,Image.INTERPOLATE_LANCZOS);image.generate_mipmaps()
	assert(ResourceSaver.save(ImageTexture.create_from_image(image),path,ResourceSaver.FLAG_COMPRESS)==OK)
	return load(path)
func run():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"regions"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEX))
	descriptor=JSON.parse_string(FileAccess.get_file_as_string("res://data/roma-terrain.json"))
	heights=FileAccess.get_file_as_bytes("res://"+descriptor.heights).to_float32_array()
	var source_hash=FileAccess.get_sha256("res://"+descriptor.heights)
	var sites=JSON.parse_string(FileAccess.get_file_as_string("res://data/sites.json"))
	var site=sites.filter(func(s):return s.key=="roma")[0]
	var projection=load("res://world.gd").new()
	var center=projection.project(site.lon,site.lat)
	var image=Image.create(PIXELS,PIXELS,false,Image.FORMAT_RF)
	var lowest=INF;var highest=-INF
	for z in PIXELS:
		for x in PIXELS:
			var position=center+Vector3((x-PIXELS*.5)*SPACING,0,(z-PIXELS*.5)*SPACING)*.001
			var geo=projection.unproject(position);var height=sample(geo.x,geo.y)
			image.set_pixel(x,z,Color(height,0,0));lowest=minf(lowest,height);highest=maxf(highest,height)
		if z%32==0:await process_frame
	projection.free()
	assert(image.save_exr(OUT+"height.exr",true)==OK)
	var assets=Terrain3DAssets.new()
	for index in 3:
		var kind=["grass","soil","rock"][index]
		var albedo=source_image(kind,"color");var normal=source_image(kind,"normal");var roughness=source_image(kind,"roughness")
		for y in 1024:
			for x in 1024:
				var a=albedo.get_pixel(x,y);a.a=.5;albedo.set_pixel(x,y,a)
				var n=normal.get_pixel(x,y);n.a=roughness.get_pixel(x,y).r;normal.set_pixel(x,y,n)
		albedo.generate_mipmaps();normal.generate_mipmaps()
		var color_path=TEX+kind+"-albedo-height.res";var normal_path=TEX+kind+"-normal-roughness.res"
		assert(ResourceSaver.save(ImageTexture.create_from_image(albedo),color_path,ResourceSaver.FLAG_COMPRESS)==OK)
		assert(ResourceSaver.save(ImageTexture.create_from_image(normal),normal_path,ResourceSaver.FLAG_COMPRESS)==OK)
		var asset=Terrain3DTextureAsset.new();asset.id=index;asset.name=kind.capitalize()
		asset.albedo_texture=load(color_path);asset.normal_texture=load(normal_path)
		asset.uv_scale=.12;asset.detiling_rotation=.2;asset.detiling_shift=.15
		assets.set_texture_asset(index,asset)
	var uses_reference=ResourceLoader.exists("res://demo/data/assets.tres")
	if uses_reference:
		var reference_assets=load("res://demo/data/assets.tres")
		for pair in [[0,0],[1,2]]:
			var texture=reference_assets.get_texture_asset(pair[0]).duplicate()
			texture.albedo_texture=normalize_reference_texture(texture.albedo_texture,TEX+"reference-%d-albedo-height.res"%pair[0])
			texture.normal_texture=normalize_reference_texture(texture.normal_texture,TEX+"reference-%d-normal-roughness.res"%pair[0])
			texture.id=pair[1];assets.set_texture_asset(pair[1],texture)
	assert(ResourceSaver.save(assets,TEX+"terrain-assets.tres")==OK)
	var stage=Node3D.new();stage.name="RomaTerrain3DMap";root.add_child(stage)
	stage.set_script(load("res://terrain3d_map_view.gd"))
	var terrain=Terrain3D.new();terrain.name="Terrain3D";terrain.region_size=256;terrain.vertex_spacing=SPACING
	terrain.data_directory=OUT+"regions"
	terrain.collision_mode=0;terrain.mesh_lods=7;terrain.assets=load(TEX+"terrain-assets.tres")
	if uses_reference:terrain.material=load("res://demo/data/M_terrain.tres").duplicate(true)
	# The demo's procedural background must not invent geography outside Roma.
	terrain.material.world_background=0
	terrain.material.auto_shader_enabled=true;terrain.material.projection_enabled=true;terrain.material.macro_variation_enabled=true
	terrain.free_editor_textures=false;stage.add_child(terrain);terrain.owner=stage
	terrain.material.set_shader_param("auto_base_texture",0);terrain.material.set_shader_param("auto_overlay_texture",2)
	terrain.material.set_shader_param("auto_slope",.45 if uses_reference else .65)
	var maps:Array[Image]=[image,null,null]
	terrain.data.import_images(maps,Vector3(-2048,0,-2048))
	terrain.data.save_directory(OUT+"regions")
	assert(terrain.data.get_regions_active().size()==4,"Imported regions must be saved and reloadable")
	assert(ResourceSaver.save(terrain.material,TEX+"terrain-material.tres")==OK)
	var packed=PackedScene.new();assert(packed.pack(stage)==OK)
	assert(ResourceSaver.save(packed,"res://terrain3d_roma.tscn")==OK)
	var manifest={"plugin":"Terrain3D 1.1.0","siteId":site.id,"originLonLat":[site.lon,site.lat],"projectedOriginKm":[center.x,center.z],"units":"metres","pixels":PIXELS,"vertexSpacingM":SPACING,"extentM":4096,"source":descriptor.heights,"sourceSha256":source_hash,"heightPresentationScale":1.5,"minimumM":lowest,"maximumM":highest,"notice":"Editable renderer derivative of existing modern filtered Copernicus DSM; 8m mesh spacing does not add source detail. Campaign renderer migration is not completed by this local scene."}
	manifest.materials="Upstream CC0 ground/cliff textures and material setup, with existing soil" if uses_reference else "Existing landscape-quality grass/soil/rock"
	FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(manifest,"  "))
	assert(FileAccess.get_sha256("res://"+descriptor.heights)==source_hash)
	print("TERRAIN3D_ROMA_IMPORTED ",JSON.stringify(manifest));stage.free();quit()
