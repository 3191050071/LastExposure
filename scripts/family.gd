extends "res://scripts/props.gd"
## The 1996 sitting, viewed from behind the canvas. All measurements are in metres.
const SHIRTS=[Color("3d5846"),Color("edc47c"),Color("e8dfc8")]
const HAIR=Color("201b1a")
const SKIN=Color("d39d78")
const HEADS=[1.292,1.55,1.341]
const HEIGHTS=[1.064,1.343,1.109]
const PLACES=[Vector3(1.053,.0,-5.37),Vector3(1.703,.0,-5.666),Vector3(2.391,.0,-5.503)]
const ANGLES=[.106,-.096,-.226]
const ARM=.269
const FOREARM=.238
var necks:Array[Node3D]=[]
var bodies:Array[Node3D]=[]
var upper:Array[Node3D]=[]
var cuffs:Array[Node3D]=[]
var hands:Array[Node3D]=[]
var glints:Array[Node3D]=[]

func build(library)->void:
	start(library)
	name="September1996"
	for i in 3:
		var actor:=begin("Seat"+str(i),PLACES[i],ANGLES[i])
		bodies.append(actor)
		wardrobe(i)
		var neck:=begin("Tilt"+str(i),Y*(HEADS[i]-.108))
		necks.append(neck)
		hair_and_ears(i)
		finish()
		finish()
	for i in 2:
		var s:=float(2*i-1)
		var sleeve:=begin("Sleeve"+str(i))
		upper.append(sleeve)
		ell("silk",V,Vector3(.071,.073,.064),SHIRTS[1],20,10)
		tube("silk",V,Y*.236,.07,SHIRTS[1],20,.059)
		for k in 4:
			ring("linen",Y*(.196+k*.011),Y,.061,.0035,Color("bd9154") if k==1 else SHIRTS[1],17,5)
		tube("paint",Y*.21,Y*ARM,.043,SKIN,17,.042)
		finish()
		var arm:=begin("Forearm"+str(i))
		cuffs.append(arm)
		ell("paint",V,Vector3(.044,.044,.043),SKIN,14,9)
		tube("paint",V,Y*FOREARM,.043,SKIN,17,.028)
		ell("paint",Y*FOREARM,Vector3(.029,.026,.029),SKIN,14,8)
		if i==0:
			ring("brass",Y*.202,Y,.034,.003,WARM,18,5)
		finish()
		hands.append(begin("Palm"+str(i)))
		ell("paint",Z*.037,Vector3(.039,.018,.051),SKIN,17,9)
		for j in 4:
			var x:float=(j-1.5)*.017
			var d:float=(1.-.133*abs(j-1))
			var a:=Vector3(x,.001,.061)
			var b:=a+Vector3(.0,-.012,.042)*d
			var c:=b+Vector3(.0,-.032,.012)*d
			tube("paint",a,b,.009,SKIN,9,.008)
			tube("paint",b,c,.008,SKIN,9,.007)
			ell("paint",c,Vector3.ONE*.007,SKIN)
		tube("paint",Vector3(-s*.021,.0,.011),Vector3(-s*.057,-.014,.069),.014,SKIN,10,.01)
		finish()
	for j in 18:
		var petal:=begin("Jasmine"+str(j))
		glints.append(petal)
		ell("jasmine",V,Vector3(.013,.023,.003)*chance(.53,1.12),WHITE,8,5)
		finish()
	reach(.0)

func wardrobe(i:int)->void:
	var child:=i==1
	var dad:=i==2
	var shoulder:float=HEIGHTS[i]
	var color:Color=SHIRTS[i]
	var w:=1.1 if dad else (.93 if child else 1.)
	var profile:=[Vector4(.069,.082,.077,.0),Vector4(.043,.149,.097,.0),Vector4(.018,.183,.107,.0),
		Vector4(-.035,.202,.112,.0),Vector4(-.102,.195,.129,.007),Vector4(-.188,.179,.119,.008),
		Vector4(-.312,.166,.114,.012),Vector4(-.398,.171,.113,.003),Vector4(-.48,.19,.123,.0),Vector4(-.538,.188,.121,.0)]
	var fabric:Array[PackedVector3Array]=[]
	for j in profile.size():
		var shape:Vector4=profile[j]
		var row:=PackedVector3Array()
		for k in 49:
			var a:=TAU*k/48.
			var fold:=.0036*sin(a*13.+j*.54)+.0021*cos(a*17.83-j*.741)
			var yy:=shape.x+shoulder-.026*absf(sin(a))*maxf(.0,1.-.1*j)
			row.append(Vector3(sin(a)*(shape.y*w+fold),yy,shape.w+cos(a)*(shape.z+fold)))
		fabric.append(row)
	smooth_fabric(fabric,color,Vector2(1.17,1.297))
	for j in [2,7]:
		cord("linen",fabric[j],.0023,color.darkened(.091),5)
	tube("paint",Y*(shoulder+.032),Y*HEADS[i],.063,SKIN,18,.051)
	var y:float=shoulder+.042
	tube("linen",Y*y,Y*(y+.061),.111,color,24,.086)
	ring("linen",Y*(y+.062),Y,.085,.005,color.lightened(.09),26,6)
	if child:
		for s:float in [-1.,1.]:
			push(Vector3(.068*s,shoulder+.047,-.046),Vector3(-.158,.53*s,.153*s))
			ell("linen",V,Vector3(.075,.021,.027),Color("e7bf83"),24,12)
			for f in 8:
				ell("silk",Vector3(.069*cos(TAU*f/8.),-.023,-.022*sin(TAU*f/8.)),Vector3(.013,.006,.009),Color("f8e3be"))
			pop()
		ell("linen",Y*.802,Vector3(.186,.067,.121),Color("745539"),29,11)
		tube("linen",Y*.261,Y*.798,.246,Color("5c5147"),26,.176)
		for s:float in [-1.,1.]:
			tube("paint",Vector3(s*.107,.06,.0),Vector3(s*.1,.31,.0),.05,SKIN,14,.063)
			roundbox("leather",Vector3(s*.113,.06,.046),Vector3(.116,.088,.223),.048,Color("5a4537"))
	else:
		for s:float in [-1.,1.]:
			var p:=Vector3(s*.178*w,shoulder-.017,.0)
			var q:=Vector3(s*.217*w,shoulder-.308,.065)
			var e:=Vector3(s*.121,shoulder-.356,.288)
			ell("silk",p,Vector3(.077,.069,.081),color,22,11)
			tube("silk",p,q,.077,color,19,.062)
			ell("silk",q,Vector3(.063,.069,.064),color,17,8)
			tube("silk",q,e,.063,color,18,.044)
			ell("paint",e+Z*.034,Vector3(.05,.036,.077),SKIN)
			var tint:=Color("3c3834")
			tube("linen",Vector3(s*.107,.608,.0),Vector3(s*.107,.584,.383),.103,tint,15,.084)
			tube("linen",Vector3(s*.107,.584,.383),Vector3(s*.123,.074,.406),.077,tint,15,.056)
			roundbox("leather",Vector3(s*.127,.06,.456),Vector3(.131,.099,.241),.052,BLACK)

func hair_and_ears(i:int)->void:
	var up:=Y*.108
	var girl:=i==1
	var dad:=i==2
	ell("paint",up+Z*.009,Vector3(.094,.131,.115),SKIN,29,17)
	for s:float in [-1.,1.]:
		var ear:=up+Vector3(s*.094,-.013,.024)
		ell("paint",ear,Vector3(.012,.033,.021),SKIN,14,8)
		if dad:
			cord("brass",[ear+Z*.106,ear+X*(s*.009)+Y*.014,ear-Z*.014-Y*.018],.0027,WARM,7)
			ring("brass",up+Vector3(.047*s,.004,.129),Z,.042,.0026,WARM,24,6)
		else:
			ell("brass",ear+Y*(-.027)+X*(s*.011),Vector3.ONE*.0044,WARM)
	var shape:=Vector3(.116,.137,.132) if not girl else Vector3(.129,.157,.146)
	ell("leather",up+Vector3(.0,.026,-.014),shape,HAIR,32,17)
	ell("leather",up+Vector3(.0,-.025,-.031),shape*.863,HAIR,24,13)
	for j in 62:
		var a:float=lerpf(-1.821,1.821,j/61.)
		var path:=PackedVector3Array()
		var count:=14
		var depth:=2.217+chance(-.051,.052)+(.577 if not dad else .0)
		for k in count+1:
			var u:=k/float(count)
			var t:=u*depth
			var phi:float=a-(.69*pow(1.-u,2.1) if not dad else .54*cos(a*2.)*sin(3.*u))
			var p:=Vector3((shape.x+.003)*sin(t)*sin(phi),(shape.y+.003)*cos(t)+.025,-(shape.z+.004)*sin(t)*cos(phi)-.015)
			if girl:
				var curl:=smoothstep(.489,1.,u)
				var side:=Vector3(.127*sin(a),-.16+chance(-.007,.007),-.124*cos(a)-.016)
				p=p.lerp(side,curl)
			if not girl and not dad:
				p=p.lerp(Vector3(.041*sin(a),-.097,-.121),smoothstep(.557,1.,u))
			path.append(up+p)
		cord("leather",path,chance(.004,.007) if not girl else chance(.007,.012),HAIR.lightened(chance(.0,.076)),6)
	if dad:
		for j in 56:
			var a:float=chance(-2.1,2.1)
			var turn:float=chance(.373,1.5)
			var p:=up+Vector3(.091*sin(turn)*sin(a),.10*cos(turn),-.102*sin(turn)*cos(a))+Y*.06
			ell("leather",p,Vector3(.039,.028,.033)*chance(.72,1.04),HAIR.lightened(chance(.008,.046)))
	elif not girl:
		for j in 16:
			var a:=TAU*j/16.
			var p:=up+Vector3(.044*cos(a),-.081+.03*sin(a),-.119)
			ell("leather",p,Vector3(.033,.034,.047),HAIR.lightened(chance(.0,.049)),15,8)
		push(up+Vector3(.127,.012,-.044),Vector3(.0,2.044,.234))
		for j in 2:
			for k in 7:
				var a:=TAU*(k+j*.527)/7.
				push(X.rotated(Z,a)*(.022-j*.009)+Z*j*.008,Vector3(.073,.21,a))
				ell("jasmine",V,Vector3(.016,.009,.006),WHITE,11,5)
				pop()
		ell("brass",Z*.014,Vector3.ONE*.009,WARM)
		pop()

func reach(t:float)->void:
	var settle:=smoothstep(.412,3.172,t)
	var kid:=bodies[1]
	kid.position=PLACES[1]+Vector3(.021*sin(t*1.53),-.058*settle-.004*sin(t*2.61),-.082+.097*settle)
	kid.rotation.x=.008+.037*settle
	for i in 3:
		var s:=float(1-i)
		necks[i].rotation.z=s*(.033-.147*settle)+.023*sin(t*1.613+i)
		necks[i].rotation.y=s*.242*sin(t*1.321+i*.53)
		necks[i].rotation.x=.033*cos(t*2.226+i*.517)
	necks[1].rotation.z=.038+.116*settle
	for i in 2:
		var s:=float(i*2-1)
		var w:=smoothstep(.073+i*.459,2.412+i*.257,t)
		var relative:Node3D=bodies[i*2]
		var start:=kid.transform*Vector3(.162*s,HEIGHTS[1]-.012,-.012)
		var on_shoulder:=relative.transform*Vector3(-s*.151,HEIGHTS[i*2]+.053,-.056)
		var destination:=on_shoulder+Vector3(.026*s,.113,.021)*(1.-w)
		var line:=start.direction_to(destination)
		var d:=clampf(start.distance_to(destination),.1,ARM+FOREARM-.0001)
		var along:float=(ARM*ARM-FOREARM*FOREARM+d*d)/(2.*d)
		var up:=Vector3(s*.417,-.77,-.298)
		var elbow:=start+line*along+up.slide(line).normalized()*sqrt(maxf(.0,ARM*ARM-along*along))
		var wrist:=start+line*d
		upper[i].transform=Transform3D(Basis(Quaternion(Y,start.direction_to(elbow))),start)
		cuffs[i].transform=Transform3D(Basis(Quaternion(Y,elbow.direction_to(wrist))),elbow)
		hands[i].position=wrist
		hands[i].rotation=Vector3(.027+.269*w,ANGLES[i*2]+s*.329,-.067*s)
	for i in glints.size():
		var u:=fposmod(i*.771+t*.159,1.)
		var p:=Vector3(1.713+1.127*sin(i*4.31)+.193*sin(t*1.57+i*4.196),2.428-u*2.232,-5.061+.81*sin(i*9.348+t*.81))
		glints[i].position=p
		glints[i].rotation=Vector3(t*2.742+i,i+t*1.682,t*.557+i*6.123)
