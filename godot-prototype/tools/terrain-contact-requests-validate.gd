extends SceneTree
class Contacts:
	extends RefCounted
	var phase="active"
	func retire(_reason):phase="rebuild_required";return true
class Boundary:
	extends RefCounted
	var ready=true
	func is_ready():return ready
class Facade:
	extends RefCounted
	var surface=Boundary.new()
class Worker:
	extends RefCounted
	var busy=true
	var cancelled=false
	var release=false
	var fail=false
	var phase="certifying"
	func cancel(_why):cancelled=true
	func snapshot():return {"phase":phase,"published":phase=="published","error":"Synthetic failure" if fail else ""}
class Owner:
	extends RefCounted
	var tree
	var private_contacts=Contacts.new()
	var private_restager
	var private_boundary_restager
	var kept_request_loop=false
	var last_error=""
	var versions=[]
	func regenerate_private_boundary(stage,_source,_native,_source_version,keep_request_loop=false):
		kept_request_loop=keep_request_loop;private_boundary_restager=Worker.new();private_boundary_restager.phase="prepared";var held=private_boundary_restager
		while not held.release:await tree.process_frame
		await tree.process_frame
		held.busy=false;held.phase="cancelled" if held.cancelled else ("failed" if held.fail else "ready")
		if held.phase=="ready":stage.surface=Boundary.new()
		return held.phase=="ready"
	func restage_private_contacts(_boundary,_blueprint,source_version,_native,_land,_hidden,_output,_policy):
		private_restager=Worker.new();versions.append(source_version.call());var held=private_restager
		while not held.release:await tree.process_frame
		# Simulate a capture that must drain before reporting cancellation.
		await tree.process_frame
		held.busy=false;held.phase="cancelled" if held.cancelled else ("failed" if held.fail else "published")
		if held.phase=="published":private_contacts.phase="active"
		return held.phase=="published"
var checks=0
var failures=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func drain(requests):
	for i in 10:
		if not requests.running:return
		await process_frame
func run():
	var owner=Owner.new();owner.tree=self;var boundary=Boundary.new();var state={"version":1,"factoryCalls":0}
	var factory=func():
		state.factoryCalls+=1
		return {"boundary":boundary,"blueprint":func():return {},"source_version":func():return state.version,"native_version":func():return 1,"land":func(_x,_y):return "land","hidden":[],"output_dir":ProjectSettings.globalize_path("res://../.runtime/terrain3d/request-fixtures").simplify_path()}
	var requests=preload("res://terrain_campaign_contact_requests.gd").new()
	check(requests.configure(owner,factory),"Private request loop configures")
	requests.request("first");requests.request("second");requests.request("third");requests.tick()
	check(requests.attempts==1 and requests.serial==3 and owner.versions==[1] and state.factoryCalls==1,"Three queued changes coalesce into one current snapshot")
	check(owner.private_contacts.phase=="rebuild_required" and requests.running,"Queries retire before asynchronous preparation")
	state.version=2;requests.request("new source");state.version=3;requests.request("newest source")
	var cancelled=owner.private_restager
	for i in 5:requests.tick()
	check(cancelled.cancelled and requests.attempts==1 and requests.running,"Superseding changes cancel and wait for the running capture to drain")
	cancelled.release=true;await drain(requests)
	check(not requests.running and requests.pending and requests.records[0].succeeded==false,"Cancelled request never publishes and leaves newest request queued")
	requests.tick();check(requests.attempts==2 and owner.versions==[1,3],"Only latest source version starts after cancellation drains")
	owner.private_restager.release=true;await drain(requests)
	check(requests.phase=="ready" and requests.records[1].succeeded and not requests.pending,"Latest successful request restores ready state")
	boundary.ready=false;requests.request("stale boundary");requests.tick()
	for i in 8:requests.tick()
	check(requests.phase=="boundary_required" and requests.attempts==2 and not requests.pending,"Stale boundary blocks without an automatic retry loop")
	boundary.ready=true;requests.request("fresh boundary available");requests.tick();owner.private_restager.fail=true;owner.private_restager.release=true;await drain(requests)
	for i in 8:requests.tick()
	check(requests.phase=="failed" and requests.attempts==3,"Preparation failure waits for a new event instead of spinning")
	requests.request("retry with fresh inputs");requests.tick();var stopped=owner.private_restager;requests.stop()
	check(not requests.enabled and requests.running and stopped.cancelled,"Stopping cancels and drains pending work")
	stopped.release=true;await drain(requests);requests.tick()
	check(requests.phase=="stopped" and requests.attempts==4 and not requests.pending,"Drained stopped loop never launches another job")
	var replacement_owner=Owner.new();replacement_owner.tree=self
	var replacement=preload("res://terrain_campaign_contact_requests.gd").new();var replacement_ref=weakref(replacement);var factory_state={"calls":0}
	var changing_factory=func():
		factory_state.calls+=1
		if factory_state.calls==1:boundary.ready=false;replacement_ref.get_ref().request("Factory observed newer inputs")
		return factory.call()
	replacement.configure(replacement_owner,changing_factory);replacement.request("Initial input snapshot");replacement.tick()
	check(replacement.pending and replacement.serial==2 and replacement.attempts==0,"Factory-side source change cannot lose the newest request even when old boundary is stale")
	boundary.ready=true;replacement.tick();replacement_owner.private_restager.release=true;await drain(replacement)
	check(replacement.phase=="ready" and replacement.attempts==1,"Fresh factory snapshot builds only the newest request")
	replacement.stop()
	var combined_owner=Owner.new();combined_owner.tree=self;var facade=Facade.new();facade.surface.ready=false;var input={"version":1,"calls":0}
	var combined_factory=func():
		input.calls+=1
		var spec=factory.call()
		spec.boundary=facade.surface
		spec.boundary_stage=facade
		spec.boundary_source=func():return null
		spec.source_version=func():return input.version
		return spec
	var combined=preload("res://terrain_campaign_contact_requests.gd").new();combined.configure(combined_owner,combined_factory)
	combined.request("source geometry changed");combined.tick()
	check(combined.running and combined_owner.kept_request_loop and combined.boundary_attempts==1,"Automatic boundary worker retains its owning request loop without self-wait")
	input.version=2;combined.request("newer geometry during preparation");var stale_parent=combined_owner.private_boundary_restager
	check(stale_parent.cancelled and combined.pending and combined.attempts==1,"Newer geometry cancels parent preparation without overlapping work")
	stale_parent.release=true;await drain(combined)
	check(combined.records[0].worker.phase=="not_started" and combined_owner.versions.is_empty(),"Cancelled parent never launches contact certification")
	combined.tick();var old_surface=facade.surface;combined_owner.private_boundary_restager.release=true
	for i in 4:await process_frame
	check(facade.surface!=old_surface and combined_owner.versions==[2] and combined.running,"Successful parent rereads specification and resumes contacts with fresh surface and version")
	combined_owner.private_restager.release=true;await drain(combined)
	check(combined.phase=="ready" and combined.attempts==2 and combined.boundary_attempts==2,"Only newest combined boundary/contact request reaches ready")
	input.version=3;combined.request("next contact change");combined.tick()
	facade.surface.ready=false;input.version=4;combined.request("native edit during capture");combined_owner.private_restager.release=true;await drain(combined)
	combined.tick();combined_owner.private_boundary_restager.release=true
	for i in 4:await process_frame
	combined_owner.private_restager.release=true;await drain(combined)
	check(combined.phase=="ready" and combined_owner.versions==[2,3,4] and not combined.records[2].succeeded and combined.records[3].succeeded,"Edit during contact capture drains then regenerates parent before latest contacts")
	facade.surface.ready=false;combined.request("failed parent");combined.tick();combined_owner.private_boundary_restager.fail=true;combined_owner.private_boundary_restager.release=true;await drain(combined)
	for i in 5:combined.tick()
	check(combined.phase=="failed" and combined.attempts==5 and combined_owner.versions.size()==3,"Parent failure never runs contacts or spins without another event")
	combined.request("stop pending parent");combined.tick();combined.stop();var stopped_parent=combined_owner.private_boundary_restager
	check(stopped_parent.cancelled and combined.running and not combined.enabled,"Stopping combined loop cancels parent work")
	stopped_parent.release=true;await drain(combined)
	check(combined.phase=="stopped" and not combined.pending and not combined.running,"Stopped combined pipeline fully drains without restart")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Request scheduling with controlled async worker: coalescing, supersession/drain, stale boundary, failure and stop; real GPU restage acceptance is separate"}
	FileAccess.open("res://evidence/terrain3d/m0c-contact-requests.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "));print("CONTACT_REQUESTS_VALIDATION ",JSON.stringify(report));quit(0 if failures.is_empty() else 1)
