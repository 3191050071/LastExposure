extends "res://scripts/kit.gd"
## Bespoke props. Positive Z is the face of an object.

const WOOD = Color("a27050")
const DARK = Color("775946")
const WARM = Color("e1bd8a")
const ROSE = Color("ca7864")
const PATINA = Color("806d50")
const GREEN = Color("537a70")
const DEEP = Color("2f4642")
const DULL = Color("83827c")
const INK = Color("352d29")
const CLOTH = Color("ae2a23")
const BLACK = Color("292623")

func sweep_skin(tag:String,hue:Color,points:Array,h:Array,w:Array,n:=14,up:=Y)->void:
	# Carry a frame along the centreline so a knuckle can bend without a seam.
	var prev:=PackedVector3Array()
	var old_normals:=PackedVector3Array()
	for j in points.size():
		var p:Vector3=points[j]
		var back:=maxi(0,j-1)
		var front:=mini(points.size()-1,j+1)
		var line:Vector3=points[front]-points[back]
		var axis:=line.normalized()
		if absf(axis.dot(up))>.975:up=Z
		up=up.slide(axis).normalized()
		var right:=axis.cross(up)
		var row:=PackedVector3Array()
		var normals:=PackedVector3Array()
		for i in n+1:
			var angle:=i*TAU/n
			var radial:=up*cos(angle)+right*sin(angle)
			var ramp:float=lerpf(h[back]-h[front],w[back]-w[front],absf(sin(angle)))
			row.append(p+up*cos(angle)*h[j]+right*sin(angle)*w[j])
			normals.append((radial+axis*ramp/maxf(.003,line.length())).normalized())
			if j>0 and i>0:
				var tint:=hue.darkened(.12*absf(sin(angle))+.043*cos(2.*j))
				quad(tag,row[i-1],row[i],prev[i],prev[i-1],tint,FULL,[normals[i-1],normals[i],old_normals[i],old_normals[i-1]])
		prev=row
		old_normals=normals

func sweep_digit(tag:String,hue:Color,points:Array,radius:float,n:=14)->void:
	var path:=[]
	var radii:=[]
	var sizes:=[1.23,1.,.85,.73]
	for i in 3:
		var a:Vector3=points[i]
		var b:Vector3=points[i+1]
		for k in 4:
			var f:=float(k)*.25
			path.append(a.cubic_interpolate(b,points[maxi(0,i-1)],points[mini(3,i+2)],f))
			radii.append(radius*(lerpf(sizes[i],sizes[i+1],f)-.095*sin(PI*f)))
	var tip:Vector3=points[3]
	var axis:Vector3=points[2].direction_to(tip)
	path.append_array([tip,tip+axis*radius*.37,tip+axis*radius*.664,tip+axis*radius*.74])
	radii.append_array([radius*.73,radius*.62,radius*.314,radius*.03])
	sweep_skin(tag,hue,path,radii,radii,n)

func smooth_fabric(rows:Array[PackedVector3Array],tint:Color,uv_size:Vector2) -> void:
	var h:=rows.size()-1
	var w:=rows[0].size()-1
	var scale_uv:=uv_size/Vector2(w,h)
	var prev:=PackedVector3Array()
	for j in h+1:
		var norms:=PackedVector3Array()
		for i in w+1:
			var tangent:Vector3=rows[j][mini(w,i+1)]-rows[j][maxi(i-1,0)]
			var up:Vector3=rows[maxi(j-1,0)][i]-rows[mini(h,j+1)][i]
			norms.append(tangent.cross(up).normalized())
			if i==0 or j==0:
				continue
			var uv:=Rect2(Vector2(i-1,j-1)*scale_uv,scale_uv)
			var a:=rows[j-1][i-1]
			var b:=rows[j-1][i]
			var c:=rows[j][i]
			var d:=rows[j][i-1]
			quad("silk",a,b,c,d,tint,uv,[prev[i-1],prev[i],norms[i],norms[i-1]])
			quad("silk",b,a,d,c,tint.darkened(.13),uv,[-prev[i],-prev[i-1],-norms[i-1],-norms[i]])
		prev=norms

func shadow(p:Vector3,w:float,d:float,power:=.75) -> void:
	plane("shade",p+Y*.002,X*w,-Z*d,Color(1.,1.,1.,power))

func roundbox(tag:String,p:Vector3,sz:Vector3,r:float,tint:Color=WHITE,n:=4)->void:
	var h:=sz.y*.5
	r=minf(minf(sz.x,sz.z)*.499,r)
	var x:=sz.x*.5-r
	var z:=sz.z*.5-r
	var corners:=[Vector3(x,0,z),Vector3(x,0,-z),Vector3(-x,0,-z),Vector3(-x,0,z)]
	var vs:=PackedVector3Array()
	var ns:=PackedVector3Array()
	for c in 4:
		for i in n+1:
			var a:float=(c+float(i)/n)*TAU_4
			var b:=Vector3(sin(a),0.,cos(a))
			vs.append(corners[c]+b*r)
			ns.append(b)
	var size:float=lib.sizes.get(tag,.5)
	var dist:=0.
	for i in vs.size():
		var j:=(i+1)%vs.size()
		var v0:=vs[i]
		var v1:=vs[j]
		var ll:=v0.distance_to(v1)
		quad(tag,p+v0+Y*h,p+v1+Y*h,p+v1-Y*h,p+v0-Y*h,tint,Rect2(dist/size,0.,ll/size,h*2./size),[ns[i],ns[j],ns[j],ns[i]])
		var u0:=Vector2(v0.x,v0.z)/size+Vector2(.5,.5)
		var u1:=Vector2(v1.x,v1.z)/size+Vector2(.5,.5)
		tri(tag,p+Y*h,p+v1+Y*h,p+v0+Y*h,tint,Vector2(.5,.5),u1,u0)
		tri(tag,p-Y*h,p+v0-Y*h,p+v1-Y*h,tint,Vector2(.5,.5),u0,u1)
		dist+=ll

func trim(tag:String,p:Vector3,w:float,h:float,e:float,d:float,tint:=WHITE)->void:
	for side:float in [-1,1]:
		box(tag,p+X*(w-e)*.5*side,Vector3(e,h,d),tint)
		box(tag,p+Y*(h-e)*.5*side,Vector3(w-2.*e,e,d),tint)

func framed(mat:String,p:Vector3,w:float,h:float,img:=-1,rim:=.047,tint:=WOOD,mount:=.028) -> void:
	var iw:=w+mount*2.
	var ih:=h+mount*2.
	box("walnut",p+Z*.019,Vector3(iw+rim*1.86,ih+rim*1.86,.038),tint)
	trim("walnut",p+Z*.047,iw+rim*2.,ih+rim*2.,rim,.046,tint)
	trim("brass",p+Z*.072,iw+rim*1.75,ih+rim*1.75,rim*.13,.011,PATINA)
	trim("brass",p+Z*.071,iw+rim*.26,ih+rim*.26,rim*.22,.012,Color("c7a882"))
	if mount>.001:
		plane("paper",p+Z*.041,X*iw,Y*ih,Color("e6d5b2"))
	plane(mat,p+Z*.045,X*w,Y*h,WHITE,photo_uv(img) if img>=0 else FULL)

func pinboard_print(key:String,p:Vector3,w:float,h:float,angle:=0.) -> void:
	push(p,Vector3(0.,0.,angle))
	poster(key,V,w,h)
	for s:float in [-1.,1.]:
		tube("brass",Vector3(s*(w*.5-.032),h*.5-.031,0.),Vector3(s*(w*.5-.032),h*.5-.031,.014),.009,WHITE,8)
	pop()

func draw_handle(p:Vector3,width:float,tint:=WHITE) -> void:
	for s:float in [-1,1]:
		var a:=p+X*s*width*.5
		tube("brass",a,a+Z*.033,.012,tint,8)
	tube("brass",p-X*width*.5+Z*.032,p+X*width*.5+Z*.032,.012,tint,10)

func drawer(p:Vector3,w:float,h:float,tint:=WOOD,plate:=false) -> void:
	box("walnut",p,Vector3(w-.012,h-.014,.045),tint,false,Vector2(chance(),chance()))
	trim("walnut",p+Z*.024,w-.045,h-.04,.009,.012,Color("a17d5e"))
	draw_handle(p+Z*.026-Y*(.025 if plate else 0.),minf(.126,w*.4),Color("d2b690"))
	if plate:
		var top:=p+Y*h*.224+Z*.027
		box("brass",top,Vector3(.147,.052,.009))
		box("paper",top+Z*.006,Vector3(.121,.034,.004),Color("cfb990"))
		for i in 5:
			box("paint",top+Z*.009+X*(i-2)*.014,Vector3(.011,.004+chance()*.015,.001),INK)

func cabinet(p:Vector3,w:float,h:float,d:float,cols:int,rows:int,rot:=0.,tint:=WOOD,labels:=true)->void:
	push(p,rot)
	shadow(V,w+.43,d+.44)
	brick("walnut",0.,h*.5,0.,w,h-.06,d,tint,true)
	for y in [.055,h]:
		brick("walnut",0.,y,0.,w+.058,.075,d+.054,DARK)
		brick("brass",0.,y+.03,0.,w+.068,.008,d+.065,PATINA)
	var dw:=(w-.074)/cols
	var dh:=(h-.162)/rows
	for i in cols:
		for j in rows:
			drawer(Vector3((i+.5-cols*.5)*dw,.103+(j+.5)*dh,d*.5+.024),dw,dh,tint.lerp(Color("d2a481"),chance(0.,.33)),labels)
	pop()

func table(p:Vector3,w:float,h:float,d:float,rot:=0.,tint:=WOOD,drawers:=false) -> void:
	push(p,rot)
	shadow(V,w+.21,d+.32,.49)
	roundbox("walnut",Vector3(0,h-.032,0),Vector3(w,.064,d),.047,tint)
	brick("walnut",0.,h-.14,0.,w-.1,.158,d-.1,DARK)
	block(Y*h*.5,Vector3(w,h,d))
	for sx in [-1.,1.]:
		for sz in [-1.,1.]:
			var foot:=Vector3(sx*(w*.5-.092),0.,sz*(d*.5-.09))
			tube("walnut",foot,foot+Y*(h-.14),.038,tint,8,.06)
			cylinder("brass",foot+Y*.055,.04,.09,PATINA,8)
			cylinder("walnut",foot+Y*(h-.28),.065,.084,DARK,8)
		brick("walnut",sx*(w*.5-.092),.195,0.,.045,.074,d-.117,tint)
		if drawers:
			drawer(Vector3(sx*(w-.11)*.25,h-.14,d*.5-.027),(w-.11)*.5,.16,tint,false)
	pop()

func book(p:Vector3,width:float,h:float,d:float,c:Color,rot:=0.,upright:=false)->void:
	push(p,rot)
	if upright:
		push(V,Vector3(0.,0.,TAU_4))
	brick("paper",0.,0.,0.,width-.005,h-.01,d-.016,Color("d1c29a"))
	for s:float in [-1.,1.]:
		brick("leather",0.,s*(h-.005)*.5,0.,width,.005,d,c)
	brick("leather",0.,0.,d*.5,width,h,.012,c)
	for f in [-.42,-.38,.34,.38]:
		brick("brass",f*width,0.,d*.5+.008,.004,h+.002,.003,WARM)
	brick("paper",.09*width,0.,d*.5+.008,.29*width,h*.64,.002,WARM)
	brick("paint",.09*width,0.,d*.5+.01,.22*width,.004,.002,INK)
	if upright:
		pop()
	pop()

func bookstack(p:Vector3,n:int,rot:=0.) -> void:
	push(p,rot)
	var t:=0.
	for i in n:
		var h:=chance(.024,.066)
		book(Y*(t+h*.5)+X*chance(-.012,.012),chance(.214,.31),h,chance(.165,.23),[DARK,GREEN,ROSE,Color("bcaf7b"),Color("727b92")][rng.randi_range(0,4)],chance(-.11,.11))
		t+=h
	pop()

func film_pack(p:Vector3,rot:=0.) -> void:
	push(p,rot)
	brick("paper",0.,.033,0.,.098,.066,.052,Color("df8326"))
	poster("film",Vector3(0,.033,.027),.098,.066)
	poster("film",Vector3(0,.067,0),.097,.052,Vector3(-TAU_4,0,0))
	pop()

func paper_stack(p:Vector3,n:int=5,rot:=0.,w:=.23,h:=.285,print_key:="")->void:
	push(p,rot)
	for i in n:
		push(Y*i*.0023+Vector3(chance(-.024,.024),.002,chance(-.028,.028)),chance(-.21,.21))
		brick("paper",0.,0.,0.,w,.002,h,Color("d9c9a7"))
		if i==n-1 and print_key!="":
			poster(print_key,Y*.0025,w,h,Vector3(-TAU_4,0,0))
		else:
			plane("crowd",Y*.0022,X*(w-.014),-Z*(h-.021),WHITE,photo_uv(rng.randi_range(0,15)))
		pop()
	pop()

func mug(p:Vector3,tint:=WHITE,rot:=0.) -> void:
	push(p,rot)
	tube("porcelain",V,Y*.112,.044,tint,20,.051,false)
	cylinder("inside",Y*.089,.048,.004,Color("9d6a44"),18)
	ring("paint",Y*.113,Y,.05,.004,Color("184046"),20)
	ring("porcelain",Vector3(.05,.064,0.),Z,.035,.008,tint,14)
	cylinder("paint",Y*.027,.046,.011,Color("9c2c1e"),20)
	pop()

func phone(p:Vector3,rot:=0.) -> void:
	push(p,rot)
	shadow(-Y*.006,.49,.382,.85)
	roundbox("bakelite",Vector3(0,.036,0),Vector3(.309,.068,.255),.034)
	roundbox("rubber",Vector3(0,.015,0),Vector3(.322,.018,.265),.044)
	push(Vector3(0,.087,.004),Vector3(.215,0.,0.))
	roundbox("bakelite",V,Vector3(.279,.065,.218),.04)
	cylinder("brass",Vector3(0,.038,.014),.091,.014,PATINA,36)
	cylinder("bakelite",Vector3(0,.048,.014),.08,.012,WHITE,36)
	cylinder("brass",Vector3(0,.057,.014),.074,.009,WHITE,32)
	cylinder("paper",Vector3(0,.063,.014),.036,.006,Color("d8c494"),28)
	for i in 10:
		var a:=TAU*(i+.2)/11
		var q:=Vector3(sin(a)*.057,.063,.014+cos(a)*.057)
		cylinder("inside",q,.012,.004,WHITE,10)
		cylinder("brass",q+Y*.001,.006,.003,Color("90795a"),8)
	for i in 4:
		brick("paint",(i-1.5)*.009,.067,.014,.006,.001,.011,INK)
	pop()
	for s:float in [-1.,1.]:
		roundbox("bakelite",Vector3(s*.101,.14,-.085),Vector3(.044,.144,.084),.021)
		brick("chrome",s*.101,.212,-.083,.044,.015,.04)
	begin("receiver",Vector3(0,.22,-.082))
	roundbox("bakelite",Y*.018,Vector3(.325,.054,.062),.03)
	for s:float in [-1.,1.]:
		var base:=X*.157*s
		ell("bakelite",base,Vector3(.057,.05,.054),WHITE,16,7)
		tube("bakelite",base,base-Y*.061-X*.021*s,.044,WHITE,21,.056)
		cylinder("bakelite",base-Y*.06-X*.022*s,.057,.021,WHITE,22)
		cylinder("brass",base-Y*.054-X*.021*s,.058,.003,PATINA,22)
	finish()
	var wire:=PackedVector3Array()
	for i in 111:
		var t:=i/110.
		wire.append(Vector3(-.196-.077*sin(PI*t)+.009*cos(t*TAU*17),.216*(1.-t)+.011+.009*sin(t*TAU*17),-.084+.17*t))
	cord("cord",wire,.0045,WHITE,5)
	sag(wire[-1],Vector3(-.14,.053,.086),.015,.005)
	mark("phone",Vector3(0,.128,0),.234,2.12)
	pop()

func camera_prop(p:Vector3,rot=0.,name_tag:="rangefinder",scale_factor:=1.,mask:=1)->Node3D:
	var camera_root:=begin(name_tag,p,rot,mask)
	roundbox("leather",V,Vector3(.169,.081,.065),.023,Color("302e29"))
	for side:float in [-1.,1.]:
		roundbox("chrome",Y*side*.042,Vector3(.171,.011,.067),.022,Color("d2c6ab"))
		var lug:=Vector3(side*.087,.021,.001)
		ring("brass",lug,Z,.008,.0016,WARM,10,4)
		brick("chrome",side*.063,.047,-.013,.022,.008,.016)
	roundbox("chrome",Y*.048,Vector3(.08,.019,.055),.01,Color("cabda7"))
	brick("bakelite",0,.057,-.014,.045,.022,.025)
	brick("glass",0,.057,-.027,.034,.014,.004)
	brick("chrome",0,.063,.007,.032,.009,.025)
	brick("rubber",0,.068,.007,.02,.002,.019)
	for i in 2:
		var v:=Vector3(-.063+i*.123,.046,-.004)
		cylinder("bakelite",v+Y*.009,.017,.016,WHITE,20)
		cylinder("chrome",v+Y*.017,.016,.004,WHITE,20)
		cylinder("bakelite",v+Y*.019,.012,.002,WHITE,20)
		for j in 14:
			var u:=v+Y*.021+Z.rotated(Y,j*TAU/14)*.009
			cylinder("paint",u,.0007,.0008,WARM,4)
	cylinder("brass",Vector3(-.046,.054,.02),.009,.009,WHITE,16)
	cylinder("paint",Vector3(-.046,.059,.02),.006,.004,Color("981a13"))
	brick("chrome",.058,.02,.034,.043,.029,.009)
	brick("glass",.058,.02,.04,.032,.02,.006)
	brick("brass",-.059,.02,.033,.032,.013,.006)
	brick("bakelite",0.,-.003,-.034,.125,.058,.004)
	brick("leather",0.,-.003,-.037,.113,.05,.003,Color("292623"))
	brick("brass",0.,.003,-.04,.044,.022,.003,PATINA)
	poster("logo",Vector3(0,.003,-.0417),.041,.015,PI)
	var c:=Vector3(.002,-.004,.034)
	var last:=0.
	for row in [[.007,.041,"chrome"],[.014,.038,"bakelite"],[.018,.036,"brass"],[.034,.036,"bakelite"],[.038,.035,"chrome"],[.052,.034,"rubber"],[.054,.035,"brass"],[.062,.034,"bakelite"],[.065,.028,"glass"]]:
		tube(row[2],c+Z*last,c+Z*row[0],row[1],WHITE,32)
		last=row[0]
	for i in 38:
		var p0:=c+Y.rotated(Z,i*TAU/38)*.036
		tube("paint",p0+Z*.019,p0+Z*.033,.0011,Color("38322b"),5)
	ell("glass",c+Z*.065,Vector3(.023,.023,.004),Color("7cbfc9"),24,9)
	camera_root.scale=Vector3.ONE*scale_factor
	finish()
	return camera_root

func ceiling_lamp(p:Vector3,drop:float,hot:=true,col:=DEEP,filament:="bulb") -> void:
	push(p)
	cylinder("iron",Y*(drop-.017),.116,.04,PATINA,24)
	tube("cord",Y*drop,Y*.225,.009)
	cylinder("brass",Y*.2,.038,.095,PATINA)
	tube("iron",Y*.027,Y*.164,.241,col,32,.081,false)
	ring("brass",Y*.025,Y,.241,.009,PATINA,32)
	disc("paint",Y*.027,-Y,.234,Color("eedeb5"),32)
	ell(filament if hot else "porcelain",Y*.005,Vector3(.073,.086,.073),WHITE,14,8)
	pop()

func bankers_lamp(p:Vector3,rot:=0.,hot:=true)->void:
	push(p,rot)
	cylinder("brass",Y*.013,.125,.026,PATINA,28)
	tube("brass",Y*.023,Y*.06,.116,WHITE,28,.056)
	cylinder("brass",Y*.184,.018,.25,WARM)
	for s:float in [-1.,1.]:
		cord("brass",[Y*.22,Y*.24+X*s*.123,Y*.297+X*s*.182,Y*.395+X*s*.182+Z*.038],.009,WARM,9)
		tube("brass",Vector3(s*.133,.39,.038),Vector3(s*.197,.39,.038),.02,WARM,10)
	ell("jade",Vector3(0,.415,.038),Vector3(.171,.085,.104),Color("bcf59e"),22,11)
	roundbox("brass",Vector3(0,.378,.04),Vector3(.328,.014,.2),.064)
	roundbox("lamp" if hot else "paint",Vector3(0,.37,.04),Vector3(.312,.016,.185),.058,Color("f3d890"))
	tube("brass",Vector3(.105,.36,.03),Vector3(.105,.182,.03),.002,WARM,5)
	ell("brass",Vector3(.105,.17,.03),Vector3(.007,.014,.007),WHITE,7,5)
	pop()

func clock(p:Vector3)->void:
	push(p)
	brick("walnut",0,-.186,.046,.68,1.02,.104,DARK)
	trim("brass",Vector3(0,-.186,.108),.642,.98,.015,.012,PATINA)
	brick("walnut",0,-.717,.064,.758,.06,.171,WOOD)
	brick("glass",0,-.474,.107,.36,.373,.017)
	trim("walnut",Vector3(0,-.48,.128),.4,.368,.023,.036,WOOD)
	begin("pendulum",Vector3(0,-.146,.129))
	cylinder("brass",Vector3(0,-.186,0),.014,.417)
	tube("brass",Vector3(0,-.383,0),Vector3(0,-.383,.026),.095,WARM,32)
	finish()
	for ring_spec in [[.414,.053,.161,"walnut"],[.367,.162,.191,"brass"],[.348,.192,.204,"walnut"]]:
		tube(ring_spec[3],Z*ring_spec[1],Z*ring_spec[2],ring_spec[0],WARM,56)
	disc("@clock",Z*.206,Z,.334,WHITE,56)
	for j in 2:
		var long_hand:bool=j==1
		var l:=.272 if long_hand else .189
		begin("minutes" if long_hand else "hours",Z*(.217+j*.012))
		brick("bakelite",0.,l*.412,0.,.013 if long_hand else .024,l*1.22,.008)
		ell("bakelite",Y*l*.82,Vector3(.016 if long_hand else .026,.044,.006),WHITE,8,5)
		finish()
	tube("brass",Z*.228,Z*.25,.023,WHITE,16)
	mark("clock",Vector3(0.,-.1,.225),.45,2.52)
	pop()

func bottle(p:Vector3,h:float=.28,mat:="wine",label:=-1,tint:=WHITE) -> void:
	push(p)
	var r:=h*chance(.139,.19)
	tube(mat,Y*.002,Y*h*.684,r,tint,16)
	tube(mat,Y*h*.68,Y*h*.786,r,tint,16,r*.48)
	cylinder(mat,Y*h*.866,r*.47,h*.18,tint,14)
	cylinder("bakelite",Y*h*.97,r*.56,h*.112,WHITE,14)
	if label>=0:
		cylinder("paper",Y*h*.373,r*1.015,h*.363,Color("ebd9af"),20)
		poster("chem"+str(label%3),Vector3(0,h*.374,r*1.026),r*1.56,h*.318)
	pop()

func plant(p:Vector3,h:float,seed_n:int=13)->void:
	push(p)
	var r:=h*.123
	shadow(V,r*3.62,r*3.45)
	tube("clay",V,Y*h*.224,r*.686,Color("baa18a"),22,r)
	cylinder("clay",Y*h*.213,r*1.095,h*.039,WHITE,24)
	disc("inside",Y*h*.237,Y,r*.933,WHITE,18)
	for i in seed_n:
		var ang:=i*2.39996
		var d:=Z.rotated(Y,ang)
		var lt:=X.rotated(Y,ang)
		var q:=Y*h*.245+d*.024
		var center:=Y*chance(.48,.82)*h+d*h*chance(.05,.216)
		beam("paint",q,center,h*.004,h*.004,Color("36482b"))
		var tint:=Color("587746").lerp(Color("b69952"),chance(0.,.44))
		var length:=h*chance(.18,.37)
		var width:=length*chance(.158,.29)
		var prev:=center
		var lw:=.001
		for j in 6:
			var t:float=(j+1.)/6.
			var pt:=center+length*(d*t+Y*(t*.81-t*t*.87))
			var w:=width*maxf(.015,sin(t*PI))
			for side:float in [-1.,1.]:
				var x:=pt+lt*side*w-Y*w*.29
				var x0:=prev+lt*side*lw-Y*lw*.29
				quad("linen",pt,x,x0,prev,tint,Rect2(0.,t*.25,w,.05))
				quad("linen",prev,x0,x,pt,tint,Rect2(0.,t*.25,w,.05))
			prev=pt
			lw=w
	block(Y*h*.224,Vector3(r*1.8,h*.448,r*1.8))
	pop()
