extends SceneTree
const Origin=preload("res://terrain_campaign_origin.gd")
const ViewportBridge=preload("res://terrain_campaign_viewport.gd")
const Authority=preload("res://terrain_surface_authority.gd")
const Registry=preload("res://terrain_migration_registry.gd")
const Frame=preload("res://terrain_coordinate_frame.gd")
const Legacy=preload("res://terrain_legacy_provider.gd")
const Camera=preload("res://terrain_campaign_camera.gd")
class Host extends Node3D:
	var camera
	var terrain_surface_authority
	var terrain_migration_registry
class Failing extends Origin:
	func _commit():return false
class FixedLegacy extends Legacy:
	func can_use_frame(frame):return frame.origin_lon==13.5
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var host=Host.new();root.add_child(host);host.camera=Camera3D.new();host.add_child(host.camera)
	var service=Authority.new(Frame.new());host.terrain_surface_authority=service
	var provider=Legacy.new(func(_lon,_lat):return .03);service.register_provider("legacy",provider,true)
	host.terrain_migration_registry=Registry.new(service)
	var compositor=ViewportBridge.new();host.add_child(compositor)
	check(compositor.configure(host),"Compositor configures for frame-only origin work")
	var original=service.frame;var signature=Camera.new(service).signature(host.camera)
	var notices=[];service.surface_changed.connect(func(change):notices.append(change))
	var prepared=Origin.new()
	check(prepared.prepare(compositor,12.491258174555,41.889976986485),"Roma frame prepares while the legacy renderer stays authoritative")
	check(service.frame==original and notices.is_empty(),"Preparation changes no public authority state")
	check(prepared.commit(),"Prepared frame commits through shared authority")
	check(service.frame.origin_lon==12.491258174555 and service.frame.origin_revision==1,"Committed origin has the requested geography and newer revision")
	check(not compositor.active and compositor.view==null and not host.camera.get_viewport().disable_3d,"No native renderer or source suppression occurs")
	check(Camera.new(service).signature(host.camera)==signature,"Source camera and projection remain unchanged")
	check(notices.size()==1 and notices[0].reason=="origin_changed" and notices[0].publication_revision==1,"Consumers receive post-commit invalidation")
	check(service.sample_surface(12.5,41.8).elevation_metres==30.,"Legacy surface elevation remains authoritative")
	check(not prepared.commit(),"Origin packet cannot replay")
	check(prepared.restore() and service.frame.origin_lon==original.origin_lon and service.frame.origin_revision==2,"Rollback restores geographic origin using a higher revision")
	check(not prepared.restore(),"Origin rollback cannot replay")
	prepared=Origin.new();prepared.prepare(compositor,12.5,41.9);host.camera.position.x+=1
	check(not prepared.commit() and service.frame.origin_revision==2,"Camera changes reject a prepared frame before publication")
	prepared=Origin.new();prepared.prepare(compositor,12.5,41.9);service.publication_revision+=1
	check(not prepared.commit(),"Changed authority publication rejects a stale preparation")
	prepared=Origin.new();prepared.prepare(compositor,12.5,41.9)
	service.providers["legacy"]=Legacy.new(func(_lon,_lat):return .03)
	check(not prepared.commit(),"Same-ID provider replacement rejects the prepared transaction")
	service.providers["legacy"]=provider
	prepared=Origin.new();prepared.prepare(compositor,12.5,41.9);prepared.candidate.origin_lon=12.6
	check(not prepared.commit(),"Modified candidate frame rejects before commit")
	prepared=Failing.new();prepared.prepare(compositor,12.5,41.9);var prior=service.frame;var count=notices.size()
	check(not prepared.commit() and service.frame==prior and notices.size()==count,"Failed renderer callback preserves the original frame and emits no invalidation")
	check(not Origin.new().prepare(compositor,NAN,41.9),"Invalid geography fails before frame construction")
	service.regions["published"]={}
	check(not Origin.new().prepare(compositor,12.5,41.9),"Published regions require the full native frame transaction")
	service.regions.clear();service.staged["pending"]={}
	check(not Origin.new().prepare(compositor,12.5,41.9),"Staged regional plans cannot be silently carried to a different frame")
	service.staged.clear();compositor.active=true
	check(not Origin.new().prepare(compositor,12.5,41.9),"Active compositor rejects frame-only preparation")
	compositor.active=false;host.camera.get_viewport().disable_3d=true
	check(not Origin.new().prepare(compositor,12.5,41.9),"Suppressed legacy renderer rejects origin preparation")
	host.camera.get_viewport().disable_3d=false
	service.providers["legacy"]=FixedLegacy.new(func(_lon,_lat):return .03)
	check(not Origin.new().prepare(compositor,12.5,41.9),"Incompatible legacy provider rejects candidate before commit")
	service.providers["legacy"]=provider
	check(compositor.prepare_legacy_origin(12.5,41.9) and compositor.restore_legacy_origin(),"Public compositor entry points perform frame-only prepare and geographic restoration")
	host.free()
	var report={"checks":checks,"passed":failures.is_empty(),"failures":failures,"scope":"Legacy-only frame transactions, stale-state/provider guards, unchanged camera/rendering and monotonic geographic rollback. No native surface, contact or campaign cutover acceptance."}
	FileAccess.open("res://evidence/terrain3d/m0c-origin.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("ORIGIN_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
