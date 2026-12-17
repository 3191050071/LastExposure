extends "res://scripts/props.gd"
## Local to the floating print. These coordinates refer to the uncropped
## negative, so the pigment can follow the point even as the tray moves.
const MOLE=Vector2(.565,.419)
const PRINT_SIZE=Vector2(.356,.468)
const SKIN=Color("947e70")
const NAIL=Color("603533")
const HAIR=Color("442321")
const Kits=preload("res://scripts/film37/mount.gd")
var tool:Node3D
var contact:Node3D

func prepare(library)->void:
	hide()
	start(library)
	if not lib.cache.has("waxhand"):lib.plain("waxhand",Color("e3ddd2"),.0,.744)

func make_grip(library)->void:
	name="Blindfold"
	prepare(library)
	if Kits.use_model(self,"grip"):return
	begin("Hand")
	skin([X*-.038,X*-.029,X*-.006,X*.021,X*.047,X*.062,X*.117],
		[.003,.018,.022,.027,.021,.021,.029],[.029,.042,.047,.042,.033,.032,.036],22)
	for i in 4:
		var z:=.022*(float(i)-1.5)
		var length:float=[.099,.112,.101,.082][i]
		var down:=.004*float(i)
		finger([Vector3(-.022,.003,z),Vector3(-length*.63,.008-down,z*1.22),
			Vector3(-length*.857,-.001-down,z*1.33),Vector3(-length,-.017-down,z*1.479)],.0117-.00055*i)
	finger([Vector3(.01,.0,.022),Vector3(-.014,.0,.053),Vector3(-.039,.001,.071),Vector3(-.061,-.009,.081)],.0142)
	tube("silk",X*.074,X*.322,.059,Color("701c1d"),20,.096)
	ring("brass",X*.077,X,.059,.0018,PATINA,24)
	finish()
	lamp("catch",Vector3(.014,.113,-.064),Color("ed8a68"),.064,.371,false)

func cover(cam:Camera3D,side:float,age:float)->void:
	visible=age>.003 and age<.222
	if not visible:return
	var reach:=smoothstep(-.022,.187,age)
	global_transform=cam.global_transform
	var hand:Node3D=groups.Hand
	hand.position=Vector3(side*lerpf(.308,-.004,reach),side*(.047-.063*reach),-.137+.053*reach)
	hand.rotation=Vector3(TAU_4,.0,(.0 if side>0. else PI)+.27-.432*reach)

func make(library)->void:
	name="SpottingBrush"
	prepare(library)
	if Kits.use_model(self,"brush"):
		tool=groups.Bamboo
		contact=groups.Pool
		return
	tool=begin("Bamboo")
	var along:=Vector3(.637,.728,.254).normalized()
	# Fine sable hairs tapering down to the very tip.
	tube("silk",V,along*.011,.00046,HAIR,11,.0028)
	tube("silk",along*.011,along*.024,.0028,Color("86573a"),11,.0036)
	for j in 8:
		var d:=along.cross(Z).rotated(along,j*TAU/8.)
		tube("linen",along*.003+d*.00071,along*.021+d*.00343,.00018,Color("c7a076"),5)
	tube("brass",along*.023,along*.046,.00386,PATINA,14,.00418)
	tube("walnut",along*.046,along*.234,.0041,Color("cf893f"),14,.0054)
	for at in [.025,.028,.041,.044,.056,.059,.191,.196,.213]:
		ring("brass",along*at,along,.00371+.006*at,.00093,WARM,12,5)
	tube("paint",along*.21,along*.238,.0051,Color("732519"),12,.00574)
	# A forefinger hooks over the shaft, the thumb supports it from below.
	var grip:=along*.094
	var palm:=grip+Vector3(.098,.014,.036)
	var wrist:=palm+Vector3(.062,.016,.021)
	var arm:=Vector3(1.,.32,.33).normalized()
	skin([palm-X*.041-Y*.006,palm-X*.029,palm-X*.008,palm+X*.017+Z*.005,wrist-arm*.018,wrist,wrist+arm*.047,wrist+arm*.083],
		[.003,.016,.025,.027,.023,.022,.026,.028],[.014,.034,.046,.042,.034,.031,.032,.035],24)
	tube("silk",wrist+arm*.029,wrist+arm*.56,.054,Color("632120"),29,.099)
	for j in 3:
		ring("silk",wrist+arm*(.032+.004*j),arm,.054,.0013,Color("9a6749") if j!=1 else Color("6e2922"),32)
	finger([palm-X*.021+Y*.011-Z*.029,grip+Vector3(.054,.03,-.019),grip+Vector3(.022,.021,-.017),grip+Vector3(-.004,.003,-.012)],.0118)
	finger([palm+Z*.022,grip+Vector3(.051,-.001,.052),grip+Vector3(.022,.002,.027),grip+Vector3(-.005,-.001,.01)],.0147)
	for i in 3:
		var root_at:=palm+Vector3(-.027,-.006,.021*i-.026)
		var mid:=grip+Vector3(.043+.009*i,-.022,.017*i-.019)
		finger([root_at,mid,mid+Vector3(-.006,-.018,.005),mid+Vector3(-.024,-.023,.012)],.011-.00078*i)
	finish()
	contact=begin("Pool")
	shadow(X*.006,.026,.013,.66)
	shadow(X*.061+Z*.023,.113,.049,.48)
	finish()

func skin(points:Array,h:Array,w:Array,n:=14)->void:
	# Carry a frame along the centreline so a knuckle can bend without a seam.
	var prev:=PackedVector3Array()
	var old_normals:=PackedVector3Array()
	var up:=Y
	for j in points.size():
		var p:Vector3=points[j]
		var back:=maxi(0,j-1)
		var front:=mini(points.size()-1,j+1)
		var line:Vector3=points[front]-points[back]
		var axis:=line.normalized()
		if absf(axis.dot(up))>.975:up=Z
		up=up.slide(axis).normalized()
		var right:=axis.cross(up)
		var row:=PackedVector3Array()
		var normals:=PackedVector3Array()
		for i in n+1:
			var angle:=i*TAU/n
			var radial:=up*cos(angle)+right*sin(angle)
			var ramp:float=lerpf(h[back]-h[front],w[back]-w[front],absf(sin(angle)))
			row.append(p+up*cos(angle)*h[j]+right*sin(angle)*w[j])
			normals.append((radial+axis*ramp/maxf(.003,line.length())).normalized())
			if j>0 and i>0:
				var tint:=SKIN.darkened(.12*absf(sin(angle))+.043*cos(2.*j))
				quad("waxhand",row[i-1],row[i],prev[i],prev[i-1],tint,FULL,[normals[i-1],normals[i],old_normals[i],old_normals[i-1]])
		prev=row
		old_normals=normals

func finger(points:Array,radius:float)->void:
	var path:=[]
	var radii:=[]
	var sizes:=[1.23,1.,.85,.73]
	for i in 3:
		var a:Vector3=points[i]
		var b:Vector3=points[i+1]
		for k in 4:
			var f:=float(k)*.25
			path.append(a.cubic_interpolate(b,points[maxi(0,i-1)],points[mini(3,i+2)],f))
			radii.append(radius*(lerpf(sizes[i],sizes[i+1],f)-.095*sin(PI*f)))
	var tip:Vector3=points[3]
	var axis:Vector3=points[2].direction_to(tip)
	path.append_array([tip,tip+axis*radius*.37,tip+axis*radius*.664,tip+axis*radius*.74])
	radii.append_array([radius*.73,radius*.62,radius*.314,radius*.03])
	skin(path,radii,radii)
	var top:=Y.slide(axis).normalized()
	push(tip+top*radius*.668-axis*.001,Basis(axis,top,axis.cross(top)))
	ell("paint",V,Vector3(.011,.00151,radius*.492),NAIL,14,7)
	ell("paint",X*.008,Vector3(.007,.0013,radius*.361),Color("493134"),14,7)
	pop()

func draw_stroke(t:float,paper:ShaderMaterial)->void:
	var touch:=smoothstep(.446,.747,t)
	var amount:=smoothstep(.936,1.517,t)
	paper.set_shader_parameter("powder",touch)
	paper.set_shader_parameter("stroke",amount)
	visible=t>.08 and t<1.821
	if not visible:return
	var lower:=smoothstep(.096,.442,t)
	var bridge:=smoothstep(.741,.933,t)
	var lift:=smoothstep(1.532,1.821,t)
	var dst:=MOLE+Vector2(.0033*sin(t*83.),.0041*cos(t*59.))
	var u:=2.*amount-1.
	var mouth:=Vector2(.508+.059*u,.519-.028*u*u-.003*u)
	dst=dst.lerp(mouth,bridge)
	var uv:=(dst-Vector2(.258,.016))/Vector2(.485,.931)
	var xy:=(uv-Vector2(.5,.5))*PRINT_SIZE
	var up:=1.-lower+lift
	var height:=.0011+.119*up+.026*sin(PI*bridge)
	tool.position=Vector3(xy.x+.198*up,height,xy.y-.044*up)
	tool.rotation.y=-.15+.37*(1.-amount)+.17*up
	contact.position=Vector3(tool.position.x,.0001,tool.position.z)
	contact.visible=height<.023
