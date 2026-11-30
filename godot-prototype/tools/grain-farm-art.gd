extends "res://tools/neapolis-free-bake.gd"
## Four original layout assets assembled offline from licensed authored modules.
## No random architectural geometry or architectural primitives are generated.
const DEST="res://assets/grain-farms/"
var module_records=[]
func run():
	var wheat=Image.load_from_file(DEST+"wheat-cutout.png");assert(wheat!=null);wheat.generate_mipmaps()
	assert(ResourceSaver.save(ImageTexture.create_from_image(wheat),DEST+"wheat-texture.res",ResourceSaver.FLAG_COMPRESS)==OK)
	for key in ["wall","wall-doorway-square","wall-window-small","roof-gable","pillar-wood"]:
		var source=load(OUT+"source/"+key+".glb").instantiate();pieces[key]=find_mesh(source);source.free()
	mats=[material("plaster","d8c5a4"),material("roof","d9c2aa"),load("res://assets/roma-showcase/timber.tres"),load("res://assets/roma-showcase/tuff.tres")]
	var plaster=ShaderMaterial.new();plaster.shader=load("res://grain_plaster.gdshader");plaster.set_shader_parameter("wall_color",load("res://assets/roma/plaster-color.jpg"));plaster.set_shader_parameter("wall_normal",load("res://assets/roma/plaster-normal.jpg"));mats[0]=plaster
	mats[1].uv1_scale=Vector3.ONE*160.;mats[1].albedo_color=Color("c4b5a0")
	for i in mats.size():
		assert(ResourceSaver.save(mats[i],DEST+"material-"+str(i)+".tres")==OK)
		mats[i]=load(DEST+"material-"+str(i)+".tres")
	var modules=[
		{"id":"farmhouse_a","w":9.,"d":12.,"h":3.1,"raised":0.,"canopy":false},
		{"id":"farmhouse_b","w":10.,"d":14.,"h":3.6,"raised":0.,"canopy":false},
		{"id":"wing","w":6.,"d":10.,"h":3.,"raised":0.,"canopy":false},
		{"id":"small_store","w":6.,"d":9.,"h":3.6,"raised":.7,"canopy":false},
		{"id":"grain_store","w":7.,"d":13.,"h":4.3,"raised":.9,"canopy":false},
		{"id":"long_granary","w":8.,"d":22.,"h":5.,"raised":1.,"canopy":false},
		{"id":"yard_shed","w":6.,"d":7.,"h":2.8,"raised":0.,"canopy":false},
		{"id":"porch_small","w":11.,"d":4.,"h":2.8,"raised":0.,"canopy":true},
		{"id":"porch_long","w":19.,"d":5.,"h":3.,"raised":0.,"canopy":true},
		{"id":"fence_post","w":.14,"d":.14,"h":1.4,"raised":0.,"canopy":false}]
	for definition in modules:
		for far in [false,true]:
			simple=far;tools=[];counts=[0,0,0,0];removed_degenerate=0
			for i in 4:
				var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES);surface.set_material(mats[i]);tools.append(surface)
			grain_module(definition)
			var mesh=ArrayMesh.new()
			for i in 4:
				if counts[i]==0:continue
				tools[i].index();tools[i].generate_tangents();tools[i].commit(mesh)
			var path=DEST+definition.id+("-far" if far else "")+".res"
			assert(ResourceSaver.save(mesh,path)==OK)
			if not far:
				var bounds=mesh.get_aabb()
				module_records.append({"name":"grain_"+definition.id,"near":path,"far":DEST+definition.id+"-far.res","footprintM":[bounds.size.x*1000,bounds.size.z*1000],"triangles":counts.reduce(func(a,b):return a+b,0),"source":"CC0 Kenney module composition with existing CC0 Poly Haven materials","quality":"authored_module_development_asset"})
	var layouts=layouts_data()
	for layout in layouts:
		var scene=Node3D.new();scene.name="GrainFarmLevel"+str(layout.level);scene.set_script(load("res://grain_farm_scene.gd"));scene.set_meta("grain_level",layout.level)
		for building in layout.buildings:
			var record=module_records.filter(func(m):return m.name==building.mesh)[0]
			var child=MeshInstance3D.new();child.mesh=load(record.near);child.name=building.mesh.trim_prefix("grain_")
			var bounds=child.mesh.get_aabb();var basis=Basis(Vector3.UP,deg_to_rad(building.yawDegrees))
			child.transform=Transform3D(basis,Vector3(building.offsetM[0],0,building.offsetM[1])*.001-basis*Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z));scene.add_child(child);child.owner=scene
		var packed=PackedScene.new();assert(packed.pack(scene)==OK);assert(ResourceSaver.save(packed,DEST+"level-"+str(layout.level)+".tscn")==OK);scene.free()
	FileAccess.open(DEST+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify({"version":1,"plotSizeM":[100,100],"modules":module_records,"levels":layouts},"  "))
	print("GRAIN_FARM_ART_READY levels=4 modules=",module_records.size());quit()
func grain_wall(a,b,height,bucket,opening="",base=0.):
	var count=maxi(1,ceili(a.distance_to(b)/3.))
	for i in count:
		var start=a.lerp(b,float(i)/count);var end=a.lerp(b,float(i+1)/count);var delta=end-start;var point=(start+end)*.5
		var kind=opening if not simple and opening!="" and (opening=="wall-window-small" or i==count/2) else "wall"
		add_piece(kind,Vector3(point.x,base,point.y),Basis(Vector3.UP,atan2(delta.x,delta.y))*Basis.from_scale(Vector3(2.8,height,delta.length())),bucket,Vector3(.45,0,0))
func grain_module(definition):
	var w=definition.w;var d=definition.d;var h=definition.h;var floor=definition.raised
	if definition.id=="fence_post":add_piece("pillar-wood",Vector3.ZERO,Basis.from_scale(Vector3(1.4,1.4,1.4)),2);return
	if definition.canopy:
		for side in [-1.,1.]:
			for i in maxi(2,ceili(w/4.)):
				var x=-w*.5+float(i)*w/float(maxi(2,ceili(w/4.))-1)
				add_piece("pillar-wood",Vector3(x,0,side*d*.40),Basis.from_scale(Vector3(.7,h,.7)),2)
		add_piece("roof-gable",Vector3(0,h,0),Basis.from_scale(Vector3(w+.7,1.1/.57,d+.7)),1);return
	var corners=[Vector2(-w*.5,-d*.5),Vector2(w*.5,-d*.5),Vector2(w*.5,d*.5),Vector2(-w*.5,d*.5)]
	for i in 4:
		var a=corners[i];var b=corners[(i+1)%4]
		grain_wall(a,b,.8+floor,3,"",-.75)
		grain_wall(a,b,h,0,"wall-doorway-square" if i==2 else "wall-window-small",floor)
	add_piece("roof-gable",Vector3(0,floor+h,0),Basis.from_scale(Vector3(w+.8,1.65/.57,d+.9)),1)
	if not simple:
		var count=ceili(w/3.);var door_x=w*.5-(floorf(count*.5)+.5)*w/count
		add_piece("wall",Vector3(door_x,floor,d*.5-.09),Basis(Vector3.UP,PI*.5)*Basis.from_scale(Vector3(.4,h*.73,w/count*.55)),2,Vector3(.45,0,0))
		# The raised granaries receive a ventilated timber loading porch.
		if floor>0:
			for x in [-w*.38,w*.38]:add_piece("pillar-wood",Vector3(x,-.4,d*.5+.9),Basis.from_scale(Vector3(.8,floor+1.2,.8)),2)
			add_piece("roof-gable",Vector3(0,floor+h*.73,d*.5+.8),Basis.from_scale(Vector3(w*.92,.5/.57,2.7)),1)
func b(mesh,x,z,yaw=0):return {"mesh":"grain_"+mesh,"offsetM":[x,z],"yawDegrees":yaw}
func field(x,z,w,d,angle=0):return {"centerM":[x,z],"sizeM":[w,d],"rotationDegrees":angle,"crop":"grain"}
func layouts_data():
	var result=raw_layouts_data()
	result[1].fields=[field(15,-29,38,11,-2),field(24,-12,28,14,2),field(24,7,28,18,0),field(19,29,30,14,-3)]
	result[2].fields=[field(21.5,-32,33,14,0),field(24,-14,28,14,0),field(24,4,28,14,1),field(24,22,28,14,-2),field(8,38,58,8,0)]
	return result
func raw_layouts_data():
	return [
		{"level":1,"name":"Grain farmyard","buildings":[b("farmhouse_b",-26,-20,0),b("wing",-31,-5,-2),b("small_store",-12,4,5),b("porch_small",-15,-12,0)],"fields":[field(15,-27,38,12,-2),field(21,-8,28,12,2),field(20,16,30,16,1)],"yard":{"centerM":[-17,21],"sizeM":[34,22]},"threshing":{"centerM":[-18,21],"radiusM":5.5},"plotSizeM":[100,100]},
		{"level":2,"name":"Grain production farm","buildings":[b("farmhouse_b",-27,-22,-2),b("wing",-31,-6,-2),b("grain_store",-11,-23,3),b("small_store",-25,13,4),b("porch_long",-16,-7,0)],"fields":[field(15,-29,38,11,-2),field(24,-12,20,11,2),field(25,7,20,16,0),field(20,28,28,12,-3)],"yard":{"centerM":[-10,17],"sizeM":[34,23]},"threshing":{"centerM":[-8,18],"radiusM":6.},"plotSizeM":[100,100]},
		{"level":3,"name":"Grain estate","buildings":[b("farmhouse_b",-28,-22,-3),b("wing",-32,-6,-3),b("long_granary",-9,-24,90),b("grain_store",-28,15,2),b("porch_long",-16,-6,0),b("yard_shed",-3,7,-5)],"fields":[field(16,-33,40,9,0),field(25,-18,20,10,0),field(26,-2,18,12,1),field(26,15,18,11,-2),field(15,32,38,10,0)],"yard":{"centerM":[-13,20],"sizeM":[39,26]},"threshing":{"centerM":[-12,20],"radiusM":7.},"plotSizeM":[100,100]},
		{"level":4,"name":"Grain estate complex","buildings":[b("farmhouse_b",-30,-30,-2),b("wing",-32,-12,-2),b("long_granary",-8,-32,90),b("grain_store",-30,9,2),b("porch_long",-16,-12,0),b("yard_shed",-3,3,-4),b("small_store",-31,30,2),b("porch_small",-16,0,0)],"fields":[field(24,-32,31,12),field(24,-17,31,12),field(24,-2,31,12),field(24,13,31,12),field(24,28,31,12),field(9,39,60,6)],"yard":{"centerM":[-9,22],"sizeM":[29,24]},"threshing":{"centerM":[-9,22],"radiusM":8.},"plotSizeM":[100,100]}]
