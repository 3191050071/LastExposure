extends "res://scripts/archive.gd"
const CRT = preload("res://shaders/television.gdshader")
var tv:ShaderMaterial

func bedroom() -> void:
	begin("Flat")
	tv=ShaderMaterial.new()
	tv.shader=CRT
	tv.set_shader_parameter("signal_photo",lib.tex("family"))
	tv.set_shader_parameter("face",lib.tex("mother"))
	tv.set_shader_parameter("test_card",lib.tex("lake"))
	lib.cache["crt"]=tv
	# The television should be visible down the entire length of the passage.
	cabinet(Vector3(24.111,0.,-3.642),2.577,.704,.756,3,2,-TAU_4,Color("bc8860"),false)
	television(Vector3(24.048,.747,-3.608))
	mark("tv",Vector3(23.738,1.143,-3.598),.564,2.164)
	push(Vector3(24.949,0.,-3.627),-TAU_4)
	pinboard_print("calendar",Vector3(.937,1.842,.057),.492,.692,-.052)
	framed("distant",Vector3(-1.226,1.79,.049),.548,.635,8,.03,DARK,.046)
	brick("walnut",.0,2.531,.223,3.458,.045,.286,DARK)
	for i in 6:
		framed("distant",Vector3(-1.361+.524*i,2.758,.161),.226,.291,(i*5+7)%16,.016,WOOD,.034)
	mug(Vector3(-.861,.746,.968),WHITE,.35)
	bottle(Vector3(-1.034,.747,.809),.35,"jade")
	bookstack(Vector3(.836,.747,.951),3,-.153)
	pop()
	# A writing desk in the light of a false window.
	table(Vector3(21.947,0.,-6.211),2.227,.813,.941,.0,Color("a47651"),true)
	chair(Vector3(22.728,0.,-5.153),-2.68)
	bankers_lamp(Vector3(21.266,.817,-6.383),-.259)
	bookstack(Vector3(22.764,.815,-6.292),4)
	paper_stack(Vector3(21.864,.815,-6.121),6,-.157,.217,.27,"card")
	mark("letter",Vector3(21.865,.858,-6.115),.254,2.044)
	mug(Vector3(22.31,.815,-6.413),Color("b3af92"),-.311)
	for i in 4:
		tube("walnut",Vector3(22.294+chance(-.024,.041),.847,-6.41),Vector3(22.31+chance(-.055,.053),1.049+chance(-.061,.042),-6.41+chance(-.06,.054)),.006,WARM,6)
	push(Vector3(21.861,1.995,-6.88))
	plane("rain",V,X*2.903,Y*1.814,Color("92a1a9"))
	trim("walnut",Z*.046,3.11,2.026,.113,.097,Color("725232"))
	for j in 3:
		brick("walnut",(j-1)*.714,0.,.053,.049,1.878,.089,DARK)
	brick("walnut",0.,0.,.048,2.976,.081,.086,DARK)
	brick("walnut",0.,-1.047,.053,3.317,.088,.307,Color("a4704e"))
	tube("brass",Vector3(-2.277,1.182,.209),Vector3(2.279,1.182,.209),.026,PATINA)
	for side:float in [-1.,1.]:
		curtain(Vector3(1.582*side,-1.118,.217),1.239,2.296,Color("6b7765"),7,side*.722)
	pop()
	# One old hairpin on the pillow nearest the door.
	bed(Vector3(21.267,0.,-1.169))
	cabinet(Vector3(19.501,0.,-.755),.942,.644,.949,1,2,-PI*.5,Color("927352"),false)
	nightlamp(Vector3(19.418,.68,-.676))
	cabinet(Vector3(23.807,0.,-.747),1.313,1.123,.801,2,3,PI,Color("8e6948"))
	plant(Vector3(23.813,1.165,-.727),1.189,12)
	wardrobe(Vector3(19.399,0.,-5.754),TAU_4)
	plane("rug",Vector3(21.561,.01,-3.635),X*2.794,-Z*2.072,Color("8e9d87"))
	for i in 8:
		var pos:=Vector3(20.423+chance(-.624,.44),.005+i*.002,-4.848+chance(-.149,.336))
		push(pos,chance(-.76,.624))
		plane("paper",V,X*.128,-Z*.157,Color("b8a480"))
		plane("crowd",Y*.001,X*.114,-Z*.129,WHITE,photo_uv((i*7+4)%16))
		pop()
	pipe_run(Vector3(24.827,2.932,-6.839),Vector3(24.827,2.932,-.073),.038)
	sag(Vector3(24.787,2.942,-5.439),Vector3(24.273,.176,-5.282),.286,.012)
	drying_line(Vector3(19.186,2.722,-.105),Vector3(24.723,2.766,-.198),.314,13,false)
	circulator(Vector3(21.726,2.942,-3.117))
	lamp("tv_light",Vector3(23.522,1.213,-3.648),Color("95e6fb"),1.668,3.828,true,Vector3(20.606,1.466,-3.732),65.,1.318)
	lamp("phosphor",Vector3(23.609,1.257,-3.6),Color("80c7fa"),.922,2.414,false,null,45.,1.167)
	lamp("bedside",Vector3(19.419,1.037,-.659),Color("ff8a48"),1.536,3.417,false,null,43.,1.037)
	lamp("home_moon",Vector3(21.837,2.316,-6.641),Color("5cacc9"),3.737,6.847,true,Vector3(20.568,.427,-2.171),45.,2.351)
	lamp("home_desk",Vector3(21.425,1.128,-6.273),Color("ffbf78"),1.621,1.972,false,Vector3(21.803,.865,-6.16),67.,1.226).light_specular=.16
	lamp("home_low",Vector3(23.648,2.262,-1.544),Color("b96543"),.826,3.58,false)
	finish()

func television(p:Vector3)->void:
	push(p,-TAU_4)
	shadow(V,1.329,.697,.842)
	for x in [-.389,.389]:
		brick("rubber",x,.044,0.,.091,.097,.399)
	roundbox("walnut",Vector3(0.,.414,0.),Vector3(1.146,.701,.626),.048,Color("ab7655"))
	brick("bakelite",0.,.414,.318,1.125,.67,.019)
	trim("brass",Vector3(0.,.414,.332),1.106,.647,.017,.022,PATINA)
	trim("iron",Vector3(-.098,.414,.337),.856,.611,.044,.033,Color("4e514c"))
	# A bowed CRT face.
	begin("crt_glass",Vector3.ZERO,0.,16)
	var lines:=PackedVector3Array()
	for j in 15:
		var vs:=PackedVector3Array()
		for i in 21:
			var u:=i/20.
			var v:=j/14.
			var p0:=Vector3(-.098+(u-.5)*.809,.414-(v-.5)*.561,.341+.056*sin(PI*u)*sin(PI*v))
			vs.append(p0)
			if i>0 and j>0:
				quad("crt",lines[i-1],lines[i],p0,vs[i-1],WHITE,Rect2(u-.05,v-1./14.,.05,1./14.))
		lines=vs
	finish()
	for j in 2:
		var f:=Vector3(.427,.584-j*.154,.346)
		begin("tv_dial_"+str(j),f)
		tube("chrome",V,Z*.024,.066,DULL,22)
		tube("bakelite",Z*.024,Z*.049,.056,WHITE,18)
		beam("paint",Z*.053-Vector3(.029,.03,.0),Z*.053+Vector3(.029,.03,.0),.015,.014,Color("c7bd9e"))
		finish()
	for k in 9:
		brick("iron",.421,.176+k*.019,.343,.172,.009,.014,DULL)
	tube("dot",Vector3(.38,.142,.342),Vector3(.38,.142,.354),.011)
	cylinder("bakelite",Vector3(0.,.801,-.107),.147,.07,WHITE,19)
	for s:float in [-1.,1.]:
		var a:=Vector3(s*.04,.818,-.109)
		var b:=Vector3(s*.473,1.501,-.148)
		tube("chrome",a,b,.009,WHITE,9,.004)
		ell("bakelite",b,Vector3.ONE*.019,WHITE,7,5)
	pop()

func bed(p:Vector3)->void:
	push(p)
	shadow(V,2.647,1.906,.88)
	brick("walnut",0.,.292,0.,2.406,.277,1.637,Color("875f43"))
	block(Y*.336,Vector3(2.466,.675,1.71))
	for x in [-1.154,1.154]:
		for z in [-.754,.754]:
			brick("walnut",x,.256,z,.087,.501,.087,Color("987254"))
	brick("walnut",-1.19,.615,0.,.089,.997,1.741,WOOD)
	brick("walnut",1.19,.446,0.,.089,.57,1.741,WOOD)
	roundbox("linen",Y*.495,Vector3(2.321,.237,1.665),.12,Color("bdb29f"))
	for z in [-.4,.369]:
		ell("linen",Vector3(-.84,.687,z),Vector3(.299,.111,.397),Color("d4cbb7"),16,9)
	var rows:Array[PackedVector3Array]=[]
	for j in 26:
		var t:=j/25.
		var vs:=PackedVector3Array()
		for i in 23:
			var f:=i/22.
			var x:=-.571+1.704*f+.051*cos(t*12.)*(1.-f)
			var y:=.676+.023*sin(f*27.+sin(t*9.414))+.025*cos(f*14.8-t*10.1)+.048*exp(-f*6.1)
			y-=.362*pow(maxf(0.,(absf(t-.5)-.43)*14.),1.65)
			var z:=(t-.5)*2.026+sin(x*16.)*.013
			vs.append(Vector3(x,y,clampf(z,-.883,.89)))
		rows.append(vs)
	smooth_fabric(rows,Color("617a65"),Vector2(2.3,1.94))
	begin("token_flower",Vector3(-.807,.816,-.4),Vector3(-TAU_4,.0,-.319))
	beam("brass",Vector3(-.127,0.,0.),Vector3(.073,.004,0.),.009,.009)
	jasmine(Vector3(.068,0.,0.),.057)
	mark("token_flower",V,.271,1.923)
	finish()
	pop()

func nightlamp(p:Vector3) -> void:
	push(p)
	cylinder("brass",Y*.026,.157,.046,PATINA,19)
	ell("porcelain",Y*.127,Vector3(.097,.124,.097),Color("c6b291"))
	cylinder("brass",Y*.241,.021,.216)
	tube("silk",Y*.274,Y*.551,.218,Color("e8aa66"),28,.136,false)
	ring("brass",Y*.274,Y,.216,.011,PATINA)
	ring("brass",Y*.548,Y,.136,.011,PATINA)
	disc("lamp",Y*.271,-Y,.202,Color("e9ac71"),28)
	pop()

func wardrobe(p:Vector3,rot:float)->void:
	push(p,rot)
	brick("walnut",0.,1.104,0.,1.795,2.208,.723,DARK,true)
	brick("walnut",0.,2.237,.012,1.888,.106,.793,WOOD)
	brick("walnut",0.,.104,.012,1.888,.123,.793,WOOD)
	brick("inside",0.,1.111,.374,1.66,1.989,.024)
	for side:float in [-1.,1.]:
		push(Vector3(side*.859,1.15,.373),.187 if side>0 else 0.)
		brick("walnut",side*-.429,0.,.039,.836,1.96,.078,Color("a27659"))
		trim("walnut",Vector3(side*-.429,0.,.085),.695,1.796,.057,.046,DARK)
		draw_handle(Vector3(-side*.723,-.013,.113),.111,PATINA)
		pop()
	archive_box(Vector3(.128,2.298,.018),.761,.294,.592,.049)
	pop()
