extends "res://campaign_boot.gd"
## Load original state/UI as a reference service. Native rendering is a sibling
## owner, with no active original terrain camera or renderer fallback.
func _ready():
	await super._ready()
	var campaign=get_node_or_null("CampaignWorld")
	if campaign==null:return
	if campaign.detail_loading!=null:campaign.detail_loading.set_process(false);campaign.detail_loading.queue_free();campaign.detail_loading=null
	campaign.startup_preparation_requested=false
	var review=preload("res://campaign_terrain_review.gd")
	review.apply(campaign,review.resolve(OS.get_cmdline_user_args()))
	var terrain=preload("res://campaign_native_owner.gd").new()
	terrain.name="ContinuousCampaignTerrain"
	add_child(terrain)
	terrain.configure(campaign)
	var cover=preload("res://campaign_native_loading.gd").new();cover.world=campaign;cover.renderer_ref=weakref(terrain)
	campaign.detail_loading=cover;add_child(cover)
	var window_controls=preload("res://campaign_window_controls.gd").new()
	window_controls.name="CampaignWindowControls"
	campaign.add_child(window_controls)
