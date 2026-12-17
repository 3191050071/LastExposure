extends "res://scripts/film37/sitting.gd"
## Build a curved photographic likeness from the original family sitting.
## The measured pupil positions determine the projection for each person.
const SKIN_SHADER=preload("res://shaders/silver_skin.gdshader")
const Mouth=preload("res://scripts/film37/mouth_curve.gd")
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
var opening:=.0

func photo_material(index:int)->void:
	person=index
	face_mat=ShaderMaterial.new()
	face_mat.shader=SKIN_SHADER
	face_mat.set_shader_parameter("album",lib.tex("family"))
	face_mat.set_shader_parameter("left_eye",EYES[person][0])
	face_mat.set_shader_parameter("right_eye",EYES[person][1])
	face_mat.set_shader_parameter("lip_level",54.25 if person==1 else 61.8)
	print_key="family37_"+str(get_instance_id())
	lib.cache[print_key]=face_mat
	eyes_center=(EYES[person][0]+EYES[person][1])*.5
	if not lib.cache.has(HAIR_KEY):
		var shade:=ShaderMaterial.new()
		shade.shader=LOCKS
		lib.cache[HAIR_KEY]=shade

func speak_curve(key:String,seconds:float)->void:
	var value:=.0
	if Mouth.TRACKS.has(key):
		var row:Array=Mouth.TRACKS[key]
		# In the nursery both sets of lips move on Mum's reply. The child
		# knows it a little too early, including the long pause in the middle.
		var echo:=person==1 and key=="flatstay"
		if row[0]==person or echo:
			var s:float=(seconds+(.237 if echo else .0))*Mouth.HZ
			var sample:=floori(s)
			var track:String=row[1]
			if sample>=0 and sample+1<track.length():
				value=(lerpf(float(track.unicode_at(sample)),float(track.unicode_at(sample+1)),s-sample)-48.)/9.
	if opening!=value:
		opening=value
		face_mat.set_shader_parameter("speaking",value)

func build_likeness()->void:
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
		var p:=Vector3(.082*sign_x,-.018,.012)
		ell("skin37",p,Vector3(.012,.029,.015),COLOR_SKIN,13,9)
		ell("skin37",p+X*.009*sign_x,Vector3(.006,.018,.011),Color("a36852"),13,8)
		var edge:=PackedVector3Array()
		for i in 19:
			var v:=TAU*(i/21.+.144)
			edge.append(p+Vector3(.011*sign_x,.024*cos(v),.013*sin(v)+.005*cos(v)))
		cord("skin37",edge,.0037,COLOR_SKIN,7)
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

# An uninterrupted cap sits under two separately combed front sections.
# The arc at the temples is defined in the same coordinates as the ear.
const HAIR_KEY="combed37"
const LOCKS=preload("res://shaders/combed_hair.gdshader")

func outer_hair(angle:float,v:float)->Vector3:
	var girl:=person==1
	var father:=person==2
	var front:=cos(angle)
	var slick:=smoothstep(.11,.96,front)
	var side:=smoothstep(-.965,.012,front)
	var length:=lerpf(2.267 if father else 2.43,1.688 if not girl else 1.864,side)
	var part:float=[.218,.018,.382][person]
	length=lerpf(length,1.067+.034*sin(angle*6.)+.027*cos(angle*15.),slick)
	if girl:length=lerpf(2.159,.97,smoothstep(.491,.902,front))
	var edge:=length+.012*sin(48.*angle+.52)
	var a:=angle+.061*sin(3.83*v)*(1.-v)+.188*pow(1.-v,2.)
	if front>.0:a+=.08*(part-angle)*sin(v*PI)
	var theta:=v*edge+.004
	var flow:float=.0022*sin(21.*angle+v*2.93)+.0012*cos(13.*angle+v*3.88)
	var phase:float=.19*cos(angle*5.) if father else .071*cos(4.*angle)
	var cap:=Vector3((.095+flow)*sin(a),.0,(.124+flow)*cos(a))
	var m:=sin(theta)
	var p:=cap*m+Vector3(.0,.017+.134*cos(theta),-.015)
	p+=Vector3(.021,.002,-.018)*pow(1.-v,2.)
	p.y+=.023*phase*m
	if girl:
		var low:=smoothstep(.518,.974,v)*(1.-smoothstep(.566,.754,front))
		p=p.lerp(Vector3(.103*sin(angle),-.091+.0043*cos(angle*9.),.113*cos(angle)-.019),low)
		p+=Vector3(.004*sin(angle*13.+v),.0,.004*sin(angle*13.))*low
	elif not father:
		var bun:=smoothstep(.51,1.,v)*(1.-smoothstep(-.817,.016,front))
		p=p.lerp(Vector3(.064*sin(angle),-.039,-.127),bun)
	else:
		p+=cap*.056*m
		p.y+=.006*sin(theta*1.301)
	# Return the tips into the volume so there is no open edge.
	if v>.929 and not girl:p-=cap*(smoothstep(.929,1.,v)*.093)
	return p

func forelock(s:float,u:float,v:float)->Vector3:
	# Layer a soft fringe from the part across the brow and around the ear.
	var split:float=[.192,.071,.362][person]
	var extent:=1.372+.91*u
	var a:=lerpf(split,s*extent,pow(v,.941))
	var crown:=.96-.913*u
	var edge:=1.515+.211*u
	var sweep:=smoothstep(.006,.989,v)
	var theta:=lerpf(crown,edge,sweep)
	var wave:float=.0014*sin(35.*u+v*5.247)+.0013*sin(23.*u-v*2.07)
	if person==2:
		wave+=.005*sin(a*6.71+1.763*u)
		theta+=.051*sin(9.13*a)*pow(1.-v,2.)
	elif person==1:
		theta+=.097*pow(1.-v,2.)
		theta+=.149*sin(v*2.331)*(1.-u)
	if s<.0 and person!=1:
		theta-=.16*sin(PI*v)
		theta+=.22*smoothstep(.51,.95,v)*(1.-u)
	var offset:=Vector3(.098*sin(a),.138*cos(theta),.132*cos(a))
	offset.x*=sin(theta)
	offset.z*=sin(theta)
	var height:=.007*pow(maxf(.0,sin(PI*u)),.83)+wave+.004
	height*=smoothstep(.0,.076,u)*smoothstep(.0,.157,v)
	height-=.022*(smoothstep(.724,.995,v)+smoothstep(.85,.987,u))+.006
	var p:=offset+offset.normalized()*height+Vector3(.0,.019,-.014)
	p.x+=.022*pow(1.-v,3.)*u
	return p

func hair_patch(rows:Array[PackedVector3Array],tint:Color,span:float,flip:=false)->void:
	var m:=rows[0].size()-1
	var n:=rows.size()-1
	var prev:=PackedVector3Array()
	var scale_uv:=Vector2(span/m,1./n)
	for j in n+1:
		var normals:=PackedVector3Array()
		for i in m+1:
			var across:=rows[j][mini(i+1,m)]-rows[j][maxi(i-1,0)]
			var up:=rows[maxi(j-1,0)][i]-rows[mini(j+1,n)][i]
			var normal:=across.cross(up).normalized()
			if flip:normal=-normal
			normals.append(normal)
			if i==0 or j==0:continue
			var a:=rows[j-1][i-1]
			var b:=rows[j-1][i]
			var c:=rows[j][i]
			var d:=rows[j][i-1]
			var uv:=Rect2(Vector2(i-1,j-1)*scale_uv,scale_uv)
			if flip:quad(HAIR_KEY,b,a,d,c,tint,Rect2(Vector2(uv.end.x,uv.position.y),Vector2(-uv.size.x,uv.size.y)),[prev[i],prev[i-1],normals[i-1],normals[i]])
			else:quad(HAIR_KEY,a,b,c,d,tint,uv,[prev[i-1],prev[i],normals[i],normals[i-1]])
		prev=normals

func scalp()->void:
	var mother:=person==0
	var dye:=Color("241b19") if person!=1 else Color("2d201d")
	var rows:Array[PackedVector3Array]=[]
	for j in 19:
		var sweep:=PackedVector3Array()
		for i in 101:sweep.append(outer_hair(-PI+i*TAU/100.,j/18.))
		rows.append(sweep)
	hair_patch(rows,dye,1.)
	for s:float in [-1.,1.]:
		rows=[]
		for j in 23:
			var sweep:=PackedVector3Array()
			for i in 22:sweep.append(forelock(s,i/21.,j/22.))
			rows.append(sweep)
		hair_patch(rows,dye.lightened(.021),.213,s<.0)
		for i in 9:
			var w:float=.018+.086*i
			var lock:=PackedVector3Array()
			for j in 19:
				var u:=j/18.
				var p:=forelock(s,w,u)
				var loose:=sin(u*PI)*(.0021+.0014*cos(i*16.3))
				p+=Vector3(p.x,p.y-.019,p.z+.014).normalized()*loose
				lock.append(p)
			cord(HAIR_KEY,lock,.00049+.00024*sin(i),dye.lightened(.059 if i%3==0 else .024),5)
		if person==1:
			ell(HAIR_KEY,Vector3(s*.076,.008,-.021),Vector3(.023,.09,.067),dye,24,16)
			ell(HAIR_KEY,Vector3(s*.081,.006,.012),Vector3(.019,.071,.043),dye,23,14)
		else:
			for k in 5:
				var sideburn:=PackedVector3Array()
				for j in 10:
					var v:=j/9.
					var p:=Vector3(s*(.078+.006*v),.053-.059*v,.042-.012*v+.004*k)
					p.x+=s*.003*sin(v*4.+k*.68)
					if person==2:p.y+=.026*v
					sideburn.append(p)
				cord(HAIR_KEY,sideburn,.0016-.0012*k/4.,dye,6)
	if mother:
		ell(HAIR_KEY,Vector3(.0,-.042,-.126),Vector3(.069,.069,.048),dye,24,13)
		ell(HAIR_KEY,Vector3(.0,-.07,-.123),Vector3(.063,.035,.049),dye.lightened(.041),24,13)
		push(Vector3(.095,.033,.034),Vector3(-.197,.744,.089))
		for i in 5:
			var ang:=TAU*i/5.+TAU_4
			if i==1:begin("Petal37")
			push(Vector3(.016*cos(ang),.016*sin(ang),.0),Vector3(.0,.0,ang))
			ell("jasmine",V,Vector3(.013,.009,.004),WHITE,12,7)
			ell("silk",Z*.003-X*.003,Vector3(.008,.0011,.0018),Color("e3bb78"),10,6)
			pop()
			if i==1:finish()
		ell("brass",Z*.003,Vector3.ONE*.007,WARM)
		pop()

func follow_eye(gaze:Vector2,lid:float,decay:float)->void:
	face_mat.set_shader_parameter("gaze",gaze.limit_length(1.))
	face_mat.set_shader_parameter("lid",lid)
	face_mat.set_shader_parameter("decay",decay)
