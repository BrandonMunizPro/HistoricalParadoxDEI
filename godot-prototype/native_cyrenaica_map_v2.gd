extends "res://native_cyrenaica_map.gd"
func fine_manifest_paths():return ["res://data/terrain3d/native-regions/ptolemais-cyrenaica-v2/manifest.json","res://data/terrain3d/native-regions/apollonia-cyrene-v1/manifest.json"]
func create_original_details():return preload("res://native_cyrenaica_details_v2.gd").new()
func inspect_rocky():inspect_shore(false,1,21.4089,32.6397,"Ptolemais - original rocky coast")
func inspect_beach():inspect_shore(true,0,21.9725,32.9039,"Apollonia - original sandy coast")
func make_ui():
	super.make_ui()
	for button in find_children("*","Button",true,false):
		if button.text=="Apollonia - rocky coast":button.text="Ptolemais - rocky coast"
		elif button.text=="Ptolemais - sandy coast":button.text="Apollonia - sandy coast"
