extends "res://tools/sicily-island-coast-source-validate.gd"
func run():
	out="res://evidence/terrain3d/sicily-coast-seams/"+Time.get_datetime_string_from_system().replace(":","-")+"/";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	groups.parent=field("parent");groups.coast=field("coast")
	var maximum=0.;var count=0;var tiles=[]
	for location in groups.coast.maps:
		var image=groups.coast.maps[location];var error=0.
		for step in range(0,1024,32):
			for pixel in [Vector2i(0,step),Vector2i(1023,step),Vector2i(step,0),Vector2i(step,1023)]:
				var point=Vector2(location*1024+pixel)*25.
				error=maxf(error,absf(image.get_pixelv(pixel).r-sample("parent",point)));count+=1
		check(error<.001,"Coastal tile edge stitches to actual parent: "+str(location)+" error="+str(error))
		maximum=maxf(maximum,error);tiles.append({"location":[location.x,location.y],"maximumEdgeErrorMetres":error})
	finish({"maximumEdgeErrorMetres":maximum,"edgeProbes":count,"tiles":tiles,"scope":"All 49 coastal tile perimeters versus revised native parent heights. Actual GPU clipmap/support verification is separate."})
