extends SceneTree
const BaseWorld=preload("res://world.gd")
const CampaignWorld=preload("res://northern_italy_world.gd")
class Overlay extends RefCounted:
	var calls=0
	var addition=.005
	func elevation(_geo,parent_height,_force_near=false):calls+=1;return parent_height+addition
	func weight(_geo):return 1.
class Coast extends RefCounted:
	func coastal_sample(_lon,_lat):return {"distance":.01}
	func profile_sample_height(_sample):return .007
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func setup(world):
	world.regional_active=false
	world.resident={"context":{"descriptor":{"id":"context","kind":"context","grid":1,"width":2,"height":2,"bounds":{"west":-180.,"east":180.,"south":-90.,"north":90.}},"heights":PackedFloat32Array([20.,20.,20.,20.])}}
	world.initialize_terrain_surface_service()
func _initialize():call_deferred("run")
func run():
	var base=BaseWorld.new();setup(base)
	var campaign=CampaignWorld.new();setup(campaign)
	var overlays=[]
	for i in 5:overlays.append(Overlay.new())
	campaign.alpine_surface=overlays[0];campaign.balkans_surface=overlays[1];campaign.anatolia_surface=overlays[2];campaign.eastern_surfaces=[overlays[3],overlays[4]]
	campaign.distance=500.
	var sites=JSON.parse_string(FileAccess.get_file_as_string("res://data/sites.json"))
	for site in sites:
		check(abs(base.elevation(site.lon,site.lat)-.030)<1e-12,"Base height remains kilometres: "+site.key)
		check(abs(campaign.elevation(site.lon,site.lat)-.055)<1e-12,"Final derived overlay stack is sampled exactly once: "+site.key)
		var sample=campaign.terrain_surface_authority.sample_surface(site.lon,site.lat)
		check(abs(sample.elevation_metres-55.)<1e-9 and sample.provider=="campaign-legacy-v1","Campaign public height and shared metres agree: "+site.key)
	for overlay in overlays:check(overlay.calls==sites.size()*2,"Overlay is never recursively applied")
	campaign.distance=4000.
	check(abs(campaign.elevation(sites[0].lon,sites[0].lat)-.030)<1e-12,"Far-view overlay cutoff is preserved")
	campaign.coastal_focus=Coast.new()
	check(abs(campaign.scenery_elevation(sites[0].lon,sites[0].lat)-.007)<1e-12,"Existing coastal placement profile is preserved")
	campaign.coastal_focus=null
	check(abs(campaign.scenery_elevation(sites[0].lon,sites[0].lat)-.035)<1e-12,"Scenery force-near path retains base-only parent sampling")
	check(campaign.terrain_migration_registry.active.is_empty() and campaign.terrain_surface_authority.regions.is_empty(),"Campaign starts on legacy with no implicit region activation")
	check(not campaign.terrain_migration_registry.stage("docs/terrain3d/01-tiber-pilot.manifest.json","campaign-legacy-v1"),"Real planned pilot cannot be activated from campaign entry")
	check(is_nan(campaign.elevation(NAN,0)),"Unavailable heights are explicit, not substituted with zero")
	var begin=Time.get_ticks_usec()
	for index in 10000:base.elevation(sites[0].lon,sites[0].lat)
	var elapsed=Time.get_ticks_usec()-begin
	base.free();campaign.free()
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"heightQueries":10000,"heightQueryElapsedMicroseconds":elapsed,"scope":"M0C partial: real campaign world height entry now uses shared legacy authority; synthetic source grid/overlays exercise dispatch, units and coastal policy. Native rendering and other placement paths are not migrated."}
	FileAccess.open("res://evidence/terrain3d/m0c-campaign-surface.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("CAMPAIGN_SURFACE_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
