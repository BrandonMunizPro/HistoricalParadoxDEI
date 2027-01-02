extends "res://tools/poc-italy-roma-gpu-field-validate.gd"
## Prepared GPU source/dispatch only, before any original-scene activation.
func material_for(code,source,rect,points,geography):
	var shader=Shader.new();shader.code="shader_type canvas_item;render_mode unshaded;\n"+code+"""
uniform sampler2D validation_points:filter_nearest,repeat_disable;
uniform sampler2D validation_geo:filter_nearest,repeat_disable;
void fragment(){
 vec4 p=texture(validation_points,UV);vec2 expected=texture(validation_geo,UV).rg;
 vec2 geo=poc_italy_frontier_geographic(p.xy);float h=poc_italy_height(p.xy);
 float error=length((geo-expected)*vec2(83000.,111195.));
 COLOR=vec4(float(abs(h-p.z)<=.25),float(error<=2.),float(poc_aricia_source_land(p.xy)==(p.w>.5)),1.);
}
"""
	var m=ShaderMaterial.new();m.shader=shader;m.set_shader_parameter("validation_points",points);m.set_shader_parameter("validation_geo",geography);m.set_shader_parameter("poc_aricia_active",true);m.set_shader_parameter("poc_aricia_detail_rect",Vector4(rect.position.x,rect.position.y,rect.size.x,rect.size.y));m.set_shader_parameter("poc_italy_height_map",source.height_texture);m.set_shader_parameter("poc_italy_height_rect",Vector4(source.height_start.x,source.height_start.y,16384.,16384.));source.frontier.bind(m,true);return m
func run():
	out="res://evidence/terrain3d/poc-aricia-gpu-field/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var host=HostFixture.new();var source=preload("res://poc_italy_ostia.gd").new(host);var aricia=preload("res://poc_italy_parent_source.gd").new(preload("res://poc_italy_aricia.gd").PATH,host.frame);var r=aricia.rect
	var points=Image.create(64,64,false,Image.FORMAT_RGBAF);var geography=Image.create(64,64,false,Image.FORMAT_RGBAF);var land=0;var water=0;var insets=[0.,1.,8.,16.,32.,64.,128.,256.,384.,511.,512.,768.]
	for y in 64:
		for x in 64:
			var f=(x+.37)/64.;var p:Vector3
			if y<48:
				var edge=y/12;var inset=insets[y%12]
				# Rect2's east/south ends are exclusive. Keep those probes at least
				# four native-coordinate float32 ULPs inside the authoritative ROI.
				p=Vector3(r.position.x+inset if edge==0 else r.end.x-.0625-inset,0.,lerpf(r.position.y,r.end.y,f)) if edge<2 else Vector3(lerpf(r.position.x,r.end.x,f),0.,r.position.y+inset if edge==2 else r.end.y-.0625-inset)
			else:p=Vector3(lerpf(r.position.x,r.end.x,f),0.,lerpf(r.position.y,r.end.y,(y-48+.61)/16.))
			var geo=host.frame.local_to_geo(p);var is_land=aricia.land_geo(geo.lon,geo.lat)
			if is_land:land+=1
			else:water+=1
			points.set_pixel(x,y,Color(p.x,p.z,aricia.height_at(p),1. if is_land else 0.));geography.set_pixel(x,y,Color(geo.lon,geo.lat,0.,1.))
	var pt=ImageTexture.create_from_image(points);var gt=ImageTexture.create_from_image(geography);var view=SubViewport.new();view.size=Vector2i(64,64);view.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(view);var quad=ColorRect.new();quad.size=Vector2(64,64);view.add_child(quad)
	var current="res://poc_italy_detail.gdshaderinc";var include_path="res://poc_italy_aricia.gdshaderinc";var code=FileAccess.get_file_as_string(current);var marker="float poc_italy_height(vec2 point){";assert(code.count(marker)==1)
	var baseline_code=code.replace(marker,"#include \"res://poc_italy_aricia.gdshaderinc\"\n"+marker)
	var baseline=await capture(view,quad,material_for(baseline_code,source,r,pt,gt));baseline.save_png(out+"before-dispatch.png");var old=count_failures(baseline)
	check(old.height>0,"Negative control detects the missing prepared Aricia height dispatch")
	var candidate=baseline_code.replace(marker,marker+"if(poc_aricia_contains(point))return poc_aricia_height(point);")
	var image=await capture(view,quad,material_for(candidate,source,r,pt,gt));image.save_png(out+"prepared-dispatch.png");var result=count_failures(image)
	check(result.geography==0,"All 4096 prepared GPU geographic lookups agree within two metres")
	check(result.height==0,"All 4096 prepared Aricia heights agree within 0.25 metres")
	check(result.classification==0,"All 4096 prepared Aricia source land/lake masks agree exactly")
	check(land>0 and water>0,"GPU qualification includes original land and Alban lake-mask samples")
	var hashes={}
	for file in [current,include_path,"res://poc_italy_parent_source.gd","res://poc_italy_aricia.gd","res://tools/poc-aricia-gpu-field-validate.gd","res://tools/poc-italy-roma-gpu-field-validate.gd","res://tools/campaign-native-owner-validate.gd"]:hashes[file]=FileAccess.get_sha256(file)
	for path in [source.DETAIL,source.frontier.PATH,preload("res://poc_italy_aricia.gd").PATH]:
		hashes[path]=FileAccess.get_sha256(path);var m=JSON.parse_string(FileAccess.get_file_as_string(path))
		for file in m.sources:hashes[file]=FileAccess.get_sha256(file)
	view.free();source=null;await process_frame;finish({"entry":"resource-only-prepared-aricia-gpu-field","sourceHashes":hashes,"samples":4096,"landSamples":land,"lakeMaskSamples":water,"baseline":old,"current":result,"scope":"Prepared ordinary Aricia GPU source/dispatch with fixed 2 m geo and 0.25 m height bounds and exact original land/lake mask, over strictly owned edges/interior. V51 runtime is unchanged. Does not certify original-scene activation, rendered lake water levels/cutouts/features, whole Italy or approval."})
