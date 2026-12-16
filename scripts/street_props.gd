extends "res://scripts/props.gd"
## Shopfronts and street furniture in a short, pre-demolition commercial lane.
const GUTTER=Color("625f56")
const ZINC=Color("9b9990")
const GREEN_PAINT=Color("1f584f")
const OLD_CONCRETE=Color("908571")
const BRICK=Color("7d5542")
const OXIDE=Color("763d29")
const TARMAC=Color("343638")
const BIKE=Vector3(6.65,.0,1.066)
const KEY_HOOK=Vector3(.764,.947,.184)

func bicycle()->void:
	begin("Roadster",BIKE,.067)
	block(Vector3(.142,.532,.015),Vector3(2.273,1.063,.575))
	for px in [-.566,.583]:
		var at:=Vector3(px,.36,0.)
		ring("rubber",at,Z,.338,.0243,Color("aeb0b1"),44,8)
		ring("chrome",at,Z,.314,.009,Color("afa494"),42,5)
		ring("iron",at,Z,.3,.0039,ZINC,40,4)
		tube("chrome",at-Z*.082,at+Z*.082,.034,WHITE,12)
		for i in 27:
			var v:=Vector3(sin(TAU*i/27.),cos(TAU*i/27.),.0)
			tube("chrome",at+Z*(.034 if i%2==0 else -.034),at+v*.309,.00136,Color("a8b5ac"),4,-1.,false)
		var line:=PackedVector3Array()
		for j in 16:
			var angle:=lerpf(-1.66,1.234,j/15.)
			line.append(at+Vector3(sin(angle),cos(angle),.0)*.385)
		cord("iron",line,.022,ZINC,7)
		shadow(Vector3(px,.008,.0),.54,.176,.82)
	var accent:=Color("af231b")
	var hub:=Vector3(-.087,.294,.0)
	var seat:=Vector3(-.234,.854,.0)
	var tip:=Vector3(.412,.903,.0)
	var front:=Vector3(.478,.681,.0)
	tube("paint",seat,hub,.024,accent,12)
	tube("paint",seat-Y*.073,tip-Y*.059,.021,accent,12)
	tube("paint",hub,front,.024,accent,12)
	tube("paint",tip,front-Y*.023,.031,accent,12)
	for signum in [-1.,1.]:
		var axle:=Vector3(-.566,.36,signum*.067)
		for dest in [seat,hub]:
			tube("paint",axle,dest,.013,accent,8)
		tube("paint",Vector3(.583,.36,signum*.054),front,.018,accent,8)
		tube("iron",axle,Vector3(-.76,.791,signum*.134),.008,ZINC,6)
		tube("iron",axle,Vector3(-.368,.791,signum*.134),.008,ZINC,6)
		tube("iron",Vector3(-.91,.79,signum*.134),Vector3(-.268,.79,signum*.134),.009,ZINC,7)
	for j in 8:
		tube("iron",Vector3(-.835+j*.071,.791,-.137),Vector3(-.835+j*.071,.791,.137),.007,ZINC,6)
	box("paint",Vector3(-.937,.744,0.),Vector3(.031,.058,.126),Color("b32013"))
	tube("chrome",seat-Y*.086,seat+Y*.103,.016)
	ell("leather",seat+Y*.078,Vector3(.147,.044,.096),Color("362820"),18)
	tube("chrome",tip-Y*.094,tip+Y*.2-X*.055,.017)
	tube("chrome",tip+Y*.2-X*.055,tip+Y*.2+X*.071,.018)
	tube("chrome",tip+Y*.2+X*.05-Z*.224,tip+Y*.2+X*.05+Z*.224,.012)
	for s:float in [-1.,1.]:
		var a:=tip+Y*.2+X*.05+Z*(.224*s)
		var b:=a+Vector3(-.13,.044,.056*s)
		tube("chrome",a,b,.014)
		tube("rubber",b,b-X*.121,.022)
		tube("chrome",b-Y*.046,b-Y*.06-X*.098,.009)
		sag(a,hub,.147,.004)
	cylinder("chrome",Vector3(.39,1.156,.237),.04,.046)
	ell("brass",Vector3(.39,1.184,.237),Vector3(.049,.028,.049),WARM)
	ring("iron",hub+Z*.076,Z,.118,.013,ZINC,25,5)
	sag(hub+Y*.117+Z*.076,Vector3(-.566,.403,.076),.005,.007)
	sag(hub-Y*.117+Z*.076,Vector3(-.566,.32,.076),.008,.007)
	for s:float in [-1.,1.]:
		var k:=hub+Vector3(.076,.112,.106)*s
		tube("chrome",hub+Z*(.1*s),k,.012)
		brick("rubber",k.x,k.y,k.z*1.7,.107,.029,.133)
	tube("iron",hub-X*.222,Vector3(-.466,.008,-.246),.012)
	# Wire basket with a clipped-on brass key and a red ribbon.
	var basket:=Vector3(.762,.797,0.)
	box("iron",basket,Vector3(.381,.022,.384),GUTTER)
	for j in 5:
		var h:=j*.065
		var r:=.184+j*.007
		for s:float in [-1.,1.]:
			var side:=basket+Vector3(0.,h,r*s)
			tube("iron",side-X*r,side+X*r,.0056,ZINC,5)
			side=basket+Vector3(r*s,h,0.)
			tube("iron",side-Z*r,side+Z*r,.0056,ZINC,5)
	for j in 12:
		var u:float=lerpf(-.181,.181,j/11.)
		for s:float in [-1.,1.]:
			tube("iron",basket+Vector3(u,0.,s*.183),basket+Vector3(u*1.15,.261,s*.213),.0034,GUTTER,4)
			tube("iron",basket+Vector3(s*.183,0.,u),basket+Vector3(s*.213,.261,u*1.15),.0034,GUTTER,4)
	paper_stack(basket+Y*.022,3,.14,.21,.272)
	begin("StreetKey",KEY_HOOK+Z*.054,Vector3(0.,.18,.08))
	cord("silk",[Vector3(-.013,.0,.0),Vector3(.064,.117,.0),Vector3(-.014,.136,-.028),Vector3(-.074,.079,.007),Vector3(.006,.0,.0)],.012,Color("e42a17"))
	ring("brass",V,Z,.042,.008,Color("ffd474"),20,6)
	ring("brass",-Y*.058,Z,.032,.011,Color("ffe189"),18,5)
	brick("brass",.0,-.151,.0,.021,.121,.015,Color("ffcc5a"))
	brick("brass",.017,-.192,.0,.057,.025,.014,WARM)
	brick("brass",.012,-.16,.0,.03,.016,.016,WARM)
	ell("key_glint",Vector3(.019,-.087,.011),Vector3(.009,.011,.009))
	finish()
	mark("street_bike",KEY_HOOK+Z*.064,.821,2.251)
	finish()

func pole(p:Vector3,arm:=1.,lit:=true,idx:=0)->void:
	push(p)
	tube("lime",V,Y*7.164,.151,Color("8e9292"),14,.114)
	block(Y*.929,Vector3(.345,1.86,.345))
	for j in 8:
		tube("paint",Y*(.12+j*.142),Y*(.12+j*.142+.147),.156,BLACK if j%2 else Color("cc932c"))
	for h in [1.47,1.51,2.96,3.3,4.43,4.797,5.932]:
		ring("iron",Y*h,Y,.147,.023,GUTTER,15,4)
	brick("iron",0.,2.632,.172,.369,.479,.23,ZINC)
	brick("black",0.,2.66,.296,.238,.172,.024)
	brick("glass",0.,2.66,.31,.209,.127,.012)
	for j in 4:
		sag(Vector3(j*.067-.101,2.415,.187),Vector3(-.1,1.723,.127),.318,.008)
	poster("alley_notice",Vector3(.0,1.864,.171),.295,.412,Vector3(.0,.0,.109),Color("cdc6b1"))
	for h in [5.447,6.764]:
		brick("iron",.0,h,0.,.123,.072,2.44,GUTTER)
		for zz in [-1.,-.56,.56,1.]:
			cylinder("porcelain",Vector3(0.,h+.13,zz),.059,.257)
			for j in 4:
				ring("porcelain",Vector3(0.,h+.075+j*.038,zz),Y,.066,.014,WHITE,10,4)
	if lit:
		tube("iron",Y*4.71,Vector3(0.,5.12,1.02*arm),.052,ZINC)
		tube("iron",Vector3(0.,5.12,1.02*arm),Vector3(0.,5.12,1.73*arm),.043,ZINC)
		tube("iron",Y*4.23,Vector3(0.,5.09,1.01*arm),.021,GUTTER)
		var base:=Vector3(0.,4.96,1.735*arm)
		tube("iron",base,base+Y*.21,.327,Color("36473e"),16,.084)
		tube("ice",base-Y*.032,base,.27,WHITE,22)
		ell("ice",base,Vector3(.191,.081,.191))
		lamp("streetlamp"+str(idx),base-Y*.163,Color("b3ecf3") if idx!=2 else Color("ffe1a2"),8.2,9.751,true,Vector3(-1.,0.,2.7*arm),58.,1.1)
	pop()

func umbrella(p:Vector3,rot:float)->void:
	push(p,Vector3(0.,rot,-1.132))
	tube("iron",-Y*.72,Y*.127,.012,ZINC)
	cord("rubber",[-Y*.71,Vector3(.01,-.763,0.),Vector3(.065,-.781,.0),Vector3(.106,-.742,0.),Vector3(.097,-.684,.0)],.017)
	for j in 12:
		var a:=j*TAU/12.
		var b:=(j+1)*TAU/12.
		var first:=Vector3(cos(a),0.,sin(a))
		var last:=Vector3(cos(b),0.,sin(b))
		var tone:=Color("952422") if j%3==0 else Color("b31e19")
		tri("silk",Y*.071,first*.322,last*.322,tone)
		tri("silk",Y*.071,last*.322,first*.322,Color("70271f"))
		quad("silk",first*.322,first*.558-Y*.171,last*.558-Y*.171,last*.322,tone)
		quad("silk",first*.322,last*.322,last*.558-Y*.171,first*.558-Y*.171,Color("70271f"))
		cord("iron",[Y*.074,first*.325+Y*.002,first*.575-Y*.177],.004,GUTTER,4)
		ell("rubber",first*.571-Y*.171,Vector3.ONE*.015,WHITE,7,4)
	pop()
	shadow(p*Vector3(1.,0.,1.)+Y*.015,1.236,.72)

func air_conditioner(p:Vector3,rot:=.0)->void:
	push(p,rot)
	brick("iron",0.,.0,0.,.94,.547,.362,Color("c0bdac"))
	brick("iron",.35,.0,.183,.224,.526,.034,GUTTER)
	disc("black",Vector3(-.139,.0,.186),Z,.235,WHITE,22)
	for j in 7:
		ring("iron",Vector3(-.139,.0,.189),Z,.042+j*.031,.006,ZINC,20,4)
	for j in 10:
		brick("iron",.334,.174-j*.041,.213,.16,.012,.014,BLACK)
	for j in [-.293,.293]:
		brick("iron",j,-.294,.0,.06,.071,.478,OXIDE)
		tube("iron",Vector3(j,-.309,.213),Vector3(j,-.51,-.18),.023,GUTTER,5)
	sag(Vector3(.433,-.014,.0),Vector3(.784,-.23,-.274),.381,.024,"rubber")
	pop()

func barricade(p:Vector3,angle:float)->void:
	push(p,angle)
	for side in [-1.,1.]:
		for dz in [-1.,1.]:
			beam("iron",Vector3(side*1.249,0.,dz*.398),Vector3(side*1.249,1.233,0.),.073,.073,OXIDE)
	for h in [.48,1.01]:
		brick("walnut",0.,h,.091,3.032,.222,.103,Color("dfc590"))
		for j in 13:
			push(Vector3(-1.32+j*.22,h,.153),Vector3(0.,0.,-.39))
			brick("paint",.0,.0,.0,.129,.239,.01,Color("9d2619"))
			pop()
	poster("alley_closed",Vector3(.0,.73,.207),1.196,.508)
	block(Vector3(.0,.636,.0),Vector3(3.023,1.272,.666))
	pop()

func drain_pipe(x:float,length:=7.)->void:
	tube("iron",Vector3(x,.228,.166),Vector3(x,length,.166),.067,ZINC,9)
	for j in range(1,int(length)):
		ring("iron",Vector3(x,j+.08,.163),Y,.068,.021,GUTTER,9,4)
	tube("iron",Vector3(x,.243,.166),Vector3(x,.098,.334),.065,ZINC,9)
	disc("inside",Vector3(x,.098,.339),Vector3(0.,-1.,1.),.047,WHITE,9)
