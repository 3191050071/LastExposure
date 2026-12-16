extends "res://scripts/film37/foyer.gd"
## Stained plaster, enamel, green lower walls, 1990s municipal fittings.
const CERAMIC=Color("c7c4a6")
const MINT=Color("709f91")
const TILE=Color("527772")
const NIGHT=Color("1e3538")
const MILK=Color("dfd8ba")
const CROSS=Color("ad3024")
const SHEETS=Color("c2d7c9")
const WARD_FONT=preload("res://assets/fonts/NotoSerifSC-VF.ttf")

func panel_sign(p:Vector3,rot:float,words:String,w:float,h:float,ink:Color=NIGHT,base:Color=CERAMIC)->void:
	push(p,rot)
	brick("enamel",.0,.0,.0,w,h,.036,base)
	trim("paint",Z*.021,w-.035,h-.031,.005,.003,ink)
	var size:=minf(h*.57,w/(maxi(1,words.length())+.54))
	text3d(words,Z*.025,size,ink,SANS)
	if ink==MILK:
		var lettering:=parent_node.get_child(-1) as Label3D
		lettering.shaded=false
		lettering.modulate=Color("a2bbae")
	for s:float in [-1.,1.]:
		disc("chrome",X*s*(w*.5-.026)+Z*.026,Z,.007)
	pop()

func border(a:Vector3,b:Vector3,height:=3.32,rail:=true)->void:
	var length:=a.distance_to(b)
	var direction:=a.direction_to(b)
	push(a.lerp(b,.5),atan2(-direction.z,direction.x))
	brick("lime",.0,height*.5,-.094,length,height,.186,CERAMIC,true)
	brick("enamel",.0,.645,.004,length,1.298,.018,MINT)
	brick("paint",.0,1.301,.021,length,.038,.012,TILE)
	brick("paint",.0,1.382,.016,length,.007,.011,TILE)
	brick("walnut",.0,.071,.02,length,.143,.054,NIGHT)
	brick("lime",.0,height-.129,-.01,length,.21,.121,Color("999781"))
	if rail and length>.52:
		tube("chrome",Vector3(-length*.49,.837,.106),Vector3(length*.49,.837,.106),.028,DULL)
		for j in ceili(length):
			var x:float=length*(-.5+(j+.5)/ceili(length))
			tube("chrome",Vector3(x,.837,.012),Vector3(x,.837,.106),.016,DULL)
			disc("iron",Vector3(x,.837,.017),Z,.05,PATINA)
	for k in ceili(length*6):
		var y:=chance(.26,2.723)
		var x:=chance(-.49,.49)*length
		var wide:=chance(.011,.065)
		if k%2==0:
			plane("lime",Vector3(x,y,.019),X*wide,Y*chance(.007,.054),Color("bca776"))
		elif y<1.08:
			beam("paint",Vector3(x,y,.015),Vector3(x+wide,y-.011,.015),.003,.002,Color("616358"))
	pop()

func ward_gate(p:Vector3,rot:float,num:String,opened:bool,width:=1.47)->void:
	push(p,rot)
	for sign_x:float in [-1.,1.]:
		brick("walnut",sign_x*(width*.5+.025),1.164,.02,.093,2.33,.271,DEEP,true)
		brick("paint",sign_x*(width*.5+.083),1.164,.156,.025,2.33,.017,TILE)
		right_leaf(sign_x,width,opened)
	brick("lime",.0,2.783,.0,width+.134,1.073,.219,CERAMIC)
	brick("walnut",.0,2.302,.036,width+.187,.139,.274,DEEP)
	brick("glass",.0,2.526,.121,width-.038,.291,.021,Color("344647"))
	for i in 5:brick("iron",(i-2)*width*.196,2.526,.154,.019,.297,.024,DULL)
	if opened:brick("iron",.0,.009,.0,width,.017,.22,DULL)
	else:block(Vector3(.0,1.116,.0),Vector3(width,2.231,.244))
	panel_sign(Vector3(.0,2.829,.142),0.,num,1.027,.289)
	pop()

func right_leaf(s:float,width:float,opened:bool)->void:
	var half:=width*.5
	push(Vector3(s*half,.0,.036),s*(-1.64 if opened else .0))
	var x:float=-s*half*.5
	brick("enamel",x,1.115,.0,half-.032,2.221,.071,TILE)
	trim("walnut",Vector3(x,1.466,.038),half-.211,.603,.044,.031,DEEP)
	brick("glass",x,1.46,.047,half-.215,.59,.009,Color("657e7b"))
	brick("iron",x,.165,.038,half-.069,.271,.013,DULL)
	var px:=x-(half*.5-.109)*s
	for z in [-1.,1.]:
		tube("brass",Vector3(px,.857,z*.103),Vector3(px,1.136,z*.103),.019,WARM)
		for y in [.864,1.132]:tube("brass",Vector3(px,y,z*.103),Vector3(px,y,z*.034),.014,WARM)
	if opened:block(Vector3(x,1.114,.0),Vector3(half-.045,2.209,.079))
	pop()

func bench(p:Vector3,rot:float,n:=3)->void:
	push(p,rot)
	var w:=n*.551
	shadow(V,w+.21,.759)
	block(Y*.361,Vector3(w,.719,.577))
	for s:float in [-1.,1.]:
		var x:=s*w*.423
		beam("iron",Vector3(x,.077,.0),Vector3(x,.443,.0),.065,.053,TILE)
		beam("chrome",Vector3(x,.054,-.25),Vector3(x,.054,.281),.069,.046,DULL)
	for j in n:
		push(X*(j-(n-1)*.5)*.551)
		var c:Color=Color("365753") if j!=1 else Color("76503d")
		roundbox("enamel",Y*.456,Vector3(.498,.058,.452),.046,c)
		push(Vector3(.0,.677,-.229),Vector3(-.126,0.,.0))
		roundbox("enamel",V,Vector3(.487,.417,.044),.051,c)
		for k in 6:
			brick("inside",.0,-.11+.047*k,.026,.279,.012,.004)
		pop()
		for s:float in [-1.,1.]:
			var axis:=X*s*.207
			beam("chrome",axis+Vector3(.0,.409,.173),axis+Vector3(.0,.409,-.263),.031,.023)
			beam("chrome",axis+Vector3(.0,.409,-.263),axis+Vector3(.0,.772,-.298),.032,.023)
		pop()
	beam("iron",Vector3(-.53*w,.377,-.081),Vector3(.53*w,.377,-.081),.069,.093)
	pop()

func iron_bed(p:Vector3,rot:float,idx:int)->void:
	push(p,rot)
	shadow(V,1.318,2.456,.87)
	block(Y*.406,Vector3(1.02,.861,2.178))
	roundbox("iron",Y*.416,Vector3(1.016,.114,2.113),.047,MINT)
	roundbox("linen",Y*.537,Vector3(.957,.144,2.062),.074,MILK)
	for a:float in [-1.,1.]:
		var z:=1.057*a
		var h:=1.063 if a<0 else .846
		for s:float in [-1.,1.]:
			var x:=.471*s
			var hub:=Vector3(x,.051,z)
			tube("enamel",hub,Vector3(x,h,z),.024,MINT,14)
			ring("rubber",hub,X,.046,.015,BLACK,16)
			ell("chrome",Vector3(x,h,z),Vector3.ONE*.025)
			tube("chrome",Vector3(x,.339,-1.057),Vector3(x,.339,1.057),.019,DULL)
		for v in [h,.587]:tube("enamel",Vector3(-.471,v,z),Vector3(.471,v,z),.021,MINT)
		for j in 7:
			var x:float=(j-3)*.116
			tube("enamel",Vector3(x,.591,z),Vector3(x,h,z),.012,MINT,9)
	# A rumpled striped top sheet with a rolled hem.
	var fabric:Array[PackedVector3Array]=[]
	for j in 27:
		var row:=PackedVector3Array()
		var v:=j/26.
		for k in 39:
			var u:=k/38.
			var x:=clampf((u-.5)*1.287,-.504,.504)
			var drop:=maxf(0.,absf(u-.5)*1.298-.453)
			var y:=.63+.066*sin(v*PI)+.012*sin(u*38.+v*4.)+.011*sin(u*11.-v*27.)
			y-=drop*1.428
			x+=signf(x)*(.009*sin(v*31.)+drop*.108)
			row.append(Vector3(x,y,1.412*v-.417+.037*sin(u*TAU*1.56)))
		fabric.append(row)
	smooth_fabric(fabric,SHEETS,Vector2(1.4,1.813))
	for j in [0,1,2,22,24]:cord("silk",fabric[j],.005,TILE,5)
	var pillow:=Vector3(.0,.664,-.728)
	roundbox("linen",pillow,Vector3(.741,.137,.388),.113,Color("f0e8cb"))
	for k in 5:
		push(Vector3(-.231+k*.123,.734,-.818),k*.053)
		brick("silk",.0,.0,.0,.001,.001,.116,SHEETS)
		pop()
	panel_sign(Vector3(.0,.735,1.09),0.,"%02d"%(16+idx),.266,.168,MILK,DEEP)
	if idx==1:
		push(pillow+Vector3(.112,.093,.022),Vector3(-1.133,.0,.26))
		flower(5,.091,true)
		pop()
		paper_stack(Vector3(-.187,.688,.023),3,-.121,.245,.316,"receipt")
		mark("bed37",Vector3(.0,.796,.193),.65,2.663)
	else:mark("empty"+str(idx),Vector3(.0,.765,.432),.633,2.369)
	for s:float in [-1.,1.]:
		brick("chrome",s*.482,.521,.241,.036,.19,.026)
	# Telescoping stand and hanging empty glass bottle.
	var pole:=Vector3(.431,.012,-.816)
	tube("chrome",pole,pole+Y*1.961,.016,DULL)
	tube("iron",pole+Y*1.16,pole+Y*1.25,.025,PATINA)
	var hook:=pole+Y*1.951
	tube("chrome",hook-X*.178,hook+X*.093,.011,DULL)
	ring("chrome",hook-X*.158-Y*.022,Z,.024,.005)
	if idx==1:
		push(hook-X*.155-Y*.111,Vector3(PI,.0,.0))
		bottle(V,.239,"glass",0)
		pop()
		sag(hook-X*.154-Y*.338,pole+Vector3(-.049,.793,.103),.067,.003,"silk",MILK)
	pop()

func shade_curtain(p:Vector3,width:float)->void:
	push(p)
	var cloth:Array[PackedVector3Array]=[]
	for j in 13:
		var row:=PackedVector3Array()
		var v:=j/12.
		for k in 41:
			var u:=k/40.
			var y:=v*(2.224+.019*sin(u*53.))
			row.append(Vector3(.054*cos(u*TAU*6.+v*.371)+.04*sin(v*4.13),y,width*u+.043*sin(v*5.)))
		cloth.append(row)
	smooth_fabric(cloth,Color("94b3a6"),Vector2(2.33,2.48))
	cloth.reverse()
	smooth_fabric(cloth,Color("83a699"),Vector2(2.33,2.48))
	for j in [1,2,11]:cord("linen",cloth[j],.008,DEEP,5)
	for j in 7:
		ring("chrome",Vector3(.048,2.248,j*width/6.),Z,.036,.006,DULL)
	pop()

func ceiling_strip(p:Vector3,id:String,dead:=false)->void:
	push(p)
	brick("iron",.0,.0,.0,.276,.063,1.314,DULL)
	for s:float in [-1.,1.]:
		tube("iron",Vector3(.0,.0,.51*s),Vector3(.0,.191,.51*s),.008,DULL)
		tube("porcelain" if dead else "ice",Vector3(.068*s,-.054,-.614),Vector3(.068*s,-.054,.614),.021,WHITE,12)
	if not dead:
		lamp(id,-Y*.187,Color("ceefe2"),2.54,5.42,true,Vector3(.0,-3.,-.1),65.,1.39)
	pop()
