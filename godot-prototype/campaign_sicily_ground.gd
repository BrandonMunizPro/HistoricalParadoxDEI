extends RefCounted
## Sicily's coarse inland ground uses the source POC slope cutoff for rock.
## Keep the accepted close coast/fine material, textures and all raster data.
const ROCK_SLOPE_END=.30
const AUTO_SLOPE=1./(2.*ROCK_SLOPE_END)
var active=false
var protected_landmark=false
var last_error=""
func sync(area,parent,_fine=null,landmark=false):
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
	# Protect the existing volcanic landmark and its parent join together. Applying
	# the inland blend to the landmark itself exposes green summit patches.
	protected_landmark=landmark
	var height_reduction=.05 if landmark else 0.
	var slope=.45 if landmark else AUTO_SLOPE
	if not is_equal_approx(float(material.get_shader_param("auto_height_reduction")),height_reduction):material.set_shader_param("auto_height_reduction",height_reduction)
	if not is_equal_approx(float(material.get_shader_param("auto_slope")),slope):material.set_shader_param("auto_slope",slope)
	active=true;last_error="";return true
func snapshot():
	return {"active":active,"error":last_error,"protectedEtnaLandmark":protected_landmark,"autoHeightReduction":.05 if protected_landmark else 0.,"autoSlope":.45 if protected_landmark else AUTO_SLOPE,"scope":"Sicily coarse inland grass/cliff blend; original Etna/parent blend retained while its landmark is active. Fine coast, textures, height/control bytes and queries retained."}
