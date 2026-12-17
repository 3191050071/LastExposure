extends "res://scripts/building.gd"

var watching:Array[Node3D]=[]
var hinges:Array[Node3D]=[]
var counter_bulb:StandardMaterial3D
const PENCIL=preload("res://assets/fonts/LXGWWenKai-Regular.ttf")

func reception() -> void:
	begin("Reception")
	counter()
	display()
	gallery()
	waiting_area()
	shop_lights()
	circulator(Vector3(1.78,2.923,3.14))
	# A little brass plaque and the stopped clock.
	clock(Vector3(4.123,2.019,.093))
	plant(Vector3(3.236,0.,.618),1.53,17)
	plant(Vector3(-4.89,0.,6.833),1.8,19)
	plant(Vector3(4.865,0.,6.84),1.32,14)
	for row in [[Vector3(-.35,.003,6.78),.3,11],[Vector3(4.,.003,3.756),-.38,5],[Vector3(.698,.003,2.312),.76,14],[Vector3(-3.89,.003,5.032),-.25,3]]:
		push(row[0],row[1])
		plane("paper",V,X*.21,-Z*.242,Color("ae9f82"))
		plane("crowd",Y*.001,X*.199,-Z*.221,WHITE,photo_uv(row[2]))
		pop()
	plane("rug",Vector3(2.395,.006,6.694),X*2.22,-Z*1.342,Color("9d8f81"))
	finish()
	tick_shell(0.)

func counter() -> void:
	push(Vector3(-2.283,0.,3.166))
	var w:=3.572
	var h:=.974
	shadow(V,w+.65,1.537,.8)
	brick("walnut",0.,.487,0.,w,.913,.872,Color("926545"))
	block(Vector3(0.,.49,0.),Vector3(w+.068,h,.97))
	for y in [.079,.829,.894]:
		brick("walnut",0.,y,0.,w+.036,.064,.923,DARK)
		brick("brass",0.,y+.024,0.,w+.044,.009,.937,PATINA)
	for i in 4:
		var x:=(i-1.5)*.868
		trim("walnut",Vector3(x,.464,.453),.794,.629,.039,.044,WOOD)
		trim("brass",Vector3(x,.464,.476),.715,.557,.008,.011,PATINA)
		brick("walnut",x,.464,.448,.639,.507,.03,Color("97664b"))
		brick("walnut",x,.465,-.467,.814,.65,.039,Color("a18160"))
		drawer(Vector3(x,.677,-.517),.818,.261,WOOD)
	for x in [-1.731,-.865,0.,.865,1.731]:
		brick("walnut",x,.466,.474,.043,.767,.067,DARK)
		brick("brass",x,.773,.476,.057,.065,.074,PATINA)
		brick("brass",x,.17,.476,.057,.065,.074,PATINA)
	roundbox("walnut",Y*.941,Vector3(w+.11,.07,1.036),.036,Color("bd9368"))
	roundbox("brass",Y*.933,Vector3(w+.124,.013,1.046),.041,PATINA)
	for x in [-1.499,-.635,.424,1.48]:
		brick("brass",x,.98,0.,.006,.007,.99,PATINA)
	paper_stack(Vector3(-.994,.981,.244),4,.124,.218,.287,"receipt")
	mark("receipt",Vector3(-.994,.998,.244),.18,1.83)
	paper_stack(Vector3(.832,.981,-.177),6,-.187,.183,.217)
	phone(Vector3(1.183,.983,.201),-.18)
	bankers_lamp(Vector3(.342,.982,-.076),.167)
	bookstack(Vector3(-1.488,.98,-.163),4,-.08)
	brick("leather",-.366,.983,.132,.62,.011,.499,Color("435144"))
	shadow(Vector3(-.358,.99,.216),.378,.23,.92)
	shadow(Vector3(.342,.977,-.076),.416,.373,.72)
	trim("brass",Vector3(-.366,.998,.372),.602,.012,.003,.005,PATINA)
	camera_prop(Vector3(-.36,1.05,.216),.29,"shop_camera",1.37)
	mark("camera",Vector3(-.36,1.063,.217),.221,2.24)
	begin("camera_strap")
	var strap:=PackedVector3Array()
	for j in 18:
		var turn:=TAU*j/18.
		strap.append(Vector3(-.358+.244*sin(turn),.996+.006*sin(turn*4.),.129+.17*cos(turn)))
	strap.append(strap[0])
	cord("leather",strap,.009,Color("8b6245"),5)
	finish()
	mug(Vector3(-1.527,.98,.24),Color("e1e0d5"),.28)
	for i in 4:
		film_pack(Vector3(-.193+i*.118,.981,-.282),chance(-.34,.18))
	ell("brass",Vector3(1.546,1.044,.345),Vector3(.066,.052,.066),Color("ddbd85"))
	cylinder("bakelite",Vector3(1.546,.999,.345),.079,.027)
	cylinder("chrome",Vector3(1.546,1.098,.345),.014,.023)
	mark("bell",Vector3(1.546,1.068,.345),.123,1.67)
	sag(Vector3(1.28,.974,-.286),Vector3(1.588,.066,-.523),.3,.008)
	sag(Vector3(1.588,.066,-.523),Vector3(1.87,.025,-.874),.026,.008)
	push(Vector3(-.926,1.004,-.302),Vector3(-.168,.23,0.))
	brick("walnut",0.,.093,0.,.389,.186,.024,DARK)
	poster("pickup",Vector3(0.,.098,.018),.381,.17)
	pop()
	pop()

func display() -> void:
	# Behind the cashier.
	framed("@shop",Vector3(-1.09,2.476,.091),3.257,.832,-1,.055,DARK,.001)
	cabinet(Vector3(-.52,0.,.41),2.18,1.394,.523,5,5,0.,Color("a57b59"))
	for x in [-1.32,-.535,.028]:
		bookstack(Vector3(x,1.434,.364),rng.randi_range(2,5),chance(-.149,.167))
	bottle(Vector3(.364,1.433,.409),.28,"jade")
	pinboard_print("price",Vector3(-2.272,1.435,.111),.638,.906,-.035)
	pinboard_print("calendar",Vector3(-4.895,1.778,.115),.517,.754,.054)
	mark("calendar",Vector3(-4.895,1.71,.128),.45,2.29)
	brick("iron",-.942,2.986,.18,2.154,.062,.197,Color("736e5b"))
	brick("lamp",-.942,2.955,.252,2.042,.024,.057)
	# Film boxes and photographic supplies along the west wall.
	push(Vector3(-5.4,0.,3.348),TAU_4)
	cabinet(Vector3(.05,0.,.321),2.863,.751,.485,3,2,0.,Color("936a4e"),false)
	for i in 4:
		var y:=.802+i*.47
		brick("walnut",.05,y,.302,2.913,.047,.434,WOOD)
		brick("brass",.05,y,.52,2.932,.024,.021,PATINA)
		if i<3:
			for j in 5:
				var x:=(j-2)*.551
				if i==0 and j==1:
					bookstack(Vector3(x,y+.026,.31),5)
				elif i==1 and j==3:
					framed("crowd",Vector3(x,y+.225,.303),.24,.297,8,.023,DARK,.021)
				elif (i+j)%3==1:
					for k in 4:
						for l in (2 if i==2 else 3):
							film_pack(Vector3(x+(k-1.5)*.1,y+.026+l*.067,chance(.298,.36)),chance(-.045,.045))
				elif (i+j)%3==2:
					for k in 3:
						bottle(Vector3(x+(k-1)*.147,y+.026,chance(.273,.383)),chance(.233,.34),"wine" if k!=2 else "jade",k)
				else:
					for k in 6:
						book(Vector3(x+(k-2.5)*.068,y+.154,.32),.257,.066,.186,[GREEN,ROSE,DULL,Color("9c774f")][k%4],0.,true)
	for x in [-1.378,.027,1.469]:
		brick("walnut",x,1.525,.305,.055,1.623,.426,DARK)
	for i in 3:
		framed("@award",Vector3(-1.04+i*1.118,2.685,.091),.737,.492,-1,.039,DARK,.009)
	pinboard_print("price",Vector3(-2.247,1.646,.108),.723,.973,.027)
	pinboard_print("index0",Vector3(1.914,1.536,.112),.411,.505,-.036)
	mark("index0",Vector3(1.924,1.495,.117),.339,2.2)
	pop()

func gallery() -> void:
	push(Vector3(5.4,0.,3.808),-TAU_4)
	# A shallow swivel for each stack, and four reversible frames.
	for i in 8:
		var t:=i if i<4 else i+1
		var x:=(t-4)*.709+signf(t-4.)*.39
		var tower:=begin("Gaze"+str(i),Vector3(x,0.,.112))
		watching.append(tower)
		for j in 3:
			var y:=.964+j*.801
			var s:=.479 if (i+j)%3==0 else .414
			var pt:=Vector3(chance(-.024,.024),y+chance(-.035,.03),.0)
			var rot:=Vector3(0.,0.,chance(-.053,.053))
			var moving:=j==1 and i>=2 and i<=5
			if moving:
				var frame:=begin("Rattle"+str(i),pt,rot)
				frame.set_meta("base",frame.transform)
				hinges.append(frame)
				plane("paper",-Z*.002,-X*(s-.014),Y*(s*1.087),Color("efdab6"))
				for side:float in [-1.,1.]:
					brick("brass",s*.329*side,s*.438,-.008,.061,.017,.01,PATINA)
				var warning:=Label3D.new()
				warning.text="身后有人"[i-2]
				warning.font=PENCIL
				warning.font_size=137
				warning.pixel_size=.00239
				warning.outline_size=3
				warning.modulate=Color("a32214")
				warning.outline_modulate=Color("8d281b")
				warning.rotation=Vector3(.0,PI,.082*cos(i*4.61))
				warning.position=-Z*.011
				warning.shaded=true
				warning.double_sided=false
				warning.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				frame.add_child(warning)
			else:
				push(pt,rot)
			framed("crowd",V,s,s*1.157,(i*3+j*7)%16,.041,WOOD if (i+j)%3==0 else DARK,.042)
			if moving:
				finish()
			else:
				pop()
		finish()
	brick("walnut",0.,1.77,.163,1.327,1.627,.049,Color("462e24"))
	framed("portrait_main",Vector3(0.,1.787,.207),.917,1.148,-1,.103,Color("a4744b"),.066)
	trim("brass",Vector3(0.,1.787,.28),1.22,1.47,.018,.017,WARM)
	brick("brass",0.,1.023,.296,.485,.071,.019,Color("a88253"))
	poster("logo",Vector3(0.,1.023,.308),.217,.066)
	brick("iron",0.,2.714,.226,1.262,.091,.287,Color("706454"))
	brick("lamp",0.,2.667,.303,.977,.02,.101)
	plane("porcelain",Vector3(0.,2.661,.307),X*.99,Z*.09)
	mark("portrait",Vector3(0.,1.791,.281),.643,2.533)
	begin("echo_portrait",Vector3(0.,1.787,.26),0.,2)
	plane("portrait_echo",V,X*.917,Y*1.148)
	for i in 9:
		var a:=float(i)*TAU/9.
		ell("jasmine",Vector3(.29+.049*cos(a),.047+.052*sin(a),.034),Vector3(.032,.03,.018),WHITE,9,5)
	ell("bulb",Vector3(.288,.046,.051),Vector3(.034,.034,.021),WARM,9,5)
	finish()
	for x in [-2.527,2.527]:
		brick("walnut",x,.344,.286,1.696,.073,.473,WOOD)
		for s:float in [-1.,1.]:
			brick("walnut",x+.615*s,.163,.288,.091,.326,.317,DARK)
		block(Vector3(x,.188,.302),Vector3(1.703,.387,.443))
	bookstack(Vector3(2.42,.382,.338),3,.063)
	pop()

func waiting_area()->void:
	push(Vector3(-2.43,0.,6.791),PI)
	shadow(V,3.104,1.27,.78)
	# Bentwood settee.
	roundbox("walnut",Vector3(0,.366,0),Vector3(2.681,.12,.785),.081,DARK)
	for sx:float in [-1.,1.]:
		for sz:float in [-1.,1.]:
			var foot:=Vector3(1.19*sx,0.,sz*.303)
			tube("walnut",foot,foot+Y*.352,.046,WOOD,10,.061)
		roundbox("walnut",Vector3(sx*1.272,.626,0.),Vector3(.138,.069,.814),.053,WOOD)
		for j in 4:
			cylinder("walnut",Vector3(sx*1.272,.525,-.261+.189*j),.025,.28,WOOD,8)
	for i in 3:
		var x:=(i-1)*.793
		roundbox("leather",Vector3(x,.469,.042),Vector3(.785,.147,.651),.1,Color("734136"))
		roundbox("leather",Vector3(x,.518,.042),Vector3(.79,.011,.654),.1,Color("b77451"))
		push(Vector3(x,.776,-.296),Vector3(-.15,0,0))
		roundbox("leather",V,Vector3(.785,.55,.168),.069,Color("724339"))
		for j in 3:
			ell("brass",Vector3((j-1)*.214,.007,.086),Vector3(.011,.011,.005),PATINA,6,4)
		pop()
	brick("walnut",0.,1.056,-.339,2.686,.081,.105,DARK)
	block(Vector3(0.,.268,0.),Vector3(2.668,.536,.77))
	block(Vector3(0.,.803,-.319),Vector3(2.668,.537,.154),false)
	paper_stack(Vector3(-.746,.545,.134),3,.131,.22,.249)
	# An optional keepsake by the window.
	begin("token_ticket",Vector3(.878,.552,.137),-.229)
	brick("paper",0.,.008,0.,.236,.011,.162,Color("e5c699"))
	plane("@receipt",Y*.015,X*.218,-Z*.151)
	tube("brass",Vector3(-.069,.021,.02),Vector3(.053,.021,-.043),.005)
	ell("jasmine",Vector3(.064,.024,-.046),Vector3(.029,.017,.026),WHITE,10,6)
	mark("token_ticket",Vector3(.0,.018,.0),.24,1.94)
	finish()
	pop()
	table(Vector3(-4.406,0.,5.524),.932,.609,.584,.21)
	bookstack(Vector3(-4.435,.614,5.519),3)
	mug(Vector3(-4.15,.614,5.39),WHITE,.66)
	sag(Vector3(-4.132,.632,5.256),Vector3(-4.32,.015,5.045),.109)

func circulator(p:Vector3)->void:
	push(p)
	cylinder("iron",Y*.46,.158,.05,PATINA)
	cylinder("iron",Y*.246,.028,.47,Color("504738"))
	cylinder("iron",Y*.054,.165,.104,Color("585247"),22)
	cylinder("brass",Y*.017,.185,.025,PATINA,24)
	ell("iron",Y*(-.03),Vector3(.135,.065,.135),Color("685339"))
	var blade:=begin("fan")
	for j in 4:
		push(V,TAU*j/4.)
		beam("brass",Z*.108,Z*.406,.062,.03,PATINA)
		push(Vector3(.042,0.,.662),Vector3(0.,.05,.166))
		roundbox("walnut",V,Vector3(.196,.018,.868),.069,Color("736047"))
		pop()
		pop()
	spins.append([blade,Y,1.97])
	finish()
	pop()

func shop_lights() -> void:
	counter_bulb=lib.plain("counter_bulb",Color("ffdeb2"),.0,.28,4.6)
	ceiling_lamp(Vector3(-1.42,2.614,3.33),.806,true,Color("32584d"),"counter_bulb")
	ceiling_lamp(Vector3(-3.713,2.587,1.381),.838,false,Color("4c4737"))
	lamp("counter",Vector3(-1.42,2.439,3.33),Color("ffc27d"),2.61,4.57,true,Vector3(-1.72,.041,3.324),67.,1.42)
	lamp("counter_fill",Vector3(-1.436,2.538,3.33),Color("ffce90"),.742,3.55,false,null,44.,.72)
	lamp("desk",Vector3(-1.907,1.269,3.185),Color("ffbf60"),.967,1.28,false,Vector3(-2.07,.775,3.303),66.,1.52).light_specular=.15
	lamp("shopname",Vector3(-1.07,2.873,.696),Color("ffcd8c"),1.596,2.974,false,Vector3(-1.071,2.071,.057),65.,.45)
	lamp("moon",Vector3(-2.63,2.602,7.182),Color("74cbf8"),5.11,8.7,true,Vector3(.51,.153,1.933),49.,1.844)
	lamp("moonfill",Vector3(-2.186,1.92,7.258),Color("7ab6ce"),1.39,4.214,false)
	lamp("neon",Vector3(-.288,1.63,7.028),Color("fe3521"),1.584,2.74,false,null,45.,1.29)
	lamp("neon_west",Vector3(-4.321,1.7,7.135),Color("ff5433"),1.381,2.52,false,null,45.,1.02)
	lamp("wall_key",Vector3(4.465,2.672,3.778),Color("ffce88"),2.269,3.53,true,Vector3(5.311,1.284,3.781),47.,.861)
	lamp("photos",Vector3(4.183,2.476,3.826),Color("ffd395"),.514,4.017,false)
	lamp("clock",Vector3(3.645,2.71,1.362),Color("8bced5"),1.638,3.088,false,Vector3(4.214,1.647,.089),49.,.59)
	lamp("door",Vector3(1.827,2.121,.608),Color("ff773a"),.58,2.048,false)
	lamp("west",Vector3(-4.567,2.063,2.912),Color("6b9f9e"),.536,3.023,false)
	lamp("return",Vector3(-3.734,2.236,.27),Color("ff3623"),1.451,2.813,false,null,40.,1.04)
	lamp("thunder",Vector3(-2.131,2.313,7.023),Color("c6f0ff"),0.,10.4,false,Vector3(-.114,.52,2.008),68.,2.04)
