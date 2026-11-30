extends Node3D
var actor_revision=preload("res://terrain_campaign_owner_revision.gd").new()
const Placement=preload("res://terrain_placement_bridge.gd")
## The same district surfaces in standalone previews and terrain-following play.
var world
var center=Vector3.ZERO
var yaw=0.
var surfaces=[]
var fence_nodes=[]
var statistics={"surfaceDraws":0}
var revision=""
func _ready():
	if has_meta("surfaces"):setup(null,Vector3.ZERO,0.,{"surfaces":get_meta("surfaces")})
func setup(owner,origin,rotation,layout,owner_revision=null):
	if owner_revision!=null:actor_revision=owner_revision
	actor_revision.begin()
	_setup_owned(owner,origin,rotation,layout)
	actor_revision.end()
func _setup_owned(owner,origin,rotation,layout):
	world=owner;center=origin;yaw=rotation
	for record in layout.surfaces:
		var child=MeshInstance3D.new();var material=ShaderMaterial.new();material.shader=load("res://roman_district_ground.gdshader")
		var kind=record.get("kind","paving")
		material.set_shader_parameter("tint",Color({"paving":"bcb096","earth":"99896a","sand":"b09a73","water":"537f82","garden":"737d4b"}.get(kind,"bcb096")))
		material.set_shader_parameter("soil_color",load("res://assets/settlement-identities/soil-color.jpg"))
		material.set_shader_parameter("soil_normal",load("res://assets/settlement-identities/soil-normal.jpg"))
		material.set_shader_parameter("paved",kind=="paving");material.set_shader_parameter("water",kind=="water")
		child.material_override=material;child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(child)
		surfaces.append({"node":child,"record":record})
	statistics.surfaceDraws=surfaces.size();update_surface(true)
func update_surface(force=false):
	var next="preview"
	if world!=null:
		if world.distance>=25.:actor_revision.set_property(self,"visible",false);return
		var center_geo=world.unproject(center)
		if not is_finite(world.elevation(center_geo.x,center_geo.y)):actor_revision.set_property(self,"visible",false);revision="";return
		next=str(world.resident.keys())+"|surface:"+str(Placement.revision(world))
		for entry in world.resident.values():next+=str(int(entry.reveal*10.))
	if not force and next==revision:actor_revision.set_property(self,"visible",true);return
	var meshes=[]
	for index in surfaces.size():
		var item=surfaces[index];var record=item.record
		var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var half=Vector2(record.sizeM[0],record.sizeM[1])*.0005
		var offset=Vector2(record.centerM[0],record.centerM[1])*.001
		var divisions=maxi(1,ceili(maxf(half.x,half.y)*500.))
		for x in divisions:
			for z in divisions:
				var points=[]
				for q in [Vector2(x,z),Vector2(x+1,z),Vector2(x,z+1),Vector2(x+1,z+1)]:
					var local=(offset-half+q/float(divisions)*half*2.).rotated(-yaw)
					var point=center+Vector3(local.x,0,local.y);var height=0.
					if world!=null:
						var geo=world.unproject(point);height=world.elevation(geo.x,geo.y)
					if not is_finite(height):actor_revision.set_property(self,"visible",false);revision="";return
					point.y=height+.00008+index*.000015;points.append(point)
				for corner in [0,1,2,1,3,2]:st.set_normal(Vector3.UP);st.set_uv(Vector2(points[corner].x,points[corner].z)*1000.);st.add_vertex(points[corner])
		st.generate_tangents();meshes.append(st.commit())
	actor_revision.set_property(self,"visible",true)
	actor_revision.changed();revision=next
	for index in surfaces.size():surfaces[index].node.mesh=meshes[index]
