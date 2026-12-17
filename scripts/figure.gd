extends "res://scripts/props.gd"
## A photographic print pinned over an articulated, cloth-draped figure.

const Mask=preload("res://shaders/mask.gdshader")
const BONE=Color("a59985")
const SHADOW=Color("302a29")
const INK_RED=Color("651a18")
const OXBLOOD=Color("8b201d")
const FIBER=Color("33231e")
var body:Node3D
var neck:Node3D
var head:Node3D
var skirt:Node3D
var plate:ShaderMaterial
var sleeves:Array[Node3D]=[]
var elbows:Array[Node3D]=[]
var palms:Array[Node3D]=[]
var tendrils:Array[Node3D]=[]
var layer:=1
var seated:=false
var base_height:=.964
var stagger:=0.
var blink:=0.
var age:=0.
var load_weight:=.0
var live:=true
var mask_id:=""
var covered:=false

func build(library,view_layer:int=1,sitting:=false,hide_face:=false)->void:
	start(library)
	layer=view_layer
	seated=sitting
	covered=hide_face
	base_height=.574 if seated else .954
	plate=ShaderMaterial.new()
	plate.shader=Mask
	plate.set_shader_parameter("photo",lib.tex("mother"))
	plate.set_shader_parameter("dust",load("res://art/surfaces/paper.png"))
	plate.set_shader_parameter("print_light",.47 if seated else .317)
	mask_id="mask_"+str(get_instance_id())
	lib.cache[mask_id]=plate
	begin("contact",V,0.,layer)
	if not seated:
		shadow(V,.958,.847,.916)
		shadow(Vector3(.012,.001,-.17),.52,.85,.915)
	finish()
	skirt=begin("lower",Y*base_height,0.,layer)
	if not seated:
		skirt_profile()
	else:
		seated_profile()
	finish()
	body=begin("thorax",Y*base_height,0.,layer)
	costume()
	neck=begin("neck",Vector3(.012,.625,.021),0.,layer)
	tube("linen",Vector3(0.,-.118,-.019),Vector3(0.,.211,.046),.064,SHADOW,16,.052)
	for i in 6:
		var p:=Y*(.026+i*.018)+Z*.026
		ring("silk",p,Y,.059+i*.0007,.007,Color("351b16"),12,4)
	head=begin("paper_head",Vector3(.0,.214,.067),0.,layer)
	ell("leather",Vector3(0.,.022,-.018),Vector3(.133,.174,.139),Color("221c1b"),24,16)
	ell("rubber",Vector3(-.014,.034,-.099),Vector3(.121,.152,.139),WHITE,18,12)
	matted_hair()
	if not covered:
		printed_mask()
	else:
		ell("black",Z*.035,Vector3(.138,.192,.137),WHITE,16,10)
	finish()
	finish()
	for side:float in [-1.,1.]:
		arm(side)
	finish()
	pose(.0,.0,.0)

func silhouette(section:Array,tag:String,col:Color,ribs:int,segments:int,folds:float,tip:=false)->void:
	var prev:=PackedVector3Array()
	for i in section.size():
		var v:Vector4=section[i]
		var row:=PackedVector3Array()
		for j in segments+1:
			var f:=float(j)/segments
			var theta:=TAU*f
			var radial:=Vector3(sin(theta),.0,cos(theta))
			var creases:=sin(theta*ribs+i*.273+sin(theta*3.)*.782)
			var peak:=1.+folds*(.63*creases+.34*cos(theta*ribs*2.+.33*i))
			var h:=v.x
			if tip and i>=section.size()-2:
				h+=.065*(.61+.42*creases+.24*sin(theta*5.))
			var pt:=Vector3(radial.x*v.y*peak,h,v.w+radial.z*v.z*peak)
			row.append(pt)
			if i==0 or j==0:
				continue
			var n0:=Z.rotated(Y,TAU*(j-1.)/segments)
			var n1:=radial
			var down:Vector3=prev[j]-row[j]
			var side:Vector3=(row[j]-row[j-1]).normalized()
			var fac:=side.cross(down).normalized()
			var a:=n0.lerp(fac,.49).normalized()
			var b:=n1.lerp(fac,.49).normalized()
			var uv:=Rect2((f-1./segments)*2.3,-float(section[i-1].x)*1.593,2.3/segments,absf(section[i-1].x-v.x)*1.593)
			quad(tag,prev[j-1],prev[j],row[j],row[j-1],col,uv,[a,b,b,a])
		prev=row

func costume()->void:
	silhouette([Vector4(.65,.097,.089,.038),Vector4(.609,.157,.11,.022),
		Vector4(.581,.234,.108,.021),Vector4(.5,.196,.123,.01),
		Vector4(.432,.17,.133,.01),Vector4(.351,.157,.11,0.),
		Vector4(.244,.132,.108,-.025),Vector4(.18,.149,.121,-.036),
		Vector4(.066,.195,.137,-.019),Vector4(-.041,.212,.145,.0)],
		"silk",Color("59332b") if covered else INK_RED,13,40,.073)
	tube("silk",Vector3(0.,.57,.024),Vector3(0.,.665,.042),.094,Color("382621"),19,.086)
	ring("brass",Vector3(.0,.658,.042),Y,.09,.004,PATINA,19)
	cord("silk",[Vector3(0.,.656,.139),Vector3(.043,.562,.137),Vector3(.128,.469,.109),Vector3(.147,.262,.018),Vector3(.19,.034,.02)],.007,Color("ac8156"))
	for i in 4:
		var p:=Vector3(.056+i*.029,.559-i*.079,.149-i*.031)
		tube("silk",p,p+Vector3(-.046,-.011,.007),.006,Color("9d733c"),7)
		ell("brass",p,Vector3(.01,.008,.008),PATINA,7,4)
	if not covered:
		for i in 6:
			var p:=Vector3(-.138,.522,.113)
			push(p,Vector3(.21,.0,i*TAU/6.))
			ell("paper",Y*.027,Vector3(.017,.025,.009),Color("bca786"),7,4)
			pop()
	for i in 4:
		create_strip(Vector3(chance(-.17,.17),.56,chance(-.11,-.043)),chance(.481,.99),chance(-.22,.22),.028,i)

func skirt_profile() -> void:
	silhouette([Vector4(.218,.141,.122,-.022),Vector4(.117,.198,.15,-.022),Vector4(.008,.222,.149,-.017),
		Vector4(-.146,.219,.166,.0),Vector4(-.329,.204,.169,-.01),Vector4(-.441,.218,.188,-.021),
		Vector4(-.635,.224,.212,-.064),Vector4(-.781,.273,.237,-.098),
		Vector4(-.865,.332,.286,-.132),Vector4(-.966,.374,.354,-.183)],
		"silk",Color("411e1b") if covered else Color("531916"),12,51,.117,true)
	for i in 13:
		var dir:=Z.rotated(Y,i*TAU/13.)
		var p:=dir*Vector3(.206,0.,.161)+Y*.139
		var f:=chance(.523,1.)
		var arr:=PackedVector3Array([p,p+Vector3(-.034,-f*.435,.007),p+Vector3(.023,-f*.662,-.046),p+Vector3(.021,-f,-.146)])
		cord("linen",arr,.006,Color("2b1814"),4)
	for i in 9:
		create_strip(Vector3(chance(-.215,.236),.14,chance(-.18,.104)),chance(.665,1.12),chance(-.25,.25),chance(.023,.059),i+6)

func seated_profile()->void:
	var rows:Array[PackedVector3Array]=[]
	for j in 20:
		var t:=float(j)/19.
		var line:=PackedVector3Array()
		for i in 25:
			var f:=float(i)/24.
			var y:=.142*cos(t*1.91)-.453*smoothstep(.37,1.,t)+.022*sin(19.*f)
			var z:=.041+.384*smoothstep(.0,.57,t)+.033*sin(f*34.+.5*t)
			line.append(Vector3((f-.5)*(.373+.176*t),y,z))
		rows.append(line)
	smooth_fabric(rows,Color("912319"),Vector2(.713,1.317))
	for s:float in [-1.,1.]:
		ell("black",Vector3(.099*s,-.533,.39),Vector3(.057,.042,.117),WHITE,11,7)

func matted_hair() -> void:
	# Uneven black locks, framing the print without flattening its silhouette.
	for i in 44:
		var a:=.753+i*4.741/43.
		var radial:=Z.rotated(Y,a)
		var start_p:=Vector3(0.,.164,-.061)+radial*.06
		var side:=X.rotated(Y,a)
		var length:=chance(.247,.691)
		var center:=radial*Vector3(.139,0.,.142)+Y*.067-Z*.022
		var tip:=Vector3(radial.x*.177+chance(-.075,.069),-length,radial.z*.141+chance(-.063,.081)-.015)
		var mid:=center.lerp(tip,.44)+radial*.033
		var w:=chance(.011,.032)
		var c:=Color("29201b").lerp(Color("514039"),chance(0.,.32))
		var chain:=[start_p,center,mid,tip]
		for j in 3:
			var s0:Vector3=chain[j]
			var s1:Vector3=chain[j+1]
			var width1:=w*(.097 if j==2 else 1.)
			quad("leather",s0-side*w,s0+side*w,s1+side*width1,s1-side*width1,c)
			quad("leather",s0+side*w,s0-side*w,s1-side*width1,s1+side*width1,c)
		if i%3==0:
			cord("rubber",[start_p,center,mid,tip],.007,Color("655951"),5)
	for i in 6:
		var side:float=1. if i%2==0 else -1.
		create_strip(Vector3(.126*side,.026-i*.016,.033-i*.022),chance(.421,.902),side*chance(.139,.488),chance(.016,.038),i+21)

func printed_mask()->void:
	# The portrait is printed on a stiff bent sheet. Local relief follows the bridge
	# of the nose, the hollows around the eyes and the folded lower corners.
	var prev:=PackedVector3Array()
	var n:=28
	var h:=29
	for j in h+1:
		var row:=PackedVector3Array()
		for i in n+1:
			var u:=float(i)/n
			var v:=float(j)/h
			var x:=(u-.5)*.284
			var y:=(.519-v)*.37
			var z:=.154-.069*pow(absf(u-.5)*2.,1.63)
			z+=.021*exp(-pow((v-.517)*9.,2.)-pow(x*61.,2.))
			z-=.017*exp(-pow((v-.404)*19.,2.)-pow((absf(x)-.058)*43.,2.))
			z+=.024*pow(v,5.)*sin(u*6.+.369)
			z+=.004*sin(14.*v+x*7.2)+.002*cos(43.*u+5.*v)
			var p:=Vector3(x,y,z)
			row.append(p)
			if j>0 and i>0:
				quad(mask_id,prev[i-1],prev[i],p,row[i-1],WHITE,Rect2(u-1./n,v-1./h,1./n,1./h))
		prev=row
	for x in [-.118,.116]:
		tube("brass",Vector3(x,.139,.096),Vector3(x,.139,.121),.005,PATINA,7)

func create_strip(p:Vector3,length:float,slope:float,w:float,index:int)->void:
	var dangling:=begin("film_"+str(index),p,Vector3(.0,.0,slope),layer)
	dangling.set_meta("angle",slope)
	tendrils.append(dangling)
	var n:=clampi(int(length/.071),5,14)
	var prev:=V
	var along:=X
	for i in n:
		var t:=float(i+1)/n
		var side:=X.rotated(Y,t*6.7+index)
		var next:=Vector3(.022*sin(t*7.3+index),-length*t,.034*sin(t*8.4+index*.619)-t*.108)
		quad("rubber",prev-along*w*.5,prev+along*w*.5,next+side*w*.5,next-side*w*.5,Color("ba8568"))
		quad("rubber",prev+along*w*.5,prev-along*w*.5,next-side*w*.5,next+side*w*.5,Color("ba8568"))
		if index%2==0:
			var shift:=along.cross(Y)*.001
			quad("strip",prev-along*w*.35+shift,prev+along*w*.35+shift,next+side*w*.35+shift,next-side*w*.35+shift,Color("775346"),photo_uv((i*3+index)%16))
		prev=next
		along=side
	finish()

func arm(side:float) -> void:
	var id:="R" if side<0. else "L"
	var joint:=begin("shoulder_"+id,Vector3(.189*side,.551,0.),0.,layer)
	sleeves.append(joint)
	ell("silk",Vector3(.009*side,-.033,0.),Vector3(.079,.089,.081),INK_RED,14,8)
	tube("silk",Vector3(.027*side,-.32,0.),V,.067,INK_RED,17,.081)
	for k in 3:
		var yy:=-.237-k*.031
		ring("silk",Vector3(.023*side,yy,.0),Y,.067,.005,Color("714d32"),14,4)
	var pivot:=begin("elbow_"+id,Vector3(.032*side,-.302,.0),0.,layer)
	elbows.append(pivot)
	tube("silk",Vector3(-.017*side,-.19,.0),Y*.037,.079,INK_RED,14,.061)
	tube("silk",Vector3(-.021*side,-.237,.0),Vector3(-.017*side,-.163,.0),.095,Color("461b19"),14,.075)
	ring("brass",Vector3(-.021*side,-.237,.0),Y,.093,.004,PATINA,14,4)
	tube("linen",Vector3(-.023*side,-.392,0.),-Y*.198,.027,Color("867963"),13,.051)
	for j in 3:
		tube("linen",Vector3(-.024*side+.012*j,-.381,.019),Vector3(-.007*side+.013*j,-.228,.037),.005,BONE,6)
	var hand:=begin("hand_"+id,Vector3(-.023*side,-.377,0.),0.,layer)
	palms.append(hand)
	ell("linen",Vector3(0.,-.052,0.),Vector3(.049,.087,.026),BONE,12,8)
	for i in 5:
		var base:=Vector3((i-1.97)*.022*side,-.102-.006*i,.0)
		var l:float=[.088,.154,.181,.159,.132][i]
		var one:=base+Vector3((i-2.26)*.014*side,-l*.49,.023)
		var two:=one+Vector3((i-2.26)*.004*side,-l*.30,.031)
		var three:=two+Vector3(-.004*side,-l*.16,.033)
		if i==0:
			base+=Y*.072
			one+=Y*.056-X*.027*side
			two+=Y*.039-X*.029*side
			three+=Y*.014-X*.032*side
		tube("linen",base,one,.012,BONE,7,.009)
		tube("linen",one,two,.009,BONE,7,.007)
		tube("leather",two,three,.007,Color("352620"),7,.002)
		ell("linen",one,Vector3.ONE*.011,BONE,6,4)
	finish()
	finish()
	finish()

## Two-link solve in world space. The grip is independent of elbow angle.
func reach_hand(idx:int,target:Vector3,hint:Vector3,grip:Basis)->void:
	var arm:Node3D=sleeves[idx]
	var elbow:Node3D=elbows[idx]
	var hand:Node3D=palms[idx]
	var start_point:=arm.global_position
	var first:=elbow.position.length()
	var second:=hand.position.length()
	var forward:=start_point.direction_to(target)
	var scale_d:=clampf(start_point.distance_to(target),.136,first+second-.005)
	var l:=clampf((first*first+scale_d*scale_d-second*second)/(2.*scale_d),.001,first)
	var height:=sqrt(maxf(.0,first*first-l*l))
	var joint:=start_point+forward*l+hint.slide(forward).normalized()*height
	var goal:=start_point+forward*scale_d
	var one:Basis=Basis(Quaternion(elbow.position.normalized(),start_point.direction_to(joint)))
	arm.global_basis=one
	var two:=Basis(Quaternion(hand.position.normalized(),joint.direction_to(goal)))
	elbow.global_basis=two
	hand.global_basis=grip

func pose(delta:float,speed:float,reach:float,still:=false) -> void:
	age+=delta
	blink=move_toward(blink,0.,delta*3.217)
	stagger=move_toward(stagger,0.,delta*.743)
	load_weight=lerpf(load_weight,reach,1.-exp(-delta*7.36))
	var t:=age
	var q:=.014*sin(t*1.783)+.022*sin(t*4.645)*speed
	var tick:=float(sin(t*6.13)>.871)
	var jerk:=.098*sin(t*36.19)*tick
	var bob:=sin(t*6.771)*speed
	var hungry:=load_weight
	var jolt:=sin(stagger*PI)
	body.position=Vector3(.014*bob,base_height+q-.16*hungry+.06*jolt,.0)
	body.rotation=Vector3(.068+.15*speed+.167*hungry-.59*jolt,.087*bob,.029*sin(t*2.32)+jerk*.33)
	skirt.rotation=Vector3(speed*.073,sin(t*2.6)*.067,.046*bob)
	neck.rotation=Vector3(-.019+.237*hungry,.063*sin(t*2.137),.051*bob)
	head.rotation=Vector3(.049+.102*sin(t*2.682)+jerk*.58-.26*hungry+jolt*.3,jerk+.126*cos(t*1.136),-.19+.161*sin(t*2.278)+jerk+.37*hungry)
	if seated:
		body.position.y=base_height+.009*sin(age*2.427)
		body.rotation=Vector3(.083+.019*sin(t*1.217),.0,.015)
		head.rotation=Vector3(.237+.167*sin(t*1.147),.031*sin(t),-.338+.116*sin(t*1.537))
	if still:
		head.rotation=Vector3(.029,0.,-.379)
	for i in 2:
		var s:float=1. if i==1 else -1.
		var a:=.267*s*bob
		sleeves[i].rotation=Vector3(-.147+a-hungry*(1.04+s*.123)+jolt*.46,.0,s*(.142+.069*sin(1.43*t)+hungry*.406))
		elbows[i].rotation=Vector3(-.182-.241*s-.221*sin(t*2.1)-.419*hungry,-.172*s,-s*.158)
		palms[i].rotation=Vector3(.117+.22*sin(t*3.21+i),s*.327,s*(.18+jerk))
		if seated:
			sleeves[i].rotation=Vector3(.058,.0,.158*s)
			elbows[i].rotation=Vector3(-1.349,.05*s,-s*.357)
			palms[i].rotation=Vector3(.539,s*.814,s*.036)
	for j in tendrils.size():
		var node:=tendrils[j]
		var angle:float=node.get_meta("angle")
		node.rotation.z=angle+sin(t*1.893+j)*(.08+.124*speed)
		node.rotation.x=.126*sin(j+t*2.637)+speed*.612+jolt*.317
	plate.set_shader_parameter("burn",blink)
	plate.set_shader_parameter("hunger",hungry)
	plate.set_shader_parameter("glare",hungry*.467)
