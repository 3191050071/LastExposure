extends "res://scripts/reception.gd"

func darkroom() -> void:
	begin("Darkroom")
	# Sideboard, trays, and a condenser enlarger at the far end of the wet bench.
	cabinet(Vector3(-3.979,0.,-3.364),2.981,.838,.825,4,3,0.,Color("897668"),false)
	brick("tile",-3.981,.906,-3.361,3.107,.057,.963,Color("c6cebc"))
	for x in [-5.479,-2.489]:
		brick("iron",x,.957,-3.374,.026,.059,.987,DULL)
	tray(Vector3(-4.931,.942,-3.257),Color("c4b6a2"),0)
	tray(Vector3(-4.225,.942,-3.257),Color("d69d74"),1)
	tray(Vector3(-3.524,.942,-3.257),Color("839b85"),2)
	enlarger(Vector3(-2.877,.94,-3.435))
	# A metal hook and old porcelain thermometers.
	cord("chrome",[Vector3(-5.145,.929,-3.682),Vector3(-5.145,1.413,-3.682),Vector3(-5.145,1.413,-3.379),Vector3(-5.145,1.322,-3.379)],.021,WHITE,12)
	cylinder("chrome",Vector3(-5.145,1.252,-3.682),.052,.077,WHITE,16)
	tube("chrome",Vector3(-5.25,1.252,-3.682),Vector3(-5.00,1.252,-3.682),.014,WHITE)
	for i in 9:
		bottle(Vector3(-4.891+i*.189,.942,chance(-3.742,-3.615)),chance(.226,.359),"wine" if i%3!=0 else "jade",i%3)
	for x in [-4.359,-3.568]:
		beam("walnut",Vector3(x,.991,-3.505),Vector3(x+.206,1.047,-3.004),.019,.016,Color("c0aa89"))
		beam("walnut",Vector3(x+.038,.991,-3.506),Vector3(x+.207,1.06,-3.004),.019,.016,Color("c0aa89"))
	mark("trays",Vector3(-4.231,1.039,-3.133),.708,2.48)
	pinboard_print("rules",Vector3(-4.856,1.877,-3.836),.514,.725,-.045)
	mark("rules",Vector3(-4.853,1.912,-3.793),.388,2.73)
	brick("walnut",-3.772,1.565,-3.772,1.365,.042,.221,DARK)
	for i in 6:
		bottle(Vector3(-4.284+i*.191,1.598,chance(-3.8,-3.734)),chance(.267,.381),"wine",i%3)
	lab_clock(Vector3(-3.835,2.246,-3.786))
	drying_line(Vector3(-7.446,2.725,-2.502),Vector3(-2.164,2.793,-2.477),.245,17,true)
	drying_line(Vector3(-7.446,2.765,-1.676),Vector3(-2.164,2.85,-1.428),.173,12,false)
	# West storage.
	cabinet(Vector3(-7.167,0.,-1.658),2.461,.773,.586,3,3,TAU_4,Color("7a756a"))
	push(Vector3(-7.6,0.,-1.658),TAU_4)
	for i in 2:
		var h:=1.383+i*.506
		brick("walnut",0.,h,.278,2.415,.056,.348,Color("b0a484"))
		for f in [-1.,1.]:
			beam("iron",Vector3(f*1.002,h-.252,.12),Vector3(f*1.002,h,.396),.021,.028,DULL)
		for j in 10:
			var x:=(j-4.5)*.221
			if (j+i*3)%4!=0:
				bottle(Vector3(x,h+.031,chance(.243,.333)),chance(.225,.412),"wine" if j%3!=0 else "jade",j%3)
			else:
				for k in 4:
					brick("paper",x,h+.068+k*.083,.257,.19,.078,.189,Color("aa8257"))
					poster("film",Vector3(x,h+.068+k*.083,.353),.17,.067)
	paper_stack(Vector3(-.431,.815,.487),6,.08,.274,.302,"receipt")
	bookstack(Vector3(.42,.815,.503),4,.227)
	for i in 5:
		film_pack(Vector3(.623+i*.109,.815,.546),chance(-.395,.42))
	for k in 3:
		bottle(Vector3(-.739-.142*k,.815,.531),.317,"wine",k)
	pop()
	ventilation(Vector3(-2.16,2.026,-1.188),-TAU_4,"lab_fan")
	brick("iron",-2.214,1.444,-2.135,.154,.392,.284,DULL)
	brick("rubber",-2.303,1.422,-2.135,.041,.252,.182)
	brick("red",-2.331,1.508,-2.135,.022,.047,.111)
	pipe_run(Vector3(-2.178,1.617,-2.134),Vector3(-2.178,3.313,-2.134),.012)
	pipe_run(Vector3(-2.178,1.312,-2.134),Vector3(-2.178,0.,-2.134),.012)
	for i in 3:
		var p:=Vector3(-2.509,0.,-.546-.424*i)
		cylinder("iron",p+Y*.22,.177,.44,DULL,18)
		ring("brass",p+Y*.432,Y,.182,.012,PATINA,18)
		cylinder("paint",p+Y*.448,.168,.011,[CLOTH,BLACK,DARK][i],18)
		block(p+Y*.219,Vector3(.332,.438,.332))
	for i in 10:
		var p:=Vector3(-6.195+chance(-.459,.499),.0051+i*.001,-1.744+chance(-.32,.727))
		push(p,chance(-.81,.611))
		plane("paper",V,X*.131,-Z*.152,Color("ae9e84"))
		plane("strip",Y*.001,X*.114,-Z*.129,WHITE,photo_uv(rng.randi_range(0,15)))
		pop()
	# Safelight and the amber work light are intentionally a little apart.
	for spec in [[Vector3(-4.016,2.509,-2.991),"red"],[Vector3(-6.728,2.466,-1.461),"red"]]:
		push(spec[0])
		cylinder("iron",Y*.184,.116,.121,Color("6b6356"))
		cylinder("iron",Y*.589,.016,.709,DULL)
		tube("iron",Y*.068,Y*.146,.192,Color("58493e"),22,.116)
		cylinder(spec[1],V,.125,.158,WHITE,26)
		cylinder("iron",-Y*.084,.129,.018,DULL,26)
		for i in 8:
			var unit:=X.rotated(Y,TAU*i/8.)*.133
			tube("iron",unit-Y*.083,unit+Y*.075,.005,DULL,5)
		pop()
	lamp("safelight",Vector3(-4.068,2.338,-3.098),Color("ff2712"),3.851,3.671,true,null,42.,1.77)
	lamp("dev_glow",Vector3(-4.624,1.637,-2.817),Color("ff8757"),1.839,2.88,false,Vector3(-4.239,.934,-3.261),54.,.846)
	lamp("lab_west",Vector3(-6.693,2.314,-1.498),Color("ff2412"),3.559,3.636,false,null,45.,1.133)
	lamp("lab_gate",Vector3(-3.532,2.318,-.892),Color("ff1d0e"),1.817,2.97,false,null,41.,.924)
	lamp("lab_fan",Vector3(-2.278,2.042,-1.182),Color("76b2bf"),.526,1.57,false,null,41.,2.317)
	finish()

func tray(p:Vector3,col:Color,index:int) -> void:
	push(p)
	roundbox("porcelain",Y*.013,Vector3(.625,.026,.478),.046,col)
	for s:float in [-1.,1.]:
		brick("porcelain",0.,.045,.222*s,.62,.072,.023,col)
		brick("porcelain",.302*s,.045,0.,.025,.072,.436,col)
		brick("paint",0.,.076,.223*s,.629,.013,.03,Color("193532"))
		brick("paint",.302*s,.076,0.,.03,.013,.443,Color("193532"))
	brick("wine",0.,.045,0.,.581,.012,.423,[Color("563726"),Color("b88756"),Color("49666a")][index])
	if index==1:
		begin("wet_paper",Y*.054,.086)
		plane("paper",V,X*.438,-Z*.322,Color("e1dabe"))
		finish()
	poster("chem"+str([0,2,1][index]),Vector3(0.,.042,.245),.134,.071)
	pop()

func enlarger(p:Vector3)->void:
	push(p)
	roundbox("paint",V,Vector3(.54,.047,.662),.044,DULL)
	roundbox("paper",Vector3(0.,.029,.05),Vector3(.394,.015,.398),.02,WARM)
	cylinder("chrome",Vector3(0.,.695,-.256),.029,1.39)
	for i in 19:
		brick("rubber",0.,.063+i*.07,-.226,.026,.003,.003)
	brick("iron",0.,.946,-.134,.107,.135,.368,DULL)
	tube("bakelite",Vector3(-.123,.925,-.243),Vector3(.126,.925,-.243),.041)
	cylinder("bakelite",Vector3(0.,1.037,.047),.19,.292,WHITE,26)
	ell("bakelite",Vector3(0.,1.189,.047),Vector3(.189,.148,.189),WHITE,22,9)
	for y in [.893,1.121,1.195]:
		cylinder("chrome",Vector3(0.,y,.047),.192,.012,WHITE,24)
	brick("iron",0.,.843,.047,.398,.055,.404,DULL)
	brick("bakelite",0.,.795,.047,.321,.042,.319)
	for i in 7:
		var sz:=.295-i*.017
		brick("rubber",0.,.754-i*.034,.047,sz,.018,sz)
		brick("inside",0.,.746-i*.034,.047,sz-.017,.028,sz-.017)
	for i in 4:
		cylinder("chrome" if i%2==0 else "bakelite",Vector3(0.,.493-i*.026,.047),.071-i*.005,.028)
	cylinder("dot",Vector3(0.,.394,.047),.041,.014)
	cord("cord",[Vector3(0.,1.337,.049),Vector3(.066,1.412,-.053),Vector3(.108,1.369,-.203),Vector3(.141,.664,-.232),Vector3(.15,.117,-.261)],.012)
	pop()

func lab_clock(p:Vector3)->void:
	push(p)
	roundbox("bakelite",V,Vector3(.381,.373,.069),.026)
	disc("@clock",Z*.046,Z,.154,WHITE,32)
	beam("bakelite",Z*.051,Vector3(.078,.056,.052),.012,.01)
	beam("paint",Z*.055,Vector3(-.014,-.101,.057),.008,.008,CLOTH)
	pop()

func drying_line(a:Vector3,b:Vector3,drop:float,n:int,strip:bool)->void:
	sag(a,b,drop,.005,"cord",WHITE,26)
	for i in n:
		var t:=(i+.35+chance(-.122,.14))/n
		var pos:=a.lerp(b,t)-Y*drop*4*t*(1.-t)
		if (not strip and i%3==1) or (i==0 and strip):
			continue
		push(pos,Vector3(chance(-.188,.128),chance(-.315,.308),chance(-.136,.112)))
		brick("walnut",-.022,-.011,.018,.026,.099,.019,WARM)
		brick("walnut",-.022,-.011,-.009,.024,.098,.014,WARM)
		brick("brass",-.022,.009,.02,.031,.025,.016,PATINA)
		if strip or i%4==0:
			var length:=rng.randi_range(2,5)
			for j in length:
				var p:=-Y*(.088+.126*j)+Z*.004*j*j
				push(p,Vector3(-.04*j,0.,0.))
				plane("strip",V,X*.122,Y*.122,Color("c69169"),photo_uv((i+j*3)%16))
				for f:float in [-1.,1.]:
					brick("rubber",f*.071,0.,0.,.021,.127,.004)
					for k in 4:
						brick("paint",f*.071,.031*(k-1.5),.003,.011,.016,.004,Color("ccb185"))
				pop()
		else:
			var q:=-Y*.161
			brick("paper",0.,-.161,0.,.217,.284,.003,Color("e0d3bd"))
			plane("crowd",q+Z*.003,X*.197,Y*.255,WHITE,photo_uv(i%16))
			plane("crowd",q-Z*.003,-X*.197,Y*.255,WHITE,photo_uv(i%16))
		pop()

func ventilation(p:Vector3,rot:float,id:String)->void:
	push(p,rot)
	brick("inside",0.,0.,0.,.79,.78,.065)
	trim("iron",Z*.058,.825,.822,.059,.101,DULL)
	ring("iron",Z*.082,Z,.345,.031,DULL,26)
	var fan:=begin(id,Z*.063)
	for k in 5:
		push(V,Vector3(0.,0.,TAU*k/5.))
		ell("iron",Vector3(.036,.183,.0),Vector3(.093,.152,.022),DULL,9,5)
		pop()
	disc("brass",Z*.032,Z,.075,PATINA,18)
	spins.append([fan,Z,3.31])
	finish()
	for i in 11:
		brick("iron",0.,(i-5)*.059,.122,.706,.016,.036,Color("716359"))
	pop()
