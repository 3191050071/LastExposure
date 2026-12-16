extends "res://scripts/darkroom.gd"

func studio() -> void:
	begin("PortraitStudio")
	backdrop()
	# A pair of chairs, pulled a little askew.
	plane("rug",Vector3(1.716,.007,-5.011),X*3.954,-Z*3.407,Color("f1d6ad"))
	# The two seats can be lifted out of the 1996 arrangement separately.
	begin("SeatLeft",Vector3(1.053,.012,-5.334),.091)
	chair(V)
	finish()
	begin("SeatRight",Vector3(2.391,.011,-5.462),-.225)
	chair(V)
	finish()
	mark("chairs",Vector3(1.72,1.101,-5.42),.768,2.23)
	begin("veil",Vector3(1.053,.016,-5.334),.091)
	shawl(Color("b61b21"))
	finish()
	# Light stands, umbrellas, backdrop reel.
	light_stand(Vector3(-.742,0.,-3.433),2.247,Vector3(1.36,1.037,-5.32),true,false)
	light_stand(Vector3(4.044,0.,-4.769),2.034,Vector3(1.47,1.26,-5.202),false,true)
	light_stand(Vector3(3.894,0.,-1.303),1.738,Vector3(2.234,1.116,-5.296),false,false)
	stand_camera(Vector3(.314,0.,-2.124),-.424)
	for xx in [-.944,4.327]:
		cord("cord",[Vector3(xx,.014,-3.273),Vector3(xx-.314,.019,-3.643),Vector3(xx-.459,.018,-3.712),Vector3(xx-.636,.015,-3.50),Vector3(xx-.48,.017,-3.358),Vector3(xx-.246,.017,-3.553),Vector3(xx-.015,.018,-4.793),Vector3(xx+.304,.018,-6.969)],.012)
	for i in 3:
		var x:=-1.525+i*.298
		cylinder("paper",Vector3(x,1.369,-7.515),.113,2.738,[WALL,WOOD,DULL][i],17)
		cylinder("rubber",Vector3(x,1.369,-7.515),.064,2.804)
		cylinder("leather",Vector3(x,.985,-7.515),.115,.097,INK)
		cylinder("leather",Vector3(x,1.993,-7.515),.115,.097,INK)
	block(Vector3(-1.212,1.195,-7.51),Vector3(.916,2.397,.351))
	# Studio supply desk.
	cabinet(Vector3(-1.407,0.,-1.409),1.646,.793,.617,2,3,TAU_4,Color("927052"),false)
	push(Vector3(-2.,0.,-1.409),TAU_4)
	framed("@award",Vector3(.333,1.791,.109),.718,.459,-1,.029,WOOD,.022)
	pinboard_print("index2",Vector3(-.45,1.554,.118),.407,.511,-.109)
	mark("index2",Vector3(-.45,1.554,.128),.328,2.27)
	bookstack(Vector3(.544,.839,.486),3)
	bottle(Vector3(.284,.836,.405),.282,"jade")
	paper_stack(Vector3(-.31,.84,.529),5,-.131,.21,.286,"card")
	mark("card",Vector3(-.332,.881,.581),.238,1.958)
	begin("token_spool",Vector3(.132,.838,.671),-.21)
	cylinder("brass",Y*.056,.063,.11,PATINA,21)
	cylinder("bakelite",Y*.055,.064,.078,WHITE,21)
	cylinder("brass",Y*.134,.023,.065,WARM,16)
	for y in [.009,.11]:
		ring("brass",Y*y,Y,.062,.007,WARM,18)
	mark("token_spool",Y*.083,.16,1.924)
	finish()
	pop()
	# Viewer marks. The painted brass X is part of the floor.
	for sign_n:float in [-1.,1.]:
		beam("brass",Vector3(1.708+sign_n*.193,.015,-2.741),Vector3(1.708-sign_n*.193,.015,-2.347),.034,.012,Color("ffcf82"))
	for j in 4:
		push(Vector3(1.71,.013,-2.55),TAU*j/4.)
		brick("brass",.343,.0,.293,.013,.008,.116,WARM)
		brick("brass",.293,.0,.343,.116,.008,.013,WARM)
		pop()
	# Back wall and open frame.
	push(Vector3(4.542,0.,-.112),PI)
	pinboard_print("index1",Vector3(.4,1.612,.013),.408,.502,.037)
	mark("index1",Vector3(.399,1.613,.022),.343,2.21)
	pop()
	sag(Vector3(5.227,3.072,-7.49),Vector3(4.97,3.06,-1.385),.249,.007)
	sag(Vector3(4.97,3.06,-1.385),Vector3(3.813,1.769,-1.385),.322,.007)
	plant(Vector3(4.767,0.,-6.788),1.998,21)
	lamp("studio_key",Vector3(-.32,2.336,-3.763),Color("ffcf92"),5.132,6.441,true,Vector3(1.415,1.095,-5.414),36.8,2.799)
	lamp("studio_rim",Vector3(4.017,2.286,-5.816),Color("92dbec"),3.274,5.744,true,Vector3(1.193,1.168,-4.318),52.,1.929)
	lamp("studio_top",Vector3(1.724,3.007,-5.121),Color("f9c895"),1.288,4.379,false,Vector3(1.51,.37,-5.429),63.,.84)
	lamp("studio_fill",Vector3(1.201,2.204,-2.122),Color("779cac"),.57,4.056,false,null,44.,.386)
	lamp("camera_rim",Vector3(-.427,2.671,-1.731),Color("ffbf83"),1.35,3.899,false,Vector3(.223,.956,-2.11),51.,.887)
	lamp("records_lamp",Vector3(-1.376,2.905,-5.277),Color("eb923a"),1.268,2.774,false,Vector3(-1.979,1.377,-5.187),45.,.576)
	lamp("mirror_glow",Vector3(4.683,2.619,-3.635),Color("63d2dc"),.953,3.111,false,null,43.,1.175)
	lamp("studio_chair",Vector3(1.11,1.872,-5.174),Color("ff2011"),0.,2.908,false,null,40.,1.12)
	finish()

func backdrop()->void:
	var origin:=Vector3(1.7,0.,-7.236)
	push(origin)
	tube("iron",Vector3(-3.096,2.994,.009),Vector3(3.096,2.994,.009),.038,DULL,13)
	for sign_n:float in [-1.,1.]:
		var dx:=3.051*sign_n
		cylinder("iron",Vector3(dx,1.571,.0),.029,3.138,INK)
		cylinder("chrome",Vector3(dx,1.226,.0),.039,2.45,DULL)
		cylinder("brass",Vector3(dx,2.427,.0),.051,.08,PATINA)
		cylinder("iron",Vector3(dx,.067,.0),.194,.131,INK)
		block(Vector3(dx,1.146,0.),Vector3(.255,2.292,.256))
	var count:=56
	var prev:=Vector3.ZERO
	for i in count+1:
		var t:=float(i)/count
		var v:=Vector3(5.082*(t-.5),0.,.014*sin(t*TAU*9.)+.035*sin(t*TAU*3.71))
		if i>0:
			quad("@lake",prev+Y*2.914,v+Y*2.914,v+Y*.107,prev+Y*.107,Color("ddd3c0"),Rect2((i-1.)/count,.0,1./count,.988))
			quad("linen",prev+Y*.107,v+Y*.107,v+Z*.42+Y*.012,prev+Z*.42+Y*.012,Color("68684e"))
		prev=v
	tube("walnut",Vector3(-2.87,2.923,0),Vector3(2.87,2.923,0),.046,WOOD,18)
	tube("brass",Vector3(-3.171,3.064,.27),Vector3(3.171,3.064,.27),.036,WARM,14)
	for side:float in [-1.,1.]:
		curtain(Vector3(2.514*side,0.,.213),1.272,3.081,Color("98211f"),6,side*.75)
		for i in 7:
			ring("brass",Vector3((1.903+i*.194)*side,3.058,.245),X,.053,.011,WHITE,9,4)
		var s:=2.866*side
		ell("brass",Vector3(s,1.15,.247),Vector3(.639,.051,.173),Color("ddae59"),20,6)
		sag(Vector3(s-.44*side,1.163,.356),Vector3(s-.061*side,1.107,.429),.111,.011,"brass",WARM)
		tube("silk",Vector3(s-.044*side,1.114,.422),Vector3(s-.013*side,.847,.431),.022,Color("eeaf4a"),11,.051)
	curtain(Vector3(0.,2.757,.279),6.366,.324,Color("801b18"),28)
	block(Vector3(0.,1.485,.122),Vector3(6.234,2.97,.305))
	pop()

func chair(p:Vector3,rot:=0.,tint:=WOOD)->void:
	push(p,rot)
	shadow(V,.997,.946,.803)
	block(Vector3(0.,.462,-.014),Vector3(.587,.924,.566))
	for s:float in [-1.,1.]:
		for z:float in [-1.,1.]:
			var foot:=Vector3(s*.253,0.,z*.238)
			tube("walnut",foot,foot+Y*.481,.026,tint,12,.041)
			for k in [.048,.136,.354]:
				cylinder("walnut",foot+Y*k,.04,.046,DARK,12)
			cylinder("brass",foot+Y*.041,.035,.024,PATINA)
		beam("walnut",Vector3(s*.25,.187,-.246),Vector3(s*.25,.187,.246),.036,.044,tint)
		beam("walnut",Vector3(-.25,.217,s*.244),Vector3(.25,.217,s*.244),.036,.039,tint)
		beam("walnut",Vector3(s*.25,.393,-.246),Vector3(s*.25,1.142,-.301),.059,.054,tint)
		ell("walnut",Vector3(.253*s,1.165,-.301),Vector3(.054,.071,.054),tint)
		cylinder("brass",Vector3(.253*s,1.119,-.301),.045,.021,WARM)
	roundbox("walnut",Vector3(0.,.449,0.),Vector3(.626,.091,.596),.069,tint)
	roundbox("leather",Vector3(0.,.51,0.),Vector3(.558,.069,.51),.066,Color("8a3b29"))
	roundbox("brass",Vector3(0.,.465,0.),Vector3(.633,.012,.605),.071,PATINA)
	for i in 7:
		var x:=(i-3)*.064
		beam("walnut",Vector3(x,.496,-.257),Vector3(x,1.083,-.306),.031,.041,tint)
		ell("walnut",Vector3(x,.796,-.281),Vector3(.023,.094,.024),tint,8,5)
		ell("brass",Vector3(x,.871,-.265),Vector3(.011,.016,.011),WARM,6,4)
	brick("walnut",0.,1.061,-.305,.568,.107,.083,tint)
	brick("walnut",0.,.558,-.26,.568,.063,.059,DARK)
	for j in 8:
		var x0:=(j-4)*.077
		var x1:=x0+.077
		beam("walnut",Vector3(x0,1.167-x0*x0,-.304),Vector3(x1,1.167-x1*x1,-.304),.067,.081,tint)
	ell("brass",Vector3(0,1.105,-.256),Vector3(.055,.062,.011),PATINA)
	pop()

func shawl(tint:Color)->void:
	# A brocade shawl draped over seat and back, modelled as a folded strip.
	var path:=[Vector2(-.471,.682),Vector2(-.401,1.113),Vector2(-.339,1.202),Vector2(-.295,1.232),Vector2(-.248,1.207),Vector2(-.186,.858),Vector2(-.141,.604),Vector2(-.077,.568),Vector2(.204,.566),Vector2(.283,.552),Vector2(.339,.511),Vector2(.367,.167),Vector2(.41,.042)]
	var rows:Array[PackedVector3Array]=[]
	var steps:=(path.size()-1)*3
	for j in steps+1:
		var t:=float(j)/steps
		var idx:=clampi(j/3,0,path.size()-2)
		var q:Vector2=path[idx].cubic_interpolate(path[idx+1],path[maxi(0,idx-1)],path[mini(idx+2,path.size()-1)],j/3.-idx)
		q=q.clamp(Vector2(-.5,.037),Vector2(.46,1.258))
		var row:=PackedVector3Array()
		for k in 49:
			var f:=float(k)/48.
			var a:=f*TAU*3.34+t*3.4+.89*sin(f*13.+t*2.63)
			var x:=(f-.5)*(.314+.226*t)+.102-.126*t+.027*cos(f*3.34+j*.122)
			var y:float=q.y+.012*cos(a)+.009*sin(f*TAU)+.019*pow(1.-t,2)
			var z:float=q.x+.016*sin(a)+.003*cos(a*2.)
			var p:=Vector3(x,y,z)
			row.append(p)
		rows.append(row)
	smooth_fabric(rows,tint,Vector2(.57,3.45))
	cord("silk",rows[-1],.005,WARM,5)
	for i in range(0,49,2):
		var p:=rows[-1][i]
		beam("silk",p,p+Vector3(.007,.017-p.y,.02+chance()*.024),.002,.002,Color("e3a65c"))

func tripod(p:Vector3,h:float,span:float,wood:=false)->void:
	push(p)
	var mat:="walnut" if wood else "iron"
	var hue:=WOOD if wood else Color("4a4741")
	var middle:=h*(.87 if wood else .23)
	for j in 3:
		push(V,TAU*j/3.+.156)
		var a:=Vector3(0.,.043,span)
		var b:=Vector3(0.,middle,.072)
		if wood:
			for s:float in [-1.,1.]:
				beam("walnut",a.lerp(b,.26)+X*s*.026,b+X*s*.045,.036,.061,Color("bb8254"))
			beam("walnut",a,a.lerp(b,.582),.055,.051,hue)
			for t in [.295,.706,.924]:
				var q:=a.lerp(b,t)
				beam("brass",q,q+Y*.058,.12,.081,WARM)
				tube("brass",q,q+X*.076,.018,PATINA,8)
		else:
			tube(mat,a,b,.017,hue,8)
		cylinder("rubber",Vector3(0.,.025,span),.039 if wood else .025,.052,WHITE,8)
		shadow(Vector3(0.,.002,span),.22,.197,.66)
		tube("iron",Vector3(0.,middle*.352,0.),a.lerp(b,.46),.014,hue,7)
		pop()
	cylinder(mat,Y*middle*.66,.04,middle*.65,hue)
	cylinder("iron",Y*middle,.084 if wood else .056,.093,hue)
	tube("chrome",Y*middle,Y*h,.034 if wood else .02)
	cylinder("brass",Y*h*.733,.04,.068,PATINA)
	shadow(V,span*1.87,span*1.94,.494)
	block(Vector3(0.,h*.459,0.),Vector3(span*1.296,h*.913,span*1.296))
	pop()

func stand_camera(p:Vector3,rot:float)->void:
	push(p,rot)
	tripod(V,1.249,.523,true)
	cylinder("iron",Y*1.25,.157,.076,PATINA,26)
	brick("walnut",0.,1.296,0.,.428,.062,.583,WOOD)
	for s:float in [-1.,1.]:
		brick("brass",.186*s,1.33,0.,.023,.023,.611,WARM)
		tube("brass",Vector3(.198*s,1.271,.142),Vector3(.246*s,1.271,.142),.036,WARM)
		tube("walnut",Vector3(.183*s,1.399,.192),Vector3(.319*s,1.053,.341),.019,WOOD)
		ell("walnut",Vector3(.319*s,1.053,.341),Vector3(.035,.042,.035),DARK)
	var y:=1.516
	for i in 13:
		var f:=i/13.
		var size:=.414-.112*f
		brick("leather",0.,y,.173-.031*i,size,.354-.076*f,.023,Color("3b2824"))
		brick("rubber",0.,y,.158-.031*i,size-.023,.332-.076*f,.021)
	brick("walnut",0.,y,.224,.492,.42,.096,Color("b28259"))
	trim("brass",Vector3(0.,y,.28),.464,.393,.022,.026,WARM)
	trim("walnut",Vector3(0.,y,.294),.394,.331,.036,.046,DARK)
	brick("glass",0.,y,.294,.332,.275,.029,Color("9faba8"))
	plane("exposed_plate",Vector3(0.,y,.309),X*.329,Y*.272)
	for s:float in [-1.,1.]:
		brick("brass",s*.049,y,.311,.002,.261,.002,PATINA)
		brick("brass",0.,y+s*.049,.311,.32,.002,.002,PATINA)
		brick("brass",s*.191,y+.194,.222,.062,.061,.109,PATINA)
		brick("brass",s*.164,y-.092,.328,.013,.073,.037,WARM)
	brick("walnut",0.,y,-.248,.37,.341,.068,Color("d59e76"))
	trim("brass",Vector3(0.,y,-.293),.353,.332,.022,.018,WHITE)
	for j in 8:
		var z:=-.29-j*.024
		var r:float=[.131,.096,.098,.084,.082,.086,.096,.098][j]
		tube("brass" if j in [0,1,3,4,6] else "bakelite",Vector3(0.,y,z),Vector3(0.,y,z-.027),r,WARM,28)
	var lens:=Vector3(0.,y,-.502)
	tube("glass",lens+Z*.012,lens,.079,WHITE,53)
	disc("optics",lens-Z*.0005,-Z,.075,WHITE,57)
	ring("brass",lens+Z*.002,-Z,.077,.0037,WARM,54,8)
	ring("brass",lens+Z*.014,-Z,.096,.0034,WARM,54,8)
	for k in 54:
		push(lens+Z*.016,Vector3(0.,0.,k*TAU/54.))
		brick("paint",0.,.0875,.0,.0013 if k%3 else .0021,.004 if k%3 else .01,.0027,Color("c6aa76"))
		pop()
	for i:float in [-1.,1.]:
		for j:float in [-1.,1.]:
			var anchor:=Vector3(.138*i,y+.128*j,-.286)
			tube("brass",anchor+Z*.009,anchor,.008,WARM,12)
			beam("black",anchor-Z*.0006-X*.005,anchor-Z*.0006+X*.005,.001,.001)
	tube("brass",Vector3(.091,1.561,-.428),Vector3(.137,1.582,-.428),.007,WARM)
	ell("bakelite",Vector3(.144,1.585,-.428),Vector3(.018,.016,.012))
	poster("logo",Vector3(0.,1.244,.293),.162,.061)
	# A cable release dangling to one side.
	sag(Vector3(.184,1.532,-.239),Vector3(.314,.891,.263),.376,.008)
	ell("rubber",Vector3(.313,.837,.263),Vector3(.036,.067,.036),WHITE)
	mark("large_camera",Vector3(0.,1.481,.145),.417,2.239)
	pop()

func light_stand(p:Vector3,h:float,aim:Vector3,lit:bool,umbrella:bool)->void:
	tripod(p,h,.376)
	var dir:=(aim-(p+Y*h)).normalized()
	var right:=Y.cross(dir).normalized()
	push(p+Y*h,Basis(right,dir.cross(right),dir))
	tube("iron",-Z*.253,Z*.074,.148,Color("4c4b44"),20)
	tube("iron",Z*.061,Z*.242,.151,Color("5a5648"),24,.238,false)
	tube("iron",Z*.071,Z*.24,.143,Color("dfd8d1"),24,.233,false)
	for i in 7:
		var v:=Z*(-.239+i*.032)
		tube("iron",v,v+Z*.009,.157,Color("514b40"),16)
	ring("brass",Z*.243,Z,.235,.012,PATINA,22,5)
	disc("lamp" if lit else "iron",Z*.226,Z,.221,WHITE,26)
	ell("bulb" if lit else "glass",Z*.231,Vector3(.118,.118,.051))
	if not umbrella:
		for j in 4:
			push(Z*.244,Vector3(0.,0.,TAU_4*j))
			push(Y*.218,Vector3(.582,0,0))
			brick("iron",0.,0.,.133,.258,.01,.245,Color("393834"))
			pop()
			pop()
	else:
		tube("iron",V,-Z*.694,.013)
		for i in 12:
			var a:=X.rotated(Z,TAU*i/12.)
			var b:=X.rotated(Z,TAU*(i+1)/12.)
			var prev:=Vector2(.01,-.684)
			for v:Vector2 in [Vector2(.237,-.653),Vector2(.486,-.551),Vector2(.636,-.413),Vector2(.739,-.246)]:
				var l:=a*prev.x+Z*prev.y
				var r:=b*prev.x+Z*prev.y
				var u:=a*v.x+Z*v.y
				var t:=b*v.x+Z*v.y
				quad("linen",l,r,t,u,Color("dcdac8"))
				quad("linen",r,l,u,t,Color("aca899"))
				tube("iron",l,u,.006,WHITE,5,-1.,false)
				prev=v
	pop()
	cord("cord",[p+Vector3(.04,h-.1,.061),p+Vector3(.072,h*.66,.239),p+Vector3(.069,h*.33,.172),p+Vector3(.11,.015,.143),p+Vector3(.488,.014,.062)],.008)
