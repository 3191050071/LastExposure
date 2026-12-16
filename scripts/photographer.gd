extends "res://scripts/props.gd"
## Zhou Ning seen only by a second lens. Forward is -Z to match the player.
const SPECIAL=32
const COAT=Color("b69760")
const SEAM=Color("846947")
const HAIR=Color("271f1d")
const SKIN=Color("dda889")
const DENIM=Color("35404a")
const CUFF=Color("bbaf9f")
const GHOST=Color("aba799")
var hand:Node3D
var clip:Node3D
var lens:Node3D
var arms:Array[Node3D]=[]

func setup(lib_ref)->void:
	start(lib_ref)
	begin("Coat",V,.0,SPECIAL)
	clothes()
	straps()
	head()
	finish()
	lens=camera_prop(Vector3(.022,1.555,-.185),PI,"Rangefinder",1.017,SPECIAL)
	for s:float in [-1.,1.]:
		var joint:=begin("LeftArm" if s<0. else "RightArm",Vector3(.18*s,1.341,-.002),.0,SPECIAL)
		sleeve(s)
		finish()
		arms.append(joint)
	clip=begin("Clip",Vector3(.106,1.564,.016),Vector3(.0,1.01,.213),SPECIAL)
	tube("brass",Vector3(-.042,.0,-.007),Vector3(.032,.019,.0),.004,WHITE,8)
	for j in 2:
		for i in 6:
			var angle:=TAU*(i+j*.5)/6.
			push(Z*.006*j+X.rotated(Z,angle)*(.022-.011*j),Vector3(.0,.217,angle))
			ell("jasmine",V,Vector3(.017,.009,.006),WHITE,9,5)
			pop()
	ell("brass",Z*.012,Vector3.ONE*.006,WARM)
	finish()
	hand=begin("ExtraHand",Vector3(-.148,1.431,.004),.0,SPECIAL)
	stranger()
	finish()

func configure(index:int,pitch:float,flower:bool)->void:
	clip.visible=flower
	hand.visible=index==1
	# The focus target is always in front of the player's face.
	var tilt:=clampf(pitch,-.55,.45)
	lens.position=Vector3(.021,1.59,.0)+Vector3(.0,-.041,-.19).rotated(X,tilt)
	lens.rotation=Vector3(-tilt,PI,.0)
	for joint in arms:
		joint.rotation.x=tilt*.437

func clothes()->void:
	# Back yoke, taper, hem and turned collar.
	var outline:=[
		Vector4(1.437,.063,.061,.0),Vector4(1.417,.138,.081,.0),
		Vector4(1.388,.198,.095,-.005),Vector4(1.326,.204,.114,-.012),
		Vector4(1.259,.187,.126,-.013),Vector4(1.193,.17,.114,-.014),
		Vector4(1.051,.161,.103,-.002),Vector4(.997,.171,.111,.006),
		Vector4(.916,.199,.125,.013),Vector4(.853,.204,.13,.014),
		Vector4(.771,.216,.141,.014),Vector4(.751,.208,.136,.013)]
	var rows:Array[PackedVector3Array]=[]
	for k in outline.size():
		var spec:Vector4=outline[k]
		var row:=PackedVector3Array()
		for j in 49:
			var a:=j*TAU/48.
			var fold:=.0083*sin(a*11.+k*.42)+.0041*cos(a*18.+k*.321)
			fold*=smoothstep(.0,6.,k)*.89
			var y:=spec.x+cos(a)*.005*sin(k*.41)-.027*absf(sin(a))*float(k==2)
			row.append(Vector3(sin(a)*(spec.y+fold),y,spec.w+cos(a)*(spec.z+fold)))
		rows.append(row)
	smooth_fabric(rows,COAT,Vector2(1.9,1.34))
	for idx in [3,6,10,11]:
		cord("linen",rows[idx],.0028 if idx!=6 else .005,SEAM,5)
	for j in [3,45]:
		var seam:=PackedVector3Array()
		for row in rows:
			seam.append(row[j]+Z*.001)
		cord("linen",seam,.0022,SEAM,4)
	tube("linen",Y*1.378,Y*1.478,.094,SEAM,21,.068)
	tube("linen",Y*1.401,Y*1.476,.108,Color("c3a375"),22,.081)
	ring("linen",Y*1.47,Y,.082,.004,SEAM,23,5)
	for s:float in [-1.,1.]:
		var hip:=Vector3(s*.097,.849,.012)
		var knee:=Vector3(s*.103,.49,s*.058-.022)
		var ankle:=Vector3(s*.123,.085,s*.078+.008)
		tube("linen",hip,knee,.098,DENIM,18,.077)
		tube("linen",knee,ankle,.077,DENIM,18,.066)
		ell("linen",knee,Vector3(.078,.087,.077),DENIM,17,8)
		cord("linen",[hip+X*.097*s,knee+X*.076*s,ankle+X*.066*s],.003,Color("53565a"))
		ring("linen",ankle+Y*.013,Y,.065,.008,DENIM,18,5)
		roundbox("leather",ankle-Y*.031-Z*.04,Vector3(.119,.087,.248),.047,Color("553d34"))
		roundbox("rubber",ankle-Y*.066-Z*.04,Vector3(.122,.026,.25),.044)
		ell("leather",ankle-Y*.02-Z*.028,Vector3(.056,.047,.089),Color("553d34"),16,8)

func straps()->void:
	var strap:=PackedVector3Array([Vector3(-.146,1.383,-.095),Vector3(-.126,1.394,.061),Vector3(-.088,1.302,.113),Vector3(-.028,1.21,.113),Vector3(.081,1.082,.107),Vector3(.205,.929,.078),Vector3(.237,.874,.0)])
	for j in strap.size()-1:
		var a:=strap[j]
		var b:=strap[j+1]
		var d:=(b-a).normalized()
		var edge:=d.cross(Z).normalized()*.017
		var back:=edge.cross(d).normalized()*.007
		if j==0:
			edge=X*.018
			back=Y*.006
		for s:float in [-1.,1.]:
			quad("leather",a-edge+back*s,a+edge+back*s,b+edge+back*s,b-edge+back*s,Color("442f23"))
			quad("leather",a+edge+back*s,a-edge+back*s,b-edge+back*s,b+edge+back*s,Color("4a3122"))
			tube("leather",a+edge*s,b+edge*s,.005,Color("785137"),7)
	push(Vector3(.062,1.111,.124),Vector3(.0,.214,.67))
	trim("brass",V,.051,.042,.005,.012,WARM)
	pop()
	push(Vector3(.223,.795,.012),1.275)
	roundbox("leather",V,Vector3(.259,.22,.113),.031,Color("51332a"))
	roundbox("leather",Vector3(.0,.058,.047),Vector3(.252,.112,.042),.013,Color("764d33"))
	brick("brass",.0,.0,.073,.041,.048,.007,WARM)
	disc("brass",Z*.078,Z,.012,WARM,12)
	pop()

func head()->void:
	tube("paint",Vector3(0.,1.411,.0),Vector3(.0,1.579,-.025),.057,SKIN,22,.056)
	var center:=Vector3(.004,1.581,-.019)
	ell("paint",center,Vector3(.091,.129,.105),SKIN,28,16)
	ell("paint",center+Vector3(.0,-.048,-.038),Vector3(.078,.078,.078),SKIN,23,16)
	ell("leather",center+Vector3(-.002,.023,.019),Vector3(.109,.139,.126),HAIR,29,17)
	ell("leather",center+Vector3(-.002,-.019,.049),Vector3(.102,.116,.094),HAIR,27,16)
	for s:float in [-1.,1.]:
		var ear:=center+Vector3(.091*s,-.022,-.009)
		ell("paint",ear,Vector3(.021,.033,.017),SKIN)
		ell("brass",ear+Vector3(s*.015,-.023,.0),Vector3.ONE*.005,Color("f5c972"))
		for j in 21:
			var bias:=j/20.
			var path:=PackedVector3Array()
			for k in 13:
				var u:=k/12.
				var angle:=lerpf(.0,2.279+bias*.57,u)
				var r:=sin(angle)*.131
				var azimuth:=s*(.147+bias*1.79)*(1.-u*u*.739)
				var y:=.024+.141*cos(angle)
				path.append(center+Vector3(r*.842*sin(azimuth),y,r*cos(azimuth)+.021))
			cord("leather",path,chance(.002,.0042),HAIR.lightened(chance(.004,.084)),5)
		for j in 6:
			var strand:=center+Vector3(.09*s,.103,.002-j*.007)
			cord("leather",[strand,strand+Vector3(.017*s,-.082,-.044),strand+Vector3(.012*s,-.173,-.039),strand+Vector3(.022*s,-.241-.008*j,-.008)],.0031,HAIR,5)
	var knot:=center+Vector3(-.012,-.073,.13)
	ell("leather",knot,Vector3(.041,.049,.051),HAIR)
	for i in 5:
		ring("silk",knot+Y*(i*.006-.011),Y,.043,.005,Color("972c21"),21,5)
	for j in 23:
		var a:=j*TAU/23.
		var c:=HAIR.lightened(chance(.001,.062))
		var locks:Array[PackedVector3Array]=[]
		var length:=chance(.216,.315)
		var curl:=chance(-.021,.018)
		for k in 14:
			var u:=k/13.
			var radius:=.029+.021*sin(3.78*u)
			var sweep:=a+sin(u*3.27)*.252+.374*u
			var p:=knot+Vector3(radius*sin(sweep)-.073*sin(u*2.493),-u*length+.018,.069*sin(2.78*u)+radius*cos(sweep))
			p.x+=u*u*curl
			var thick:=(.0117+.004*sin(u*4.66))*(1.-smoothstep(.689,1.019,u))
			var section:=PackedVector3Array()
			for m in 7:
				var v:=m*TAU/6.
				section.append(p+Vector3(sin(v),.0,cos(v))*thick)
			locks.append(section)
		smooth_fabric(locks,c,Vector2(.276,1.842))
	for j in 17:
		var a:=j*TAU/17.
		var path:=PackedVector3Array()
		for k in 13:
			var u:=k/12.
			var r:=.036+.033*sin(u*3.72)
			path.append(knot+Vector3(r*sin(a+.697*u)-.074*sin(u*2.432),-.279*u+u*.031*cos(j*3.741),.071*sin(2.78*u)+r*cos(a+.697*u)))
		cord("leather",path,.0017,HAIR.lightened(chance(.041,.126)),4)
	cord("silk",[knot+X*.041,knot+Vector3(.054,-.077,.04),knot+Vector3(.061,-.119,.021)],.006,CLOTH,6)

func sleeve(s:float)->void:
	var elbow:=Vector3(.126*s,-.098,-.219)
	var wrist:=Vector3(-.061*s,.159,-.209)
	var palm:=Vector3(-.082*s+.016,.194,-.203)
	ell("linen",V,Vector3(.083,.092,.079),COAT,17,13)
	tube("linen",V,elbow,.081,COAT,18,.063)
	ell("linen",elbow,Vector3(.064,.061,.067),COAT,17,10)
	tube("linen",elbow,wrist,.065,COAT,18,.043)
	for j in 6:
		var at:=elbow.lerp(wrist,.069+.063*j)
		ring("linen",at,Y.rotated(X,sin(j*1.53)*.316),.062-j*.002,.004,COAT.darkened(.055),15,5)
	tube("linen",wrist-Y*.057,wrist,.048,SEAM,16,.047)
	tube("linen",wrist-Y*.032,wrist+Y*.022,.042,CUFF,16,.039)
	tube("paint",wrist,palm,.033,SKIN,15,.036)
	ell("paint",palm,Vector3(.029,.05,.031),SKIN)
	for j in 4:
		var a:=palm+Vector3(.0,.042-j*.016,-.012)
		var b:=a+Vector3(-.017*s,.004,-.031)
		var c:=b+Vector3(-.026*s,.001,.006)
		tube("paint",a,b,.008,SKIN,7,.007)
		tube("paint",b,c,.007,SKIN,7,.006)

func stranger()->void:
	var wrist:=Vector3(.064,-.093,-.224)
	ell("wax",Vector3(-.019,.018,-.017),Vector3(.063,.021,.087),GHOST,19,9)
	tube("wax",Vector3(-.024,.016,-.054),wrist,.043,GHOST,15,.032)
	tube("silk",Vector3(.014,-.037,-.137),wrist,.054,Color("292722"),18,.062)
	for j in 4:
		var d:=absf(j-1.246)
		var p:=Vector3((j-2.28)*.027,.024,.048-d*.008)
		var q:=p+Vector3((j-1.88)*.006,-.031,.045)
		var b:=q+Vector3(.002,-.077+d*.018,.016)
		var c:=b+Vector3(.001,-.034,-.012)
		tube("wax",p,q,.013,GHOST,11,.012)
		tube("wax",q,b,.012,GHOST,11,.009)
		tube("wax",b,c,.009,GHOST,9,.008)
		ell("wax",q,Vector3.ONE*.012,GHOST)
		ell("wax",b,Vector3.ONE*.009,GHOST)
		tube("leather",c+Y*.012+Z*.009,c+Vector3(.009,-.034,-.009),.008,Color("513731"),7,.001)
		for k in 2:
			ring("silk",q.lerp(b,.217+.074*k),Y,.012,.0008,Color("534131"),9,4)
