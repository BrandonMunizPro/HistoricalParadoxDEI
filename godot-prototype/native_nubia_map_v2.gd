extends "res://native_nubia_map.gd"
func create_original_details():return preload("res://native_nubia_details_v2.gd").new()
func make_assets():
	var assets=super.make_assets();var rock=assets.get_texture_asset(0)
	# Keep native normals/roughness, with a subdued arid surface rather than
	# the demo cliff's aggressive normal relief repeated across flat desert.
	rock.normal_depth=.22;rock.ao_strength=.2;rock.roughness=.08
	rock.uv_scale=.18;rock.detiling_rotation=.35;rock.detiling_shift=.3
	return assets
