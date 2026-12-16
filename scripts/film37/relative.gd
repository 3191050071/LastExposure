extends "res://scripts/film37/portrait_head.gd"
## One likeness in three different poses. All gaze targets are supplied in world
## space. Hands have their own local anchors, shared by scenery and arm IK.
const SHOULDER_HEIGHT=[1.351,.928,1.087]
const SEAT=[.92,.468,.526]
const W=[1.,.826,1.119]
const BONE=[.292,.239,.318]
const REACH=[.249,.218,.269]
const PAINTS=[Color("a54028"),Color("dbb76c"),Color("387a67")]
const TROUSERS=Color("434442")
var arms:Array[Node3D]=[]
var elbows:Array[Node3D]=[]
var hands:Array[Node3D]=[]
var shoulder:=.0
var width:=.0
var chest:Node3D
var domestic:=true

func create_person(library,n:int)->void:
	start(library)
	person=n
	batch_depth=true
	name=["Mei","Ning","Qiao"][n]
	shoulder=SHOULDER_HEIGHT[n]
	width=W[n]
	rng.seed=812+n*73
	begin("Lap")
	legs()
	finish()
	chest=begin("Shirt",Y*SEAT[n])
	garment()
	head=begin("Head",Y*(shoulder-SEAT[n]+.115*width))
	build_likeness(n)
	finish()
	finish()
	lib.cache.erase(print_key)
	for i in 2:arm(i)
	if domestic:
		if n==2:newspaper()
		pose(.0,global_position+Z+Y*1.5,.0,.0)

func garment()->void:
	var fabric:Array[PackedVector3Array]=[]
	var color:Color=STYLES[person]
	var heights:float=shoulder-SEAT[person]
	var contour=[Vector3(.075,.066,.071),Vector3(.041,.142,.091),Vector3(.008,.184,.107),Vector3(-.052,.196,.114),Vector3(-.135,.191,.134),Vector3(-.234,.177,.123),Vector3(-.339,.16,.109),Vector3(-.406,.167,.123),Vector3(-.512,.176,.126),Vector3(-.57,.184,.119)]
	for j in contour.size():
		var p:Vector3=contour[j]*width
		if not domestic and person==2:
			var tuck:=smoothstep(6.,9.,float(j))
			p.y-=.069*tuck
			p.z-=.051*tuck
		var points:=PackedVector3Array()
		for i in 49:
			var a:=TAU*i/48.
			var fold:=.004*sin(a*15.+j*.348)+.003*cos(a*11.-.387*j)
			var h:=p.x+heights-.018*absf(sin(a))*maxf(.0,1.-.091*j)
			var bib:=.011*maxf(.0,sin(.428*j))
			points.append(Vector3(sin(a)*(p.y+fold),h,cos(a)*(p.z+fold)+bib))
		fabric.append(points)
	smooth_fabric(fabric,color,Vector2(1.218,1.421))
	var p0:=Y*heights
	tube("paint",p0+Y*.023,p0+Y*.172,.059*width,COLOR_SKIN,19,.05*width)
	var collar:=Color("e9ddbd") if person!=2 else Color("c9bd9e")
	tube("linen",p0+Y*.053*width,p0+Y*.086*width,.084*width,collar,34,.072*width)
	for side:float in [-1.,1.]:
		var a:=p0+Vector3(.023*side,.076,.077)*width
		var b:=p0+Vector3(.116*side,.049,.094)*width
		var c:=p0+Vector3(.068*side,-.072,.155)*width
		var d:=p0+Vector3(.0,-.039,.158)*width
		quad("linen",a,b,c,d,collar)
		quad("linen",a,d,c,b,collar)
		cord("linen",[a,b,c,d],.0029,collar)
	for i in 5:
		ell("porcelain",fabric[i+3][0]+Z*.003,Vector3(.007,.007,.003),collar)
	if person==0 and domestic:
		var apron:=Color("c1b290")
		for s:float in [-1.,1.]:
			cord("linen",[p0+Vector3(s*.134,.027,-.041),p0+Vector3(s*.121,.051,.044),p0+Vector3(s*.117,-.123,.132)],.013,apron)
		var rows:Array[PackedVector3Array]=[]
		for j in 11:
			var row:=PackedVector3Array()
			for i in 19:
				var a:float=(i/18.-.5)*minf(2.63,1.481+j*.31)
				var radius:=.163+.0027*cos(a*20.+.22*j)+.009*sin(j*.859)
				row.append(p0+Vector3((.192+.004*j)*sin(a),-.119-j*.068,cos(a)*radius+.018))
			rows.append(row)
		smooth_fabric(rows,apron,Vector2(.46,.781))
		cord("linen",rows[0],.008,PAINTS[0])
		for j in [8,9,10]:cord("linen",rows[j],.004,PAINTS[0])
		cord("linen",fabric[7],.0154,apron)
	if person==2:
		var pocket:=Vector3(-.096,heights-.182,.145)
		brick("linen",pocket.x,pocket.y,pocket.z,.098,.101,.013,color)
		tube("iron",pocket+Y*.013,pocket+Y*.091,.006,INK,8)
		ell("brass",pocket+Y*.091,Vector3.ONE*.006,WARM)
	if person==1:
		for s:float in [-1.,1.]:
			ell("silk",p0+Vector3(.024*s,-.042,.162),Vector3(.031,.02,.015),PAINTS[0])
		ell("linen",p0+Vector3(.0,-.042,.173),Vector3.ONE*.014,PAINTS[0].lightened(.123))

func legs()->void:
	var kid:=person==1
	var color:Color=TROUSERS if not kid else Color("664433")
	for s:float in [-1.,1.]:
		var hip:=Vector3(.087*s*width,SEAT[person]-.046,.0)
		var foot:=Vector3(.131*s*width,.085,.075*s if person==0 else .35*width-.041*s)
		var knee:=hip.lerp(foot,.49)+Z*.045 if person==0 else Vector3(.133*s*width,SEAT[person]-.056,.331*width)
		tube("linen",hip,knee,.112*width,color,19,.088*width)
		ell("linen",knee,Vector3.ONE*.088*width,color)
		tube("linen",knee,foot,.085*width,color,17,.063*width)
		ring("linen",foot+Y*.033,Y,.065*width,.006,color.darkened(.22))
		ell("leather",foot-Y*.022+Z*.038,Vector3(.066,.057,.142)*width,Color("812f22") if kid else LACQUER,18,9)
		ell("rubber",foot-Y*.065+Z*.038,Vector3(.07,.02,.148)*width,WHITE,18,7)
	if kid:
		roundbox("linen",Vector3(.0,.481,.133),Vector3(.39,.141,.418),.06,STYLES[1])
		for j in 13:
			ell("linen",Vector3(.029*(j-6),.442,.297),Vector3(.028,.104,.049),STYLES[1].darkened(.038*(j%3)))

func arm(i:int)->void:
	var s:=float(i*2-1)
	var mat:Color=STYLES[person]
	var a:float=BONE[person]
	var b:float=REACH[person]
	arms.append(begin("Upper"+str(i)))
	ell("silk",V,Vector3(.071,.065,.074)*width,mat,19,11)
	tube("silk",V,Y*a*.694,.074*width,mat,19,.062*width)
	ring("linen",Y*a*.694,Y,.061*width,.006,mat.lightened(.114))
	tube("paint",Y*a*.658,Y*a,.048*width,COLOR_SKIN,14,.04*width)
	finish()
	elbows.append(begin("Lower"+str(i)))
	ell("paint",V,Vector3.ONE*.041*width,COLOR_SKIN)
	tube("paint",V,Y*b,.044*width,COLOR_SKIN,15,.027*width)
	ell("paint",Y*b,Vector3.ONE*.027*width,COLOR_SKIN)
	if i==0 and person!=1:
		ring("brass",Y*(b-.045),Y,.036,.004,WARM)
		if person==2:
			ring("leather",Y*(b-.051),Y,.034,.009,LACQUER)
			cylinder("brass",Y*(b-.051)-X*.034,.015,.017,WARM)
	finish()
	hands.append(begin("Hand"+str(i)))
	fingered(V,Z,Y,-s,COLOR_SKIN)
	if not domestic:
		finish()
		return
	if person==0 and i==0:
		begin("Spoon")
		var stem:=Vector3(.041,.077,.063)
		var spoon:=Vector3(-.029,-.193,.131)
		tube("walnut",spoon,stem,.009,Color("be7a39"),11,.012)
		ell("walnut",spoon,Vector3(.034,.031,.017),Color("b16528"))
		finish()
	elif person==1 and i==0:
		begin("Pencil")
		var nib:=Vector3(.042,-.056,.091)
		var end:=Vector3(-.051,.099,.029)
		tube("paint",nib,end,.005,Color("993120"),6)
		tube("brass",end,end+Y*.009,.005,WARM,7)
		tube("walnut",nib-Y*.009,nib,.0008,WOOD,7,.005)
		finish()
	finish()

func newspaper()->void:
	begin("News")
	var paper_tint:=Color("e5d8ba")
	for s:float in [-1.,1.]:
		push(Vector3(s*.156,.0,.027),-s*.176)
		box("paper",V,Vector3(.318,.336,.0021),paper_tint)
		text3d("永 安 晚 报" if s<0 else "城 南 一 周",Vector3(.0,.128,.002),.045,INK)
		brick("paint",.0,.089,.002,.291,.004,.0008,INK)
		for k in 3:
			for j in 24:
				if (k==1 and j<10) or (k==2 and j>17):continue
				brick("paint",(k-1)*.097,.074-j*.0094,.002,chance(.069,.088),.003,.0009,INK)
		poster("family",Vector3(.0,.028,.0022),.09,.081,.0,WHITE,Rect2(.526,.143,.37,.495))
		text3d("福 记\n豆 腐",Vector3(.097,-.124,.002),.021,INK)
		pop()
	finish()

func limbs(i:int,wrist:Vector3,rotation_arm:Vector3)->void:
	var s:=float(i*2-1)
	var a:float=BONE[person]
	var b:float=REACH[person]
	var start_point:=chest.transform*Vector3(s*.166*width,shoulder-SEAT[person]-.048,.0)
	var line:=start_point.direction_to(wrist)
	var dist:=clampf(start_point.distance_to(wrist),.082,a+b-.0001)
	var step:float=(a*a-b*b+dist*dist)/(2.*dist)
	var elbow:=start_point+line*step+Vector3(.571*s,-1.,-.369).slide(line).normalized()*sqrt(maxf(.0,a*a-step*step))
	var end:=start_point+line*dist
	arms[i].transform=Transform3D(Basis(Quaternion(Y,start_point.direction_to(elbow))),start_point)
	elbows[i].transform=Transform3D(Basis(Quaternion(Y,elbow.direction_to(end))),elbow)
	hands[i].transform=Transform3D(Basis.from_euler(rotation_arm),end)

func pose(t:float,target:Vector3,attention:float,bleach:float,turn:=.0)->void:
	var idle:=1.-attention
	var breath:=sin(t*2.163+.471*person)*idle
	chest.position.y=SEAT[person]+.0046*breath
	chest.rotation.x=([.064,.137,.031][person]+.006*breath)*idle
	var to:Vector3=chest.to_local(target)-head.position-Y*pivot_up
	var yaw:=atan2(to.x,to.z)
	var pitch:float=-atan2(to.y,Vector2(to.x,to.z).length())
	var rest_yaw:=.074*idle*sin(t*1.521+.0+person)
	head.rotation.y=lerpf(rest_yaw,clampf(yaw,-1.48-1.658*bleach,1.48+1.658*bleach),attention)
	head.rotation.x=lerpf([.39,.49,.27][person]+.021*breath,clampf(pitch,-.65,.68),attention)
	head.rotation.z=.033*idle*sin(t*.831+person)+[-.136,.131,.047][person]*attention
	var blink:=1.-smoothstep(.019,.079,absf(fposmod(t+.381+person,3.819)-.134))
	follow_eye(Vector2(yaw,pitch)*attention+.65*Vector2(.0,idle),blink*idle,bleach)
	var stir:=t*3.49
	var pencil:float=fposmod(t,2.9)/2.9
	var news_y:=.986+.009*breath-.157*turn
	if person==2:
		groups.News.position=Vector3(.0,news_y,.344)
		groups.News.rotation=Vector3(-.396+.616*turn,PI*turn,.0)
	for i in 2:
		var s:=float(i*2-1)
		match person:
			0:
				if i==0:limbs(i,Vector3(-.029+cos(stir)*.071,1.104+.011*sin(stir*2.),.371+.072*sin(stir)),Vector3(.008,.11,.291))
				else:limbs(i,Vector3(.203,.982,.382),Vector3(.118,-.49,.762))
			1:
				if i==0:limbs(i,Vector3(-.112+.087*pencil,.811+.012*cos(31.*stir),.281+.024*sin(8.*stir)),Vector3(.032,.0,.108))
				else:limbs(i,Vector3(.119,.78,.252),Vector3(.047,-.46,.0))
			2:limbs(i,Vector3(s*.283,news_y-.081,.238),Vector3(-.218,-s*.19,-s*1.201))
