extends "res://scripts/film37/foyer.gd"
## The types of surfaces matter here. Walls are strips of wallpaper backed
## by a silver plate. At the end each strip can unwind from its own seam.
const ROOT=Vector3(30.,.0,27.)
const BOUNDS=Rect2(-7.4,-6.78,14.8,13.6)
const START=Vector3(-.537,.015,5.626)
const VIEW=Vector3(-4.481,1.308,-3.49)
const BOWL=Vector3(-4.467,.931,-3.147)
const CLASS=Vector3(3.149,.765,-4.552)
const SOFA=Vector3(3.891,.0,1.627)
const TABLE=Vector3(-3.39,.0,1.924)
const WATCH=Vector3(-2.746,.876,2.201)
const MANTEL=Vector3(7.129,1.245,1.673)
const FAUCET=Vector3(-2.491,1.201,-6.201)
const CHAIRS=[Vector3(-4.469,.0,-3.641),Vector3(3.141,.0,-4.917),SOFA]
const DOORS=[-4.234,.323,4.873]
const LEAF=Color("4c7165")
const MAPLE=Color("a46c43")
const CLOVER=Color("7a5036")
const WASH=Color("a8ac8c")
const SMOKE=Color("ddd2ae")
const MOSS=Color("32453e")
const CHERRY=Color("b84727")
const PLASTER=Color("efd6ab")
const NIGHT=Color("74c4ed")
const LINING=Color("809078")
const H=3.28
const FLOWERS=[6,7,5]
var lining:ShaderMaterial
var city:ShaderMaterial
var tv:ShaderMaterial
var water:ShaderMaterial
var pane:ShaderMaterial
var hatch:CollisionShape3D
var material_keys:Array[String]=[]

func shader_for(label:String,shader:Shader)->ShaderMaterial:
	var fx:=ShaderMaterial.new()
	fx.shader=shader
	lib.cache[label]=fx
	material_keys.append(label)
	return fx

func bind_surfaces()->void:
	lining=shader_for("brocade",preload("res://shaders/brocade.gdshader"))
	city=shader_for("horizon",preload("res://shaders/pool_window.gdshader"))
	tv=shader_for("paper_boat",preload("res://shaders/paper_boat.gdshader"))
	water=shader_for("wash_basin",preload("res://shaders/wash_basin.gdshader"))
	pane=shader_for("frame_pane",preload("res://shaders/frame_pane.gdshader"))

func foundation()->void:
	begin("UnderFloor")
	brick("planks",.0,-.092,.02,14.986,.18,13.728,Color("c08559"))
	brick("tile",-3.912,-.058,-4.16,6.989,.118,5.218,Color("d1c7ad"))
	block(Vector3(.0,-.121,.02),Vector3(15.,.242,13.81))
	brick("lime",.0,H+.087,.02,15.,.174,13.824,PLASTER,true)
	for z:float in [-6.872,6.913]:
		brick("lime",.0,1.64,z,15.18,H,.185,LINING,true)
	for x:float in [-7.49,7.49]:
		brick("lime",x,1.64,.0,.18,H,13.99,LINING,true)
	for gap in [[-7.4,-6.514],[-2.861,1.711],[3.156,7.4]]:
		brick("lime",(gap[0]+gap[1])*.5,1.64,-1.54,gap[1]-gap[0],H,.186,SMOKE,true)
	brick("lime",-.436,1.64,-4.157,.202,H,5.24,SMOKE,true)
	for span in [[-4.6875,3.653],[2.433,1.445]]:
		brick("walnut",span[0],2.882,-1.54,span[1],.798,.236,DARK,true)
		for dz:float in [-.131,.131]:
			brick("lime",span[0],2.93,-1.54+dz,span[1],.68,.028,SMOKE)
		for s:float in [-1.,1.]:
			brick("walnut",span[0]+s*(span[1]*.5+.018),1.27,-1.54,.151,2.54,.294,MAPLE,true)
			for dz:float in [-.159,.159]:
				brick("walnut",span[0]+s*(span[1]*.5+.045),1.27,-1.54+dz,.036,2.54,.038,CLOVER)
		brick("walnut",span[0],2.496,-1.54,span[1]+.246,.133,.321,MAPLE)
		brick("walnut",span[0],.014,-1.54,span[1],.028,.274,CLOVER)
	finish()
	begin("Living")
	dress_wall(Vector3(-7.39,.0,2.665),TAU_4,8.287)
	dress_wall(Vector3(7.39,.0,2.665),-TAU_4,8.287)
	dress_wall(Vector3(.0,.0,6.803),PI,14.84)
	dress_wall(Vector3(-.575,.0,-1.421),.0,4.482)
	dress_wall(Vector3(5.281,.0,-1.421),.0,4.11)
	dress_wall(Vector3(-6.953,.0,-1.421),.0,.762)
	finish()

func dress_wall(p:Vector3,angle:float,w:float,hue:=LEAF,cover:=WHITE)->void:
	push(p,angle)
	brick("enamel",.0,.51,.014,w,1.022,.032,hue)
	brick("paper",.0,2.092,.018,w,2.154,.032,Color("989887"))
	for leg in [[.086,.165,.062],[.17,.039,.078],[1.001,.135,.071],[1.086,.031,.092],[3.19,.18,.123],[3.063,.062,.084]]:
		brick("walnut",.0,leg[0],leg[2]*.5,w,leg[1],leg[2],MAPLE if leg[0]<2. else DARK)
	var n:=ceili(w/.499)
	var width:=w/n
	for k in n:
		var px:=k*width-w*.5
		brick("enamel",px,.575,.041,.031,.823,.026,hue.darkened(.21))
		brick("brass",px,1.031,.079,.017,.016,.005,PATINA)
		# The strips have separate vertices, even at shared edges.
		var depth:=.041+.003*(k%2)
		for row in 35:
			var a:=float(row)/35.
			var b:=float(row+1)/35.
			var top:=Vector3(px,3.102-2.047*a,depth)
			var bottom:=Vector3(px,3.102-2.047*b,depth)
			quad("brocade",top,top+X*width,bottom+X*width,bottom,cover,Rect2(float(k)+.003,a,.994,b-a))
	pop()

func back_rooms()->void:
	begin("Private")
	dress_wall(Vector3(3.497,.0,-6.778),.0,7.796,Color("819682"),Color("fff1d9"))
	dress_wall(Vector3(7.382,.0,-4.179),-TAU_4,5.128,LINING,Color("ffdfdf"))
	dress_wall(Vector3(-.325,.0,-4.165),TAU_4,5.101,LINING,Color("ffdfdf"))
	dress_wall(Vector3(.639,.0,-1.647),PI,1.927,LINING)
	dress_wall(Vector3(5.308,.0,-1.647),PI,4.096,LINING)
	for side in [[-3.914,-6.752,.0,6.915],[-7.367,-4.178,TAU_4,5.168],[-.554,-4.178,-TAU_4,5.168],[-1.69,-1.663,PI,2.214]]:
		push(Vector3(side[0],.0,side[1]),side[2])
		brick("lime",.0,2.643,.0,side[3],1.274,.031,PLASTER)
		brick("tile",.0,1.027,.0,side[3],2.066,.042,Color("81a599"))
		brick("enamel",.0,2.087,.017,side[3],.053,.05,Color("36564b"))
		brick("enamel",.0,.081,.013,side[3],.161,.061,DEEP)
		pop()
	push(Vector3(2.435,.0,-1.54))
	begin("Nursery")
	door_skin(1.395,2.408,Color("618580"))
	brick("walnut",.0,1.614,.056,.685,.341,.067,WOOD)
	brick("paper",.0,1.614,.097,.613,.267,.018,PLASTER)
	text3d("宁宁的房间",Vector3(.0,1.609,.111),.094,INK)
	mark("flat_room",Vector3(.0,1.424,.179),.641,2.47)
	hatch=block(Y*1.201,Vector3(1.431,2.42,.106))
	finish()
	pop()
	finish()
	begin("AllWindows")
	window(Vector3(-7.299,.0,2.174),TAU_4,3.747,Color("ad6239"),true)
	window(Vector3(-3.628,.0,-6.68),.0,3.739,Color("b56538"),false)
	window(Vector3(3.557,.0,-6.692),.0,3.613,Color("c4764c"),true)
	window(Vector3(7.279,.0,4.416),-TAU_4,2.643,Color("417e73"),true)
	finish()

func window(p:Vector3,rot:float,width:float,shade:Color,curtains:bool)->void:
	push(p,rot)
	var mid:=Y*1.926
	brick("walnut",.0,1.926,.0,width+.221,1.98,.091,DARK)
	plane("horizon",mid+Z*.054,X*width,Y*1.817)
	trim("enamel",mid+Z*.097,width+.121,1.891,.062,.148,SMOKE)
	for s:float in [-1.,.0,1.]:
		brick("enamel",s*width*.25,1.926,.09,.059,1.816,.082,SMOKE)
	brick("walnut",.0,.939,.151,width+.288,.091,.412,MAPLE)
	brick("enamel",.0,2.397,.102,width,.051,.082,SMOKE)
	brick("iron",.0,3.017,.184,width+.514,.033,.042,PATINA)
	for s:float in [-1.,1.]:
		ell("brass",Vector3((width*.5+.274)*s,3.017,.184),Vector3.ONE*.064,WARM)
		if not curtains:continue
		var rows:Array[PackedVector3Array]=[]
		for j in 25:
			var row:=PackedVector3Array()
			var v:=j/24.
			for i in 34:
				var u:=i/33.
				var r:=.119+.068*cos(u*TAU*7.+2.1*sin(v*4.1))
				var off:=.256+u*(.794+.14*v-.539*sin(v*2.878))+.086*sin(v*3.)
				if s<.0:off=.256+(1.-u)*(.794+.14*v-.539*sin(v*2.878))+.086*sin(v*3.)
				row.append(Vector3((width*.5-.936+off)*s,2.995-v*2.815+.016*cos(u*25.31*v),.239+r))
			rows.append(row)
		smooth_fabric(rows,shade,Vector2(.973,2.13))
		cord("linen",rows[22],.014,WARM,7)
		cord("linen",rows[23],.0073,WARM,7)
		cord("silk",rows[14],.027,Color("c89157"),9)
	pop()

func door_skin(w:float,h:float,tone:Color)->void:
	brick("walnut",.0,h*.5,.0,w,h,.092,tone)
	for s:float in [-1.,1.]:
		push(V,.0 if s>0 else PI)
		for panel in [[.461,.657],[1.572,1.282]]:
			trim("walnut",Y*panel[0]+Z*.058,w-.263,panel[1],.053,.081,tone.lightened(.093))
			trim("walnut",Y*panel[0]+Z*.068,w-.396,panel[1]-.137,.015,.043,tone.darkened(.21))
		var latch:=Vector3(w*.5-.146,1.073,.075)
		brick("brass",latch.x,latch.y,latch.z,.081,.323,.073,PATINA)
		tube("brass",latch,latch+Z*.125,.032,WARM)
		ell("brass",latch+Z*.147,Vector3.ONE*.057,WARM,15,11)
		pop()

func three_doors()->void:
	for i in 3:
		begin("Door"+str(i),Vector3(DOORS[i],.0,6.651),PI)
		door_skin(1.275,2.463,Color("87442a"))
		trim("walnut",Y*1.247,1.486,2.645,.106,.306,MAPLE)
		brick("brass",.0,2.169,.123,.295,.142,.011,WARM)
		text3d("3 0 1",Vector3(.0,2.169,.139),.078,INK)
		var mirror:=Vector3(.0,1.533,.13)
		disc("glass",mirror,Z,.335,WHITE,42)
		ring("walnut",mirror,Z,.359,.034,DARK,41,7)
		ring("brass",mirror+Z*.003,Z,.327,.0075,WARM,42)
		mark("exit37_"+str(i),mirror+Z*.086,.661,2.369)
		begin("Pin"+str(i),mirror+Z*.013,.0,2)
		flower(FLOWERS[i],.239,i==2)
		finish()
		finish()
		if i!=1:groups["Door"+str(i)].hide()
