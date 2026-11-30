extends Node3D
var actor_revision=preload("res://terrain_campaign_owner_revision.gd").new()
const Placement=preload("res://terrain_placement_bridge.gd")
## Ground cover and foliage for one authored farm plot; no architectural generation.
var world
var center=Vector3.ZERO
var yaw=0.
var definition={}
var surfaces=[]
var crops:MultiMeshInstance3D
var crop_points=[]
var fence_nodes=[]
var fence_records=[]
var revision=""
var statistics={"fields":0,"cropClumps":0,"fieldAreaM2":0.,"surfaceDraws":0}
func setup(owner,origin,rotation,layout,owner_revision=null):
	if owner_revision!=null:actor_revision=owner_revision
	actor_revision.begin()
	_setup_owned(owner,origin,rotation,layout)
	actor_revision.end()
func _setup_owned(owner,origin,rotation,layout):
	world=owner;center=origin;yaw=rotation;definition=layout
	if world==null:add_surface({"centerM":[0,0],"sizeM":[94,94]},-1)
	add_surface(layout.yard,0)
	for field in layout.fields:
		add_surface(field,1);add_crop_points(field)
		statistics.fields+=1;statistics.fieldAreaM2+=field.sizeM[0]*field.sizeM[1]
	var radius=layout.threshing.radiusM
	add_surface({"centerM":layout.threshing.centerM,"sizeM":[radius*2.,radius*2.]},2)
	var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=wheat_mesh();mm.instance_count=crop_points.size()
	crops=MultiMeshInstance3D.new();crops.multimesh=mm;crops.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(crops)
	statistics.cropClumps=crop_points.size();statistics.surfaceDraws=surfaces.size()+1
	add_fence()
	update_surface(true)
func world_point(point):
	var offset=Vector3(point.x*.001,0,point.y*.001).rotated(Vector3.UP,yaw)
	return center+offset
func height(point):
	if world==null:return center.y
	var geo=world.unproject(point);return world.elevation(geo.x,geo.y)
func add_surface(record,kind):
	var material=ShaderMaterial.new();material.shader=load("res://grain_farm_ground.gdshader")
	material.set_shader_parameter("soil_color",load("res://assets/settlement-identities/soil-color.jpg"));material.set_shader_parameter("soil_normal",load("res://assets/settlement-identities/soil-normal.jpg"))
	material.set_shader_parameter("half_size",Vector2(record.sizeM[0],record.sizeM[1])*.5);material.set_shader_parameter("surface_kind",kind)
	var node=MeshInstance3D.new();node.material_override=material;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(node)
	surfaces.append({"node":node,"definition":record,"kind":kind})
func surface_mesh(record,kind):
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half=Vector2(record.sizeM[0],record.sizeM[1])*.5;var offset=Vector2(record.centerM[0],record.centerM[1]);var angle=deg_to_rad(record.get("rotationDegrees",0.))
	var nx=maxi(1,ceili(record.sizeM[0]/4.));var nz=maxi(1,ceili(record.sizeM[1]/4.))
	for z in nz:
		for x in nx:
			var points=[]
			for q in [Vector2(x,z),Vector2(x+1,z),Vector2(x,z+1),Vector2(x+1,z+1)]:
				var uv=Vector2(-half.x+q.x*record.sizeM[0]/nx,-half.y+q.y*record.sizeM[1]/nz)
				var p=world_point(offset+uv.rotated(-angle));var ground=height(p)
				if not is_finite(ground):return null
				p.y=ground+.00025+float(kind)*.00004;points.append({"position":p,"uv":uv})
			for i in [0,1,2,1,3,2]:st.set_normal(Vector3.UP);st.set_uv(points[i].uv);st.add_vertex(points[i].position)
	st.generate_normals();st.generate_tangents();st.index();return st.commit()
func add_crop_points(field):
	var nx=maxi(1,int(field.sizeM[0]/.95));var nz=maxi(1,int(field.sizeM[1]/1.1));var offset=Vector2(field.centerM[0],field.centerM[1]);var angle=deg_to_rad(field.get("rotationDegrees",0.))
	for z in nz:
		for x in nx:
			if (x*17+z*31)%19==0:continue
			var p=Vector2(-field.sizeM[0]*.5+(x+.5)*.95,-field.sizeM[1]*.5+(z+.5)*1.1)
			p+=Vector2(float((x*13+z*7)%11-5)*.018,float((x*5+z*3)%9-4)*.018)
			crop_points.append({"position":world_point(offset+p.rotated(-angle)),"angle":float((x*19+z*7)%31)*.20,"scale":.80+float((x*5+z*13)%11)*.025})
func wheat_mesh():
	var material=ShaderMaterial.new();material.shader=load("res://grain_wheat.gdshader");material.set_shader_parameter("wheat",load("res://assets/grain-farms/wheat-texture.res"))
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);st.set_material(material)
	for plane in 3:
		var basis=Basis(Vector3.UP,plane*PI/3.)
		var vertices=[Vector3(-.0007,0,0),Vector3(.0007,0,0),Vector3(-.0007,.0011,0),Vector3(.0007,.0011,0)]
		var uv=[Vector2(0,1),Vector2(1,1),Vector2(0,0),Vector2(1,0)]
		for i in [0,2,1,1,2,3]:st.set_normal(basis*Vector3.FORWARD);st.set_uv(uv[i]);st.add_vertex(basis*vertices[i])
	st.index();return st.commit()
func add_fence():
	var points=[Vector2(-42,-42),Vector2(42,-42),Vector2(42,42),Vector2(-42,42)]
	for edge in 4:
		var a=points[edge];var b=points[(edge+1)%4];var steps=28
		for i in steps:
			var start=a.lerp(b,float(i)/steps);var end=a.lerp(b,float(i+1)/steps)
			if edge==2 and abs((start.x+end.x)*.5)<9.:continue
			fence_records.append({"a":world_point(start),"b":world_point(end)})
	var mesh=load("res://assets/grain-farms/fence_post.res")
	for kind in 3:
		var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=mesh;mm.instance_count=fence_records.size()
		var node=MultiMeshInstance3D.new();node.multimesh=mm;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(node);fence_nodes.append(node)
func update_surface(force=false):
	if world!=null:
		actor_revision.set_property(crops,"visible",world.distance<1.5)
		if world.distance>=25.:actor_revision.set_property(self,"visible",false);return
		if not is_finite(height(center)):actor_revision.set_property(self,"visible",false);revision="";return
	var next="flat"
	if world!=null:
		next=str(world.resident.keys())+"|surface:"+str(Placement.revision(world))
		for entry in world.resident.values():next+=str(int(entry.reveal*10.))
	if not force and next==revision:actor_revision.set_property(self,"visible",true);return
	if world!=null and world.has_method("guard_native_footprint"):
		var low=Vector2(-42,-42);var high=Vector2(42,42)
		var records=[definition.yard]+definition.fields+[{"centerM":definition.threshing.centerM,"sizeM":[definition.threshing.radiusM*2.,definition.threshing.radiusM*2.]}]
		for record in records:
			var origin=Vector2(record.centerM[0],record.centerM[1]);var half=Vector2(record.sizeM[0],record.sizeM[1])*.5
			for x in [-1.,1.]:
				for z in [-1.,1.]:
					var corner=origin+Vector2(x*half.x,z*half.y).rotated(-deg_to_rad(record.get("rotationDegrees",0.)))
					low=low.min(corner);high=high.max(corner)
		var coverage=world.guard_native_footprint(world_point((low+high)*.5),(high-low)*.001,yaw)
		if not coverage.status in ["legacy","ready"]:actor_revision.set_property(self,"visible",false);revision="";return
	var meshes=[];var crop_transforms=[];var fence_transforms=[]
	for surface in surfaces:
		var mesh=surface_mesh(surface.definition,surface.kind)
		if mesh==null:actor_revision.set_property(self,"visible",false);revision="";return
		meshes.append(mesh)
	for i in crop_points.size():
		var crop=crop_points[i];var p=crop.position;p.y=height(p)-.00006
		if not p.is_finite():actor_revision.set_property(self,"visible",false);revision="";return
		crop_transforms.append(Transform3D(Basis(Vector3.UP,crop.angle).scaled(Vector3.ONE*crop.scale),p))
	for i in fence_records.size():
		var record=fence_records[i];var a=record.a;var b=record.b;a.y=height(a);b.y=height(b)
		if not a.is_finite() or not b.is_finite():actor_revision.set_property(self,"visible",false);revision="";return
		var transforms=[Transform3D(Basis.IDENTITY,a)]
		for rail in 2:
			var delta=b-a;var along=delta.normalized();var side=Vector3.UP.cross(along).normalized();var normal=side.cross(along).normalized()
			var basis=Basis(side,along,normal).scaled(Vector3(.65,delta.length()/.0014,.65))
			transforms.append(Transform3D(basis,a+Vector3.UP*(.00055+rail*.0006)))
		fence_transforms.append(transforms)
	actor_revision.set_property(self,"visible",true)
	actor_revision.changed();revision=next
	for index in surfaces.size():surfaces[index].node.mesh=meshes[index]
	for index in crop_transforms.size():crops.multimesh.set_instance_transform(index,crop_transforms[index])
	for index in fence_transforms.size():
		for kind in 3:fence_nodes[kind].multimesh.set_instance_transform(index,fence_transforms[index][kind])
