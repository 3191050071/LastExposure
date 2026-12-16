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
const Mounts=preload("res://scripts/film37/mount.gd")
var arms:Array[Node3D]=[]
var elbows:Array[Node3D]=[]
var hands:Array[Node3D]=[]
var shoulder:=.0
var width:=.0
var chest:Node3D
var domestic:=true

func create_person(library,n:int)->void:
	start(library)
	if not lib.cache.has("skin37"):lib.plain("skin37",Color("fff5ee"),.0,.674)
	person=n
	batch_depth=true
	name=["Haitang","Ning","Jianguo"][n]
	shoulder=SHOULDER_HEIGHT[n]
	width=W[n]
	rng.seed=812+n*73
	photo_material(n)
	if Mounts.use_model(self,("home" if domestic else "studio")+str(n),face_mat):
		reconnect()
	else:
		sculpt(n)
	lib.cache.erase(print_key)
	if domestic:pose(.0,global_position+Z+Y*1.5,.0,.0)

func reconnect()->void:
	chest=groups.Shirt
	head=groups.Head
	for k in 2:
		arms.append(groups["Upper"+str(k)])
		elbows.append(groups["Lower"+str(k)])
		hands.append(groups["Hand"+str(k)])

func sculpt(n:int)->void:
	begin("Lap")
	legs()
	finish()
	chest=begin("Shirt",Y*SEAT[n])
	garment()
	head=begin("Head",Y*(shoulder-SEAT[n]+.105*width))
	build_likeness()
	finish()
	finish()
	for i in 2:arm(i)
	if domestic and n==2:newspaper()

# A seam follows the shirt's own surface, including its creases and taper.
func stitch(rows:Array[PackedVector3Array],side:float,row:float,lift:=.002)->Vector3:
	var x:=fposmod(side,48.)
	var y:=clampf(row,.0,8.999)
	var i:=floori(x)
	var j:=floori(y)
	var a:=rows[j][i].lerp(rows[j][i+1],x-i)
	var b:=rows[j+1][i].lerp(rows[j+1][i+1],x-i)
	return a.lerp(b,y-j)+Vector3(sin(TAU*side/48.),.0,cos(TAU*side/48.))*lift

func facing(rows:Array[PackedVector3Array],origin:Vector3)->void:
	var color:Color=STYLES[person]
	var collar:Color=[Color("2f493a"),Color("ffe3a1"),Color("eee1c8")][person]
	var dark:Color=collar.darkened(.233)
	var thin:=Color("baa383") if person==0 else Color("e5ca99")
	var v:=width
	# Form a soft slope between the neck and the first shirt ring.
	var top:=origin+Y*v*(.072 if person==0 else .061)
	tube("linen",origin+Y*.014*v,top,.078*v,collar,36,.059*v)
	ring("silk",top,Y,.059*v,.0024,collar,32)
	if person==0:
		cord("silk",[top+Z*.06,origin+Vector3(.006,.043,.078),stitch(rows,.18,1.3),stitch(rows,.18,2.4)],.0026,dark)
	else:
		for side:float in [-1.,1.]:
			var fall:Array[PackedVector3Array]=[]
			for j in 8:
				var strip:=PackedVector3Array()
				var q:=j/7.
				for k in 14:
					var t:=k/13.
					var roundness:=pow(maxf(.0,sin(t*PI)),.612)
					var angle:=side*(.062+t*1.127)
					var hi:=top+Vector3(sin(angle)*.062,-.019*(1.-t),cos(angle)*.064)*v
					var lo:Vector3
					if person==2:
						lo=stitch(rows,side*lerpf(.526,5.062,t),lerpf(3.15,1.17,t*t),.014)
						if k<7:lo+=Y*.083*(1.-k/7.)
					else:
						lo=stitch(rows,side*lerpf(.119,5.241,t),1.367+1.719*roundness-.37*t,.01)
					var spot:=hi.lerp(lo,q)
					spot+=Vector3(.004*sin(angle),.006,.011)*sin(q*PI)
					strip.append(spot)
				fall.append(strip)
			smooth_fabric(fall,collar,Vector2(.123,.079))
			cord("linen",fall[7],.0021,dark)
			if person==1:
				for a in [3,6,9]:
					var p:Vector3=fall[5][a]+Z*.003+Y*.001
					var paint:=Color("e28b4f") if a==6 else Color("ebae53")
					for k in 5:
						var theta:=k*TAU/5.
						ell("silk",p+Vector3(cos(theta)*.0037,sin(theta)*.0037,.0),Vector3(.0022,.0025,.0017),paint,6,4)
					ell("linen",p+Z*.001,Vector3.ONE*.0021,thin,6,4)
					ell("silk",p+side*X*.008-Y*.005,Vector3(.0037,.0019,.0024),Color("77956a"),6,4)
	for j in 6:
		var start:=1.57+j*1.23
		if j==0 and person!=0:continue
		var p:=stitch(rows,.0,start,.005)
		if person==0:
			for side:float in [-1.,1.]:
				var loop:=PackedVector3Array()
				for k in 15:
					var t:=k*TAU/14.
					loop.append(stitch(rows,side*(.116+.661*(1.+cos(t))),start+.043*sin(t),.004))
				cord("linen",loop,.0022,Color("48624b"),6)
			ell("silk",p,Vector3(.0068,.0048,.0049),Color("657962"),9,6)
		else:
			ell("porcelain",p,Vector3(.0052,.0052,.0023),collar,11,7)
			for k:float in [-1.,1.]:ell("silk",p+X*.0019*k+Z*.0022,Vector3.ONE*.00072,dark,5,3)
	var seam:=PackedVector3Array()
	for i in 33:seam.append(stitch(rows,.382,1.67+i*.221,.002))
	cord("silk",seam,.0012,color.darkened(.18),5)

func shirt_pocket(rows:Array[PackedVector3Array])->void:
	var fold:Array[PackedVector3Array]=[]
	for j in 6:
		var strip:=PackedVector3Array()
		for i in 10:
			var edge:=absf(i-4.5)/4.5
			var d:=3.918+j*.224+(1.-edge)*.128*pow(j/5.,3.)
			strip.append(stitch(rows,-5.53+.451*i,d,.011+.006*(1.-edge)))
		fold.append(strip)
	smooth_fabric(fold,STYLES[2],Vector2(.174,.115))
	cord("linen",fold[0],.0028,Color("eee1c8"))
	cord("linen",fold[5],.0017,Color("d1c6aa"))
	var pen:Vector3=fold[0][7]
	tube("bakelite",pen-Y*.017-Z*.007,pen+Y*.029-Z*.007,.0058,INK,10)
	tube("brass",pen+Y*.019,pen-Y*.029,.0017,WARM,7)
	ell("brass",pen+Y*.029-Z*.006,Vector3(.006,.003,.006),WARM,10,5)

func garment()->void:
	var fabric:Array[PackedVector3Array]=[]
	var color:Color=STYLES[person]
	var heights:float=shoulder-SEAT[person]
	var contour=[Vector3(.034,.066,.071),Vector3(.021,.142,.091),Vector3(.008,.184,.107),Vector3(-.052,.196,.114),Vector3(-.135,.191,.134),Vector3(-.234,.177,.123),Vector3(-.339,.16,.109),Vector3(-.406,.167,.123),Vector3(-.512,.176,.126),Vector3(-.57,.184,.119)]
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
	tube("skin37",p0-Y*.011,p0+Y*.156,.061*width,COLOR_SKIN.darkened(.125),28,.046*width)
	facing(fabric,p0)
	if person==0 and domestic:
		var apron:=Color("c1b290")
		for s:float in [-1.,1.]:
			var tie:=PackedVector3Array([p0+Vector3(s*.11,-.112,-.097),p0+Vector3(s*.109,.0,-.086),p0+Vector3(s*.107,.02,-.033),p0+Vector3(s*.104,.029,.0),p0+Vector3(s*.104,.016,.051)])
			for i in 14:
				tie.append(stitch(fabric,s*(5.307-i*.077),1.16+i*.229,.015))
			tie.append(p0+Vector3(s*.103,-.119,.158))
			cord("linen",tie,.0087,apron,8)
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
	if person==2:shirt_pocket(fabric)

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
	tube("skin37",Y*a*.658,Y*a,.048*width,COLOR_SKIN,14,.04*width)
	finish()
	elbows.append(begin("Lower"+str(i)))
	ell("skin37",V,Vector3.ONE*.041*width,COLOR_SKIN)
	tube("skin37",V,Y*b,.044*width,COLOR_SKIN,15,.027*width)
	ell("skin37",Y*b,Vector3.ONE*.027*width,COLOR_SKIN)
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
	head.rotation.x=lerpf([.289,.381,.219][person]+.021*breath,clampf(pitch,-.65,.68),attention)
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
