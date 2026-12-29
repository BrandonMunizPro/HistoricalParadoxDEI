extends RefCounted
## Sicily's coarse inland ground uses the source POC slope cutoff for rock.
## Keep the accepted close coast/fine material, textures and all raster data.
const ROCK_SLOPE_END=.30
const AUTO_SLOPE=1./(2.*ROCK_SLOPE_END)
var active=false
var last_error=""
func sync(area,parent,fine=null,landmark=false):
	active=false
	if area!="sicily":return true
	if not is_instance_valid(parent) or parent.material==null:
		last_error="Native Sicily parent material unavailable";return false
	var material=parent.material
	for parameter in ["auto_height_reduction","auto_slope"]:
		if material.get_shader_param(parameter)==null:
			last_error="Native Sicily automatic material parameter missing: "+parameter;return false
	# The demo's .05 height reduction blends flat 1000 m ground halfway to cliff
	# and makes flat 2000 m ground entirely cliff. Source Sicily has woodland at
	# those heights; its separate volcanic treatment and fine Etna remain intact.
	if not is_zero_approx(float(material.get_shader_param("auto_height_reduction"))):material.set_shader_param("auto_height_reduction",0.)
	if not is_equal_approx(float(material.get_shader_param("auto_slope")),AUTO_SLOPE):material.set_shader_param("auto_slope",AUTO_SLOPE)
	# Etna's landmark must use its parent's blend to avoid a new rectangular
	# appearance boundary. The accepted Taormina fine coast keeps its own art.
	if landmark and is_instance_valid(fine):
		fine.material.set_shader_param("auto_height_reduction",0.)
		fine.material.set_shader_param("auto_slope",AUTO_SLOPE)
	active=true;last_error="";return true
func snapshot():
	return {"active":active,"error":last_error,"autoHeightReduction":0.,"autoSlope":AUTO_SLOPE,"scope":"Sicily coarse automatic grass/cliff blend only; accepted fine coast, textures, height/control bytes and queries retained."}
