extends "res://tools/grain-farm-art.gd"
## Offline Roman architectural kit. Authored source walls/roofs plus original
## columns, arcades, hydraulic works and purpose-specific equipment.
const ROMAN="res://assets/roman-buildings/"
var recipes={}

func run():
	for key in ["wall","wall-doorway-square","wall-window-small","roof-gable","pillar-wood"]:
		var source=load(OUT+"source/"+key+".glb").instantiate();pieces[key]=find_mesh(source);source.free()
	mats=[load("res://assets/grain-farms/material-0.tres"),load("res://assets/grain-farms/material-1.tres"),load("res://assets/roma-showcase/timber.tres"),load("res://assets/roma-showcase/tuff.tres")]
	mats[1]=mats[1].duplicate();mats[1].uv1_scale=Vector3.ONE*95.;mats[1].albedo_color=Color("b2a08b")
	for color in ["cfc3a5","6b9997","9b7f43","666b6c","8f8062","984c3d","626e43"]:
		var material=StandardMaterial3D.new();material.albedo_color=Color(color);material.roughness=.86
		material.vertex_color_use_as_albedo=true;material.vertex_color_is_srgb=true
		material.cull_mode=BaseMaterial3D.CULL_DISABLED
		if mats.size()==4:
			material.normal_enabled=true;material.normal_texture=load("res://assets/roma/plaster-normal.jpg");material.normal_scale=.18
			material.uv1_triplanar=true;material.uv1_scale=Vector3.ONE*260.
		if mats.size()==5:material.roughness=.22;material.metallic=.15
		if mats.size() in [6,7]:material.metallic=.65;material.roughness=.5
		mats.append(material)
	for i in mats.size():
		ResourceSaver.save(mats[i],ROMAN+"material-%d.tres"%i);mats[i]=load(ROMAN+"material-%d.tres"%i)
	recipes=JSON.parse_string(FileAccess.get_file_as_string(ROMAN+"recipes.json"))
	var records=[]
	for definition in recipes.moduleDefinitions:
		if definition.id=="tree":records.append(bake_olive());continue
		for far in [false,true]:
			simple=far;tools=[];counts=[]
			for material in mats:
				var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES);tool.set_material(material);tools.append(tool);counts.append(0)
			assemble_module(definition)
			var mesh=ArrayMesh.new()
			for i in tools.size():
				if counts[i]==0:continue
				tools[i].index();tools[i].generate_tangents();tools[i].commit(mesh)
			var path=ROMAN+definition.id+("-far" if far else "")+".res";assert(ResourceSaver.save(mesh,path)==OK)
			if not far:
				var bounds=mesh.get_aabb()
				records.append({"name":"roman_"+definition.id,"near":path,"far":ROMAN+definition.id+"-far.res","footprintM":[bounds.size.x*1000,bounds.size.z*1000],"triangles":counts.reduce(func(a,b):return a+b,0),"type":definition.type})
	for layout in recipes.layouts:
		var scene=Node3D.new();scene.name=layout.id;scene.set_meta("roman_catalog_id",layout.id)
		for part in layout.parts:
			var record=records.filter(func(m):return m.name==part.mesh)[0]
			var child=MeshInstance3D.new();child.mesh=load(record.near);child.name=part.mesh
			var bounds=child.mesh.get_aabb();var basis=Basis(Vector3.UP,deg_to_rad(part.yawDegrees))
			child.transform=Transform3D(basis,Vector3(part.offsetM[0],0,part.offsetM[1])*.001-basis*Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z))
			scene.add_child(child);child.owner=scene
		var environment=Node3D.new();environment.name="DistrictGround";environment.set_script(load("res://roman_district_environment.gd"));environment.set_meta("surfaces",layout.surfaces)
		scene.add_child(environment);environment.owner=scene
		var packed=PackedScene.new();assert(packed.pack(scene)==OK);assert(ResourceSaver.save(packed,ROMAN+layout.id+".tscn")==OK);scene.free()
	FileAccess.open(ROMAN+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify({"version":1,"modules":records,"scenes":recipes.layouts.map(func(l):return {"id":l.id,"name":l.name,"tier":l.tier,"kind":l.kind,"variant":l.variant,"scene":ROMAN+l.id+".tscn"}),"quality":"Original modular visual studies; historical admission and production-art review pending","sources":["Existing CC0 Kenney source components","Existing CC0 Poly Haven material inputs","Original Roman kit geometry authored by repository scripts"]},"  "))
	print("ROMAN_ART_READY modules=",records.size()," compositions=",recipes.layouts.size());quit()

func bake_olive():
	simple=true;tools=[];counts=[]
	for material in mats:
		var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES);tool.set_material(material);tools.append(tool);counts.append(0)
	assemble_module({"id":"tree","type":"tree","w":5.,"d":5.,"h":8.})
	var coarse=ArrayMesh.new()
	for i in tools.size():
		if counts[i]>0:tools[i].index();tools[i].generate_tangents();tools[i].commit(coarse)
	assert(ResourceSaver.save(coarse,ROMAN+"tree-far.res")==OK)
	var document=GLTFDocument.new();var state=GLTFState.new()
	assert(document.append_from_file("res://assets/regional-vegetation/olive.glb",state)==OK)
	var source=document.generate_scene(state);root.add_child(source)
	var combined=AABB();var first=true
	var children=source.find_children("*","MeshInstance3D",true,false)
	for child in children:
		var bounds=child.global_transform*child.mesh.get_aabb();combined=bounds if first else combined.merge(bounds);first=false
	var scale_value=.008/combined.size.y
	var mesh=ArrayMesh.new();var triangle_count=0
	for child in children:
		for surface in child.mesh.get_surface_count():
			var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
			var transform=child.global_transform
			transform.basis=transform.basis.scaled(Vector3.ONE*scale_value)
			transform.origin=(transform.origin-Vector3(combined.get_center().x,combined.position.y,combined.get_center().z))*scale_value
			tool.append_from(child.mesh,surface,transform);tool.set_material(child.mesh.surface_get_material(surface));tool.generate_tangents();tool.commit(mesh)
			triangle_count+=child.mesh.surface_get_arrays(surface)[Mesh.ARRAY_INDEX].size()/3
	assert(ResourceSaver.save(mesh,ROMAN+"tree.res")==OK)
	# The explicit coarse silhouette is used only at regional distance.
	source.free()
	var bounds=mesh.get_aabb()
	return {"name":"roman_tree","near":ROMAN+"tree.res","far":ROMAN+"tree-far.res","footprintM":[bounds.size.x*1000,bounds.size.z*1000],"triangles":triangle_count,"type":"olive","source":"Existing Innerscene mature olive CC0 GLB, normalized to 8m"}

func triangle(a,b,c,bucket,color=Color.WHITE):
	var n=(b-a).cross(c-a).normalized();var tool=tools[bucket]
	if n.length_squared()<.5:return
	# Godot front faces use clockwise winding; keep the outward authored normal.
	for point in [a,c,b]:
		tool.set_normal(n);tool.set_color(color)
		tool.set_uv(Vector2(point.x,point.z)*.2 if abs(n.y)>.5 else Vector2(point.x+point.z,point.y)*.2)
		tool.add_vertex(point*.001)
	counts[bucket]+=3

func block(at,size,bucket=4):
	# Chamfered corners catch light instead of razor-edged primitive silhouettes.
	var x=size.x*.5;var z=size.z*.5;var bevel=minf(.08,minf(x,z)*.18)
	var ring=[Vector2(-x+bevel,-z),Vector2(x-bevel,-z),Vector2(x,-z+bevel),Vector2(x,z-bevel),Vector2(x-bevel,z),Vector2(-x+bevel,z),Vector2(-x,z-bevel),Vector2(-x,-z+bevel)]
	for i in ring.size():
		var a=at+Vector3(ring[i].x,0,ring[i].y);var b=at+Vector3(ring[(i+1)%ring.size()].x,0,ring[(i+1)%ring.size()].y)
		triangle(a,a+Vector3.UP*size.y,b+Vector3.UP*size.y,bucket);triangle(a,b+Vector3.UP*size.y,b,bucket)
		triangle(at+Vector3.UP*size.y,b+Vector3.UP*size.y,a+Vector3.UP*size.y,bucket)
		triangle(at,a,b,bucket)

func lathe(at,profile,bucket=4,segments=24,flute=0.):
	segments=12 if simple else segments
	for j in range(profile.size()-1):
		for i in segments:
			var angles=[TAU*float(i)/segments,TAU*float(i+1)/segments];var points=[]
			for entry in [profile[j],profile[j+1]]:
				for angle in angles:
					var r=entry.x*(1.-flute*(.5+.5*cos(angle*12.)))
					points.append(at+Vector3(cos(angle)*r,entry.y,sin(angle)*r))
			triangle(points[0],points[2],points[3],bucket);triangle(points[0],points[3],points[1],bucket)

func column(at,height=5.,radius=.38,bucket=4):
	lathe(at,[Vector2(0,0),Vector2(radius*1.45,0),Vector2(radius*1.45,.18),Vector2(radius*1.15,.26),Vector2(radius,.4),Vector2(radius*.83,height-.48),Vector2(radius*1.08,height-.36),Vector2(radius*1.3,height-.25),Vector2(radius*1.3,height-.08),Vector2(0,height-.08)],bucket,48,.065 if not simple else 0.)
	block(at+Vector3(0,height-.12,0),Vector3(radius*2.9,.20,radius*2.9),bucket)

func roof(at,w,d,h):
	add_piece("roof-gable",at,Basis.from_scale(Vector3(w,h/.57,d)),1)
	block(at+Vector3(0,-.14,0),Vector3(w+.12,.22,d+.12),9)
	if not simple:
		for x in [-w*.5,w*.5]:block(at+Vector3(x,-.22,0),Vector3(.18,.18,d+.2),4)

func shifted_house(at,w,d,h):
	# Reuse the authored apertures from the farm kit, with a translated footprint.
	var corners=[Vector2(at.x-w*.5,at.z-d*.5),Vector2(at.x+w*.5,at.z-d*.5),Vector2(at.x+w*.5,at.z+d*.5),Vector2(at.x-w*.5,at.z+d*.5)]
	for i in 4:
		grain_wall(corners[i],corners[(i+1)%4],.65,3,"",at.y-.6)
		grain_wall(corners[i],corners[(i+1)%4],h,0,"wall-doorway-square" if i==2 else "wall-window-small",at.y)
	roof(at+Vector3(0,h,0),w+.6,d+.7,1.5)

func portico(at,w,d,h=4.):
	block(at-Vector3(0,.18,0),Vector3(w+.7,.22,d+.7),4)
	for x in range(0,int(w/3.)+1):
		for z in [-d*.38,d*.38]:column(at+Vector3(-w*.46+x*(w*.92/int(w/3.)),0,z),h,.24)
	block(at+Vector3(0,h-.05,0),Vector3(w+.4,.35,d+.4),4)
	roof(at+Vector3(0,h+.3,0),w+.8,d+.8,1.1)

func portico_z(at,length,width,h):
	block(at-Vector3(0,.18,0),Vector3(width+.7,.22,length+.7),4)
	for i in range(0,int(length/3.)+1):
		for x in [-width*.38,width*.38]:column(at+Vector3(x,0,-length*.46+i*(length*.92/int(length/3.))),h,.24)
	block(at+Vector3(0,h-.05,0),Vector3(width+.4,.35,length+.4),4)
	roof(at+Vector3(0,h+.3,0),width+.8,length+.8,1.1)

func steps(at,w,count=5):
	for i in count:block(at+Vector3(0,i*.24,-i*.34),Vector3(w,.24,1.+(count-i)*.34),4)

func temple(definition):
	var w=definition.w;var d=definition.d;var h=definition.h
	for i in 3:block(Vector3(0,float(i)*.32,0),Vector3(w+2.-float(i)*.4,.34,d+2.-float(i)*.4),3 if i==0 else 4)
	shifted_house(Vector3(0,1.,-d*.15),w*.67,d*.57,h*.72)
	for row in [d*.18,d*.37]:
		for i in int(definition.get("columns",4)):
			var count=int(definition.get("columns",4));var x=-w*.43+float(i)*w*.86/maxi(1,count-1)
			column(Vector3(x,1.,row),h,.35 if w<14 else .43)
	for z in range(0,maxi(2,int(d/4.))):
		for x in [-w*.43,w*.43]:column(Vector3(x,1.,-d*.40+z*(d*.57/maxi(1,int(d/4.)-1))),h,.35)
	block(Vector3(0,h+.9,0),Vector3(w+.2,.5,d+.2),4)
	block(Vector3(0,h+1.4,0),Vector3(w+.5,.2,d+.5),9)
	roof(Vector3(0,h+1.6,0),w+1.,d+1.,2.8)
	steps(Vector3(0,0,d*.5+1.3),w*.48)
	# Pediment, beam ends and restrained antefix rhythm.
	if not simple:
		for x in range(-int(w*.45),int(w*.45)+1,2):block(Vector3(x,h+.82,d*.5+.21),Vector3(.35,.28,.35),4)

func rotunda(definition):
	var radius=definition.w*.5;var h=definition.h
	lathe(Vector3.ZERO,[Vector2(0,0),Vector2(radius+.9,0),Vector2(radius+.9,.3),Vector2(radius+.55,.3),Vector2(radius+.55,.65),Vector2(0,.65)],4,64)
	lathe(Vector3.ZERO,[Vector2(radius*.58,.6),Vector2(radius*.58,h),Vector2(radius*.63,h),Vector2(radius*.63,.6)],0,64)
	for i in 16:
		var a=TAU*i/16.;column(Vector3(cos(a)*radius*.86,.65,sin(a)*radius*.86),h-.65,.32)
	lathe(Vector3.ZERO,[Vector2(0,h),Vector2(radius+1.,h),Vector2(radius+1.,h+.3),Vector2(radius*.25,h+3.1),Vector2(0,h+3.35)],1,64)
	steps(Vector3(0,0,radius+.8),radius*.8,3)

func arch(at,width,height,depth):
	var r=width*.5;var spring=height-r
	for x in [-r-.48,r+.48]:block(at+Vector3(x,0,0),Vector3(.95,spring,depth),3)
	var slices=10 if simple else 22
	for i in slices:
		var a=PI*float(i)/slices;var b=PI*float(i+1)/slices
		var inner=[Vector2(cos(a)*r,sin(a)*r+spring),Vector2(cos(b)*r,sin(b)*r+spring)]
		var outer=[Vector2(cos(a)*(r+.8),sin(a)*(r+.8)+spring),Vector2(cos(b)*(r+.8),sin(b)*(r+.8)+spring)]
		var v=[]
		for z in [-depth*.5,depth*.5]:
			for p in [inner[0],inner[1],outer[1],outer[0]]:v.append(at+Vector3(p.x,p.y,z))
		for q in [[0,1,2,3],[7,6,5,4],[0,4,5,1],[3,2,6,7],[1,5,6,2],[0,3,7,4]]:
			triangle(v[q[0]],v[q[1]],v[q[2]],3);triangle(v[q[0]],v[q[2]],v[q[3]],3)

func aqueduct(definition):
	var count=5;var span=definition.w/count
	for i in count:arch(Vector3(-definition.w*.5+span*(i+.5),0,0),span-1.,definition.h-1.,2.)
	for x in range(-17,18,2):block(Vector3(x,definition.h-.2,0),Vector3(1.98,.9,3.),3)
	for z in [-1.05,1.05]:block(Vector3(0,definition.h+.7,z),Vector3(definition.w+.6,.8,.55),4)
	block(Vector3(0,definition.h+.75,0),Vector3(definition.w,.05,1.4),5)

func fountain():
	lathe(Vector3.ZERO,[Vector2(0,0),Vector2(6.6,0),Vector2(6.6,.35),Vector2(6.2,.55),Vector2(6.2,1.2),Vector2(5.7,1.2),Vector2(5.7,.4),Vector2(0,.4)],4,64)
	lathe(Vector3.ZERO,[Vector2(0,.48),Vector2(5.6,.48),Vector2(0,.49)],5,64)
	lathe(Vector3.ZERO,[Vector2(1.1,.4),Vector2(.7,1.3),Vector2(.6,2.),Vector2(2.9,2.4),Vector2(3.1,2.7),Vector2(2.8,2.9),Vector2(.4,2.45),Vector2(.35,4.),Vector2(1.5,4.1),Vector2(1.6,4.35),Vector2(0,4.2)],4,48)
	for i in 8:
		var angle=TAU*i/8.;lathe(Vector3(cos(angle)*4.,.5,sin(angle)*4.),[Vector2(.10,0),Vector2(.06,1.8),Vector2(0,1.9)],5,8)

func tank(definition):
	var w=definition.w;var d=definition.d
	block(Vector3.ZERO,Vector3(w,.3,d),3)
	for x in [-w*.5,w*.5]:block(Vector3(x,0,0),Vector3(.9,definition.h,d),3)
	for z in [-d*.5,d*.5]:block(Vector3(0,0,z),Vector3(w,definition.h,.9),3)
	block(Vector3(0,definition.h*.5,0),Vector3(w-.9,.06,d-.9),5)
	for x in [-w*.5,w*.5]:block(Vector3(x,definition.h,0),Vector3(1.4,.3,d+.7),4)
	steps(Vector3(w*.5+2.,0,d*.1),3.,6)

func urn(at,r=.55,h=1.6,bucket=1):
	lathe(at,[Vector2(0,0),Vector2(r*.35,0),Vector2(r,.5*h),Vector2(r*.8,.75*h),Vector2(r*.35,.85*h),Vector2(r*.4,h),Vector2(r*.28,h),Vector2(r*.28,.9*h)],bucket,24)

func bench(at):
	for x in [-1.7,1.7]:block(at+Vector3(x,0,0),Vector3(.5,.65,.8),4)
	block(at+Vector3(0,.65,0),Vector3(5.,.25,1.2),4)

func courtyard(definition):
	var w=definition.w;var d=definition.d
	for x in [-w*.42,w*.42]:portico_z(Vector3(x,0,0),d,4.,definition.h)
	shifted_house(Vector3(0,0,-d*.38),w*.6,6.,definition.h)
	for x in [-3.,3.]:bench(Vector3(x,0,5.))

func theatre(definition,oval=false):
	var rows=7 if simple else 13
	var span=TAU if oval else PI*1.14
	var segments=40 if simple else 80
	for row in rows:
		var r=8.+row*.58;var height=row*.43
		for i in segments:
			var a=-span*.5+span*i/segments;var b=-span*.5+span*(i+1)/segments
			var v=[]
			for p in [Vector2(r,a),Vector2(r+.62,a),Vector2(r+.62,b),Vector2(r,b)]:v.append(Vector3(sin(p.y)*p.x,height,cos(p.y)*p.x*(1.28 if oval else 1.)))
			triangle(v[0],v[2],v[1],4);triangle(v[0],v[3],v[2],4)
			triangle(v[1]-Vector3.UP*.43,v[1],v[2],3);triangle(v[1]-Vector3.UP*.43,v[2],v[2]-Vector3.UP*.43,3)
	if not oval:
		shifted_house(Vector3(0,0,-4.),25.,5.,5.);block(Vector3(0,.3,0),Vector3(24.,.6,5.),2)
	else:
		block(Vector3(0,-.15,0),Vector3(13.,.2,20.),8)

func equipment(at,kind):
	if kind=="ballista":
		block(at,Vector3(1.6,1.3,4.5),2);block(at+Vector3(0,1.5,0),Vector3(5.,.3,.45),2)
		for x in [-2.,2.]:lathe(at+Vector3(x,0,1.4),[Vector2(0,0),Vector2(.55,0),Vector2(.55,.25),Vector2(0,.25)],7,20)
	elif kind=="training":
		for x in [-2.,0.,2.]:
			block(at+Vector3(x,0,0),Vector3(.22,2.4,.22),2);lathe(at+Vector3(x,1.5,0),[Vector2(.55,0),Vector2(.55,.15),Vector2(0,.15)],2,20)
	elif kind=="cart":
		block(at+Vector3(0,.9,0),Vector3(2.4,.25,3.8),2)
		for x in [-1.15,1.15]:block(at+Vector3(x,1.1,0),Vector3(.15,.8,3.8),2)
		block(at+Vector3(0,.6,3.),Vector3(.18,.18,3.),2)
		for x in [-1.4,1.4]:
			var radius=.85
			for i in 12:
				var a=TAU*i/12.;block(at+Vector3(x,.85+sin(a)*radius,cos(a)*radius),Vector3(.2,.2,.2),2)
	else:
		for x in [-2.,0.,2.]:
			block(at+Vector3(x,0,0),Vector3(1.6,1.,1.6),2)
			for z in [-.6,0.,.6]:block(at+Vector3(x,1.,z),Vector3(1.6,.08,.08),2)
			block(at+Vector3(x,.2,1.8),Vector3(1.5,.8,1.3),3)

func yard_equipment(kind):
	match kind:
		"shieldrack":
			for x in [-3.,3.]:block(Vector3(x,0,0),Vector3(.18,2.3,.18),2)
			block(Vector3(0,2.,0),Vector3(6.5,.18,.18),2)
			for x in [-2.4,-1.2,0.,1.2,2.4]:
				block(Vector3(x,.5,.1),Vector3(.85,1.4,.15),9)
				block(Vector3(x,1.08,.24),Vector3(.32,.32,.12),6)
				block(Vector3(x,.1,-.7),Vector3(.08,2.2,.08),2)
		"stonework":
			for row in 3:
				for x in [-2.5,0.,2.5]:block(Vector3(x,row*.64,-2.+row*.4),Vector3(2.25,.6,1.35),4)
			for x in [-2.,2.]:column(Vector3(x,0,2.),2.6,.6)
		"brickstack":
			for y in 4:
				for x in 5:
					for z in 3:block(Vector3(-2.5+x*1.1+(y%2)*.25,y*.35,-1.7+z*1.1),Vector3(1.,.3,1.),1)
		"ingots":
			for y in 3:
				for x in 4:
					for z in 3:block(Vector3(-2.+x*1.25,y*.3,-1.2+z*.85),Vector3(1.,.25,.65),7)
		"crane":
			for x in [-1.,1.]:block(Vector3(x,0,0),Vector3(.3,6.2,.3),2)
			block(Vector3(0,5.8,2.),Vector3(2.6,.35,7.),2)
			block(Vector3(0,1.7,4.5),Vector3(.07,4.2,.07),2)
			lathe(Vector3(-1.,1.,0),[Vector2(2.,0),Vector2(2.,.25),Vector2(1.85,.25),Vector2(1.85,0)],2,40)
			block(Vector3(0,0,4.5),Vector3(2.6,1.7,2.),4)
		"sculptureyard":
			for x in [-2.5,2.5]:
				block(Vector3(x,0,0),Vector3(1.8,.8,1.8),4)
				lathe(Vector3(x,.8,0),[Vector2(.45,0),Vector2(.5,.3),Vector2(.7,1.1),Vector2(.9,1.6),Vector2(.6,1.8),Vector2(.2,1.9),Vector2(.3,2.1),Vector2(.4,2.4),Vector2(.25,2.7),Vector2(0,2.8)],4,32)
			block(Vector3(0,0,2.5),Vector3(2.5,2.,1.8),4)
		"charcoal":
			for x in [-1.5,1.5]:lathe(Vector3(x,0,0),[Vector2(2.,0),Vector2(1.7,.7),Vector2(.9,1.6),Vector2(0,1.9)],7,14)
		"crucibles":
			for x in [-2.,0.,2.]:lathe(Vector3(x,0,0),[Vector2(0,0),Vector2(.7,0),Vector2(.9,1.5),Vector2(.65,1.5),Vector2(.55,.3),Vector2(0,.3)],3,24)
			for z in [-2.,2.]:block(Vector3(0,0,z),Vector3(5.,.5,1.2),6)

func masonry_band(at,width,height,depth,along_z=false):
	if simple:
		block(at,Vector3(depth,height,width) if along_z else Vector3(width,height,depth),4);return
	var courses=ceili(height/.48)
	for course in courses:
		var cursor=-width*.5;var remaining=width;var first=true
		while remaining>.01:
			var length=minf(remaining,.9 if first and course%2==1 else 1.8)
			var offset=Vector3(0,course*height/courses,cursor+length*.5) if along_z else Vector3(cursor+length*.5,course*height/courses,0)
			block(at+offset,Vector3(depth-.025,height/courses-.025,length-.025) if along_z else Vector3(length-.025,height/courses-.025,depth-.025),4)
			cursor+=length;remaining-=length;first=false

func assemble_module(definition):
	var w=definition.w;var d=definition.d;var h=definition.h;var kind=definition.type
	match kind:
		"temple":temple(definition)
		"rotunda":rotunda(definition)
		"portico":portico(Vector3.ZERO,w,d,h)
		"aqueduct":aqueduct(definition)
		"fountain":fountain()
		"tank":tank(definition)
		"theatre":theatre(definition)
		"arena":theatre(definition,true)
		"forum","gymnasium":courtyard(definition)
		"latrine":
			shifted_house(Vector3(0,0,-6.),w,5.,h)
			for x in [-6.,6.]:
				for z in range(-2,8,2):
					for side in [-.72,.72]:block(Vector3(x+side,0,z),Vector3(.32,.9,1.6),4)
					lathe(Vector3(x,.9,z),[Vector2(.27,0),Vector2(.27,.16),Vector2(.84,.16),Vector2(.84,0)],4,32)
				block(Vector3(x+(-1.5 if x<0 else 1.5),0,2.),Vector3(.65,.05,14.),5)
			portico(Vector3(0,0,-6.),w+1.,5.,h)
		"kiln":
			lathe(Vector3.ZERO,[Vector2(3.,0),Vector2(3.,1.4),Vector2(2.5,3.),Vector2(1.,4.2),Vector2(.7,5.),Vector2(.35,5.),Vector2(.5,4.2)],1,40)
			arch(Vector3(0,0,2.3),1.6,2.,1.)
			for x in [-2.,2.]:block(Vector3(x,0,4.),Vector3(1.,1.4,2.),3)
		"altar":
			block(Vector3.ZERO,Vector3(3.1,.25,4.),4);block(Vector3(0,.25,0),Vector3(2.5,1.3,3.3),4);block(Vector3(0,1.55,0),Vector3(3.,.3,3.8),4)
			lathe(Vector3(0,1.85,0),[Vector2(.8,0),Vector2(.7,.2),Vector2(0,.2)],6,24)
		"urns":
			for x in [-.8,.8]:
				for z in [-.8,.8]:urn(Vector3(x,0,z),.45,1.5)
		"bench":bench(Vector3.ZERO)
		"stock","cart","training","ballista":equipment(Vector3.ZERO,kind)
		"shieldrack","stonework","brickstack","ingots","crane","sculptureyard","charcoal","crucibles":yard_equipment(kind)
		"tree":
			lathe(Vector3.ZERO,[Vector2(.25,0),Vector2(.18,5.8),Vector2(0,6.)],2,12)
			for i in 5:
				var a=TAU*i/5.;lathe(Vector3(cos(a),3.5+float(i%2),sin(a)),[Vector2(0,0),Vector2(1.9,.7),Vector2(2.3,1.5),Vector2(1.5,2.4),Vector2(0,3.)],10,16)
		"tower":
			for x in [-w*.43,w*.43]:masonry_band(Vector3(x,0,0),d,h,.9,true)
			for z in [-d*.43,d*.43]:masonry_band(Vector3(0,0,z),w-1.4,h,.9)
			block(Vector3(0,h-.35,0),Vector3(w,.35,d),4)
			for x in [-w*.4,0.,w*.4]:
				for z in [-d*.4,d*.4]:block(Vector3(x,h,z),Vector3(1.1,1.,1.),4)
			for z in [-d*.15,d*.15]:
				for x in [-w*.4,w*.4]:block(Vector3(x,h,z),Vector3(1.,1.,1.),4)
		"wall":
			masonry_band(Vector3.ZERO,w,h,d)
			for x in range(-int(w*.5),int(w*.5),2):block(Vector3(x,h,0),Vector3(1.1,.8,d),4)
		"gate":
			arch(Vector3.ZERO,6.,h,4.)
			for x in [-6.,6.]:masonry_band(Vector3(x,0,0),5.,h+1.,d+1.)
			block(Vector3(0,h,0),Vector3(w,.7,d+1.),4)
		_:
			shifted_house(Vector3.ZERO,w,d,h)
			if kind=="inn":shifted_house(Vector3(0,h,0),w*.8,d*.8,h*.7)
			if kind in ["barrack","allied"]:
				portico_z(Vector3(w*.6,0,0),d,3.,h*.85)
				for z in range(-int(d*.4),int(d*.4),4):block(Vector3(w*.52,0,z),Vector3(1.,.6,1.4),2)
			if kind in ["armorer","foundry","brick","masonry","sculpture","jeweller","siege"]:
				portico(Vector3(0,0,d*.65),w,5.,h*.85)
				for x in [-w*.28,w*.28]:
					block(Vector3(x,0,d*.65),Vector3(2.6,1.1,1.8),2)
				if kind in ["armorer","foundry","brick"]:
					lathe(Vector3(w*.55,0,-3.),[Vector2(1.9,0),Vector2(1.9,2.),Vector2(.9,3.6),Vector2(.6,h+1.4),Vector2(.3,h+1.4)],1,32)
				if kind=="siege":equipment(Vector3(0,0,d*.8),"ballista")
				if kind=="sculpture":
					for x in [-3.,3.]:
						column(Vector3(x,0,d*.8),3.2,.5);block(Vector3(x,0,d*.5),Vector3(1.4,2.8,1.4),4)
				if kind in ["jeweller","armorer"]:
					for x in [-3.,0.,3.]:urn(Vector3(x,1.1,d*.65),.25,.7,int(definition.get("metal",7)))
				if kind=="brick":
					for x in range(-4,5,2):block(Vector3(x,0,d*.9),Vector3(1.6,.8,1.6),1)
			if kind=="wine":
				for x in [-w*.35,0.,w*.35]:urn(Vector3(x,0,d*.6),.55,1.8)
			if definition.id in ["school","library"]:
				portico(Vector3(0,0,d*.57),w,4.,h)
				for x in [-3.,3.]:bench(Vector3(x,0,d*.85))
