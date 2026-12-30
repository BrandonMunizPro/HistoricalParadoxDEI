extends RefCounted
## Recontact ready ORIGINAL scenery uploads on native detail publications. Keep
## source anchors/bases/tints and reveal state, cancel only unfinished producers.
const Source=preload("res://terrain_instance_source.gd")
const META="poc_sicily_scenery_anchors_v1"
static func recontact(world,owns):
	var scenery=world.scenery;var staged=[];var contacts=0;var groups=[scenery.roots,scenery.local_roots]
	for group in groups:
		for root in group.values():
			if not is_instance_valid(root) or not root.is_inside_tree() or root.is_queued_for_deletion() or not root.get_meta("ready",false):continue
			for node in root.get_children():
				if not node is MultiMeshInstance3D or node.multimesh==null:continue
				var mm=node.multimesh;var snapshot=Source.snapshot(mm)
				if snapshot.is_empty() or snapshot.data.size()!=mm.instance_count*20:return {"ok":false,"error":"Untracked original scenery upload","changed":{}}
				if not mm.has_meta(META):mm.set_meta(META,snapshot.data.duplicate())
				var original=mm.get_meta(META)
				if original.size()!=snapshot.data.size():return {"ok":false,"error":"Original scenery layout changed","changed":{}}
				var data=snapshot.data.duplicate();var transform=node.global_transform;var inverse=transform.affine_inverse()
				for i in mm.instance_count:
					var k=i*20;var point=transform*Vector3(original[k+3],original[k+7],original[k+11]);var geo=world.unproject(point)
					if not owns.call(geo.x,geo.y):continue
					for component in 12:data[k+component]=original[k+component]
					var sample=world.terrain_surface_authority.sample_surface(geo.x,geo.y)
					if sample.status!="ready" or not is_finite(sample.elevation_metres):return {"ok":false,"error":"Scenery contact surface unavailable","changed":{}}
					point.y=sample.elevation_metres*.001;var local=inverse*point;data[k+7]=local.y;contacts+=1
					if sample.land_or_water!="land":
						for component in [0,1,2,4,5,6,8,9,10]:data[k+component]=0.
					elif original[k+16]>.5:
						# Preserve the original stand's tangent-plane protocol on the
						# newly rendered surface, without moving any X/Z anchor.
						var gx=world.unproject(point+Vector3(.1,0,0));var gz=world.unproject(point+Vector3(0,0,.1))
						var gradient=Vector3((world.elevation(gx.x,gx.y)-point.y)/.1,0,(world.elevation(gz.x,gz.y)-point.y)/.1)
						var basis_x=Vector3(original[k],original[k+4],original[k+8]);var basis_z=Vector3(original[k+2],original[k+6],original[k+10]);var height_scale=Vector3(original[k+1],original[k+5],original[k+9]).length()
						if height_scale>0:data[k+18]=basis_x.dot(gradient)/height_scale;data[k+19]=basis_z.dot(gradient)/height_scale
				if data!=snapshot.data:staged.append({"node":node,"data":data})
	var changed={};var cancelled=0;scenery.actor_revision.begin()
	for group in groups:
		for id in group.keys():
			var root=group[id]
			if not root.get_meta("ready",false):
				scenery.actor_revision.retire(root);group.erase(id);scenery.startup_pins.erase(id);cancelled+=1
	for item in staged:
		if not Source.publish(item.node.multimesh,item.data):
			scenery.actor_revision.end();return {"ok":false,"error":"Original scenery contact upload rejected","changed":{}}
		changed[item.node.get_instance_id()]=true
	scenery.surface_revision=world.terrain_publication_revision();scenery.actor_revision.end()
	return {"ok":true,"changed":changed,"contacts":contacts,"cancelled":cancelled}
