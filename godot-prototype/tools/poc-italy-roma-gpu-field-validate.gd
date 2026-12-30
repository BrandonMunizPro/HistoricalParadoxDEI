extends "res://tools/campaign-native-owner-validate.gd"
## Prepared original Roma field through the actual shared GPU dispatcher.
var roma_source
class HostFixture:
	extends RefCounted
	var world=null
	var land_texture=null
	var frame=preload("res://terrain_coordinate_frame.gd").new(15.305,37.854)
	var runtime_manifest={"frameOriginLonLat":[15.305,37.854]}
func _initialize():call_deferred("run")
func material(code,source,points,geography):
	var result=ShaderMaterial.new();var shader=Shader.new()
	shader.code="shader_type canvas_item;render_mode unshaded;\n"+code+"""
uniform sampler2D validation_points:filter_nearest,repeat_disable;
uniform sampler2D validation_geo:filter_nearest,repeat_disable;
void fragment(){
 vec4 p=texture(validation_points,UV);vec2 expected=texture(validation_geo,UV).rg;
 vec2 geo=poc_italy_frontier_geographic(p.xy);float h=poc_italy_height(p.xy);
 float position_error=length((geo-expected)*vec2(83000.,111195.));
 COLOR=vec4(float(abs(h-p.z)<=.25),float(position_error<=2.),float((h>=0.)==(p.w>.5)),1.);
}
"""
	result.shader=shader;result.set_shader_parameter("validation_points",points);result.set_shader_parameter("validation_geo",geography)
	result.set_shader_parameter("poc_italy_height_map",source.height_texture);result.set_shader_parameter("poc_italy_height_rect",Vector4(source.height_start.x,source.height_start.y,16384.,16384.));source.frontier.bind(result,true)
	if shader.get_shader_uniform_list().any(func(u):return u.name=="poc_roma_active"):
		var r=roma_source.rect;var b=roma_source.manifest.sourceTile.bounds
		var values={"poc_roma_active":true,"poc_roma_detail_rect":Vector4(r.position.x,r.position.y,r.size.x,r.size.y),"poc_roma_geo":Vector4(b.west,b.south,b.east,b.north),"poc_roma_geo_offset":Vector4(b.west-13.5,b.south-41.5,b.east-13.5,b.north-41.5),"poc_roma_heights":roma_source.texture,"poc_roma_normals":roma_source.normal_texture}
		for key in values:result.set_shader_parameter(key,values[key])
	return result
func capture(view,quad,shader):
	quad.material=shader
	for i in 4:await process_frame
	await RenderingServer.frame_post_draw;return view.get_texture().get_image()
func count_failures(image):
	var result={"height":0,"geography":0,"classification":0,"examples":[]}
	for y in 64:
		for x in 64:
			var c=image.get_pixel(x,y)
			if c.r<.99:result.height+=1
			if c.g<.99:result.geography+=1
			if c.b<.99:result.classification+=1
			if minf(c.r,minf(c.g,c.b))<.99 and result.examples.size()<12:result.examples.append({"pixel":[x,y],"channels":c})
	return result
func run():
	out="res://evidence/terrain3d/poc-italy-roma-gpu-field/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var source=preload("res://poc_italy_ostia.gd").new(HostFixture.new());roma_source=preload("res://poc_italy_local_source.gd").new("res://data/terrain3d/poc-italy/roma-source-v1/manifest.json",source.host.frame,source.frontier.land,source.frontier.land_texture);var r=roma_source.rect
	var points=Image.create(64,64,false,Image.FORMAT_RGBAF);var geography=Image.create(64,64,false,Image.FORMAT_RGBAF)
	var insets=[0.,1.,8.,16.,32.,64.,128.,256.,384.,511.,512.,768.]
	for y in 64:
		for x in 64:
			var f=(x+.37)/64.;var p:Vector3
			if y<48:
				var edge=y/12;var inset=insets[y%12]
				p=Vector3(r.position.x+inset if edge==0 else r.end.x-inset,0.,lerpf(r.position.y,r.end.y,f)) if edge<2 else Vector3(lerpf(r.position.x,r.end.x,f),0.,r.position.y+inset if edge==2 else r.end.y-inset)
			else:p=Vector3(lerpf(r.position.x,r.end.x,f),0.,lerpf(r.position.y,r.end.y,(y-48+.61)/16.))
			var g=source.host.frame.local_to_geo(p);var h=roma_source.height_at(p)
			points.set_pixel(x,y,Color(p.x,p.z,h,1. if h>=0. else 0.));geography.set_pixel(x,y,Color(g.lon,g.lat,0.,1.))
	var point_texture=ImageTexture.create_from_image(points);var geo_texture=ImageTexture.create_from_image(geography)
	var view=SubViewport.new();view.size=Vector2i(64,64);view.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(view);var quad=ColorRect.new();quad.size=Vector2(64,64);view.add_child(quad)
	var previous="res://data/terrain3d/poc-sicily/v42/source/poc_italy_detail.gdshaderinc.txt";var current="res://poc_italy_detail.gdshaderinc"
	var baseline=await capture(view,quad,material(FileAccess.get_file_as_string(previous),source,point_texture,geo_texture));baseline.save_png(out+"v42-diagnostic.png");var old=count_failures(baseline)
	check(old.geography>0 and old.height>0,"GPU fixture detects the retained pre-fix projection/height defect")
	var image=await capture(view,quad,material(FileAccess.get_file_as_string(current),source,point_texture,geo_texture));image.save_png(out+"current.png");var result=count_failures(image)
	check(result.geography==0,"All 4096 native GPU geographic lookups agree within two metres")
	check(result.height==0,"All 4096 native GPU field heights agree within 0.25 metres")
	check(result.classification==0,"All 4096 GPU field samples retain shared land/water classification")
	var hashes={}
	for file in [previous,current,"res://tools/poc-italy-roma-gpu-field-validate.gd","res://tools/campaign-native-owner-validate.gd","res://poc_italy_ostia.gd","res://poc_italy_frontier.gd","res://poc_italy_frontier_material.gd","res://poc_italy_roma.gdshaderinc","res://poc_italy_local_source.gd"]:hashes[file]=FileAccess.get_sha256(file)
	for path in [source.DETAIL,source.frontier.PATH,"res://data/terrain3d/poc-italy/roma-source-v1/manifest.json"]:
		hashes[path]=FileAccess.get_sha256(path);var m=JSON.parse_string(FileAccess.get_file_as_string(path))
		for file in m.sources:hashes[file]=FileAccess.get_sha256(file)
	view.free();source=null;await process_frame
	finish({"entry":"resource-only-gpu-arithmetic-fixture-original-roma-field","sourceHashes":hashes,"samples":4096,"baseline":old,"current":result,"scope":"Actual product Roma GPU height dispatcher and geographic arithmetic over four original-source ownership edges, fixed insets and interior. Immutable pre-fix V42 source is a negative control. Fixed tolerances 2 m geographic distance (includes float32 reference texture quantization), 0.25 m height; exact land/water agreement. Not actual original-boot scene coverage, all views, whole Italy or approval."})
