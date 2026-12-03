extends RefCounted
## Existing historical inland exclusions, shared by legacy setup and review.
static func africa(code:String)->String:
	code=code.replace('#include "res://political_map.gdshaderinc"','#include "res://political_map.gdshaderinc"\n#include "res://shoreline.gdshaderinc"\nuniform sampler2D africa_reservoir_mask:filter_nearest,repeat_disable;\nuniform vec4 africa_reservoir_rect;')
	code=code.replace("void fragment(){","void fragment(){vec2 ag=coast_geographic(world_pos.xz);vec2 aq=vec2((ag.x-africa_reservoir_rect.x)/africa_reservoir_rect.z,(africa_reservoir_rect.y+africa_reservoir_rect.w-ag.y)/africa_reservoir_rect.w);if(all(greaterThanEqual(aq,vec2(0.)))&&all(lessThanEqual(aq,vec2(1.)))){vec2 sz=vec2(textureSize(africa_reservoir_mask,0));if(texture(africa_reservoir_mask,(aq*(sz-1.)+.5)/sz).r>.5)discard;}")
	return code
static func hispania(code:String,bounds)->String:
	if not code.contains('#include "res://shoreline.gdshaderinc"'):code=code.replace('#include "res://political_map.gdshaderinc"','#include "res://political_map.gdshaderinc"\n#include "res://shoreline.gdshaderinc"')
	code=code.replace("void fragment(){","uniform sampler2D hispania_reservoir_mask:filter_nearest,repeat_disable;\nvoid fragment(){vec2 hg=coast_geographic(world_pos.xz);vec2 hq=hispania_water_uv(hg);if(all(greaterThanEqual(hq,vec2(0.)))&&all(lessThanEqual(hq,vec2(1.)))){vec2 hs=vec2(textureSize(hispania_reservoir_mask,0));if(texture(hispania_reservoir_mask,(hq*(hs-1.)+.5)/hs).r>.5)discard;}")
	var helper="vec2 hispania_water_uv(vec2 g){return vec2((g.x-(%.6f))/%.6f,(%.6f-g.y)/%.6f);}\n"%[bounds.west,bounds.east-bounds.west,bounds.north,bounds.north-bounds.south]
	return code.replace("void fragment(){",helper+"void fragment(){")
static func variants():
	var base=FileAccess.get_file_as_string("res://inland_water.gdshader")
	var bounds=JSON.parse_string(FileAccess.get_file_as_string("res://data/hispania/manifest.json")).bounds
	return [base,africa(base),hispania(base,bounds),hispania(africa(base),bounds)]
static func resolve(code,policy):
	if not policy is Dictionary or not policy.get("dependencies") is Dictionary or policy.dependencies.is_empty():return {}
	for path in policy.dependencies:
		if FileAccess.get_sha256(path)!=policy.dependencies[path]:return {}
	var normalized=code.replace("\r\n","\n")
	for expected in variants():
		if normalized==expected.replace("\r\n","\n"):return {"path":"reviewed-inland-water/"+normalized.sha256_text(),"mode":"inland_world","code":expected,"dependencies":policy.dependencies}
	return {}
