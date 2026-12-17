extends "res://scripts/film37/yard_props.gd"
## A short, roofed dogleg buffers the entrance from the open court.
## At the handle the gaps between sheets project onto the three window columns.
const Mounts=preload("res://scripts/film37/mount.gd")
const Plan=preload("res://scripts/film37/floorplan.gd")
const ROOT=Vector3(-32.,0.,31.)
const MAIN=Rect2(-5.978,.349,11.956,5.48)
const LINK=Rect2(-5.424,5.692,1.881,.699)
const HALL=Rect2(-5.817,6.185,5.417,3.124)
const START=Vector3(-1.448,.02,8.274)
const VIEW=Vector3(-4.783,1.351,7.115)
const HANDLE=Vector3(.0,1.036,3.618)
const POSITION=Vector3(.0,1.675,4.681)
const AIM=Vector3(.0,3.882,FRAME_Z+.431)
const EXIT=Vector3(-1.448,1.267,9.241)
const LINE_Z=-.284
const GAP=SPACING*(POSITION.z-LINE_Z)/(POSITION.z-AIM.z)
const LABELS={"out37":"推门回北桥巷","rope37":"摇动晾衣绳","slip37":"看夹在墙上的纸条","slots37":"翻看旧信箱"}
var plan=Plan.new()
var cloth:ShaderMaterial
var elapsed:=.0
var last_quality:=-1
var drift:=.0
var carried:=.0
var swinging:=.0
var ringing:=false

func setting(lib_ref)->void:
	name="LaundryCourt"
	position=ROOT
	start(lib_ref)
	rng.seed=712486
	batch_depth=true
	lib.plain("litpane37",Color("ffdb92"),.0,.746,.738)
	lib.plain("fifth37",Color("a9e1c2"),.0,.516,1.07)
	lib.plain("goldfish37",Color("f5450b"),.0,.426,.28)
	var glass=lib.plain("bowl37",Color("17534594"),.043,.242)
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	cloth=ShaderMaterial.new()
	cloth.shader=preload("res://shaders/washline.gdshader")
	cloth.set_shader_parameter("weave",preload("res://art/surfaces/linen.png"))
	cloth.set_shader_parameter("stains",preload("res://art/surfaces/lime.png"))
	lib.cache["drying37"]=cloth
	# The offline geometry pass has no street or water viewport.
	if not lib.cache.has("pavement"):lib.plain("pavement",STEEL,.24,.57)
	if not Mounts.use_model(self,"courtyard"):
		shell()
		for n in range(1,10):window_unit(n)
		thoroughfare()
		tools()
		lines()
		still_life()
	plan.build(ROOT,[MAIN,LINK,HALL],blocks)

func shell()->void:
	begin("Shallows",V,.0,16)
	plane("pavement",V,X*12.48,-Z*12.08)
	block(Vector3(.0,-.117,1.979),Vector3(12.58,.234,16.1),false)
	finish()
	begin("RearElevation")
	brick("lime",.0,4.431,-6.037,12.66,9.179,.243,Color("90897a"),true)
	brick("tile",.0,.36,-5.911,12.33,.776,.207,Color("3a6159"))
	for j in 4:
		var y:=.242+STEP_Y*j
		brick("lime",.0,y,-5.796,12.39,.183,.47,SHELL)
		brick("iron",.0,y-.091,-5.588,12.39,.043,.051,STEEL)
	for j in 4:
		var x:=(j-1.5)*SPACING
		brick("lime",x,4.131,-5.8,.267,8.412,.331,Color("796851"))
		for i in 22:
			var h:=.063+i*.377
			brick("lime",x,h,-5.624,.261,.01,.019,Color("43312b"))
	for side:float in [-1.,1.]:
		var x:=5.378*side
		tube("iron",X*x-Z*5.573,Y*8.47+X*x-Z*5.573,.096,PINE,18)
		for j in 11:ring("iron",Vector3(x,j*.78+.31,-5.573),Y,.105,.017,RUSTED)
		push(X*6.172*side,-side*TAU_4)
		brick("lime",.0,4.638,.0,12.24,9.482,.287,SHELL,true)
		brick("tile",.0,.717,.182,12.27,1.463,.097,PINE)
		brick("lime",.0,1.48,.197,12.27,.079,.159,Color("cec4a3"))
		for k in 4:
			for j in 3:
				var p:=Vector3(-4.413+k*2.931,1.947+j*2.86,.231)
				box("walnut",p,Vector3(1.697,1.521,.188),DEEP)
				plane("glass" if (k+j)%3!=2 else "porcelain",p+Z*.1,X*1.611,Y*1.42,Color("514737"))
				for s in 7:box("iron",p+Vector3((s-3)*.215,.0,.152),Vector3(.023,1.482,.026),STEEL)
				box("walnut",p+Y*.314+Z*.151,Vector3(1.617,.037,.041),STEEL)
				box("lime",p-Y*.762+Z*.073,Vector3(1.801,.133,.489),SHELL)
		pop()
	for j in 6:
		sag(Vector3(-6.,7.88+j*.127,-3.27-j*.286),Vector3(6.,8.916,4.283-.951*j),1.364+.186*sin(j),.014,"cord",INK)
	# Raised washing channels keep the walkable side of the clothes line clear.
	for j in 7:
		var p:=Vector3((j-3)*1.662,.336,-.238)
		box("lime",p,Vector3(1.643,.629,1.078),Color("6d7369"))
		box("tile",p+Y*.331,Vector3(1.551,.037,.763),Color("30453e"))
		for side:float in [-1.,1.]:
			box("tile",p+Vector3(.0,.392,.474*side),Vector3(1.643,.153,.129),PINE)
			box("lime",p+Vector3(.79*side,.393,.0),Vector3(.077,.154,.944),SHELL)
		tube("iron",p+Vector3(.613,.368,-.339),p+Vector3(.613,.824,-.339),.024,STEEL)
		tube("brass",p+Vector3(.613,.824,-.339),p+Vector3(.613,.824,.037),.026,PATINA)
		tube("brass",p+Vector3(.613,.851,.037),p+Vector3(.613,.756,.037),.031,PATINA)
	block(Vector3(.0,.948,-.213),Vector3(12.099,1.886,1.113))
	lamp("skylight",Vector3(.161,8.662,-.937),Color("84b2c9"),5.94,14.97,true,Vector3(-1.,.0,1.3),62.,.34)
	lamp("fog",Vector3(-2.936,3.571,-3.618),Color("fac38e"),1.869,5.845,false,null,45.,.73)
	lamp("beacon",Vector3(.0,3.845,-4.289),Color("baffdf"),.0,6.187,false)
	finish()

func thoroughfare()->void:
	begin("Lintel")
	brick("tile",-3.163,-.048,7.581,6.22,.093,3.86,Color("686059"))
	for h in [1.418,2.587]:
		brick("lime",-3.088,h-.021,9.39,5.977,.039,.161,SHELL)
	brick("lime",-3.086,1.456,9.45,5.819,3.068,.288,MILK,true)
	brick("lime",-5.977,1.456,7.774,.321,3.068,3.458,MILK,true)
	brick("lime",-.281,1.456,7.737,.232,3.068,3.434,SHELL,true)
	brick("planks",-3.069,3.012,7.57,6.153,.195,3.721,DARK)
	for j in 8:
		brick("walnut",-5.902+.776*j,2.844,7.582,.116,.172,3.23,DARK)
		brick("tile",-5.762+.711*j,.654,9.237,.708,1.306,.121,PINE)
	brick("lime",-5.761,2.079,6.029,.67,4.29,.36,SHELL,true)
	brick("lime",1.364,2.079,6.029,9.819,4.29,.36,SHELL,true)
	brick("lime",-4.473,3.407,6.029,2.217,1.555,.36,SHELL)
	brick("walnut",-4.473,2.592,6.028,2.156,.171,.543,DEEP)
	for x in [-5.447,-3.524]:brick("walnut",x,1.32,6.021,.119,2.677,.553,PINE)
	brick("lime",.0,6.746,6.102,12.494,5.132,.39,Color("73776e"))
	push(Vector3(1.311,.0,5.846),PI)
	brick("tile",.0,.733,.022,9.608,1.477,.093,Color("304f4e"))
	for j in 4:
		brick("walnut",-3.341+2.238*j,1.792,.098,1.85,1.563,.116,DEEP)
		brick("glass",-3.341+2.238*j,1.792,.167,1.773,1.476,.025)
		for k in 5:brick("iron",-3.341+2.238*j+(k-2)*.33,1.77,.218,.024,1.529,.018,STEEL)
	brick("iron",.0,3.27,.371,9.881,.093,.997,PINE)
	panel_sign(Vector3(.0,2.953,.151),.0,"惠 民 洗 染 店",3.14,.532,MILK,PINE)
	pop()
	push(Vector3(-1.448,.0,9.236),PI)
	brick("walnut",.0,1.224,.054,1.721,2.45,.143,DEEP)
	for i in 2:
		var side:=float(i*2-1)
		brick("planks",.396*side,1.157,.15,.774,2.232,.073,PINE)
		brick("glass",.396*side,1.711,.199,.657,.793,.041)
		for j in 4:brick("iron",.396*side+(j-1.5)*.141,1.711,.242,.026,.778,.035,STEEL)
		brick("brass",.138*side,1.063,.223,.051,.33,.057,PATINA)
	panel_sign(Vector3(.0,2.464,.169),.0,"北 桥 巷",1.078,.289,MILK,PINE)
	mark("out37",Vector3(.0,1.331,.251),.981,2.568)
	pop()
	panel_sign(Vector3(-2.244,1.843,6.256),.0,"晾衣院　←",1.356,.414,CROSS)
	poster("alley_notice",Vector3(-1.173,1.673,6.217),.485,.671,.0,Color("c9c2a5"))
	poster("alley_mark",Vector3(-5.793,1.466,7.442),.766,.767,TAU_4)
	ceiling_lamp(Vector3(-4.349,2.933,7.272),.377,true,DEEP)
	lamp("passage",Vector3(-4.351,2.333,7.227),Color("ffc079"),1.87,4.993,true)
	brick("ice",-1.437,2.719,8.742,.756,.031,.065)
	lamp("return",Vector3(-1.437,2.513,8.761),Color("92dfcb"),1.03,3.584,false)
	# A bank of nine letter slots. One still has a folded strip under its lip.
	push(Vector3(-4.147,1.431,9.065),PI)
	brick("walnut",.0,.0,-.085,1.823,1.132,.288,DARK)
	for j in 9:
		var p:=Vector3((j%3-1)*.581,(1-j/3)*.352,.087)
		box("enamel",p,Vector3(.564,.347,.04),PINE if j!=4 else RUSTED)
		box("inside",p+Y*.076+Z*.031,Vector3(.403,.029,.016))
		box("iron",p+Y*.099+Z*.044,Vector3(.442,.024,.077),STEEL)
		disc("brass",p+Vector3(.203,-.051,.026),Z,.022,PATINA)
		if j!=4:text3d(str(j+1),p-Y*.054+Z*.026,.102,MILK,SANS)
		box("brass",p+Vector3(-.184,-.071,.029),Vector3(.064,.04,.01),PATINA)
	brick("paper",.0,.031,.197,.314,.157,.017,MILK)
	mark("slots37",Z*.264,.802,2.238)
	pop()
	lamp("slot",Vector3(-4.047,1.867,8.524),Color("ffc789"),.545,1.87,false)
	finish()

func tools()->void:
	begin("CrankPost",HANDLE)
	brick("iron",.0,-.551,-.163,.317,1.096,.329,STEEL)
	brick("lime",.0,-.976,-.163,.631,.147,.626,SHELL)
	brick("iron",.0,.014,-.161,.524,.394,.354,PINE)
	for e:float in [-1.,1.]:
		tube("iron",X*.192*e-Z*.171,Vector3(e*.212,.237,-.176),.025,STEEL)
		sag(Vector3(e*.212,.237,-.176),Vector3(e*5.91,4.776,LINE_Z),.311,.011,"cord",INK,24)
		ring("brass",Vector3(.179*e,.044,.061),Z,.022,.004,WARM)
	panel_sign(Vector3(.0,-.473,.038),.0,"收　衣",.411,.182,NIGHT,MILK)
	block(Vector3(.0,-.446,-.153),Vector3(.616,1.19,.831))
	mark("rope37",Vector3(.0,.0,.126),.59,2.46)
	tube("iron",V,Z*.142,.051,STEEL,22)
	begin("Wheel",Z*.156)
	ring("paint",V,Z,.312,.021,APPLE,38,7)
	for j in 5:beam("paint",V,X.rotated(Z,j*TAU/5.)*.309,.034,.028,APPLE)
	tube("brass",-Z*.026,Z*.047,.067,PATINA,19)
	tube("walnut",X*.27,X*.27+Z*.178,.034,WOOD,16)
	ell("brass",X*.27+Z*.179,Vector3.ONE*.035,WARM)
	finish()
	# The cracked green shade is visible as soon as the corner is turned.
	var pole:=Vector3(1.053,-1.036,-.212)
	tube("iron",pole,pole+Y*2.641,.047,PINE)
	tube("iron",pole+Y*2.641,pole+Y*2.641-X*.653,.046,PINE)
	ceiling_lamp(pole+Y*2.641-X*.653,.143,true,PINE)
	lamp("crank",Vector3(.427,1.21,-.231),Color("ffb45a"),2.123,4.064,true,Vector3(.0,-.597,.22),59.)
	block(pole+Y*1.24,Vector3(.154,2.489,.154))
	var card:=Vector3(1.054,.428,-.124)
	box("walnut",card,Vector3(.607,.571,.044),DEEP)
	box("paper",card+Z*.029,Vector3(.545,.487,.021),MILK)
	text3d("永 安",card+Y*.104+Z*.042,.111,CROSS)
	text3d("71 · ? ? ? ?",card-Y*.046+Z*.042,.073,NIGHT)
	text3d("宁宁",card+Vector3(.159,-.148,.042),.048,INK)
	mark("slip37",card+Z*.054,.343,2.31)
	finish()

func lines()->void:
	begin("Hoist")
	for side:float in [-1.,1.]:
		var at:=Vector3(5.817*side,4.696,LINE_Z)
		tube("iron",at,at-Y*4.665,.059,PINE)
		ring("brass",at,Z,.153,.024,PATINA)
		tube("iron",at-Z*.171,at+Z*.12,.039,STEEL)
	sag(Vector3(-5.847,4.816,LINE_Z),Vector3(5.847,4.816,LINE_Z),.052,.011,"cord")
	tube("cord",Vector3(-5.853,4.546,LINE_Z),Vector3(5.853,4.546,LINE_Z),.016,INK)
	for i in [-2,-1,1,2]:
		var tint:Color=[Color("b59773"),Color("e2d3ae"),Color("bbd0c7"),Color("aaa899")][i+2 if i<0 else i+1]
		begin("Sheet"+str(i),Vector3(i*GAP,4.52,LINE_Z))
		for pegs in [-1.,1.]:
			box("walnut",Vector3(.609*pegs,-.011,.008),Vector3(.039,.147,.044),WOOD)
			box("brass",Vector3(.609*pegs,.013,.042),Vector3(.043,.025,.012),PATINA)
		var edge:=PackedVector3Array()
		var n:=34
		var m:=22
		for row in m+1:
			var t:=float(row)/m
			var strip:=PackedVector3Array()
			for col in n+1:
				var u:=float(col)/n
				var sag_y:=.052*sin(PI*u)+t*.024*sin(2.*u*PI+i)
				var left:=(u-.5)*(GAP-.058)
				var y:=-3.296*t-sag_y
				strip.append(Vector3(left,y,.022*sin(8.*u+i*.691)*t))
				if col>0 and row>0:
					quad("drying37",edge[col-1],edge[col],strip[col],strip[col-1],tint,Rect2(u-1./n,t-1./m,1./n,1./m))
			edge=strip
		finish()
	finish()

func still_life()->void:
	begin("Drains")
	for j in 22:
		var p:=Vector3(-5.666+j*.53,.011,1.131)
		box("iron",p,Vector3(.493,.012,.207),STEEL)
		for k in 7:
			box("inside",p+X*(k-3)*.064+Y*.009,Vector3(.036,.006,.172))
	for j in 4:
		var p:=Vector3(-5.372+.112*cos(j*3.1),.0,1.447+j*.667)
		var h:=.421+.083*cos(j)
		tube("enamel",p,p+Y*h,.225,CERAMIC if j%2==0 else PINE,18,.291)
		ring("iron",p+Y*h,Y,.289,.016,STEEL)
		disc("glass",p+Y*(h+.002),Y,.271)
		block(p+Y*.22,Vector3(.586,.44,.573))
	for j in 7:
		var a:float=j%3
		var b:=floorf(float(j)/3.)
		var p:=Vector3(5.372,.241+b*.494,1.348+a*.79)
		push(p,.08*cos(j))
		box("planks",V,Vector3(.831,.464,.755),DARK,true)
		for x:float in [-.341,.341]:
			box("iron",X*x,Vector3(.024,.482,.764),STEEL)
			box("iron",Z*x,Vector3(.847,.482,.024),STEEL)
		pop()
	bench(Vector3(3.942,.0,5.259),PI,3)
	plant(Vector3(-5.422,.0,5.385),1.131,17)
	block(Vector3(-5.422,.339,5.385),Vector3(.631,.674,.623))
	for j in 29:
		var p:=Vector3(chance(-5.691,5.691),.015,chance(.631,5.506))
		push(p,chance(-PI,PI))
		tri("silk",V,X*.088,-Z*.043,Color("ac7743") if j%3 else PINE)
		pop()
	finish()

func align(at:float)->void:
	drift=at
	for i in [-2,-1,1,2]:
		groups["Sheet"+str(i)].position.x=(i+drift)*GAP
	groups.Wheel.rotation.z=-drift*TAU*.794

func update(dt:float,position_index:int,reduced:bool,detail:int)->void:
	if last_quality!=detail:
		last_quality=detail
		for l in lamps:l.shadow_enabled=l.get_meta("shadow") and (detail>1 or (detail>0 and l.name=="crank"))
	elapsed+=dt
	var old:=drift
	align(move_toward(drift,position_index,dt*(1.36 if reduced else 2.24)))
	var velocity:float=(drift-old)/maxf(dt,.001)
	carried=lerpf(carried,velocity*(.151 if reduced else .419),1.-exp(-6.*dt))
	cloth.set_shader_parameter("pull",carried)
	cloth.set_shader_parameter("wind",.32 if reduced else 1.)
	cloth.set_shader_parameter("age",elapsed)
	groups.Spinner.rotation.z=elapsed*1.04-.618*sin(elapsed*1.393)
	groups.Swimmer.position.x=.069*cos(1.129*elapsed)
	groups.Swimmer.rotation.y=.59*sin(2.156*elapsed)
	groups.Swimmer.rotation.z=.159*cos(2.49*elapsed)
	groups.GreenSleeve.rotation.z=.059*sin(2.314*elapsed)
	groups.GreenSleeve.rotation.y=.339*sin(1.637*elapsed)
	if ringing:swinging+=dt
	else:swinging=.0
	groups.FifthPane.visible=ringing
	groups.LooseReceiver.rotation.z=sin(swinging*3.36)*(.04+.431*exp(-.371*swinging))*(.37 if reduced else 1.)
	groups.LooseReceiver.rotation.y=sin(swinging*1.89)*.291
	fixtures.beacon.light_energy=(1.643+.21*sin(6.47*swinging)) if ringing else .0

func weather(lane,inside:bool)->void:
	if not lane.rain_node:return
	if inside:
		lane.rain_node.global_position=ROOT-Z*5.897
		lane.rain_node.scale=Vector3(.403,1.,1.49)
	else:lane.rain_node.transform=Transform3D.IDENTITY
