extends "res://scripts/props.gd"

const RAIN=preload("res://shaders/rain.gdshader")
const H:=3.45
const CREAM:=Color("e7dec4")
const WALL:=Color("80aa98")
const WALL_B:=Color("617970")
const SKIRT:=Color("6e4f3d")
const PALE:=Color("b9c3ba")

var gates:Dictionary={}
var curtains:Array=[]
var quiet_cues:Dictionary={}
var spins:Array=[]
var portraits:Array=[]
var lamps_by_room:Dictionary={}
var clock_hour:=11
var clock_minute:=40
var age:=0.
var bolt:=0.
var shutter:=0.
var blackout:=0.
var danger:=0.
var finder:=0.
var hall_cycle:=0
var gust:=0.

func structure()->void:
	var window_mat:=ShaderMaterial.new()
	window_mat.shader=RAIN
	lib.cache["rain"]=window_mat
	begin("Entrance")
	base(-5.4,5.4,0.,7.6,"floor",Color("d5c4aa"))
	for a in [[-5.4,-4.45],[-2.95,.78],[2.86,5.4]]:
		wall(a[0],a[1],0.)
	sidewall(0.,7.6,-5.4)
	sidewall(0.,7.6,5.4)
	wall(-5.4,-4.93,7.6)
	wall(.26,1.23,7.6)
	wall(3.55,5.4,7.6)
	shop_window()
	shutter_gate()
	gateway("lab",Vector3(-3.7,0.,0.),1.5,0.,"lab","cloth",Color("61564a"),true)
	gateway("studio",Vector3(1.82,0.,0.),2.08,0.,"portrait","cloth",Color("941c1b"))
	for px in [-3.02,2.62]:
		brick("walnut",px,H-.121,3.8,.154,.21,7.56,DARK)
	for pz in [1.06,3.84,6.68]:
		brick("walnut",0.,H-.058,pz,10.67,.115,.113,SKIRT)
	pipe_run(Vector3(-5.257,3.162,.1),Vector3(-5.257,3.162,7.44),.018)
	pipe_run(Vector3(-5.257,3.106,.1),Vector3(-5.257,3.106,7.44),.01)
	sag(Vector3(-5.25,3.105,1.43),Vector3(-3.011,3.29,3.1),.44,.008)
	sag(Vector3(-3.011,3.29,3.1),Vector3(2.62,3.22,3.79),.29,.009)
	finish()
	begin("StudioShell")
	base(-2.,5.4,-7.8,0.,"planks",Color("c59c82"))
	wall(-2.,5.4,-7.8,Color("b9ac95"),WALL_B)
	sidewall(-7.8,-4.55,5.4,CREAM,WALL_B)
	sidewall(-2.65,0.,5.4,CREAM,WALL_B)
	sidewall(-4.,0.,-2.,CREAM,WALL_B)
	sidewall(-7.8,-6.08,-2.,CREAM,WALL_B)
	sidewall(-4.57,-4.,-2.,CREAM,WALL_B)
	gateway("records",Vector3(-2.,0.,-5.325),1.51,TAU_4,"records","oak",DARK)
	gateway("mirror",Vector3(5.4,0.,-3.6),1.90,-TAU_4,"","glass",DARK)
	for pz in [-7.21,-4.5,-1.19]:
		brick("walnut",1.7,3.315,pz,7.28,.245,.16,SKIRT)
	for px in [-1.46,.2,2.95,4.91]:
		brick("iron",px,3.159,-3.9,.071,.074,7.68,PATINA)
	pipe_run(Vector3(4.94,3.06,-.19),Vector3(4.94,3.06,-7.55),.018)
	pipe_run(Vector3(-1.48,3.06,-.19),Vector3(-1.48,3.06,-7.55),.018)
	sag(Vector3(-1.48,3.06,-5.3),Vector3(4.94,3.06,-4.19),.35,.008)
	sag(Vector3(-1.48,3.06,-4.7),Vector3(-1.48,3.06,-.19),.256,.009)
	finish()
	begin("LabShell")
	base(-7.6,-2.,-4.,0.,"tile",Color("93918a"))
	wall(-7.6,-5.4,0.,PALE,WALL_B)
	sidewall(-4.,0.,-7.6,PALE,WALL_B)
	wall(-7.6,-6.918,-4.,PALE,WALL_B)
	wall(-5.54,-2.,-4.,PALE,WALL_B)
	gateway("secret",Vector3(-6.229,0.,-4.),1.378,0.,"","oak",WOOD)
	brick("tile",-3.85,1.25,-3.899,3.22,2.45,.039,Color("c3c0ac"))
	brick("tile",-2.121,1.25,-2.,.059,2.45,3.85,Color("c3c0ac"))
	for py in [2.72,2.83,2.92]:
		pipe_run(Vector3(-7.43,py,-3.846),Vector3(-2.17,py,-3.846),.029 if py<2.8 else .017)
		pipe_run(Vector3(-7.43,py,-3.846),Vector3(-7.43,py,-.2),.029 if py<2.8 else .017)
	pipe_run(Vector3(-2.44,0.,-3.732),Vector3(-2.44,2.845,-3.732),.022)
	pipe_run(Vector3(-2.34,0.,-3.732),Vector3(-2.34,2.745,-3.732),.017)
	sag(Vector3(-7.414,2.797,-.428),Vector3(-2.45,2.906,-3.82),.273,.018)
	finish()
	begin("ArchiveShell")
	base(-7.6,-2.,-7.8,-4.,"planks",Color("af9786"))
	wall(-7.6,-2.,-7.8,Color("cdb192"),WALL_B)
	sidewall(-7.8,-4.,-7.6,Color("cdb192"),WALL_B)
	for x in [-6.8,-5.1,-3.4]:
		brick("walnut",x,3.39,-5.91,.135,.12,3.7,DARK)
	finish()
	begin("PassageShell")
	base(5.4,18.6,-4.9,-2.3,"floor",Color("8ba2a0"))
	wall(5.4,18.6,-4.9,Color("b8b09f"),Color("6a7d7c"))
	wall(5.4,18.6,-2.3,Color("b8b09f"),Color("6a7d7c"))
	sidewall(-4.9,-4.55,5.4)
	sidewall(-2.65,-2.3,5.4)
	sidewall(-4.9,-4.39,18.6)
	sidewall(-2.81,-2.3,18.6)
	gateway("home",Vector3(18.6,0.,-3.6),1.58,-TAU_4,"","oak",WOOD)
	for i in 5:
		var xx:=6.7+2.74*i
		brick("walnut",xx,H-.38,-3.6,.18,.76,2.56,DARK)
		for z in [-4.75,-2.45]:
			brick("walnut",xx,1.5,z,.145,3.,.118,SKIRT)
			brick("brass",xx,1.12,z,.155,.052,.129,PATINA)
	pipe_run(Vector3(5.62,2.69,-4.656),Vector3(18.33,2.69,-4.656),.03)
	pipe_run(Vector3(5.62,2.615,-4.656),Vector3(18.33,2.615,-4.656),.018)
	finish()
	begin("BedroomShell")
	base(18.6,25.,-7.,.1,"planks",Color("bd9788"))
	wall(18.6,25.,-7.,Color("bdad8e"),Color("918462"))
	wall(18.6,25.,.1,Color("bdad8e"),Color("918462"))
	sidewall(-7.,-4.90,18.6)
	sidewall(-2.30,.10,18.6)
	sidewall(-7.,.10,25.)
	for px in [19.1,21.8,24.2]:
		brick("walnut",px,H-.121,-3.45,.154,.21,7.01,DARK)
	finish()

func base(x0:float,x1:float,z0:float,z1:float,kind:String,tint:Color)->void:
	var x:=(x0+x1)*.5
	var z:=(z0+z1)*.5
	var w:=x1-x0
	var d:=z1-z0
	brick(kind,x,-.1,z,w,.20,d,tint,true)
	brick("lime",x,H+.072,z,w,.144,d,Color("9f9c87"))

func wall(a:float,b:float,z:float,c:=CREAM,lower:=WALL)->void:
	push(Vector3((a+b)*.5,0,z))
	wall_part(b-a,c,lower)
	pop()

func sidewall(a:float,b:float,x:float,c:=CREAM,lower:=WALL)->void:
	push(Vector3(x,0,(a+b)*.5),TAU_4)
	wall_part(b-a,c,lower)
	pop()

func wall_part(width:float,c:Color,lower:Color)->void:
	box("lime",Y*H*.5,Vector3(width,H,.158),c,false,Vector2(chance(),0.))
	box("enamel",Y*.552,Vector3(width,1.105,.188),lower,false,Vector2(chance(),0.))
	for item in [[.07,.14,.229],[1.107,.057,.22],[3.374,.147,.231],[3.283,.04,.212]]:
		brick("walnut",0.,item[0],0.,width,item[1],item[2],SKIRT)
	brick("brass",0.,1.121,0.,width,.008,.226,PATINA)
	block(Y*H*.5,Vector3(width,H,.203))

func pipe_run(a:Vector3,b:Vector3,r:float) -> void:
	tube("iron",a,b,r,PATINA,9)
	var dir:=a.direction_to(b)
	var n:=int(a.distance_to(b)/1.15)+1
	for i in n:
		var p:=a.lerp(b,(i+.5)/n)
		tube("iron",p-dir*.026,p+dir*.026,r*1.34,DULL,8)

func shop_window() -> void:
	push(Vector3(-2.335,0.,7.6),PI)
	brick("enamel",0.,.323,0.,5.19,.646,.2,WALL)
	brick("walnut",0.,.66,.035,5.26,.074,.37,DARK)
	brick("lime",0.,3.286,0.,5.19,.34,.165,CREAM)
	plane("rain",Vector3(0.,1.896,0.),X*5.188,Y*2.45)
	trim("walnut",Vector3(0.,1.9,.055),5.24,2.52,.091,.182,SKIRT)
	for i in 6:
		brick("walnut",(i-2.5)*.829,1.92,.069,.052,2.402,.117,DARK)
		brick("brass",(i-2.5)*.829,1.92,.131,.017,2.402,.012,PATINA)
	for py in [1.411,2.507]:
		brick("walnut",0.,py,.074,5.084,.06,.12,DARK)
	for i in 10:
		var y:=2.993-i*.117
		push(Vector3(0,y,.158),Vector3(.55+.038*sin(i),0.,i*.0032))
		brick("iron",0.,0.,0.,5.13,.044,.116,Color("6f7066"))
		pop()
	for xx in [-2.12,0.,2.12]:
		tube("cord",Vector3(xx,3.06,.197),Vector3(xx,1.87,.197),.005)
	for row in [["neon",-2.09],["neon2",1.997]]:
		var a:=Vector3(row[1],1.73,.246)
		box("iron",a,Vector3(.46,1.262,.066),INK)
		poster(row[0],a+Z*.038,.44,1.25)
		sag(a+Y*.605,Vector3(row[1]-.38,3.098,.113),.15,.006)
	for px in [-1.679,-1.45,.63,1.22]:
		bottle(Vector3(px,.705,.088),chance(.12,.285),"jade" if px>0 else "wine")
	block(Y*1.72,Vector3(5.18,3.44,.27))
	pop()

func shutter_gate() -> void:
	push(Vector3(2.39,0.,7.6),PI)
	brick("iron",0.,1.684,0.,2.32,3.37,.144,Color("6c7875"),true)
	for i in 26:
		var py:=.123+i*.118
		brick("iron",0.,py,.09,2.29,.024,.052,Color("84817a"))
		brick("iron",0.,py-.019,.09,2.29,.014,.029,INK)
	trim("walnut",Vector3(0.,1.554,.113),2.454,3.18,.109,.19,DARK)
	brick("iron",0.,3.275,.1,2.38,.323,.381,DULL)
	for xx in [-.837,.837]:
		brick("iron",xx,1.49,.117,.084,2.86,.045,DULL)
	draw_handle(Vector3(.852,1.03,.152),.21)
	push(Vector3(.098,1.52,.184),Vector3(0.,.0,-.08))
	brick("walnut",0.,0.,0.,.831,.389,.041,DARK)
	poster("closed",Vector3(0.,0.,.023),.816,.372)
	cord("cord",[Vector3(-.343,.158,-.021),Vector3(.046,.495,-.05),Vector3(.344,.158,-.021)],.006)
	pop()
	mark("exit",Vector3(0.,1.31,.207),.95,2.35)
	pop()

func gateway(id:String,p:Vector3,width:float,rot:float,sign_key:String,style:String,tint:Color,opened:=false) -> void:
	begin("frame_"+id,p,rot)
	var h:=2.34
	brick("lime",0.,(h+H)*.5,0.,width,H-h,.158,CREAM)
	brick("walnut",0.,h,0.,width+.253,.15,.303,DARK)
	brick("walnut",0.,h+.086,0.,width+.322,.057,.342,WOOD)
	brick("walnut",0.,H-.081,0.,width+.015,.16,.232,SKIRT)
	brick("brass",0.,.01,0.,width,.02,.235,PATINA)
	for side:float in [-1.,1.]:
		brick("walnut",side*(width*.5-.024),h*.5,0.,.13,h,.274,DARK)
		brick("walnut",side*(width*.5+.042),h*.5,0.,.049,h,.323,WOOD)
		for side2:float in [-1.,1.]:
			brick("brass",side*(width*.5-.01),h*.5,.14*side2,.014,h,.014,PATINA)
	if sign_key!="":
		framed("@"+sign_key,Vector3(0.,h+.342,.079),.792,.341,-1,.025,DARK,0.)
		if sign_key=="lab":
			brick("iron",0.,h+.689,.128,.394,.08,.12,DULL)
			brick("red",0.,h+.691,.194,.327,.053,.02)
			lamp("lab_sign",Vector3(0.,h+.627,.314),Color("ff1d0d"),1.56,1.92,false,Vector3(0.,h+.216,.035),66.,1.24)
	var collider:=block(Y*1.16,Vector3(width,2.31,.197))
	var leaf:=begin("gate_"+id)
	if style=="cloth":
		for s:float in [-1.,1.]:
			begin(id+("_l" if s<0 else "_r"),Vector3(s*width*.5,0,0))
			curtain(Vector3(-s*width*.25,0,0.),width*.54,2.35,tint,8,0.,false)
			finish()
	elif style=="oak":
		brick("walnut",0.,1.15,0.,width-.131,2.29,.094,tint)
		for side:float in [-1.,1.]:
			push(V,PI if side<0 else 0.)
			for xx:float in [-1.,1.]:
				for row in [[.612,.932],[1.694,1.011]]:
					var center:=Vector3(xx*(width-.294)*.25,row[0],.061)
					trim("walnut",center,(width-.31)*.5,row[1],.048,.04,DARK)
					box("walnut",center-Z*.008,Vector3((width-.57)*.5,row[1]-.13,.028),Color("c59a70"))
			brick("brass",width*.319,1.081,.08,.101,.293,.039,PATINA)
			ell("brass",Vector3(width*.319,1.072,.154),Vector3(.052,.049,.067),WHITE)
			pop()
		if id=="records":
			brick("iron",0.,1.37,.111,.526,.234,.098,DULL)
			for j in 3:
				tube("brass",Vector3((j-1)*.133,1.37,.15),Vector3((j-1)*.133,1.37,.192),.055,WARM,18)
	elif style=="glass":
		brick("walnut",0.,1.157,0.,width-.118,2.296,.064,INK)
		plane("glass",Vector3(0.,1.144,.039),X*1.67,Y*2.22)
		trim("brass",Vector3(0.,1.157,.066),width-.193,2.271,.042,.047,PATINA)
		trim("brass",Vector3(0.,1.157,.071),width-.316,2.133,.014,.043,PATINA)
		for z in [-1.,1.]:
			brick("walnut",z*.816,1.16,.089,.061,2.154,.078,DARK)
	finish()
	if id!="lab":
		mark(id,Vector3(0,1.263,.15),width*.48,2.52)
	gates[id]={"leaf":leaf,"block":collider,"width":width,"style":style,"open":opened,"p":float(opened)}
	finish()
	set_gate(id,opened,true)

func set_gate(id:String,is_open:bool,instant:=false) -> void:
	var gate:Dictionary=gates[id]
	gate.open=is_open
	if instant:
		gate.p=float(is_open)
		set_gate_pose(id,gate)

func set_gate_pose(id:String,g:Dictionary) -> void:
	var k:float=smoothstep(0.,1.,g.p)
	if g.style=="cloth":
		groups[id+"_l"].scale.x=1.-k*.81
		groups[id+"_r"].scale.x=1.-k*.81
	elif g.style=="glass":
		g.leaf.position.y=2.42*k
		g.leaf.visible=k<.995
	else:
		g.leaf.position.x=-k*g.width*.50
		g.leaf.scale.x=maxf(.028,1.-k)
		g.leaf.visible=k<.995
	if g.block.disabled!=(k>.73):
		g.block.disabled=k>.73

func curtain(p:Vector3,w:float,h:float,tint:Color,waves:int,sweep:float=0.,thick:=true) -> void:
	var n:=waves*10
	var rows:=12 if thick else 5
	var grid:Array[PackedVector3Array]=[]
	for j in rows+1:
		var pts:=PackedVector3Array()
		var t:=float(j)/rows
		for i in n+1:
			var f:=float(i)/n
			var a:=f*TAU*waves+.33*sin(f*31.+t*4.)+.23*sin(f*6.+t*7.)
			var x:=(f-.5)*w+sweep*(sin(t*PI*.83)*.23+sin(t*t*PI)*.21)*w
			var z:=(sin(a)+.18*sin(a*2.))*minf(.111,w/waves*.359)*(.88+.29*t)
			var pt:=p+Vector3(x,h-(h-.016)*t+.015*cos(a)*t,.012*cos(a*.5)+z)
			pts.append(pt)
		if j==rows and thick:
			cord("silk",pts,.012,Color("cf9652"),4)
		grid.append(pts)
	smooth_fabric(grid,tint,Vector2(w,h)/.86)

func tick_shell(delta:float,still_clock:=false) -> void:
	age+=delta
	for id in gates:
		var g:Dictionary=gates[id]
		if not is_equal_approx(g.p,float(g.open)):
			g.p=move_toward(g.p,float(g.open),delta*(.69 if id=="mirror" else .97))
			set_gate_pose(id,g)
	if groups.has("pendulum"):
		if not still_clock:
			groups.pendulum.rotation.z=sin(age*PI)*.18
		var m:float=-TAU*clock_minute/60.
		var h:float=-TAU*(clock_hour+clock_minute/60.)/12.
		if not is_zero_approx(angle_difference(groups.minutes.rotation.z,m)):
			groups.minutes.rotation.z=m
		if not is_zero_approx(angle_difference(groups.hours.rotation.z,h)):
			groups.hours.rotation.z=h
	for obj in spins:
		obj[0].rotate_object_local(obj[1],delta*obj[2])
	lib.cache.rain.set_shader_parameter("lightning",bolt)
