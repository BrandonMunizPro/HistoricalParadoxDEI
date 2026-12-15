extends "res://campaign_boot.gd"
## Use the original campaign, camera, UI and simulation throughout rollout.
func _ready():
	await super._ready()
	var campaign=get_node_or_null("CampaignWorld")
	if campaign==null:return
	var terrain=preload("res://campaign_continuous_terrain.gd").new()
	terrain.name="ContinuousCampaignTerrain"
	campaign.add_child(terrain)
	terrain.configure(campaign)
	var window_controls=preload("res://campaign_window_controls.gd").new()
	window_controls.name="CampaignWindowControls"
	campaign.add_child(window_controls)
