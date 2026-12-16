extends "res://scripts/film37/ward_props.gd"
## County hospital, third ward. A separate physical set beyond the shop.
const ROOT=Vector3(0.,0.,33.)
const START=Vector3(.31,.017,7.341)
const VIEW=Vector3(-.277,1.442,-5.124)
const STATION=Vector3(2.97,1.263,-8.057)
const DESK=Vector3(3.022,.0,-8.149)
const CORRIDOR=Rect2(-1.89,-11.89,3.78,20.47)
const ROOM=Rect2(-7.83,-5.91,6.34,7.43)
const NURSE=Rect2(1.63,-11.88,5.67,6.14)
const LABELS={"roster37":"查看住院登记板","bed37":"查看十七床的白花","empty0":"查看十六床","empty2":"查看十八床","jack37":"护士站　·　接线台","ward_note":"查看值班簿"}
var time:=.0
var fade:=.0
var emergency:=false
var sweep:=.0
var quality:=2
var lost:Node3D
var scare_done:=false
const Mounts=preload("res://scripts/film37/mount.gd")

func scenery(library)->void:
	name="No3Ward"
	position=ROOT
	start(library)
	rng.seed=9172026
	batch_depth=true
	lib.plain("clinic",Color("6ed7b6"),.0,.34,1.713)
	lib.plain("window37",Color("376580"),.0,.64,.432)
	lib.plain("bedlamp",Color("e6ae6c"),.0,.51,1.63)
	if Mounts.use_model(self,"ward"):return
	hall()
	room_three()
	nurse_desk()

func build_ward(library,detail:int)->void:
	scenery(library)
	quality_lamps(detail)
	lost=preload("res://scripts/figure.gd").new()
	add_child(lost)
	lost.build(library,1,true)
	lost.position=Vector3(1.43,.026,-.487)
	lost.rotation.y=-TAU_4
	lamp("visitor",Vector3(.83,2.162,-.345),Color("8db5ac"),.662,1.977,false,lost.position+Y*1.111,42.)
	lost.hide()
	hide()

func quality_lamps(detail:int)->void:
	quality=detail
	for l in lamps:
		l.shadow_enabled=l.get_meta("shadow") and (detail>=2 or (detail==1 and str(l.name) in ["strip1","station","late_sun","bed37"]))

func foundation(rec:Rect2)->void:
	var x:=rec.get_center().x
	var z:=rec.get_center().y
	var width:=rec.size.x
	var depth:=rec.size.y
	brick("tile",x,-.091,z,width,.181,depth,Color("c0beac"))
	block(Vector3(x,-.135,z),Vector3(width,.27,depth))
	brick("lime",x,3.38,z,width,.125,depth,Color("8a897d"))
	for side:float in [-1.,1.]:
		brick("enamel",x+(width*.5-.211)*side,.001,z,.187,.004,depth,TILE)
		brick("enamel",x+(width*.5-.334)*side,.001,z,.019,.004,depth,DEEP)
	for k in ceili(depth/2.5):
		var zz:=rec.position.y+2.5*k
		brick("lime",x,3.232,zz,width,.161,.107,Color("aaa792"))
	for k in 66:
		var center:=Vector3(x+chance(-.45,.45)*width,.003,z+chance(-.49,.49)*depth)
		push(center,chance(-.31,.31))
		plane("lime",V,X*chance(.008,.044),-Z*chance(.016,.061),Color("766d59"))
		pop()

func hall()->void:
	begin("Wards")
	foundation(Rect2(-1.89,-11.92,3.78,20.58))
	for j in [[8.66,7.01],[5.552,.876],[-.836,-6.354],[-7.808,-11.918]]:
		border(Vector3(-1.826,0.,j[0]),Vector3(-1.826,0.,j[1]))
	for j in [[-5.78,-3.83],[-2.37,2.119],[3.57,8.66]]:
		border(Vector3(1.826,0.,j[0]),Vector3(1.826,0.,j[1]))
	border(Vector3(-1.826,.0,-11.901),Vector3(1.826,.0,-11.901),3.32,false)
	border(Vector3(1.826,.0,8.608),Vector3(-1.826,.0,8.608),3.32,false)
	ward_gate(Vector3(-1.826,0.,6.28),TAU_4,"01 病房",false)
	ward_gate(Vector3(-1.826,0.,.018),TAU_4,"03 病房",true,1.71)
	ward_gate(Vector3(-1.826,0.,-7.081),TAU_4,"05 病房",false)
	ward_gate(Vector3(1.826,0.,2.849),-TAU_4,"02 病房",false)
	ward_gate(Vector3(1.826,0.,-3.101),-TAU_4,"04 病房",false)
	# The printed schedule catches the last warm light left on this side.
	push(Vector3(-1.726,1.896,3.62),TAU_4)
	brick("walnut",.0,.0,.0,1.94,1.147,.07,DARK)
	brick("enamel",.0,.0,.04,1.801,1.003,.013,Color("21483b"))
	trim("brass",Z*.058,1.843,1.047,.014,.006,WARM)
	text3d("住  院  部     值  班  表",Vector3(.0,.342,.067),.134,MILK,SANS)
	for i in 4:
		push(Vector3(-.631+.421*i,-.119,.057),Vector3(.0,.0,.028*sin(1.73*i)))
		brick("paper",.0,.0,.0,.38,.658,.004,Color("f4deb8"))
		disc("paint",Vector3(.0,.299,.005),Z,.014,CLOTH)
		text3d(["一病区","二病区","三病区","门诊部"][i],Vector3(.0,.213,.006),.049,CROSS)
		for j in 7:
			brick("paint",.0,.147-j*.056,.004,.315,.002,.002,Color("977b56"))
			brick("paint",-.066,.117-j*.056,.004,.065+.058*cos(i+j),.012,.001,DULL)
		pop()
	mark("roster37",Z*.106,.792,2.91)
	pop()
	bench(Vector3(-1.448,.0,3.722),TAU_4,4)
	bench(Vector3(1.447,.0,-.496),-TAU_4,5)
	bench(Vector3(1.425,.0,5.938),-TAU_4,4)
	paper_stack(Vector3(1.388,.503,5.468),8,.179,.213,.294,"calendar")
	plant(Vector3(-1.359,.0,1.59),1.618,21)
	plant(Vector3(1.316,.0,-5.059),1.881,15)
	# Overhead wayfinding, exposed pipes and ceiling lamps.
	for k in 3:
		var x:=1.175+k*.173
		tube("iron",Vector3(x,3.045,-11.885),Vector3(x,3.045,8.633),.043 if k==0 else .029,Color("879573"),12)
		for j in 9:
			ring("iron",Vector3(x,3.045,8.-j*2.38),Z,.046,.009,DULL)
	for j in 6:
		var at:=Vector3(.0,3.112,7.811-3.51*j)
		ceiling_strip(at,"strip"+str(j),j in [2,4])
	for row in [[4.793,"←  住院部   /   三病区"],[-1.513,"值班室   护士站  →"],[-8.17,"急诊值班　→"]]:
		var z:float=row[0]
		for side:float in [-1.,1.]:
			tube("iron",Vector3(side*.648,3.342,z),Vector3(side*.648,2.641,z),.013,DULL)
		panel_sign(Vector3(.0,2.61,z),.0,row[1],1.826,.382,MILK,DEEP)
		panel_sign(Vector3(.0,2.61,z-.047),PI,"病房　 /　 出口  →",1.826,.381,MILK,DEEP)
		brick("clinic",.0,2.414,z,1.784,.018,.049)
	for i in 3:
		var x:float=(i-1)*.878
		push(Vector3(x,1.859,-11.851))
		brick("window37",.0,.0,.0,.84,2.72,.031)
		for j in 6:
			brick("iron",.0,-1.281+j*.501,.036,.879,.032,.044,DULL)
		brick("iron",.0,.0,.039,.029,2.59,.021,DULL)
		pop()
	panel_sign(Vector3(-1.684,1.873,-3.183),TAU_4,"静",.543,.564,CROSS)
	panel_sign(Vector3(1.664,1.934,.465),-TAU_4,"请 勿 吸 烟",1.042,.339,CROSS)
	for sign_x:float in [-1.,1.]:
		var x:=sign_x*1.503
		for z in [1.496,-4.94]:
			var y:=2.364
			brick("enamel",x,y,z,.561,.266,.047,MILK)
			brick("jade",x,y,z+.031,.487,.191,.011)
			text3d("病 房",Vector3(x,y,z+.038),.12,MILK,SANS)
			brick("paint",x,y,z-.038,.472,.156,.006,TILE)
	# Waiting area's old cart, empty and abandoned under the skylight.
	trolley(Vector3(-1.105,.0,-4.207),.151)
	lamp("board",Vector3(-.88,2.619,3.451),Color("f1bd79"),2.476,2.959,true,Vector3(-1.752,1.38,3.64),48.)
	lamp("cold",Vector3(.083,1.76,-11.183),Color("6dbdce"),1.983,6.511,false)
	lamp("green",Vector3(.194,2.718,.14),Color("609899"),.821,5.379,false)
	lamp("foot",Vector3(-.919,.628,-4.734),Color("a44926"),.418,3.789,false)
	finish()

func trolley(p:Vector3,rot:float)->void:
	push(p,rot)
	block(Y*.484,Vector3(.624,.991,1.139))
	shadow(V,.824,1.231)
	for sx:float in [-1.,1.]:
		for sz:float in [-1.,1.]:
			var hub:=Vector3(sx*.234,.082,sz*.504)
			tube("chrome",hub,hub+Y*.963,.017,DULL)
			ring("rubber",hub,X,.064,.017,BLACK,17)
			disc("chrome",hub,X,.056)
	for h in [.266,.91]:
		roundbox("enamel",Y*h,Vector3(.564,.061,1.123),.033,MINT)
		for side:float in [-1.,1.]:
			tube("chrome",Vector3(.233*side,h+.126,-.509),Vector3(.233*side,h+.126,.509),.009)
	for j in 6:
		bottle(Vector3(.073*(j%3),.95,.093*(j/3)-.397),.162+(j%2)*.061,"wine",1)
	roundbox("linen",Vector3(.0,.402,.14),Vector3(.456,.206,.509),.061,SHEETS)
	mug(Vector3(-.097,.951,.268))
	paper_stack(Vector3(.039,.941,.036),6,-.073,.221,.27)
	pop()

func room_three()->void:
	begin("Room3")
	foundation(Rect2(-7.85,-5.928,6.007,7.461))
	border(Vector3(-7.762,.0,1.536),Vector3(-7.762,.0,-5.91),3.32,false)
	border(Vector3(-7.762,.0,-5.91),Vector3(-1.83,.0,-5.91),3.32,false)
	border(Vector3(-1.83,.0,1.524),Vector3(-7.792,.0,1.524),3.32,false)
	for j in 3:
		var z:float=.085-j*2.31
		iron_bed(Vector3(-6.211,.0,z),TAU_4,j)
		var name_tag:String=["16　许兰","17　林海棠","18　孟春梅"][j]
		panel_sign(Vector3(-7.566,1.626,z),TAU_4,name_tag,.733,.236,NIGHT,MILK)
		lamp("name%d"%j,Vector3(-7.069,1.964,z),Color("d3c99d") if j==1 else Color("79afa7"),.633 if j==1 else .428,1.44,false,Vector3(-7.588,1.603,z),46.)
		if j!=2:
			var far:=z-1.09
			cabinet(Vector3(-6.986,.0,far),.571,.733,.474,1,2,TAU_4,TEAL_GREEN,false)
			bottle(Vector3(-6.958,.784,far),.317,"jade")
			tube("chrome",Vector3(-7.66,2.598,far),Vector3(-4.36,2.598,far),.019,DULL)
			push(Vector3(-7.356,.31,far),TAU_4)
			shade_curtain(V,1.132)
			pop()
		if j==1:
			brick("bedlamp",-7.562,1.42,z,.103,.071,.411)
			lamp("bed37",Vector3(-7.328,1.363,z),Color("ffc575"),1.43,2.789,true,Vector3(-5.898,.5,z),56.)
		ceiling_strip(Vector3(-4.13,3.11,z),"over"+str(j),j in [0,2])
	for j in 3:
		push(Vector3(-4.456+.836*(j-1),1.664,-5.847))
		brick("window37",.0,.0,.0,.826,1.874,.041)
		trim("iron",Z*.043,.765,1.767,.021,.074,DEEP)
		for q in 5:brick("iron",.0,-.743+q*.423,.094,.748,.034,.047,TILE)
		pop()
	bench(Vector3(-2.629,.0,-5.45),.0,2)
	tube("chrome",Vector3(-7.411,2.611,-3.318),Vector3(-4.177,2.611,-3.318),.019,DULL)
	lamp("late_sun",Vector3(-4.588,2.471,-5.354),Color("7baad3"),4.238,7.737,true,Vector3(-4.733,.231,-.944),49.)
	lamp("nightfill",Vector3(-4.677,1.295,-.221),Color("68a0ac"),.511,4.212,false)
	finish()

const TEAL_GREEN=Color("466552")

func nurse_desk()->void:
	begin("Exchange")
	foundation(Rect2(1.853,-11.933,5.512,6.171))
	border(Vector3(1.818,.0,-11.896),Vector3(7.328,.0,-11.896),3.32,false)
	border(Vector3(7.331,.0,-11.902),Vector3(7.331,.0,-5.783),3.32,false)
	border(Vector3(7.331,.0,-5.783),Vector3(1.822,.0,-5.783),3.32,false)
	# Nurses' desk opening onto corridor, two passages behind it.
	push(DESK,-TAU_4)
	table(V,3.541,.932,.764,0.,DEEP,true)
	brick("enamel",.0,.447,.321,3.506,.892,.092,MINT)
	panel_sign(Vector3(.0,.598,.382),.0,"夜 间 值 班",1.14,.277,NIGHT,MILK)
	phone(Vector3(-.013,.949,.037),-.182)
	bankers_lamp(Vector3(-.835,.933,-.021),.384)
	mug(Vector3(-1.261,.933,.147))
	bookstack(Vector3(1.213,.94,-.031),4,-.036)
	paper_stack(Vector3(.592,.947,.093),7,.0,.29,.314)
	mark("ward_note",Vector3(.57,.996,.093),.255,2.219)
	mark("jack37",Vector3(.0,1.193,.028),.464,2.571)
	push(Vector3(-.029,1.238,-.248),Vector3(-.165,.0,.0))
	roundbox("walnut",V,Vector3(.893,.429,.126),.032,ROSE_DARK)
	brick("bakelite",.0,.0,.068,.807,.366,.017)
	for k in 8:
		for j in 3:
			var p:=Vector3((k-3.5)*.093,(j-1)*.091,.091)
			disc("inside",p,Z,.028,WHITE,12)
			ring("brass",p,Z,.027,.007,WARM,14)
			if j==2:disc("red" if k%3==0 else "jade",p+Y*.049,Z,.008,WHITE,9)
	pop()
	pop()
	for j in 3:
		var z:float=-10.245+1.539*j
		cabinet(Vector3(6.771,.0,z),1.51,2.312,.659,4,8,-TAU_4,GREEN)
		for k in 6:bottle(Vector3(6.637,2.369,z+(k-3)*.181),.293,"wine",k%3)
	clock(Vector3(3.585,2.387,-11.73))
	plant(Vector3(2.156,.0,-11.423),1.774,19)
	panel_sign(Vector3(4.847,2.693,-5.994),PI,"护士站",1.858,.43,CROSS)
	panel_sign(Vector3(2.094,2.454,-6.389),.0,"值　班",.958,.36,CROSS,MILK)
	brick("red",2.12,2.71,-6.365,.629,.049,.108)
	tube("chrome",Vector3(2.094,2.438,-6.423),Vector3(2.094,3.328,-6.423),.017,DULL)
	ceiling_strip(Vector3(4.963,3.123,-8.701),"work_night")
	lamp("station",STATION+Vector3(-.169,.629,.643),Color("ffc671"),1.937,2.771,true,STATION,53.)
	lamp("ringer",Vector3(2.329,1.325,-8.05),Color("fd903d"),.586,2.416,false)
	lamp("sign37",Vector3(1.761,2.562,-6.016),Color("fa2b17"),1.112,3.984,false)
	finish()

const ROSE_DARK=Color("7a3826")

func reset()->void:
	time=.0
	emergency=false
	lost.hide()
	scare_done=false
	fade=.0
	sweep=.0

func play(dt:float,g,alarm:bool)->void:
	time+=dt
	if g.opts.quality!=quality:quality_lamps(g.opts.quality)
	var p:Vector3=g.player.position-ROOT
	var hum:=1.+.037*sin(83.*time)+.013*sin(71.*time)
	var slam:=0. if g.opts.reduced else float(sin(time*4.17)+cos(time*2.34)>1.953)
	var pulse:=.42+.58*(.5+.5*cos(4.97*time))
	fixtures.ringer.light_energy=.413+(1.611*pulse if alarm else .0)
	fixtures.sign37.light_energy=.419+pulse*(1.843 if alarm else .737)
	for id in ["strip0","strip1","strip3","strip5","over1","work_night"]:
		var k:=1. if id not in ["strip5","strip0"] else .67
		if id=="over1" and alarm:k*=.368
		if id=="strip3":k*=1.-slam*.728
		fixtures[id].light_energy=k*hum*1.883
	if alarm and not scare_done:
		lost.visible=true
		lost.pose(dt,.0,.0)
		lost.head.rotation=Vector3(.58-.687*smoothstep(.21,.433,sweep),-.085,.38-.79*smoothstep(.224,.455,sweep))
		var target:=lost.global_position+Y*1.291
		var seen:bool=g.player.forward().dot(g.player.eye().direction_to(target))>.842 and g.room.line_open(g.player.eye(),target,.14)
		if seen or sweep>.0:sweep+=dt
		if sweep>.82 or p.x>-.427:
			lost.hide()
			scare_done=true
			g.sound.at("creak",lost.global_position,-13.7,.632,4.1)
			g.shock=.057 if g.opts.reduced else .19
	else:lost.hide()
