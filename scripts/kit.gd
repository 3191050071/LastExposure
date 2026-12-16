extends Node3D
## Immediate construction in local metres. Surfaces are batched by finish, per moving group.

const Materials = preload("res://scripts/materials.gd")
const X = Vector3.RIGHT
const Y = Vector3.UP
const Z = Vector3.BACK
const V = Vector3.ZERO
const WHITE = Color.WHITE
const FULL = Rect2(0,0,1,1)
const TAU_4 = PI * .5

var lib: RefCounted
var rng := RandomNumberGenerator.new()
var xf := Transform3D.IDENTITY
var parent_node: Node3D
var surfaces: Dictionary = {}
var layers_mask := 1
var frames: Array[Transform3D] = []
var levels: Array = []
var phys: StaticBody3D
var interactive: Dictionary = {}
var blocks: Array[Dictionary] = []
var groups: Dictionary = {}
var fixtures: Dictionary = {}
var lamps: Array[Light3D] = []
var stat_verts := 0
var stat_draws := 0
var batch_depth:=false
var depth_batches:Array=[]
var depth_double:StandardMaterial3D

func start(library = null) -> void:
	lib=library if library != null else Materials.new()
	rng.seed=19960917
	parent_node=self

func spin(angle) -> Basis:
	if angle is Vector3:
		return Basis.from_euler(angle)
	if angle is Basis:
		return angle
	return Basis(Y,angle)

func push(pos:Vector3=V, rot=0.) -> void:
	frames.append(xf)
	xf=xf*Transform3D(spin(rot),pos)

func pop() -> void:
	assert(not frames.is_empty())
	xf=frames.pop_back()

func begin(tag:String,pos:Vector3=V,rot=0.,mask:int=1) -> Node3D:
	var group:=Node3D.new()
	group.name=tag
	parent_node.add_child(group)
	group.transform=xf*Transform3D(spin(rot),pos)
	levels.append([parent_node,xf,surfaces,phys,layers_mask,frames.size()])
	parent_node=group
	xf=Transform3D.IDENTITY
	surfaces={}
	phys=null
	layers_mask=mask
	if not tag.is_empty():
		groups[tag]=group
	return group

func finish() -> Node3D:
	bake()
	var out:=parent_node
	var state:Array=levels.pop_back()
	parent_node=state[0]
	xf=state[1]
	surfaces=state[2]
	phys=state[3]
	layers_mask=state[4]
	assert(frames.size()==state[5],"Unbalanced transforms in "+str(out.name))
	return out

func bake() -> void:
	if surfaces.is_empty():
		return
	var mesh:=ArrayMesh.new()
	# Keep the colour surfaces intact. All rigid surfaces with the same culling
	# rule share one depth draw per shadow map. No meshes are read back from GPU.
	var merge:=batch_depth and layers_mask==1 and surfaces.size()>=3
	var positions:=[PackedVector3Array(),PackedVector3Array()]
	var normals:=[PackedVector3Array(),PackedVector3Array()]
	for tag in surfaces:
		var st:SurfaceTool=surfaces[tag]
		var material:Material=lib.get_mat(tag)
		if merge:
			var arrays:=st.commit_to_arrays()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			mesh.surface_set_material(mesh.get_surface_count()-1,material)
			if tag!="shade":
				var double_sided:bool=material is ShaderMaterial and "cull_disabled" in material.shader.code
				var band:=int(double_sided)
				positions[band].append_array(arrays[Mesh.ARRAY_VERTEX])
				normals[band].append_array(arrays[Mesh.ARRAY_NORMAL])
		else:
			st.set_material(material)
			st.commit(mesh)
		mesh.surface_set_name(mesh.get_surface_count()-1,tag)
		stat_draws+=1
	var inst:=MeshInstance3D.new()
	parent_node.add_child(inst)
	inst.name="Geometry"
	inst.mesh=mesh
	inst.layers=layers_mask
	if layers_mask!=1:
		inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif merge:
		var depth:=ArrayMesh.new()
		for band in 2:
			if positions[band].is_empty():continue
			var data:=[]
			data.resize(Mesh.ARRAY_MAX)
			data[Mesh.ARRAY_VERTEX]=positions[band]
			data[Mesh.ARRAY_NORMAL]=normals[band]
			depth.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
			if band==1:
				if not depth_double:
					depth_double=StandardMaterial3D.new()
					depth_double.cull_mode=BaseMaterial3D.CULL_DISABLED
				depth.surface_set_material(depth.get_surface_count()-1,depth_double)
		if depth.get_surface_count()>0:
			var caster:=MeshInstance3D.new()
			caster.name="Depth"
			caster.mesh=depth
			caster.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			parent_node.add_child(caster)
			inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			depth_batches.append([inst,caster])
	surfaces={}

func surface(tag:String)->SurfaceTool:
	if not surfaces.has(tag):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		surfaces[tag]=st
	return surfaces[tag]

func block(p:Vector3,sz:Vector3,nav:bool=true) -> CollisionShape3D:
	if not is_instance_valid(phys):
		phys=StaticBody3D.new()
		phys.name="Solid"
		parent_node.add_child(phys)
	var shape:=BoxShape3D.new()
	shape.size=sz.abs()
	var hit:=CollisionShape3D.new()
	hit.shape=shape
	phys.add_child(hit)
	hit.transform=xf.translated_local(p)
	if nav:
		var t:Transform3D=hit.global_transform
		var ext:Vector3=t.basis.x.abs()*sz.x+t.basis.y.abs()*sz.y+t.basis.z.abs()*sz.z
		if t.origin.y-ext.y*.5 < 1.62 and t.origin.y+ext.y*.5 > .04:
			var wh:=Vector2(ext.x,ext.z)
			blocks.append({"rect":Rect2(Vector2(t.origin.x,t.origin.z)-wh*.5,wh),"node":hit})
	return hit

func mark(key:String,point:Vector3,radius:=.22,reach:=2.2,desc:="") -> void:
	interactive[key]={"pos":parent_node.to_global(xf*point),"r":radius,"reach":reach,"desc":desc,"group":parent_node}

func lamp(key:String,p:Vector3,hue:Color,power:float,reach:float,shadow:=false,target=null,cone:float=46.,volume:float=.5) -> Light3D:
	var l:Light3D
	if target==null:
		l=OmniLight3D.new()
		l.omni_range=reach
		l.omni_attenuation=1.38
	else:
		l=SpotLight3D.new()
		l.spot_range=reach
		l.spot_angle=cone
		l.spot_angle_attenuation=.92
		l.spot_attenuation=1.32
	parent_node.add_child(l)
	l.name=key
	l.position=xf*p
	l.light_color=hue
	l.light_energy=power
	l.light_size=.042
	l.light_volumetric_fog_energy=volume
	l.shadow_enabled=shadow
	l.shadow_normal_bias=.65
	l.shadow_bias=.055
	l.shadow_blur=1.35
	l.distance_fade_enabled=true
	l.distance_fade_begin=16.
	l.distance_fade_length=5.
	l.distance_fade_shadow=12.
	if target!=null:
		var dest:=parent_node.to_global(xf*Vector3(target))
		l.look_at(dest, Z if absf(l.global_position.direction_to(dest).dot(Y))>.992 else Y)
	l.set_meta("base",power)
	l.set_meta("shadow",shadow)
	fixtures[key]=l
	lamps.append(l)
	return l

func _v(s:SurfaceTool,p:Vector3,n:Vector3,t:Vector3,uv:Vector2)->void:
	s.set_normal(n)
	s.set_tangent(Plane(t,-1.))
	s.set_uv(uv)
	s.add_vertex(p)

## Clockwise points, starting in the top left of the texture.
func quad(tag:String,a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color=WHITE,uv:Rect2=FULL,ns:PackedVector3Array=[]) -> void:
	var s:=surface(tag)
	s.set_color(tint.srgb_to_linear())
	var pa:=xf*a
	var pb:=xf*b
	var pc:=xf*c
	var pd:=xf*d
	var t:=(pb-pa+pc-pd).normalized()
	var n:=t.cross((pa+pb-pd-pc).normalized()).normalized()
	if t.is_zero_approx() or n.is_zero_approx():
		return
	var na:=n
	var nb:=n
	var nc:=n
	var nd:=n
	if ns.size()==4:
		na=xf.basis*ns[0]
		nb=xf.basis*ns[1]
		nc=xf.basis*ns[2]
		nd=xf.basis*ns[3]
	var l:=uv.position
	var r:=uv.end
	_v(s,pa,na,t,l)
	_v(s,pb,nb,t,Vector2(r.x,l.y))
	_v(s,pc,nc,t,r)
	_v(s,pa,na,t,l)
	_v(s,pc,nc,t,r)
	_v(s,pd,nd,t,Vector2(l.x,r.y))
	stat_verts+=6

func tri(tag:String,a:Vector3,b:Vector3,c:Vector3,tint:Color=WHITE,u1:=Vector2(.5,0),u2:=Vector2(1,1),u3:=Vector2(0,1)) -> void:
	var s:=surface(tag)
	s.set_color(tint.srgb_to_linear())
	var pa:=xf*a
	var pb:=xf*b
	var pc:=xf*c
	var t:=(pb-pc).normalized()
	var n:=t.cross(pa-pc).normalized()
	_v(s,pa,n,t,u1)
	_v(s,pb,n,t,u2)
	_v(s,pc,n,t,u3)
	stat_verts+=3

func plane(tag:String,p:Vector3,right:Vector3,up:Vector3,tint:Color=WHITE,uv:Rect2=FULL) -> void:
	var r:=right*.5
	var u:=up*.5
	quad(tag,p-r+u,p+r+u,p+r-u,p-r-u,tint,uv)

func poster(key:String,p:Vector3,w:float,h:float,rot=0.,tint:Color=WHITE,uv:Rect2=FULL) -> void:
	var b:=spin(rot)
	plane("@"+key,p,b.x*w,b.y*h,tint,uv)

func box(tag:String,p:Vector3,sz:Vector3,tint:Color=WHITE,solid:=false,offset:=Vector2.ZERO) -> void:
	var r:=X*sz.x
	var u:=Y*sz.y
	var f:=Z*sz.z
	var span:float=lib.sizes.get(tag,1.)
	var front:=Rect2(offset,Vector2(sz.x,sz.y)/span)
	var side:=Rect2(offset,Vector2(sz.z,sz.y)/span)
	var top:=Rect2(offset,Vector2(sz.x,sz.z)/span)
	plane(tag,p+f*.5,r,u,tint,front)
	plane(tag,p-f*.5,-r,u,tint,front)
	plane(tag,p+r*.5,-f,u,tint,side)
	plane(tag,p-r*.5,f,u,tint,side)
	plane(tag,p+u*.5,r,-f,tint,top)
	plane(tag,p-u*.5,r,f,tint,top)
	if solid:
		block(p,sz)

func brick(tag:String,x:float,y:float,z:float,w:float,h:float,d:float,tint:Color=WHITE,solid:=false) -> void:
	box(tag,Vector3(x,y,z),Vector3(w,h,d),tint,solid)

func beam(tag:String,a:Vector3,b:Vector3,w:float,d:float,tint:Color=WHITE) -> void:
	var up:=(b-a).normalized()
	if up.is_zero_approx():
		return
	var r:=up.cross(Z if absf(up.z)<.99 else X).normalized()
	var ahead:=r.cross(up)
	push((a+b)*.5,Basis(r,up,ahead))
	box(tag,V,Vector3(w,a.distance_to(b),d),tint)
	pop()

func disc(tag:String,p:Vector3,normal:Vector3,radius:float,tint:Color=WHITE,steps:=16) -> void:
	var n:=normal.normalized()
	var side:=(Y if absf(n.y)<.98 else -Z).cross(n).normalized()
	var up:=n.cross(side)
	for i in steps:
		var a:=TAU*i/steps
		var b:=TAU*(i+1)/steps
		var r1:=Vector2(sin(a),cos(a))
		var r2:=Vector2(sin(b),cos(b))
		tri(tag,p,p+(side*r1.x+up*r1.y)*radius,p+(side*r2.x+up*r2.y)*radius,tint,
			Vector2(.5,.5),Vector2(.5,.5)+r1*Vector2(.5,-.5),Vector2(.5,.5)+r2*Vector2(.5,-.5))

func tube(tag:String,a:Vector3,b:Vector3,r:float,tint:Color=WHITE,steps:=12,r2:float=-1.,caps:=true) -> void:
	var u:=(b-a).normalized()
	if u.is_zero_approx():
		return
	if r2<0.:
		r2=r
	var x:=u.cross(Z if absf(u.z)<.98 else X).normalized()
	var z:=x.cross(u)
	var h:=a.distance_to(b)
	var slant:=(r-r2)/h
	var size:float=lib.sizes.get(tag,1.)
	for i in steps:
		var n0:=z.rotated(u,TAU*i/steps)
		var n1:=z.rotated(u,TAU*(i+1)/steps)
		var na:=(n0+u*slant).normalized()
		var nb:=(n1+u*slant).normalized()
		quad(tag,b+n0*r2,b+n1*r2,a+n1*r,a+n0*r,tint,
			Rect2(i*TAU*r/(steps*size),0.,TAU*r/(steps*size),h/size),[na,nb,nb,na])
	if caps:
		if r2>.0001:
			disc(tag,b,u,r2,tint,steps)
		if r>.0001:
			disc(tag,a,-u,r,tint,steps)

func cylinder(tag:String,p:Vector3,r:float,h:float,tint:Color=WHITE,steps:=16) -> void:
	tube(tag,p-Y*h*.5,p+Y*h*.5,r,tint,steps)

func ell(tag:String,p:Vector3,rad:Vector3,tint:Color=WHITE,n:=12,m:=7)->void:
	for j in m:
		var a:float=PI*(.499-float(j)*.998/m)
		var b:float=PI*(.499-float(j+1)*.998/m)
		for i in n:
			var f0:=Z.rotated(Y,TAU*i/n)
			var f1:=Z.rotated(Y,TAU*(i+1)/n)
			var n0:=f0*cos(a)+Y*sin(a)
			var n1:=f1*cos(a)+Y*sin(a)
			var n2:=f1*cos(b)+Y*sin(b)
			var n3:=f0*cos(b)+Y*sin(b)
			quad(tag,p+n0*rad,p+n1*rad,p+n2*rad,p+n3*rad,tint,
				Rect2(float(i)/n,float(j)/m,1./n,1./m),
				[(n0/rad).normalized(),(n1/rad).normalized(),(n2/rad).normalized(),(n3/rad).normalized()])

func ring(tag:String,p:Vector3,normal:Vector3,r:float,width:float,tint:Color=WHITE,steps:=24,sides:=6)->void:
	var n:=normal.normalized()
	var arm:=n.cross(Z if absf(n.z)<.98 else X).normalized()
	for i in steps:
		var a:=p+arm.rotated(n,TAU*i/steps)*r
		var b:=p+arm.rotated(n,TAU*(i+1)/steps)*r
		tube(tag,a,b,width,tint,sides,-1.,false)

func cord(tag:String,pts:PackedVector3Array,r:=.009,tint:Color=WHITE,count:=6)->void:
	for i in pts.size()-1:
		tube(tag,pts[i],pts[i+1],r,tint,count,-1.,false)

func sag(a:Vector3,b:Vector3,depth:float,r:=.006,tag:="cord",tint:Color=WHITE,n:=14) -> void:
	var pts:=PackedVector3Array()
	for i in n+1:
		var t:=float(i)/n
		pts.append(a.lerp(b,t)-Y*depth*4*t*(1.-t))
	cord(tag,pts,r,tint)

func photo_uv(i:int) -> Rect2:
	return Rect2(Vector2(float(i%4),floorf(i/4.))*.25+Vector2(.004,.004),Vector2(.242,.242))

func chance(minimum:float=0.,maximum:float=1.) -> float:
	return rng.randf_range(minimum,maximum)
