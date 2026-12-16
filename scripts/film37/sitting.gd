extends "res://scripts/film37/foyer.gd"
## Backstage still-life setting. Portraits are photographed with an actual
## Godot camera, including the reflected photographer and the untrimmed edges.
const Family=preload("res://scripts/family.gd")
const SKIN=Color("db9b75")
const HAIR=Color("2e201a")
const MUM=Color("315043")
const HONEY=Color("f3c482")
const LINEN=Color("efe2c4")

func fingered(p:Vector3,toward:Vector3,up:Vector3,side:float,hue:=SKIN)->void:
	var z:=toward.normalized()
	var x:=up.cross(z).normalized()
	var y:=z.cross(x).normalized()
	push(p,Basis(x,y,z))
	ell("paint",.027*Z,Vector3(.034,.022,.048),hue,19,10)
	for j in 4:
		var s:=1.-absf(float(j)-1.57)*.13
		var a:=Z*.048+X*(j-1.5)*.015
		var b:=a+Z*.041*s+X*(j-1.5)*.002
		var c:=b+Z*.024*s-Y*.019
		tube("paint",a,b,.008,hue,8,.007)
		ell("paint",b,Vector3.ONE*.0072,hue)
		tube("paint",b,c,.007,hue,8,.005)
		ell("paint",c,Vector3.ONE*.0056,hue)
	var delta:=side*X
	var q:=delta*.047+Z*.041-Y*.009
	tube("paint",delta*.02+Z*.011,q,.014,hue,11,.012)
	tube("paint",q,q+Z*.031-Y*.016,.011,hue,9,.008)
	pop()

func clothed_arm(a:Vector3,b:Vector3,c:Vector3,hue:Color)->void:
	var d:=a.lerp(b,.72)
	ell("silk",a,Vector3.ONE*.069,hue,21,13)
	tube("silk",a,d,.071,hue,20,.061)
	tube("linen",d,d+(b-a)*.038,.063,hue.lightened(.08),20)
	tube("paint",d,b,.046,SKIN,17,.041)
	ell("paint",b,Vector3.ONE*.042,SKIN,19,11)
	tube("paint",b,c,.044,SKIN,19,.027)
	ell("paint",c,Vector3.ONE*.028,SKIN)

func photographer(p:Vector3,rot:float)->void:
	push(p,rot)
	tube("linen",Y*.899,Y*1.392,.195,LINEN,27,.224)
	ell("linen",Y*1.39,Vector3(.227,.117,.217),LINEN,25,13)
	for j in 4:
		disc("porcelain",Vector3(-.022,1.056+j*.097,.207+j*.006),Z,.009,WARM)
	tube("paint",Y*1.41,Y*1.605,.081,SKIN,18)
	ell("paint",Y*1.615,Vector3(.113,.152,.105),SKIN,22,17)
	ell("leather",Y*1.693-Z*.014,Vector3(.121,.102,.132),HAIR,24,15)
	for j in 18:
		var s:=TAU*j/18.
		ell("leather",Vector3(.086*cos(s),1.725-.031*sin(s*3.),.101*sin(s)-.012),Vector3(.046,.034,.042),HAIR)
	for sign_x:float in [-1.,1.]:
		push(Vector3(sign_x*.068,1.48,.103),Vector3(.48,0.,sign_x*.632))
		brick("silk",0.,.0,.0,.084,.123,.03,LINEN)
		pop()
		ring("brass",Vector3(.048*sign_x,1.636,.112),Z,.041,.0047,WARM,21)
		disc("glass",Vector3(.048*sign_x,1.636,.113),Z,.039,BLACK)
		tube("brass",Vector3(.09*sign_x,1.64,.117),Vector3(.112*sign_x,1.637,.014),.004,WARM)
		ell("paint",Vector3(.112*sign_x,1.601,.0),Vector3(.021,.044,.021),SKIN)
		var a:=Vector3(.18*sign_x,1.389,.034)
		var b:=Vector3(.229*sign_x,1.358,.273)
		var c:=Vector3(.13*sign_x,1.544,.235)
		clothed_arm(a,b,c,LINEN)
		fingered(c,Vector3(-sign_x,.52,.04),Vector3(.0,.0,1.),sign_x)
		sag(Vector3(.096*sign_x,1.57,.207),a,.221,.007,"leather",DARK)
	tube("brass",Vector3(-.01,1.64,.117),Vector3(.01,1.64,.117),.004,WARM)
	camera_prop(Vector3(0.,1.589,.186),.0,"MirrorCamera",1.34)
	pop()

func machine(p:Vector3)->void:
	push(p,-.254)
	roundbox("walnut",V,Vector3(.588,.045,.302),.026,DARK)
	roundbox("bakelite",Y*.035,Vector3(.54,.041,.236),.016,INK)
	roundbox("enamel",Vector3(-.199,.142,0.),Vector3(.097,.211,.119),.038,BLACK)
	roundbox("enamel",Vector3(-.014,.251,0.),Vector3(.437,.103,.097),.047,BLACK)
	roundbox("bakelite",Vector3(.163,.211,.0),Vector3(.076,.147,.081),.034,BLACK)
	tube("chrome",Vector3(.159,.066,.0),Vector3(.159,.237,.0),.004)
	tube("brass",Vector3(.154,.064,.009),Vector3(.136,.064,-.019),.007)
	for side in [-1,1]:
		brick("brass",.021,.225,side*.049,.196,.004,.003,WARM)
	var hub:=Vector3(-.267,.247,.0)
	ring("chrome",hub,X,.079,.009,DULL,32)
	for j in 7:tube("chrome",hub,hub+Y.rotated(X,TAU*j/7.)*.079,.005,DULL)
	disc("brass",Vector3(-.114,.251,.051),Z,.032,WARM)
	cylinder("chrome",Y*.318,.004,.064)
	cylinder("silk",Y*.322,.018,.04,CLOTH)
	sag(Y*.33,Vector3(.157,.276,.019),.023,.0018,"red",CLOTH)
	pop()

func jasmines(library)->void:
	start(library)
	var fam:=Family.new()
	add_child(fam)
	fam.build(library)
	fam.reach(.42)
	fam.bodies[2].hide()
	for obj in fam.glints+fam.upper+fam.cuffs+fam.hands:obj.hide()
	var mum:Node3D=fam.bodies[0]
	mum.position=Vector3(-.425,.146,.0)
	mum.rotation=Vector3(.031,2.562,-.038)
	fam.necks[0].rotation=Vector3(-.033,-.37,-.126)
	var girl:Node3D=fam.bodies[1]
	girl.position=Vector3(.009,.0,-.124)
	girl.rotation=Vector3(.073,-2.842,.042)
	fam.necks[1].rotation=Vector3(.157,.234,.151)
	begin("Seamstress")
	var clip:=Vector3(-.089,1.564,-.013)
	push(clip,Vector3(-.081,-.408,.191))
	flower(5,.044,true)
	pop()
	var wrist:=Vector3(-.162,1.487,.033)
	clothed_arm(Vector3(-.268,1.215,.076),Vector3(-.162,1.195,.201),wrist,MUM)
	fingered(wrist,clip-wrist,Vector3(-.4,.21,1.),1.)
	ring("jade",wrist+Vector3(0.,-.046,.029),Vector3(0.,-.829,.476),.036,.006,Color("a3ba99"))
	var other:=Vector3(-.263,1.217,.101)
	clothed_arm(Vector3(-.126,1.319,-.136),Vector3(-.128,1.074,-.065),other,HONEY)
	fingered(other,Vector3(-.7,.9,-.26),Z,-1.)
	clothed_arm(Vector3(.173,1.318,-.147),Vector3(.202,1.079,-.176),Vector3(.133,.858,-.281),HONEY)
	# A dark glass door. Put the virtual photographer behind that plane at his
	# reflected distance. The brass muntins give the glass its depth cues.
	brick("lime",.0,1.316,-2.813,7.,2.851,.052,Color("91a093"))
	brick("enamel",-.57,.518,-2.746,6.,1.317,.056,GREEN)
	brick("walnut",.0,1.158,-2.711,6.,.058,.062,DARK)
	for j in 8:
		bottle(Vector3(-.38+j*.116,.895,-.93),.118+(j%3)*.047,"jade",-1,Color("cbb99c"))
	table(Vector3(-.411,.0,-.828),2.22,.881,.624,.0,DARK)
	machine(Vector3(-.821,.914,-.643))
	slipper(Vector3(-.199,.904,-.719),.68,true)
	paper_stack(Vector3(.197,.924,-.714),6)
	bookstack(Vector3(.37,.905,-.939),5,.086)
	framed("@lake",Vector3(-.149,1.759,-2.707),.769,.515,-1,.052,DARK)
	pinboard_print("portrait",Vector3(-.886,1.649,-2.641),.47,.69,-.045)
	plant(Vector3(.01,.0,-1.939),1.59,17)
	# Frosted side window, half-shut linen curtains.
	brick("lamp",-1.551,1.92,-1.914,1.126,1.767,.048,WARM)
	for j in 4:brick("walnut",-2.092+j*.361,1.92,-1.872,.038,1.779,.047,WOOD)
	for j in 5:brick("walnut",-1.551,1.195+j*.365,-1.874,1.148,.036,.056,DARK)
	for j in 16:
		var h:=1.17+.122*cos(j*1.154)
		tube("linen",Vector3(-1.184-j*.037,2.84-h,-1.737),Vector3(-1.093-j*.052,2.818,-1.81),.055,Color("b88457"),9,.053)
	photographer(Vector3(1.055,.012,-1.795),-.302)
	cabinet(Vector3(.88,0.,-1.07),.872,1.013,.39,2,3)
	trim("walnut",Vector3(.896,1.631,-.826),.889,1.253,.058,.082,DARK)
	for j in 2:
		brick("walnut",.456+j*.875,1.611,-.951,.053,1.213,.266,DARK)
		brick("brass",.534+j*.713,1.614,-.786,.012,1.153,.012,WARM)
	for j in [0,1,3]:brick("walnut",.877,1.104+j*.263,-.813,.852,.019,.026,DARK)
	finish()
	lamp("soft",Vector3(-1.266,1.658,-.381),Color("ffd29d"),3.65,4.,true,Vector3(-.12,1.28,.051),68.)
	lamp("rim",Vector3(.387,1.982,-.64),Color("ffcc76"),3.1,3.,true,Vector3(.043,1.485,-.03),62.)
	lamp("fill",Vector3(-.452,2.14,.984),Color("a4b4b0"),.714,2.37,false)
	lamp("alcove",Vector3(.773,1.851,-1.011),Color("ffdfac"),.71,1.86,false,Vector3(1.14,1.56,-1.57),43.)
	lamp("wall",Vector3(-.646,1.945,-1.331),Color("f9ba70"),.75,2.602,false,Vector3(-.18,1.553,-2.48),53.)
