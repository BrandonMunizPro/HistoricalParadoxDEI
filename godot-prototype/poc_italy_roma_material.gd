extends RefCounted
## Retain native geometry and tangent setup; Roma's complete original surface
## replaces the later native PBR outputs, so those outputs need no evaluation.
static func decorate(code):
	var fragment=code.find("void fragment() {");var control=RegEx.new();var final=RegEx.new()
	control.compile("\\buvec4\\s+control\\s*=");final.compile("if\\s*\\(\\s*poc_italy_detail_active\\s*&&\\s*poc_italy_material_active\\s*\\)")
	var start=control.search(code,fragment);var end=final.search(code,fragment)
	assert(fragment>=0 and start!=null and end!=null and start.get_start()<end.get_start(),"Native/POC Roma material cost anchors changed")
	code=code.insert(end.get_start(),"}\n").insert(start.get_start(),"if(!(poc_roma_skip_redundant_pbr&&poc_italy_detail_active&&poc_italy_material_active&&poc_roma_contains(v_vertex.xz))){\n")
	return code.replace("shader_type spatial;","shader_type spatial;\nuniform bool poc_roma_skip_redundant_pbr=true;")
