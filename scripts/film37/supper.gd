extends "res://scripts/film37/flat_walls.gd"
## Saucer, one-sided fish, bowl and hand marks for the family supper.

func pan(p:Vector3,r:float,h:float,tone:=WHITE,food:=false)->void:
	push(p)
	tube("porcelain",V,Y*h*.23,r*.51,tone,25,r*.63)
	tube("porcelain",Y*h*.23,Y*h*.72,r*.63,tone,25,r*.935,false)
	tube("porcelain",Y*h*.72,Y*h,r*.935,tone,25,r,false)
	tube("porcelain",Y*h,Y*h*.26,r*.961,tone,25,.592*r,false)
	disc("porcelain",Y*h*.28,Y,r*.614,tone,27)
	ring("porcelain",Y*h,Y,r,.0039,tone,27,6)
	ring("paint",Y*(h-.006),Y,r*.997,.003,LEAF,26,6)
	if food:
		ell("porcelain",Y*h*.78,Vector3(.865*r,.498*h,.865*r),WHITE,19,9)
		for i in 41:
			var d:=Z.rotated(Y,i*2.394)
			var f:=chance(.0,.82)
			ell("paint",Y*h*(1.274-.478*f*f)+d*f*r,Vector3(.004,.0036,.007),PLASTER,6,4)
	pop()

func melon(p:Vector3)->void:
	push(p)
	var shade:=Color("d6372c")
	var green:=Color("26714c")
	var r:=.142
	for i in 7:
		var a:=PI*i/14.
		tube("paint",Y*(.002+r*(1.-cos(a))),Y*(.002+r*(1.-cos(a+PI/14.))),r*sin(a)+.001,green,26,r*sin(a+PI/14.),false)
	disc("porcelain",Y*(r+.002),Y,r-.003,WHITE,36)
	disc("paint",Y*(r+.003),Y,r-.013,shade,36)
	for j in 13:
		var p1:=Z.rotated(Y,j*TAU/13.)
		ell("paint",p1*chance(.071,.108)+Y*(r+.004),Vector3(.0037,.0027,.0072),INK,7,4)
		var stripe:=PackedVector3Array()
		for i in 12:
			var a:=i*TAU_4/11.
			stripe.append(p1*(r*sin(a)+.001)+Y*(r*(1.-cos(a))+.002))
		cord("paint",stripe,.0047,Color("729444"))
	ell("paint",Y*(r+.001),Vector3(.057,.019,.057),shade,22,7)
	ell("chrome",Vector3(.046,.16,-.027),Vector3(.019,.008,.028),WHITE)
	tube("chrome",Vector3(.046,.16,-.027),Vector3(.077,.239,-.177),.0046,WHITE,7,.0091)
	mark("melon",Y*.144,.218,2.2)
	pop()

func fish_course()->void:
	begin("BluePlate",TABLE+Vector3(.071,.811,.093),-.28)
	push(V,Basis.from_scale(Vector3(1.59,1.,.932)))
	pan(V,.214,.041,WHITE)
	disc("porcelain",Y*.018,Y,.178,WHITE,31)
	for i in 21:
		var p:=Z.rotated(Y,TAU*i/21.)*.193+Y*.033
		ell("paint",p,Vector3(.005,.004,.008),LEAF,8,5)
	pop()
	mark("fish",Y*.094,.342,2.378)
	for i in 26:
		var p:=Z.rotated(Y,i*2.4)*chance(.113,.157)
		p.x*=1.176
		p.y=.045
		tube("paint",p,p+Vector3(chance(-.037,.023),.007,chance(.0,.051)),.005,LEAF if i%3!=1 else CHERRY,7)
	begin("PrintFish",Y*.051)
	var silver:=Color("9a9582")
	ell("paint",V,Vector3(.183,.041,.083),silver,28,10)
	ell("paint",Vector3(.158,.0,.0),Vector3(.058,.039,.061),Color("786452"),18,9)
	for x:float in [-.122,-.069,-.016,.037,.09]:
		cord("paint",[Vector3(x-.035,.026,-.063),Vector3(x,.043,-.021),Vector3(x+.031,.039,.037),Vector3(x+.032,.021,.063)],.004,Color("c5bda4"))
	ell("paint",Vector3(.176,.036,-.023),Vector3(.014,.007,.014),WHITE)
	ell("paint",Vector3(.176,.041,-.023),Vector3(.009,.003,.008),INK)
	for k in 16:
		tube("paint",Vector3(-.142,.0,.0),Vector3(-.257+sin(k/15.*PI)*.031,.0,.01*(k-7.5)),.0065,silver,6,.0057)
	finish()
	finish()

func chair(p:Vector3,yaw:float,high:=.439)->void:
	push(p,yaw)
	shadow(V,.634,.646)
	roundbox("walnut",Y*high,Vector3(.475,.051,.47),.041,MAPLE)
	for s:float in [-1.,1.]:
		for d:float in [-1.,1.]:
			var foot:=Vector3(.192*s,.0,.182*d)
			beam("walnut",foot,foot+Y*(high if d>0 else high+.511),.047,.052,CLOVER)
		brick("walnut",s*.172,.18,.0,.038,.047,.37,CLOVER)
	roundbox("walnut",Vector3(.0,high+.438,-.187),Vector3(.49,.131,.061),.022,MAPLE)
	for k in 5:
		brick("walnut",.071*(k-2),high+.203,-.184,.026,.374,.034,MAPLE)
	block(Y*high,Vector3(.451,high*2.,.451))
	pop()

func dining()->void:
	begin("Dining",TABLE)
	shadow(V,2.84,2.84)
	cylinder("walnut",Y*.765,1.018,.091,MAPLE,63)
	ring("walnut",Y*.749,Y,1.015,.019,CLOVER,58)
	ring("brass",Y*.791,Y,1.018,.0073,WARM,58)
	cylinder("walnut",Y*.703,.939,.128,CLOVER,54)
	cylinder("walnut",Y*.385,.166,.58,CLOVER,19)
	for j in 4:
		push(V,TAU_4*j)
		beam("walnut",Vector3(.0,.329,.0),Vector3(.0,.085,.58),.121,.127,MAPLE)
		cylinder("walnut",Vector3(.0,.061,.58),.071,.122,CLOVER)
		pop()
	block(Y*.393,Vector3(1.54,.804,1.53))
	block(Y*.393,Vector3(1.96,.804,.887))
	block(Y*.393,Vector3(.893,.804,1.96))
	for a:float in [.063,3.227,4.736]:
		push(V,a)
		pan(Vector3(.0,.81,.754),.094,.088,WHITE,true)
		pan(Vector3(.196,.81,.665),.077,.056,WHITE)
		for dx:float in [.104,.119]:
			tube("walnut",Vector3(dx,.823,.674),Vector3(dx+.034,.817,.953),.0038,Color("af6336"),8,.0051)
		chair(Z*1.219,PI)
		pop()
	melon(Vector3(-.351,.81,-.236))
	mug(Vector3(.36,.811,-.401),SMOKE,.762)
	bottle(Vector3(.186,.811,-.493),.276,"jade")
	pan(Vector3(-.366,.812,.291),.155,.056)
	for k in 23:
		var v:=Z.rotated(Y,k*2.399)*chance(.0,.11)+Vector3(-.366,.864,.291)
		ell("paint",v,Vector3(.032,.029,.025),Color("c36134").lightened(chance(.0,.22)),8,6)
	brick("linen",.633,.814,.262,.361,.007,.337,Color("b99866"))
	brick("brass",.639,.82,.269,.246,.009,.012,WARM)
	brick("brass",.639,.82,.269,.012,.009,.248,WARM)
	mark("mounted",WATCH-TABLE,.405,2.467)
	camera_prop(WATCH-TABLE,2.103,"Mounted",1.32)
	begin("MountedLamp",WATCH-TABLE+Vector3(.064,.098,.0))
	ell("red",V,Vector3.ONE*.013)
	finish()
	finish()
	fish_course()

func counter()->void:
	begin("Kitchen")
	cabinet(Vector3(-4.721,.0,-3.023),2.391,.841,.713,3,2,.0,Color("6f8474"),false)
	brick("tile",-4.721,.872,-3.023,2.543,.046,.814,SMOKE)
	block(CHAIRS[0]+Y*.706,Vector3(.431,1.429,.431))
	begin("Basin",BOWL-Y*.038)
	pan(V,.173,.135)
	disc("paint",Y*.072,Y,.142,Color("deb958"),31)
	finish()
	mark("bowl",BOWL+Z*.139,.326,2.406)
	mark("mum",CHAIRS[0]+Y*1.433+Z*.234,.371,2.966)
	roundbox("walnut",Vector3(-5.21,.916,-2.946),Vector3(.552,.042,.386),.039,Color("c9965c"))
	for i in 11:
		var p:=Vector3(-5.354,.944,-2.846-i*.017)
		tube("paint",p,p+Vector3(.262,.006,chance(-.094,.038)),.009,LEAF,7,.006)
	for i in 3:bottle(Vector3(-5.782+i*.144,.896,-2.94),chance(.19,.297),"wine",3)
	cabinet(Vector3(-6.953,.0,-4.634),3.968,.837,.711,5,2,TAU_4,LEAF,false)
	brick("tile",-6.91,.878,-4.622,.812,.062,4.073,PLASTER)
	for i in 2:
		var p:=Vector3(-6.887,.928,-4.27-.721*i)
		cylinder("iron",p,.237,.049,BLACK,21)
		push(p+Y*.022)
		tube("iron",V,Y*.187,.127,INK,27,.296,false)
		tube("iron",Y*.187,Y*.01,.289,BLACK,27,.127,false)
		for d:float in [-1.,1.]:
			ring("iron",Vector3(.0,.16,d*.29),X,.065,.011,INK)
		disc("iron",Y*.195,Y,.297,DULL,27)
		tube("iron",Y*.198,Y*.261,.282,DULL,26,.067)
		cylinder("bakelite",Y*.279,.048,.043)
		pop()
		brick("enamel",-7.053,1.999,p.z,.718,.227,.738,DEEP)
		cylinder("iron",Vector3(-7.113,2.61,p.z),.213,1.219,DULL)
		brick("lamp",-6.845,1.875,p.z,.109,.017,.567)
	cabinet(Vector3(-3.945,.0,-6.267),4.978,.835,.817,5,2,.0,LEAF,false)
	brick("tile",-3.953,.877,-6.234,5.114,.066,.939,SMOKE)
	for k in 8:
		pan(Vector3(-3.523,.911+k*.022,-6.144),.138,.043)
	for k in 4:bottle(Vector3(-5.613+k*.204,.912,-6.166),chance(.246,.38),"wine",k)
	basin()
	fridge()
	finish()

func basin()->void:
	push(FAUCET)
	roundbox("chrome",Vector3(.0,-.28,.0),Vector3(.949,.047,.58),.083)
	roundbox("enamel",Vector3(.0,-.249,.0),Vector3(.789,.039,.477),.079,DEEP)
	for j in 4:ring("chrome",Vector3(.0,-.226,.064),Y,.064+j*.041,.0024,DULL,29)
	var points:=PackedVector3Array([Vector3(.0,-.294,-.236)])
	for i in 19:points.append(Vector3(.0,.138*sin(PI*i/18.),-.128*cos(PI*i/18.)-.108))
	points.append(Vector3(.0,-.076,.02))
	cord("chrome",points,.022,WHITE,12)
	begin("Stream",Vector3(.0,-.075,.021))
	for k in 5:
		var a:=X.rotated(Y,k*1.258)*.013
		tube("ice",V,a-Y*.153,.0028,Color("6f9594"),5)
	finish()
	mark("tap",Vector3(.0,-.071,.11),.386,2.124)
	plant(Vector3(.512,-.29,.047),.626,17)
	for i in 7:
		push(Vector3(.511+cos(i*2.41)*.087,.134+sin(i*3.473)*.064,.053+sin(i*2.41)*.092),Vector3(-.67,i*.56-.81,.16))
		flower(5,.039,i==2)
		pop()
	pop()

func fridge()->void:
	push(Vector3(-1.145,.0,-5.139),-TAU_4)
	roundbox("enamel",Y*.903,Vector3(.898,1.784,.803),.075,SMOKE)
	block(Y*.893,Vector3(.906,1.805,.902))
	for door in [[.617,1.138],[1.492,.54]]:
		roundbox("enamel",Vector3(.0,door[0],.413),Vector3(.901,door[1],.148),.053,Color("c8c892"))
		brick("chrome",-.338,door[0],.525,.049,.281,.062)
	text3d("双  燕",Vector3(.161,1.534,.491),.081,PATINA)
	brick("paper",.012,.823,.496,.278,.324,.004,PLASTER)
	text3d("记得买葱\n别忘了！",Vector3(.012,.824,.499),.052,INK)
	ell("paint",Y*.956+Z*.502,Vector3(.031,.031,.014),CHERRY)
	plant(Y*1.793,.62)
	pop()
