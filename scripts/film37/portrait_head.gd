extends "res://scripts/film37/sitting.gd"
## Build a curved photographic likeness from the original family sitting.
## The measured pupil positions determine the projection for each person.
const SKIN_SHADER=preload("res://shaders/silver_skin.gdshader")
const EYES=[[Vector2(224.,282.),Vector2(281.,274.)],[Vector2(415.,155.),Vector2(464.,148.)],[Vector2(599.,257.),Vector2(656.,250.)]]
const COLOR_SKIN=Color("ce9670")
const LACQUER=Color("261b15")
const SOURCE_SIZE=Vector2(900.,600.)
const SIZE=[.001107,.001167,.001094]
const STYLES=[Color("28423a"),Color("efbb60"),Color("e4d5b6")]
var person:=0
var face_mat:ShaderMaterial
var eyes_center:=Vector2.ZERO
var head:Node3D
var print_key:=""
var pivot_up:=.082

func build_likeness(index:int)->void:
	person=index
	face_mat=ShaderMaterial.new()
	face_mat.shader=SKIN_SHADER
	face_mat.set_shader_parameter("album",lib.tex("family"))
	face_mat.set_shader_parameter("left_eye",EYES[person][0])
	face_mat.set_shader_parameter("right_eye",EYES[person][1])
	print_key="family37_"+str(get_instance_id())
	lib.cache[print_key]=face_mat
	eyes_center=(EYES[person][0]+EYES[person][1])*.5
	push(Vector3(.0,pivot_up,.024))
	cranium()
	scalp()
	ears()
	pop()

func position_on_face(i:int,j:int,w:int,h:int)->Vector3:
	var a:float=(float(i)/w-.5)*PI
	var v:float=float(j)/h
	var theta:float=lerpf(.146,PI-.111,v)
	var y:float=cos(theta)*.121+.015
	var scale_x:float=sin(theta)*(.084 if person==1 else .089)
	var jaw:=1.-.134*smoothstep(.024,.121,-y)
	var x:float=scale_x*sin(a)*jaw
	var z:float=.009+.097*sin(theta)*cos(a)
	var inv:=smoothstep(.087,.404,cos(a))
	z+=inv*.027*smoothstep(.031,.109,-y)
	var nose:=.024*exp(-pow(x*72.,2.)-pow((y+.026)*58.,2.))
	nose+=.014*exp(-pow(x*95.,2.)-pow((y+.004)*28.,2.))
	var eye:float=.013*exp(-pow((absf(x)-.031)*53.,2.)-pow(y*66.,2.))
	var mouth:float=.01*exp(-pow(x*28.,2.)-pow((y+.065)*103.,2.))
	var chin:float=.0071*exp(-pow(x*31.,2.)-pow((y+.091)*117.,2.))
	var cheeks:float=.0085*exp(-pow((absf(x)-.042)*45.,2.)-pow((y+.034)*51.,2.))
	var brow:float=.005*exp(-pow((absf(x)-.035)*49.,2.)-pow((y-.018)*92.,2.))
	z+=inv*(nose-eye+mouth+chin+cheeks+brow)
	return Vector3(x,y,z)

func cranium()->void:
	var w:=52
	var h:=54
	var rows:Array[PackedVector3Array]=[]
	var st:=surface(print_key)
	var tilt:float=(EYES[person][1]-EYES[person][0]).angle()
	for j in h+1:
		var row:=PackedVector3Array()
		for i in w+1:row.append(position_on_face(i,j,w,h))
		rows.append(row)
	var normals:Array[PackedVector3Array]=[]
	for j in h+1:
		var current:=PackedVector3Array()
		for i in w+1:
			var dx:=rows[j][mini(w,i+1)]-rows[j][maxi(0,i-1)]
			var dy:=rows[maxi(0,j-1)][i]-rows[mini(h,j+1)][i]
			current.append(dx.cross(dy).normalized())
		normals.append(current)
	st.set_color(Color.WHITE)
	for j in h:
		for i in w:
			for n in [Vector2i(i,j),Vector2i(i+1,j),Vector2i(i+1,j+1),Vector2i(i,j),Vector2i(i+1,j+1),Vector2i(i,j+1)]:
				var p:Vector3=rows[n.y][n.x]
				var sample_p:=Vector2(p.x,-p.y)/float(SIZE[person])
				if person==1:sample_p.y*=.951
				var uv:Vector2=(eyes_center+sample_p.rotated(tilt))/SOURCE_SIZE
				var normal:Vector3=xf.basis*normals[n.y][n.x]
				var tangent:=normal.cross(-Y).normalized()
				_v(st,xf*p,normal,tangent,uv)
	ell("paint",Vector3(.0,.008,-.018),Vector3(.079,.103,.073),COLOR_SKIN,28,19)
	ell("leather",Vector3(.0,.026,-.044),Vector3(.096,.123,.096),LACQUER,28,18)

func ears()->void:
	for sign_x:float in [-1.,1.]:
		var p:=Vector3(.084*sign_x,-.019,.011)
		ell("paint",p,Vector3(.013,.031,.017),COLOR_SKIN,13,9)
		ell("paint",p+X*.009*sign_x,Vector3(.006,.019,.011),Color("995b47"),13,8)
		if person==0:
			ell("brass",p+Vector3(.006*sign_x,-.033,.006),Vector3.ONE*.0041,WARM)
		if person==2:
			var eye:=Vector3(.032*sign_x,.0,.111)
			var tint:=Color("baa481")
			# A thin oval wire frame, with open lenses so the eyes stay legible.
			var points:=PackedVector3Array()
			for i in 26:
				var angle:=TAU*i/25.
				points.append(eye+Vector3(.0294*cos(angle),.0233*sin(angle),-.0025*sign_x*cos(angle)))
			cord("brass",points,.00142,tint,6)
			cord("brass",[eye+X*sign_x*.029,Vector3(.079*sign_x,.008,.086),p+Y*.025,p+Y*.007-Z*.018],.00191,tint,6)
	if person==2:
		tube("brass",Vector3(-.007,.003,.113),Vector3(.007,.003,.113),.00176,WARM,7)

func scalp()->void:
	var girl:=person==1
	var dad:=person==2
	var mother:=person==0
	var dye:=Color("281e1b") if dad else Color("251916")
	ell("leather",Vector3(.0,.09,-.019),Vector3(.091,.061,.093),dye,35,13)
	for k in 27:
		var u:=float(k)/26.
		var p:=Vector3(lerpf(-.016,.035,u),.128-.021*u,.052+u*.019)
		var end:=Vector3(-.079,.052-.036*u,.038)
		var path:=PackedVector3Array()
		for j in 13:
			var v:=j/12.
			path.append(p.lerp(end,v)+Vector3(-.021,.021,.019)*sin(v*PI))
		cord("leather",path,.0069,dye.lightened(chance(.0,.066)),6)
	for i in 68:
		var a:=TAU*i/68.
		var dir:=Vector3(sin(a),.0,-cos(a))
		var curve:=PackedVector3Array()
		var over:=smoothstep(.15,.78,dir.z)
		var length:=lerpf(2.41 if not girl else 2.62,1.02,over)
		var shade:=dye.lightened(chance(.0,.047))
		if dad:length=lerpf(1.743,.961,over)
		for j in 11:
			var t:=j/10.
			var theta:=t*length
			var ang:=a+.158*sin(t*PI)-.28*(1.-t)*signf(sin(a+.41))
			var off:=Vector3(sin(ang)*.101,.0,-cos(ang)*.116)
			var pt:=off*sin(theta)+Vector3(.0,.017+.132*cos(theta),-.017)
			if girl:
				var low:=smoothstep(.53,1.,t)*(1.-over)
				pt=pt.lerp(Vector3(.105*sin(a),-.095+chance(-.013,.013),-.111*cos(a)-.031),low)
			elif dad:pt.y+=.008*sin(a*9.+t*4.)+.012
			elif mother:
				pt=pt.lerp(Vector3(.047*sin(a),-.055,-.107),smoothstep(.57,1.,t)*(1.-over))
			curve.append(pt)
		cord("leather",curve,chance(.0038,.0071),shade,6)
	if girl:
		for s:float in [-1.,1.]:
			ell("leather",Vector3(s*.082,.013,-.016),Vector3(.029,.116,.092),dye,24,13)
			for j in 9:
				var p:=Vector3(s*.099,.084,.049-j*.012)
				cord("leather",[p,p+X*.006*s-Y*.067,p-Y*.176-X*.006*s],.0041,dye.lightened(.019),7)
	if mother:
		ell("leather",Vector3(.0,-.042,-.126),Vector3(.069,.069,.048),dye,24,13)
		ell("leather",Vector3(.0,-.07,-.123),Vector3(.063,.035,.049),dye.lightened(.041),24,13)
		push(Vector3(.099,.033,.022),Vector3(-.421,.984,.302))
		for i in 5:
			var ang:=TAU*i/5.
			push(Vector3(.017*cos(ang),.017*sin(ang),.0),Vector3(.0,.0,ang))
			ell("jasmine",V,Vector3(.013 if i!=0 else .009,.009,.004),WHITE,12,7)
			pop()
		ell("brass",Z*.003,Vector3.ONE*.007,WARM)
		pop()

func follow_eye(gaze:Vector2,lid:float,decay:float)->void:
	face_mat.set_shader_parameter("gaze",gaze.limit_length(1.))
	face_mat.set_shader_parameter("lid",lid)
	face_mat.set_shader_parameter("decay",decay)
