extends RefCounted
## Original Egypt habitat footprint, without a second terrain renderer.
## The original Levant scope is zero throughout this bounded Egypt window;
## the independent original-function source proof checks that invariant.
var region="egypt"
var oases_image=null
func weight(geo):return preload("res://africa_regions.gd").egypt_weight(geo)
