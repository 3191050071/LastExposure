extends "res://scripts/film37/flat_walls.gd"
## Saucer, one-sided fish, bowl and hand marks for the family supper.

func pan(p:Vector3,r:float,h:float,tone:=WHITE,food:=false)->void:
	push(p)
	shadow(V,2.18*r,2.18*r,.61)
	# Revolve the foot, the blue glaze on the lip, and the well together.
	var shallow:=h<r*.53
	var rim:=Color("244e79")
	var n:=44 if r>.16 else 28
	var curve:=[Vector2(.47,.0),Vector2(.47,.121),Vector2(.616,.175),
		Vector2(.778,.363),Vector2(.937,.706),Vector2(.978,.878),
		Vector2(.99,.936),Vector2(1.,.982),Vector2(.978,1.),Vector2(.959,.948),
		Vector2(.946,.88),Vector2(.922,.762),Vector2(.899,.708),
		Vector2(.769,.441),Vector2(.607,.303)]
	if shallow:
		curve[2]=Vector2(.759,.135)
		curve[3]=Vector2(.884,.361)
		curve[11]=Vector2(.928,.78)
		curve[12]=Vector2(.906,.683)
		curve[13]=Vector2(.85,.49)
		curve[14]=Vector2(.754,.303)
	disc("porcelain",V,-Y,r*.47,tone,n)
	for j in range(1,curve.size()):
		var a:Vector2=curve[j-1]*Vector2(r,h)
		var b:Vector2=curve[j]*Vector2(r,h)
		var slope:=(b-a).normalized()
		var c:Color=rim if j in [5,8,12] else tone
		for i in n:
			var d:=Z.rotated(Y,i*TAU/n)
			var e:=Z.rotated(Y,(i+1)*TAU/n)
			var left:=d*slope.y-Y*slope.x
			var right:=e*slope.y-Y*slope.x
			quad("porcelain",d*b.x+Y*b.y,e*b.x+Y*b.y,e*a.x+Y*a.y,d*a.x+Y*a.y,c,FULL,[left,right,right,left])
	disc("porcelain",Y*h*.303,Y,r*curve.back().x,tone,n)
	if food:
		ell("porcelain",Y*h*.78,Vector3(.865*r,.498*h,.865*r),WHITE,19,9)
		for i in 41:
			var d:=Z.rotated(Y,i*2.394)
			var f:=chance(.0,.82)
			ell("paint",Y*h*(1.274-.478*f*f)+d*f*r,Vector3(.004,.0036,.007),PLASTER,6,4)
	pop()

func melon(p:Vector3)->void:
	push(p)
	shadow(V,.264,.264,.61)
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

# The fish is a single photographic print. Oil, ginger and the plate
# remain in the room even after it has turned its blank back to us.
const FISH_LINE=[
	Vector4(-.176,.019,.013,-.008),Vector4(-.144,.023,.015,-.007),
	Vector4(-.107,.042,.025,-.004),Vector4(-.048,.067,.037,-.001),
	Vector4(.013,.079,.042,.001),Vector4(.073,.077,.04,.002),
	Vector4(.122,.067,.035,.001),Vector4(.163,.055,.031,-.001),
	Vector4(.198,.039,.027,-.004),Vector4(.232,.019,.015,-.007),
	Vector4(.239,.004,.007,-.008)]
const FISH_LIFT=.063

func carp(x:float,angle:float,offset:=.0)->Vector3:
	var point:Vector4=FISH_LINE[0]
	for j in range(1,FISH_LINE.size()):
		var l:Vector4=FISH_LINE[j-1]
		var r:Vector4=FISH_LINE[j]
		point=l.lerp(r,clampf((x-l.x)/(r.x-l.x),.0,1.))
		if x<=r.x:break
	return Vector3(point.x,(point.z+offset)*cos(angle)+point.w,(point.y+offset)*sin(angle))

func flanks()->void:
	var back:=Color("354854")
	var silver:=Color("667d82")
	var cream:=Color("ceb98c")
	var fin:=Color("956039")
	for i in range(1,FISH_LINE.size()):
		var x0:float=FISH_LINE[i-1].x
		var x1:float=FISH_LINE[i].x
		for j in 24:
			var a:=TAU*j/24.
			var b:=TAU*(j+1)/24.
			var v:=sin((a+b)*.5)
			var tint:=silver.lerp(cream,v) if v>.0 else silver.lerp(back,-v)
			if x0>=.122:tint=tint.lerp(Color("958267"),.48)
			var normals:=PackedVector3Array()
			for p:Vector2 in [Vector2(x0,a),Vector2(x1,a),Vector2(x1,b),Vector2(x0,b)]:
				var along:=carp(p.x+.013,p.y)-carp(p.x-.013,p.y)
				var arc:=carp(p.x,p.y+.03)-carp(p.x,p.y-.03)
				normals.append(arc.cross(along).normalized())
			quad("paint",carp(x0,a),carp(x1,a),carp(x1,b),carp(x0,b),tint,FULL,normals)
	# Half-moons on the silver flanks.
	for i in 14:
		for j in 8:
			var x:float=-.115+.016*i+(j%2)*.008
			var a:float=(j-4)*.263
			var s:float=.84+.16*sin(i*2.14+j*1.73)
			var tint:=Color("bed1c3").lerp(back,clampf(-a*.667+.165,.0,1.)).darkened(.18*(1.-s))
			var prev:=carp(x,a-.126,.0015)
			for k in range(1,5):
				var next:=carp(x-.005*sin(k*.785),a-.126+.063*k,.0015)
				var under:=carp(x+.003-.005*sin(k*.785),a-.126+.063*k,.0013)
				quad("paint",prev,prev+X*.0029,under,next,tint)
				prev=next
	# Forked tail with two translucent-looking webs and warm ribs.
	var prev_tip:=V
	for i in 25:
		var z:float=(i-12)/12.
		var tip:=Vector3(-.229-.045*pow(absf(z),1.6),-.015+.007*sin(8.*z),.087*z)
		var tip_root:=Vector3(-.156,-.007,z*.018)
		if i>0:
			var prior:=tip_root-Z*.0015
			var c:=fin.lerp(CHERRY,.279).lightened(.12*absf(z))
			quad("paint",prev_tip,prior,tip_root,tip,c)
			quad("paint",tip,tip_root,prior,prev_tip,c.darkened(.36))
		if i%2==0:tube("paint",tip_root,tip,.0028,Color("6a452c"),6,.001)
		prev_tip=tip
	for i in 15:
		var x:float=-.092+i*.013
		var p:=carp(x,-1.302,-.005)
		var ray:=Vector3(-.041,.0,-.027-.011*cos(i*.36))
		tube("paint",p,p+ray,.008,back.lerp(fin,.29),7,.004)
		tube("paint",p+Y*.006,p+ray+Y*.004,.0014,silver,5,.0007)
	for i in 8:
		var p:=carp(.117,.69,.001)
		var q:=carp(.046,.648+i*.093,.009)
		tube("paint",p,q,.0054,fin.lerp(cream,i*.082),6,.0037)
	# Gill, eye, lip and three cuts made before steaming.
	for k in 4:
		var path:=PackedVector3Array()
		for j in 15:
			var a:float=-.969+j*.144
			var x:=.147-.028*cos(a*1.483) if k==3 else -.066+k*.063-.037*a
			path.append(carp(x,a,.0018))
		cord("paint",path,.004 if k<3 else .0026,Color("805238"),6)
		if k<3:
			for j in path.size():path[j]+=Vector3(.003,.002,.0)
			cord("paint",path,.003,Color("ffe6c3"),6)
	var p:=carp(.183,-.315)
	ell("paint",p,Vector3(.016,.008,.017),Color("78532c"),15,7)
	ell("porcelain",p+Y*.004,Vector3(.012,.008,.013),Color("ffe599"),16,8)
	ell("paint",p+Y*.01,Vector3(.0072,.0037,.0072),Color("11151a"),13,7)
	ell("porcelain",p+Vector3(.0028,.013,-.0021),Vector3.ONE*.0028,WHITE,7,5)
	cord("paint",[carp(.235,.0,.001),carp(.228,.458,.002),carp(.198,.9,.003)],.0027,Color("522c23"))

func fish_course()->void:
	begin("BluePlate",TABLE+Vector3(.071,.811,.093),-.28)
	push(V,Basis.from_scale(Vector3(1.59,1.,.932)))
	pan(V,.214,.041,WHITE)
	disc("paint",Y*.018,Y,.177,Color("883015"),44)
	disc("paint",Y*.019,Y,.172,Color("582517"),44)
	for i in 24:
		var p:=Z.rotated(Y,TAU*i/24.)*.189+Y*.0285
		for s:float in [-1.,1.]:
			var q:=p.rotated(Y,.024*s)
			ell("porcelain",q,Vector3(.0048,.0025,.0048),Color("30628a"),7,4)
	pop()
	mark("fish",Y*.094,.342,2.378)
	for i in 47:
		var p:=Z.rotated(Y,i*2.4)*chance(.092,.141)
		p.x*=1.57
		p.y=.021
		if i%2==1:
			disc("porcelain",p,Y,chance(.003,.007),Color("d88e35"),8)
		else:
			var end:=p+Vector3(chance(-.041,.029),.001,chance(-.033,.029))
			tube("paint",p,end,.0036,[Color("427b33"),Color("e14226"),Color("f5bd54")][i%3],6)
	begin("PrintFish",Y*FISH_LIFT)
	flanks()
	for i in 17:
		var x:=chance(-.085,.114)
		var a:=chance(-.286,.419)
		var end:=clampf(x+chance(-.047,.062),-.104,.139)
		var c:Color=[Color("28763e"),Color("de321b"),Color("87ab34"),Color("eed66f")][i%4]
		var p:=carp(x,a,.008)
		var q:=carp(end,a+.271,.006)
		cord("paint",[p,(p+q)*.5+Y*chance(.002,.009),q],.0034,c,6)
	finish()
	finish()

func boneless(p:Vector3)->void:
	push(p)
	disc("paint",Y*.026,Y,.057,Color("99612e"),28)
	for side:float in [-1.,1.]:
		push(Vector3(.005*side,.038,.021*side),.16-side*.17)
		ell("paint",V,Vector3(.039,.017,.02),Color("d7ac7c"))
		for j in 5:
			var f:=1.-absf(j-2)*.096
			push(Vector3((j-2)*.013,.007*f,.0),Vector3(.0,.25,-.241))
			ell("porcelain",V,Vector3(.011,.017*f,.018*f),Color("f5dfb2"),9,5)
			pop()
		tube("paint",Vector3(-.014,.025,-.006),Vector3(.021,.025,.008),.003,Color("3a7f37"),6)
		pop()
	pop()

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
		if a<1.:boneless(Vector3(.196,.81,.665))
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
	shadow(-Y*.291,1.08,.714,.69)
	roundbox("chrome",-Y*.282,Vector3(.938,.025,.585),.064)
	plane("wash_basin",-Y*.259,X*.806,-Z*.446)
	# A stamped metal lip with white enamel sloping into the water.
	var edge:=[Vector2(.459,-.286),Vector2(.456,-.231),Vector2(.447,-.221),
		Vector2(.438,-.218),Vector2(.424,-.218),Vector2(.407,-.224),
		Vector2(.399,-.239),Vector2(.393,-.268)]
	for j in range(1,edge.size()):
		var a:Vector2=edge[j-1]
		var b:Vector2=edge[j]
		var slope:=(b-a).normalized()
		var path:=[]
		for k in 4:
			var o:Vector3=[Vector3(.333,.0,.152),Vector3(.333,.0,-.152),Vector3(-.333,.0,-.152),Vector3(-.333,.0,.152)][k]
			for i in 9:
				var d:=Z.rotated(Y,(k+i/8.)*TAU_4)
				path.append([o+d*(a.x-.333)+Y*a.y,o+d*(b.x-.333)+Y*b.y,d*slope.y-Y*slope.x])
		for i in path.size():
			var p0:Array=path[i]
			var p1:Array=path[(i+1)%path.size()]
			var tag:="chrome" if j<4 else "porcelain"
			quad(tag,p0[1],p1[1],p1[0],p0[0],WHITE,FULL,[p0[2],p1[2],p1[2],p0[2]])
	roundbox("chrome",Vector3(.0,-.184,-.253),Vector3(.367,.064,.08),.033,WHITE)
	for s:float in [-1.,1.]:
		var valve:=Vector3(.111*s,-.156,-.251)
		tube("chrome",valve,valve+Y*.087,.025,WHITE,14,.019)
		cylinder("chrome",valve+Y*.077,.043,.017,WHITE,16)
		cylinder("paint",valve+Y*.087,.022,.005,CHERRY if s<.0 else Color("355c86"))
	var points:=PackedVector3Array([Vector3(.0,-.294,-.236)])
	for i in 19:points.append(Vector3(.0,.138*sin(PI*i/18.),-.128*cos(PI*i/18.)-.108))
	points.append(Vector3(.0,-.076,.02))
	cord("chrome",points,.022,WHITE,12)
	cylinder("chrome",Vector3(.0,-.057,.02),.026,.042,WHITE,19)
	cylinder("rubber",Vector3(.0,-.079,.02),.022,.005,WHITE,19)
	cylinder("chrome",Vector3(.0,-.196,-.236),.039,.079,WHITE,20)
	begin("Stream",Vector3(.0,-.075,.021))
	tube("chrome",V,-Y*.187,.013,Color("bddfdf"),12,.008)
	for k in 6:
		var a:=X.rotated(Y,k*1.047)*.012
		tube("ice",a,a*.58-Y*.184,.0018,Color("56787c"),5)
		ell("ice",a*1.3-Y*(.175+sin(k*4.728)*.006),Vector3(.003,.004,.003),Color("5c898b"),7,4)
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
