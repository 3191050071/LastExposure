extends "res://scripts/film37/supper.gd"

## Centre and full extents, shared with the listener's footstep test.
const LOUNGE_MAT=Vector4(2.317,1.662,3.284,4.832)
const DOOR_MAT=Vector4(.307,5.965,1.82,1.016)
const BED_MAT=Vector4(3.866,-3.787,3.337,2.806)

func sofa_and_frame()->void:
	begin("Lounge")
	push(SOFA+X*.333,-TAU_4)
	shadow(V,3.496,1.65)
	block(Y*.437,Vector3(3.098,.86,1.16))
	roundbox("walnut",Y*.184,Vector3(3.11,.312,1.161),.096,CLOVER)
	var linen:=Color("6d7c56")
	for s:float in [-1.,1.]:
		roundbox("linen",Vector3(s*1.432,.481,.0),Vector3(.251,.503,1.171),.112,linen)
		roundbox("walnut",Vector3(s*1.432,.731,.0),Vector3(.277,.051,1.174),.046,MAPLE)
	for i in 3:
		var x:float=(i-1)*.87
		roundbox("linen",Vector3(x,.361,.055),Vector3(.852,.166,1.037),.072,linen.lightened(i*.026))
		roundbox("linen",Vector3(x,.706,-.424),Vector3(.881,.826,.315),.106,linen)
		for s:float in [-1.,1.]:
			ell("linen",Vector3(x+s*.148,.802,-.267),Vector3(.026,.026,.017),linen.darkened(.313))
			brick("linen",x+s*.014,1.123,-.415,.507,.014,.219,SMOKE)
			brick("linen",x+s*.014,1.045,-.287,.507,.167,.021,SMOKE)
		for k in 19:
			var p:=Vector3(x+(k-9)*.026,1.001,-.284)
			tube("linen",p,p-Y*(.075+.019*sin(k*1.7)),.004,SMOKE,5)
	block(Y*.795,Vector3(.564,1.56,.924))
	mark("dad",Vector3(.0,1.176,.661),.411,2.766)
	mark("news",Vector3(.0,.927,.761),.358,2.372)
	pop()
	push(Vector3(6.931,.0,1.628),-TAU_4)
	cabinet(V,3.333,.91,.813,4,2,.0,CLOVER,false)
	plant(Vector3(-1.217,.945,.073),.813)
	bankers_lamp(Vector3(.99,.948,.015),-.48)
	bookstack(Vector3(.567,.947,.211),3)
	framed("@r37_summer",Vector3(.0,2.209,-.279),1.474,.982,-1,.097,DARK,.116)
	for k in 3:
		var p:=Vector3(-.829+k*.173,.953,.103)
		bottle(p,.221,"jade")
	pop()
	begin("FatherFrame",MANTEL,Vector3(-.069,-TAU_4,.0))
	roundbox("walnut",-Z*.024,Vector3(.479,.574,.048),.035,MAPLE)
	trim("walnut",Z*.027,.464,.56,.054,.092,CLOVER)
	trim("brass",Z*.073,.397,.495,.009,.004,WARM)
	trim("brass",Z*.066,.362,.46,.007,.014,PATINA)
	poster("family",Z*.005,.368,.466,.0,WHITE,Rect2(.587,.194,.23,.437))
	plane("frame_pane",Z*.066,X*.36,Y*.458)
	tube("brass",Y*.152-Z*.027,Vector3(.0,-.281,-.187),.016,PATINA)
	inside_photo()
	mark("framed",Z*.091,.417,1.818)
	finish()
	finish()

# A shallow articulated relief between the emulsion and the glass. The
# fingertip travels in depth, but never passes through the pane.
const PALM=Vector3(-.108,-.172,.033)
const TIP=Vector3(-.004,.077,.015)
const PANE_Z=.066
const PAD_RADIUS=.0107
const HAND_TONE=Color("c98f65")

func finger(points:PackedVector3Array,width:Array,light:float)->void:
	for i in points.size():
		var tint:=HAND_TONE.lightened(light+i*.029)
		var radius:float=width[i]
		ell("paint",points[i],Vector3.ONE*radius,tint,10,6)
		if i==0:continue
		tube("paint",points[i-1],points[i],width[i-1],tint,11,radius,false)

func inside_photo()->void:
	begin("Tapper",PALM,Vector3(.0,.0,-.139))
	# Shirt cuff with a button, a palm and a bent thumb.
	push(Vector3(.001,-.079,-.003),Basis.from_scale(Vector3(1.,1.,.341)))
	tube("linen",-Y*.009,Y*.041,.059,PLASTER,25,.052)
	tube("linen",Y*.021,Y*.046,.057,SMOKE,25,.056)
	ell("porcelain",Vector3(.021,.032,.052),Vector3(.008,.008,.009),WARM)
	pop()
	ell("paint",Vector3(.0,-.023,-.002),Vector3(.043,.044,.017),HAND_TONE.darkened(.08),18,9)
	ell("paint",Vector3(.003,.008,.0),Vector3(.051,.049,.019),HAND_TONE,19,10)
	ell("paint",Vector3(-.022,-.006,.007),Vector3(.026,.034,.016),HAND_TONE.lightened(.074),14,9)
	finger([Vector3(-.032,-.012,.005),Vector3(-.05,.004,.011),Vector3(-.054,.028,.014),Vector3(-.039,.043,.017)],[.015,.014,.013,.012],.063)
	# Middle, ring and little fingers curl back towards the palm.
	for j in 3:
		var p:=Vector3(.0+j*.02,.041-j*.008,-.004)
		var size:=1.-j*.116
		var knuckle:=p+Vector3(.006,.021,.007)*size
		var bend:=p+Vector3(.003,.015,.021)*size
		var tip:=p+Vector3(-.005,-.006,.025)*size
		finger([p-Y*.009,knuckle,bend,tip],[.013*size,.012*size,.011*size,.01*size],.012)
		ell("paint",tip+Vector3(-.0008,.001,.008)*size,Vector3(.0066,.0077,.0024)*size,Color("e1b083"))
		if j==1:ring("brass",knuckle-Y*.011,(knuckle-p).normalized(),.0116,.0022,WARM,12,5)
	begin("Finger",Vector3(-.023,.037,.001))
	finger([V,Vector3(-.002,.032,.004),Vector3(-.004,.059,.011),TIP],[.013,.012,.0109,PAD_RADIUS],.063)
	for p in [Vector3(-.002,.032,.016),Vector3(-.004,.057,.021)]:
		tube("paint",p-X*.005,p+X*.006,.00087,Color("885337"),6)
	finish()
	finish()

func receiver()->void:
	begin("Broadcast",Vector3(.628,.0,1.376),TAU_4)
	cabinet(V,1.968,.51,.803,3,1,.0,MAPLE,false)
	var p:=Vector3(.0,1.014,.0)
	block(p,Vector3(1.31,.975,.796))
	roundbox("walnut",p,Vector3(1.311,.91,.775),.084,Color("704c32"))
	roundbox("bakelite",p+Z*.373,Vector3(1.253,.822,.075),.047,WHITE)
	roundbox("glass",p+Vector3(-.122,.0,.398),Vector3(.944,.713,.08),.075)
	plane("paper_boat",p+Vector3(-.122,.0,.447),X*.911,Y*.68)
	for i in 2:
		var c:=p+Vector3(.477,.239-.193*i,.41)
		tube("walnut",c,c+Z*.061,.082,CLOVER,23)
		ring("brass",c+Z*.067,Z,.073,.009,WARM)
		brick("brass",c.x,c.y,.495,.033,.113,.02,WARM)
	for k in 15:brick("iron",.47,.682+.016*k,.427,.188,.007,.021,DULL)
	ell("red",p+Vector3(.417,-.21,.445),Vector3.ONE*.012)
	for s:float in [-1.,1.]:
		var tip:=Vector3(s*.391,1.948,.0)
		tube("chrome",Y*1.466,tip,.006,DULL)
		ell("paint",tip,Vector3.ONE*.014,BLACK)
	brick("porcelain",-.791,.582,.158,.231,.067,.349)
	cord("cord",[Vector3(-.553,.879,-.214),Vector3(-.818,.61,-.193),Vector3(-.953,.029,-.218),Vector3(-1.042,.043,.237),Vector3(-.807,.584,.211)],.008,INK)
	begin("Plug",Vector3(-.807,.647,.204))
	roundbox("rubber",V,Vector3(.083,.094,.102),.021)
	for x:float in [-.016,.016]:
		cylinder("brass",Vector3(x,-.047,.0),.005,.047)
	finish()
	mark("tv",p+Z*.479,.679,2.49)
	finish()

func mat(rect:Vector4,tone:Color)->void:
	var w:=rect.z
	var d:=rect.w
	push(Vector3(rect.x,.0,rect.y),.0)
	brick("rug",.0,.006,.0,w,.012,d,tone)
	for s:float in [-1.,1.]:
		for k in [.076,.134,.197]:
			brick("linen",s*(w*.5-k),.014,.0,.019,.004,d-2.*k,SMOKE)
			brick("linen",.0,.014,s*(d*.5-k),w-2.*k,.004,.019,SMOKE)
	for j in 3:
		push(V,Basis.from_scale(Vector3(w/d,1.,1.)))
		ring("linen",Y*.013,Y,d*(.126+.031*j),.004,Color("c6a172"),38,4)
		pop()
	for k in 12:
		push(Y*.014,TAU*k/12.)
		ell("linen",Z*d*.093,Vector3(.063,.004,.077),Color("d3ad78"),7,4)
		pop()
	pop()

func sitting_room()->void:
	begin("LivingThings")
	mat(LOUNGE_MAT,Color("914638"))
	mat(DOOR_MAT,Color("3e6255"))
	cabinet(Vector3(-1.393,.0,6.386),1.531,.984,.557,3,3,PI,WOOD,false)
	plant(Vector3(-1.843,1.021,6.298),.787)
	mug(Vector3(-1.043,1.027,6.221),WHITE)
	for k in 4:
		var x:float=.99+.136*k
		push(Vector3(x,.0,6.119+.093*sin(k*.77)),PI+.125*sin(k*2.61))
		ell("rubber",Y*.037,Vector3(.057,.026,.131))
		ell("linen",Vector3(.0,.057,.041),Vector3(.064,.046,.076),ROSE if k<2 else DEEP)
		pop()
	clock(Vector3(-1.787,2.07,-1.312))
	framed("@lake",Vector3(.0,1.871,-1.33),1.988,1.138,-1,.079,MAPLE,.121)
	framed("@r37_lane",Vector3(5.237,1.873,-1.336),1.76,1.174,-1,.079,CLOVER,.104)
	cabinet(Vector3(5.183,.0,-1.019),3.007,.862,.661,3,2,.0,WOOD,false)
	bankers_lamp(Vector3(4.012,.904,-1.049),.49)
	for i in 2:bookstack(Vector3(5.8+i*.32,.906,-.997),3+i)
	plant(Vector3(6.864,.0,-.742),1.384)
	plant(Vector3(-6.734,.0,-.756),1.812)
	plant(Vector3(-6.831,.0,5.719),1.363)
	plant(Vector3(-6.873,.0,4.158),1.067)
	cabinet(Vector3(-6.224,.0,6.373),1.828,.771,.616,3,1,PI,CLOVER,false)
	phone(Vector3(-6.223,.81,6.31),PI)
	ceiling_lamp(Vector3(-3.413,2.46,1.962),.82,true,Color("bc6138"))
	ceiling_lamp(Vector3(-4.335,2.637,-2.721),.643,true,LEAF)
	ceiling_lamp(Vector3(2.9,2.683,1.332),.597,true,Color("c48955"))
	ceiling_lamp(Vector3(3.174,2.73,-3.789),.55,true,CHERRY)
	finish()

func bedroom()->void:
	begin("GirlRoom")
	mat(BED_MAT,Color("758477"))
	table(Vector3(3.173,.0,-4.422),1.738,.742,.65,PI,MAPLE,true)
	chair(CHAIRS[1],.0,.349)
	block(CHAIRS[1]+Y*.484,Vector3(.341,.959,.36))
	bankers_lamp(Vector3(3.712,.745,-4.468),-1.113)
	bookstack(Vector3(2.584,.746,-4.342),4)
	mug(Vector3(2.662,.749,-4.628),SMOKE)
	for k in 7:
		var pen:=Vector3(2.654,.797,-4.62)+X*chance(-.038,.032)
		tube("paint",pen,pen+Vector3(chance(-.032,.032),chance(.123,.169),chance(-.043,.029)),.005,[CHERRY,LEAF,WOOD][k%3],6)
	mark("little",CHAIRS[1]+Vector3(.0,.989,.239),.49,2.506)
	begin("NameBook",CLASS)
	roundbox("paper",V,Vector3(.408,.023,.306),.012,WHITE)
	for i in 10:
		brick("paint",.0,.013,.027*(i-4.5),.364,.0011,.0016,ROSE)
	for i in 13:
		brick("paint",.029*(i-6),.013,.0,.0015,.0012,.243,ROSE)
	push(Y*.017,Vector3(-TAU_4,.0,.0))
	for j in 7:text3d("宁 宁 宁 宁 宁 宁 宁 宁 宁 宁 宁",Vector3(.0,.096-j*.027,.0),.019,INK)
	pop()
	finish()
	mark("letters",CLASS+Y*.049,.23,2.083)
	cabinet(Vector3(.363,.0,-5.476),1.934,2.478,.842,2,1,TAU_4,MAPLE,false)
	cabinet(Vector3(.346,.0,-2.99),1.627,.761,.777,2,2,TAU_4,MAPLE,false)
	push(Vector3(.304,.0,-2.949),TAU_4)
	for j in 3:
		var y:=.783+j*.389
		brick("walnut",.0,y,.0,1.574,.042,.478,MAPLE)
		for k in 18:
			var h:=chance(.191,.32)
			book(Vector3(.066*(k-9),y+.023+h*.5,.0),h,.061,.212,[DEEP,WOOD,CLOTH,DULL,LINING][(k+j)%5],.0,true)
	for s:float in [-1.,1.]:
		brick("walnut",s*.783,1.372,.0,.055,1.221,.531,CLOVER)
	brick("walnut",.0,1.981,.0,1.665,.082,.547,MAPLE)
	pop()
	bed()
	finish()

func bed()->void:
	push(Vector3(5.949,.0,-4.799))
	shadow(V,2.486,3.352)
	roundbox("walnut",Y*.221,Vector3(1.99,.392,2.969),.099,MAPLE)
	roundbox("linen",Y*.468,Vector3(2.013,.228,2.991),.118,Color("dbbc88"))
	block(Y*.298,Vector3(2.039,.596,2.981))
	roundbox("walnut",Vector3(.0,.53,-1.501),Vector3(2.059,1.02,.131),.052,CLOVER)
	ell("linen",Vector3(.0,.625,-.935),Vector3(.693,.153,.335),PLASTER,23,11)
	var quilt:Array[PackedVector3Array]=[]
	for j in 29:
		var row:=PackedVector3Array()
		for i in 33:
			var x:=i/16.-1.
			var z:=j/28.
			var drop:float=.424*pow(absf(x),18.)+.329*pow(z,22.)
			row.append(Vector3(x*(1.344-.256*pow(absf(x),7.)),.702-drop+.016*sin(x*24.+z*4.)+.021*cos(z*38.+x*6.),-.488+z*2.366-.322*pow(z,10.)))
		quilt.append(row)
	smooth_fabric(quilt,Color("c16b52"),Vector2(1.64,1.91))
	for j in [1,2,3,23,24]:cord("linen",quilt[j],.009,SMOKE)
	push(Vector3(-.648,.62,-.648),-.527)
	ell("linen",Y*.139,Vector3(.093,.121,.089),PLASTER)
	ell("linen",Y*.312,Vector3(.119,.126,.119),PLASTER,18,11)
	for s:float in [-1.,1.]:
		ell("linen",Vector3(s*.059,.455,.0),Vector3(.04,.156,.039),PLASTER)
		ell("linen",Vector3(s*.059,.455,.03),Vector3(.021,.111,.017),ROSE)
		ell("paint",Vector3(s*.052,.323,.107),Vector3.ONE*.012,INK)
		ell("linen",Vector3(s*.069,.059,.068),Vector3(.057,.039,.089),PLASTER)
	ell("paint",Vector3(.0,.29,.117),Vector3(.019,.012,.012),CHERRY)
	ring("silk",Y*.226,Y,.096,.021,CHERRY)
	pop()
	pop()
