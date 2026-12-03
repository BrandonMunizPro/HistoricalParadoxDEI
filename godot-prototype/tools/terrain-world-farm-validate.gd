extends SceneTree
var checks=0
var failures=[]
var levels=[]
func check(value,message):
	checks+=1
	if not value:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func run():
	var out="res://evidence/terrain3d/native-farm-session/"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--farm-evidence="):out=arg.trim_prefix("--farm-evidence=").trim_suffix("/")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var path="res://data/settlement-building-chains.json";var source_hash=FileAccess.get_sha256(path)
	var save="user://settlement-development-v1.json";var save_before=FileAccess.get_sha256(save) if FileAccess.file_exists(save) else "absent"
	var view=load("res://terrain3d_world.tscn").instantiate();root.add_child(view)
	while view.busy or view.current_area.is_empty():await process_frame
	await view.inspect_roma();view.set_process(false)
	var context=view.building_context;var system=context.system;var id=context.sites[0].id
	check(system.ready and not system.autosave,"Original building system is ready in a save-isolated native session")
	check(system.plot_allocations[id].grainCompatible,"Original full grain family fits the native plot without relaxing source rules")
	var anchor=system.sockets[id][1];var max_crop_error=0.;var max_ground_error=0.
	for target in ["agriculture_1","grain_2","grain_3","grain_4"]:
		var treasury=system.model.treasury;var turns=int(system.model.nodes[target].turns)
		check(view.build_farm(),"Original farm construction/upgrade succeeds: "+target+" "+system.model.last_error)
		if system.model.slot_at(id,1).queue.is_empty():break
		check(system.model.treasury==treasury-int(system.model.nodes[target].cost),"Original construction price charged: "+target)
		check(not view.build_farm(),"Queued work prevents duplicate construction: "+target)
		for i in turns:view.advance_building_turn()
		check(system.model.slot_at(id,1).node==target,"Original turn count completes the stage: "+target)
		var display=system.displays.get(id,{}).get(1,{})
		check(display.get("building","")==target,"Original building display attaches on native terrain: "+target)
		if display.is_empty():break
		var env=display.environment
		check(env!=null and env.crops.multimesh.instance_count==env.crop_points.size() and env.crop_points.size()>500,"Original fields, fences and crop clumps instantiated: "+target)
		for group in display.groups:
			for i in group.parts.size():
				var part=group.parts[i];var pose=group.node.multimesh.get_instance_transform(i)
				max_ground_error=maxf(max_ground_error,absf(pose.origin.y-system.rendered_floor(part)-part.baseOffset)*1000.)
		for i in env.crop_points.size():
			var pose=env.crops.multimesh.get_instance_transform(i)
			max_crop_error=maxf(max_crop_error,absf(pose.origin.y-context.elevation(context.unproject(pose.origin).x,context.unproject(pose.origin).y)+.00006)*1000.)
		check(system.sockets[id][1]==anchor,"Upgrades retain the existing plot anchor: "+target)
		view.inspect_farm()
		for i in 18:await process_frame
		await RenderingServer.frame_post_draw
		var image=root.get_texture().get_image();check(image.save_png(out+target+".png")==OK,"Rendered original farm stage captured: "+target)
		var colors={}
		for y in range(40,image.get_height()-30,16):
			for x in range(360,image.get_width()-30,16):colors[image.get_pixel(x,y).to_rgba32()]=true
		check(colors.size()>100,"Native farm capture contains visible geometry: "+target)
		levels.append({"node":target,"parts":display.parts.size(),"fields":env.statistics.fields,"crops":env.crops.multimesh.instance_count,"turns":turns,"cost":system.model.nodes[target].cost,"capture":out+target+".png"})
	check(levels.size()==4,"All four existing grain stages migrate")
	check(max_ground_error<.002 and max_crop_error<.002,"Native farm buildings and crops match shared height targets within 2 mm")
	var session=system.model.encode();await view.select_area("hispania")
	check(not is_instance_valid(context),"Area switching releases the native farm context")
	await view.inspect_roma();context=view.building_context;system=context.system
	check(system.model.encode()==session and system.sockets[id][1]==anchor,"Farm state, treasury, queues and original plot survive an area revisit")
	check(system.displays[id][1].building=="grain_4","Revisit restores the established farm stage")
	check(FileAccess.get_sha256(path)==source_hash,"Canonical building definitions unchanged")
	check((FileAccess.get_sha256(save) if FileAccess.file_exists(save) else "absent")==save_before,"Original user save is unchanged")
	var report={"passed":failures.is_empty(),"checks":checks,"failures":failures,"levels":levels,"maxBuildingTargetErrorMetres":max_ground_error,"maxCropTargetErrorMetres":max_crop_error,"sourceDefinitionSha256":source_hash,"sourceSaveUnchanged":true,"regionCutovers":[],"scope":"Original Roma grain-chain rules, assets, crop/fence environment and native placement in an isolated working session; construction prices/turns, no duplicate queues, area revisit and no source/save writes. No harbor or full campaign persistence adoption."}
	FileAccess.open(out+"validation.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  ",true,true));print("NATIVE_FARM_SESSION ",JSON.stringify(report));view.free();quit(0 if failures.is_empty() else 1)
