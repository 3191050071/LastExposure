extends "res://scripts/film37/vault_racks.gd"
## The hidden store. Brass tracks lead across the mobile stacks. The far wall
## is impenetrable even when the door is an available interaction.
const FloorPlan=preload("res://scripts/film37/floorplan.gd")
const Mounts=preload("res://scripts/film37/mount.gd")
const ROOT=Vector3(-31.,.0,-24.)
const BOUNDS=Rect2(-7.52,-9.286,15.04,17.893)
const START=Vector3(.184,.017,7.673)
const VIEW=Vector3(-1.529,1.311,1.185)
const ALARM=Vector3(-5.038,1.12,6.669)
const CAMERA=Vector3(4.728,1.478,-1.436)
const EXIT=Vector3(4.104,1.356,-9.083)
const VISITOR=Vector3(.009,.01,-3.067)
const DESK_STEP=Vector3(-3.856,.016,6.152)
const BEHIND=Vector3(3.983,.013,-4.437)
const BANKS=[-5.854,-2.388,2.388,5.854]
const SLOTS_Z=[[-4.693,4.034],[2.345,4.965]]
const W=Color("c58248")
const ICE=Color("68a5b7")
const PINE=Color("304e46")
const ECRU=Color("aea287")
var plan=FloorPlan.new()
var visitor
var elapsed:=.0
var detail:=-1
var scattered:=.0
var stroke:=.0
var lamps_on:=false
var flashing:=.0
var floors:Array[Rect2]=[]
var chunk:=0
var generated:=false

func construct(library,quality:int)->void:
	while not generated:generate_part(library,quality)

func generate_part(library,quality:int)->void:
	if generated:return
	match chunk:
		0:
			name="ColdStore"
			position=ROOT
			start(library)
			rng.seed=966221
			batch_depth=true
			lib.plain("sodium",Color("ebaf5f"),.0,.198,2.648)
			lib.plain("green_lens",Color("77df82"),.0,.236,2.381)
			lib.plain("reserve",Color("076359"),.0,.553,.417)
			if Mounts.use_model(self,"cold"):chunk=13
			else:enclosure()
		1:aisles()
		10:telephone()
		11:camera_dock()
		12:exit_gate()
		13:reels()
		14:
			illumination()
			plan.build(ROOT,[BOUNDS],blocks)
			set_quality(quality)
		15:
			visitor=preload("res://scripts/figure.gd").new()
			add_child(visitor)
			visitor.build(lib)
			visitor.position=VISITOR
			visitor.visible=true
			generated=true
		_:cabinets(chunk-2)
	chunk+=1

func set_quality(value:int)->void:
	detail=value
	for light in lamps:
		var important:bool=light.name in ["clock37","center37","camera37","north"]
		light.shadow_enabled=light.get_meta("shadow") and (value>=2 or (value==1 and important))
		if value==0:light.light_specular=.184
		else:light.light_specular=.61

func enclosure()->void:
	begin("Boundary")
	var center:=BOUNDS.get_center()
	brick("tile",center.x,-.105,center.y,BOUNDS.size.x,.207,BOUNDS.size.y,Color("a19a87"))
	block(Vector3(center.x,-.118,center.y),Vector3(BOUNDS.size.x,.236,BOUNDS.size.y))
	brick("lime",center.x,3.871,center.y,15.324,.176,18.17,Color("655d51"))
	for pair in [[Vector3(0.,.0,-9.351),0.,15.29],[Vector3(0.,.0,8.671),PI,15.29],[Vector3(-7.566,.0,-.34),TAU_4,18.34],[Vector3(7.566,.0,-.34),-TAU_4,18.34]]:
		push(pair[0],pair[1])
		var w:float=pair[2]
		brick("lime",.0,1.93,.0,w,.0+3.86,.167,ECRU,true)
		brick("lime",.0,.774,.085,w,1.537,.033,PINE)
		brick("walnut",.0,.11,.123,w,.212,.059,DEEP)
		brick("paint",.0,1.529,.117,w,.043,.024,PUTTY)
		brick("paint",.0,1.579,.117,w,.012,.024,PUTTY)
		for j in 11:
			var x:float=-w*.45+.09*w*j
			brick("iron",x,2.981,.157,.038,.547,.061,ENDS)
			if j%3==0:
				brick("lime",x,1.795,.114,.18,3.6,.183,Color("928d77"))
		for k in 3:
			var y:=2.818+k*.17
			tube("iron",Vector3(-w*.5,y,.229),Vector3(w*.5,y,.229),.058,STEEL,11)
			for j in 8:ring("chrome",Vector3((j-3.61)*w/8.,y,.229),X,.057,.011,DULL,10,4)
		pop()
	for k in 7:
		var z:float=-8.183+2.664*k
		brick("iron",.0,3.679,z,15.159,.213,.148,ENDS)
		brick("iron",.0,3.574,z,15.159,.061,.236,STEEL)
		if k%2==0:
			sag(Vector3(-7.486,3.412,z),Vector3(7.486,3.412,z),.33,.023,"cord",BLACK,34)
	for x:float in [-1.189,1.189]:
		tube("iron",Vector3(x,3.561,-9.242),Vector3(x,3.561,8.513),.069,STEEL)
		for z in 11:ring("brass",Vector3(x,3.561,-8.64+z*1.639),Z,.071,.011,PATINA,10,4)
	for n in 175:
		var x:=chance(-7.13,7.13)
		var z:=chance(-9.02,8.273)
		push(Vector3(x,.004,z),chance(-PI,PI))
		var sz:=chance(.008,.071)
		plane("lime",V,X*sz,-Z*sz*.49,Color("7d7258"))
		if n%7==0:
			plane("paper",Y*.001,X*.14,-Z*.091,BUFF)
			plane("paint",Y*.002,X*.129,-Z*.077,DEEP)
		pop()
	finish()

func aisles()->void:
	begin("Rails")
	for pair in SLOTS_Z:
		for i in 2:
			var z:float=pair[0]+(.5-i)*(pair[1]-.441)
			brick("iron",0.,.002,z,14.43,.011,.146,ENDS)
			for side:float in [-1.,1.]:
				brick("chrome",.0,.009,z+.044*side,14.429,.008,.008,DULL)
			for k in 34:
				var x:float=-7.079+k*.417
				brick("iron",x,.01,z,.059,.007,.031,PATINA)
	for side:float in [-1.,1.]:
		for x:float in [1.528,3.423,4.968]:
			for step in 36:
				if (step*7+int(x*11))%13==2:continue
				brick("paint",x*side,.007,-8.846+step*.476,.027,.008,.327,BUFF)
	for i in 5:locker(6.698,.577+i*.687,-TAU_4,i+9)
	for i in 6:locker(-6.872,-6.346+i*.687,TAU_4,i+2)
	for i in 8:
		var x:float= -.0+(-1. if i<4 else 1.)*(.589+(i%4)*.794)
		locker(x,-8.909,.0,i+17)
	finish()

func cabinets(index:int)->void:
	var i:=index/4
	var j:=index%4
	var center:=Vector3(BANKS[j],.01,SLOTS_Z[i][0])
	var length:float=SLOTS_Z[i][1]
	rack(index+1,center,length,2.519 if j in [1,2] else 2.769,.893,TAU_4)
	floors.append(Rect2(center.x-.447,center.z-length*.5,.894,length))

func telephone()->void:
	begin("Diversion")
	var at:=Vector3(-5.235,.0,6.546)
	push(at,TAU_4)
	table(V,2.221,.894,.893,0.,Color("905036"),true)
	bankers_lamp(Vector3(.714,.896,-.247),.0)
	phone(Vector3(.429,.897,.138),.238)
	event_card(Vector3(.135,.913,-.072),-.187)
	bookstack(Vector3(-.755,.896,-.178),5,.139)
	begin("Alarm",Vector3(-.123,1.119,.197))
	ring_clock(V)
	finish()
	pop()
	mark("alarm37",ALARM,.416,2.49)
	mark("vaultphone",Vector3(-5.092,1.043,6.114),.268,2.336)
	cabinet(Vector3(-6.951,.0,6.289),3.338,1.27,.661,3,5,TAU_4,Color("7a5437"))
	clock(Vector3(-7.348,2.241,6.275))
	panel_sign(Vector3(-6.548,1.77,6.184),TAU_4,"值班室　/　接警",1.944,.326,MILK,DEEP)
	for n in 4:paper_stack(Vector3(-6.883,1.288,5.283+n*.638),5+n,.364,.316,.391)
	stool_at(Vector3(-5.117,.0,7.983))
	finish()

func event_card(p:Vector3,rot:float)->void:
	push(p,rot)
	plane("paper",V,X*.24,-Z*.313,BUFF)
	for i in 8:
		brick("paint",.0,.001,-.087+i*.024,chance(.082,.214),.002,.003,INK)
	pop()

func stool_at(p:Vector3)->void:
	push(p)
	cylinder("walnut",Y*.548,.279,.071,WOOD)
	for j in 3:
		var q:=Z.rotated(Y,j*TAU/3.)
		tube("iron",q*.169+Y*.53,q*.258,.026,STEEL)
	ring("brass",Y*.194,Y,.213,.017,PATINA,24,5)
	block(Y*.283,Vector3(.491,.564,.491))
	pop()

func camera_dock()->void:
	begin("GlassCase")
	tripod(Vector3(CAMERA.x,.0,CAMERA.z),-TAU_4)
	mark("tripod37",CAMERA+Vector3(-.139,.121,.13),.546,2.62)
	for row in 3:
		var x:=7.389
		var y:=1.84
		var z:float= -2.213+row*.783
		push(Vector3(x,y,z),-TAU_4)
		brick("reserve",.0,.0,.0,.781,1.909,.061)
		trim("iron",Z*.043,.812,1.933,.054,.047,STEEL)
		for k in 5:
			brick("iron",.0,-.722+k*.367,.079,.779,.014,.012,ENDS)
			for j in 3:
				var a:float=-.239+j*.239
				push(Vector3(a,-.74+k*.367,.085),Vector3(.0,.0,chance(-.183,.183)))
				plane("enamel",V,X*.19,Y*.267,Color("837b68"))
				plane("distant",Z*.004,X*.18,Y*.239,WHITE,photo_uv((j+row+k)%16))
				pop()
		pop()
	panel_sign(Vector3(6.447,2.538,-1.359),-TAU_4,"翻 拍　/　取 样",1.933,.389,MILK,DEEP)
	cabinet(Vector3(6.942,0.,-1.375),2.533,.798,.678,4,3,-TAU_4,WOOD)
	for i in 5:
		var point:=Vector3(6.903,.811,-2.41+i*.533)
		if i==2:paper_stack(point,8,.097,.219,.326)
		else:bottle(point,.23+.044*(i%2),"wine",i%3)
	brick("ice",6.428,2.32,-1.359,.053,.034,1.872)
	# A faded safety marking for people waiting outside the flash field.
	push(BEHIND)
	for side:float in [-1.,1.]:
		brick("paint",side*.827,.002,.0,.033,.003,1.358,Color("9fc3be"))
		brick("paint",.0,.002,side*.667,1.668,.003,.033,Color("9fc3be"))
		for i in 7:brick("reserve",side*.781,.004,(i-3)*.171,.022,.003,.085)
	push(Y*.008,Vector3(-PI*.5,.0,.0))
	text3d("等  候  线",V,.198,MILK,SANS)
	pop()
	pop()
	panel_sign(Vector3(5.378,1.536,-4.319),-TAU_4,"等候区",.783,.249,MILK,DEEP)
	finish()

func exit_gate()->void:
	begin("Portal")
	push(Vector3(4.1,.0,-9.156))
	brick("enamel",.0,1.291,.0,1.973,2.596,.112,PINE)
	for side:float in [-1.,1.]:
		brick("iron",side*.957,1.316,.089,.11,2.628,.243,STEEL)
		var x:=side*.456
		trim("iron",Vector3(x,1.246,.07),.798,2.252,.048,.048,ENDS)
		brick("glass",x,1.707,.093,.611,.831,.028)
		for j in 4:brick("chrome",x-.257+j*.17,1.712,.12,.025,.821,.031,DULL)
		brick("iron",x,.611,.109,.649,.695,.043,STEEL)
		tube("chrome",Vector3(side*.149,.88,.189),Vector3(side*.149,1.41,.189),.027,WARM)
		for y in [.89,1.417]:tube("brass",Vector3(side*.149,y,.07),Vector3(side*.149,y,.194),.023,WARM)
	brick("inside",.0,2.643,.076,2.112,.113,.257)
	panel_sign(Vector3(.0,2.827,.144),.0,"镜廊　/　出口",1.496,.331,MILK,DEEP)
	brick("green_lens",.0,2.67,.252,1.384,.022,.027)
	pop()
	mark("escape37",EXIT,.885,2.81)
	finish()

func reels()->void:
	begin("Suspension")
	for row in [[-6.518,-2.147,4.843],[2.31,6.632,-.07],[-5.06,1.284,-6.96],[1.6,6.892,-5.49]]:
		var a:=Vector3(row[0],3.094,row[2])
		var b:=Vector3(row[1],3.094,row[2])
		for point in [a,b]:tube("chrome",point,point+Y*.564,.014,DULL)
		film_chain(a,b,8)
	for pos in [[6.091,"← 值班　　翻拍 →"],[-1.502,"乙 库　/　底 片"],[-7.118,"出 口　　→"]]:
		var z:float=pos[0]
		for s:float in [-1.,1.]:tube("iron",Vector3(s*.674,2.863,z),Vector3(s*.674,3.748,z),.018,PATINA)
		panel_sign(Vector3(.0,2.828,z),0.,pos[1],1.92,.371,MILK,DEEP)
		brick("sodium",.0,2.625,z,1.798,.032,.071)
	finish()

func illumination()->void:
	begin("Electricity")
	for row in [[.0,4.92,"entry",W],[.0,-1.432,"center37",W],[.0,-6.032,"back",ICE],[-4.13,1.479,"west",W],[-4.17,-4.839,"west2",ICE],[4.17,3.669,"east",W],[4.11,-4.38,"north",ICE]]:
		var at:=Vector3(row[0],2.637,row[1])
		if row[2] in ["entry","back","center37"]:at.x=-1.014
		ceiling_lamp(at,.926,true,STEEL)
		lamp(row[2],at-Y*.123,row[3],2.95,6.682,true,at-Y*2.1,54.)
	lamp("sky",Vector3(.0,2.862,3.048),Color("50817d"),.746,8.11,false)
	lamp("rear",Vector3(.0,2.663,-5.53),Color("537875"),.717,7.5,false)
	lamp("clock37",Vector3(-4.718,2.085,6.458),Color("ffb561"),1.857,3.365,true,ALARM,56.)
	lamp("phone37",Vector3(-5.17,1.511,6.221),Color("ff773e"),.626,3.63,false)
	lamp("marker",Vector3(-3.684,1.972,6.338),Color("ed995e"),1.117,5.316,false)
	lamp("camera37",Vector3(3.756,2.436,-.812),Color("e0edfa"),2.527,3.378,true,CAMERA,52.)
	lamp("window",Vector3(6.191,1.68,-1.435),Color("75d9eb"),1.847,4.625,false)
	lamp("glow",Vector3(4.079,2.442,-8.83),Color("59d596"),1.471,4.157,false)
	lamp("flash",CAMERA+Vector3(-.314,.278,.0),Color("fff0d6"),.0,11.53,false)
	lamp("flashback",Vector3(.0,1.873,-1.41),Color("78aace"),.0,4.78,false)
	finish()

func update_room(dt:float,g,ring_time:float,remaining:float,magnesium:float,open:bool)->void:
	elapsed+=dt
	if detail!=g.opts.quality:set_quality(g.opts.quality)
	var alarms:float=float(ring_time>0.)
	var pulse:=.5+.5*sin(9.634*elapsed)
	groups.Alarm.rotation.z=.051*alarms*sin(elapsed*48.09)
	fixtures.phone37.light_energy=.434+alarms*(.66+pulse*.72)
	fixtures.camera37.light_energy=2.061+(1.46*pulse if remaining>0. else .0)
	fixtures.glow.light_energy=1.931+.36*pulse if open else .373
	fixtures.flash.light_energy=magnesium*(3.47 if g.opts.reduced else 12.1)
	fixtures.flashback.light_energy=magnesium*(1.271 if g.opts.reduced else 5.4)
	fixtures.center37.light_energy=2.571+.116*sin(elapsed*7.611)
	fixtures.back.light_energy=1.827
	fixtures.east.light_energy=1.709
	fixtures.west2.light_energy=.973
	if not g.opts.reduced and sin(elapsed*.818)> .965:
		fixtures.center37.light_energy*=.69+.2*cos(72.217*elapsed)
