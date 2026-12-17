extends "res://scripts/film37/sitting.gd"
## Practical elements of the final shots. Every shot shares a camera and the
## same studio or shop as the part played from the first-person view.
const Group=preload("res://scripts/film37/original.gd")
const POST=Vector3(-2.652,1.211,3.327)
const WINDOW=Vector3(3.609,1.631,3.63)
const DESK=Vector3(2.298,.861,-4.603)
const GRIP=Vector3(.084,.043,-.047)
const INKSTONE=Color("562d20")
const SKY=Color("f4cf94")
const DAWN=Color("a3d8ec")
const SKIN_LIGHT=Color("d29b78")
const SMOKE_HAND=Color("8e876d")
var people
var ready37:=false
var start_yaw:=.0
var start_tilt:=.0
var started:=false
var start_lit:=false
var studio_ready:=false
var shadows:Node3D
var controls:Array[Node3D]=[]
var setup_ready:=false
var compatibility:=false
var last_pane:ShaderMaterial

func setup(library)->void:
	if setup_ready:return
	setup_ready=true
	name="MorningLight"
	compatibility=RenderingServer.get_current_rendering_method()=="gl_compatibility"
	start(library)
	batch_depth=true
	postcard()
	hide()

func part(level)->void:
	if ready37:return
	if not is_instance_valid(people):
		people=Group.new()
		add_child(people)
		people.hide()
	if not people.made:
		people.part(level)
		return
	if not studio_ready:
		hands()
		reflection()
		studio_ready=true
		return
	repair()
	ready37=true
	clear_stage()

func complete(level)->void:
	while not ready37:part(level)

func clear_stage()->void:
	hide()
	if is_instance_valid(people):people.hide()
	for key in ["Hands","Reflected","Repair","Morning","Blank"]:
		if key in groups:groups[key].hide()

func postcard()->void:
	begin("Morning")
	push(POST,Vector3(-.178,.151,-.023))
	framed("@r37_zero",V,.501,.334,-1,.024,Color("ae6834"),.025)
	tube("walnut",Vector3(.0,.094,-.044),Vector3(.0,-.206,-.189),.018,DARK,10)
	pop()
	lamp("sunup",Vector3(-2.874,1.837,4.639),SKY,1.19 if compatibility else 2.06,4.637,true,POST,49.)
	lamp("window_bounce",Vector3(-.917,2.143,3.761),Color("d4d9ae"),1.03 if compatibility else 1.616,6.839)
	lamp("sky_bounce",Vector3(-3.321,1.762,2.311),DAWN,1.341,4.768)
	for k in 63:
		var r:=Vector3(chance(-3.807,-1.583),chance(.434,2.257),chance(2.143,4.637))
		ell("jasmine",r,Vector3.ONE*chance(.00062,.00126),Color("ab8653"),5,3)
	finish()
	groups.Morning.hide()

func hands()->void:
	shadows=begin("Hands")
	for i in 2:
		var side:=float(i*2-1)
		controls.append(begin("Wrist"+str(i)))
		var q:=Vector3(.266*side,.038,.302)
		tube("linen",q,q*.551,.072,Color("31463d"),18,.066)
		tube("paint",q*.563,V,.048,SMOKE_HAND,16,.026)
		ring("brass",q*.306,q.normalized(),.037,.004,Color("948668"),19)
		fingered(V,Vector3(-.317*side,.183,-1.),Y,-side,SMOKE_HAND)
		finish()
	lamp("finger37",Vector3(.0,-.089,-.267),Color("ddaa78"),.118,.748)
	finish()
	shadows.hide()

func reflection()->void:
	begin("Reflected",WINDOW,-1.095)
	brick("walnut",.0,-.341,-.127,2.429,3.446,.181,DEEP)
	trim("walnut",V,1.817,1.416,.107,.161,MAPLE37)
	brick("paper",.0,.0,-.018,1.713,1.296,.067,Color("dfd2a9"))
	poster("r37_official",Vector3(-.181,.0,.021),1.108,.79)
	trim("brass",Vector3(-.181,.0,.045),1.164,.827,.022,.039,PATINA)
	text3d("一九九六年　九月十七日",Vector3(-.21,-.484,.026),.048,INK)
	# Both the hand and its glass live in the tilted frame's coordinates.
	begin("HandMirror",Vector3(.568,.0,.078),Vector3(.0,-.174,-.036))
	trim("walnut",Z*.031,.371,.639,.046,.14,DARK)
	trim("brass",Z*.094,.299,.558,.009,.009,PATINA)
	brick("glass",.0,.0,-.026,.326,.592,.021)
	poster("ning",Vector3(.0,.0,-.012),.301,.538,.0,Color("bcaa95"),Rect2(.282,.0,.466,1.))
	last_pane=ShaderMaterial.new()
	last_pane.shader=preload("res://shaders/frame_pane.gdshader")
	lib.cache["trap37"]=last_pane
	plane("trap37",Z*.084,X*.285,Y*.542)
	begin("BehindGlass",Vector3(-.074,-.133,.047))
	push(V,Basis.from_scale(Vector3(1.07,1.05,.682)))
	fingered(V,Y,-Z,1.,Color("d39b75"))
	tube("paint",V,Vector3(-.018,-.088,-.011),.026,Color("c99370"),14,.033)
	tube("silk",Vector3(-.007,-.041,-.011),Vector3(-.033,-.171,-.014),.039,Color("423a41"),15,.049)
	pop()
	finish()
	finish()
	lib.cache.erase("trap37")
	lamp("last_frame",Vector3(-.64,.457,.987),SKY,1.431,2.726)
	lamp("glass37",Vector3(.423,.164,.389),Color("89aaaf"),.227,1.133)
	finish()
	groups.Reflected.hide()
	begin("Blank",Vector3(1.741,.362,-4.561),Vector3(-1.248,.0,.108))
	brick("paper",.0,.0,.0,.312,.399,.003,Color("efd8ae"))
	poster("mother",Z*.002,.286,.358)
	finish()
	groups.Blank.hide()

const MAPLE37=Color("8a5434")

func brush_grip()->void:
	# The wrist target moves with the pen. Curl three fingers behind the
	# handle and pinch it between the pad of the index and the thumb.
	var skin:=Color("c58b68")
	var knuckle:=Vector3(.038,.047,-.009)
	tube("paint",GRIP,knuckle,.026,skin,18,.032)
	ell("paint",GRIP,Vector3(.029,.025,.027),skin)
	ell("paint",knuckle,Vector3(.034,.023,.042),skin)
	for i in 3:
		var a:=Vector3(.031,.05,-.005-.014*i)
		var b:=Vector3(.012+.007*i,.024,-.009-.014*i)
		var c:=Vector3(.042+.006*i,.017,-.013-.012*i)
		tube("paint",a,b,.009,skin,12,.008)
		ell("paint",b,Vector3.ONE*.008,skin)
		tube("paint",b,c,.008,skin,12,.006)
		ell("paint",c,Vector3.ONE*.006,skin)
	var index:=[Vector3(.034,.053,.017),Vector3(.013,.044,.019),Vector3(.004,.024,.013)]
	var thumb:=[Vector3(.051,.049,-.018),Vector3(.004,.057,-.022),Vector3(-.012,.032,-.009)]
	for chain in [index,thumb]:
		var radius:=.011 if chain==thumb else .0083
		for j in 2:
			tube("paint",chain[j],chain[j+1],radius,skin,14,radius*.95)
			ell("paint",chain[j+1],Vector3.ONE*radius,skin)
	ell("paint",Vector3(.004,.026,.019),Vector3(.006,.008,.0034),Color("e4b497"))

func repair()->void:
	begin("Repair",DESK)
	roundbox("walnut",Y*-.041,Vector3(1.267,.078,.687),.045,MAPLE37)
	brick("leather",.0,.003,.0,.874,.011,.552,Color("4d6958"))
	for side:float in [-1.,1.]:
		for front:float in [-1.,1.]:
			brick("walnut",side*.521,-.457,front*.239,.061,.861,.061,DARK)
	push(Vector3(.003,.016,.0),Vector3(-TAU_4,PI-.083,.0))
	brick("paper",.0,.0,.0,.402,.283,.004,Color("fff2d5"))
	poster("r37_zero",Z*.004,.381,.254)
	pop()
	bankers_lamp(Vector3(-.51,.0,-.201),.606)
	brick("walnut",.48,.014,.091,.166,.019,.256,CLOTH)
	cylinder("bakelite",Vector3(.491,.04,.11),.058,.046)
	ring("brass",Vector3(.491,.061,.11),Y,.056,.004,WARM,18)
	begin("Paintbrush",Vector3(.129,.116,-.041))
	tube("walnut",V,Y*.216,.0066,Color("9d4d23"),13,.0049)
	tube("brass",V,-Y*.019,.0068,WARM,9)
	tube("leather",-Y*.017,-Y*.046,.0068,INKSTONE,9,.0013)
	brush_grip()
	finish()
	begin("NingHand")
	var ridge:=Vector3(.097,.022,.532)
	tube("linen",ridge,ridge*.37,.062,Color("b07d47"),17,.051)
	tube("paint",V,ridge*.39,.026,SKIN_LIGHT,18,.041)
	ring("brass",ridge*.113,ridge.normalized(),.033,.0019,WARM)
	fingered(V,-Z,Y,1.,SKIN_LIGHT)
	finish()
	lamp("retouch37",Vector3(-.414,.328,-.091),Color("ffe9ba"),.264,1.611)
	lamp("reach37",Vector3(.497,.769,.737),SKY,.452,2.991)
	finish()
	groups.Repair.hide()

func mount(g)->void:
	complete(g.room)
	if not started:
		start_yaw=g.player.yaw
		start_tilt=g.player.pitch
		start_lit=g.player.lit
	started=true
	clear_stage()
	show()
	people.show()
	g.player.set_aim(false,true)
	g.player.lit=false
	g.player.animate(.0,false)
	g.player.viewmodel.hide()
	g.player.head.cull_mask=1
	g.player.fill.hide()
	g.entity.halt()
	g.room.groups.veil.hide()
	g.scene_refresh=4

func restore(g)->void:
	if started:
		started=false
		g.player.yaw=start_yaw
		g.player.pitch=start_tilt
		g.player.rotation.y=start_yaw
		g.player.head.position=Y*g.Player.HEIGHT
		g.player.head.rotation=Vector3(start_tilt,.0,.0)
		g.player.head.cull_mask=21
		g.player.lit=start_lit
		g.player.animate(.0)
		g.player.head.fov=g.opts.fov
		g.player.fill.show()
		g.entity.halt()
		g.scene_refresh=3
	clear_stage()

func point_camera(g,from:Vector3,to:Vector3,angle:float,roll:=.0)->void:
	var cam:Camera3D=g.player.head
	cam.global_position=from
	cam.look_at(to)
	cam.fov=angle
	cam.rotate_object_local(Z,roll)

func reach(g,t:float)->void:
	var p:=smoothstep(5.739,7.271,t)*(1.-smoothstep(8.063,9.117,t))
	shadows.visible=p>.0
	if p<=.0:return
	shadows.global_transform=g.player.head.global_transform
	for i in 2:
		var s:=float(i*2-1)
		var node:=controls[i]
		node.position=Vector3(lerpf(.397,.198,p)*s,lerpf(-.143,-.051,p)+.003*sin(t*7.+i),-.372+.048*p)
		node.rotation=Vector3(-.197,.314*s,.243*s)

func transfer(g,n)->void:
	var t:float=n.seconds
	var u:=smoothstep(.0,2.731,t)
	var wobble:float=.0 if g.opts.reduced else .006*g.opts.shake*sin(t*6.82)*u
	point_camera(g,Group.CAMERA+Vector3(-.012*n.displace,.0,.0),Group.SUBJECT+X*n.displace*.073,32.4+wobble*47.,wobble)
	if t<7.212:
		people.capture("rise",t,smoothstep(1.637,4.143,t))
		var mother=people.family[0]
		var move:=smoothstep(3.478,6.626,t)
		mother.head.rotation.y=lerpf(mother.head.rotation.y,.241,move)
		mother.head.rotation.x=-.296*move
		mother.head.rotation.z=-.176*move
		mother.face_light(.843+.139*move,.318*move)
		var child=people.family[1]
		child.head.rotation.y=lerpf(child.head.rotation.y,-.063,smoothstep(4.683,5.589,t))
		child.head.rotation.z=-.289*move
		var dark:=smoothstep(4.182,4.955,t)
		people.brightness((1.-.94*dark)*(.617 if compatibility else .973))
		g.blackout=.693*dark
	else:
		var run:=smoothstep(7.212,9.729,t)
		people.capture("rescue",minf(.0,t-9.91),run)
		people.brightness(.081+(.527 if compatibility else .89)*run)
		g.blackout=.731*(1.-run)
	reach(g,t)

func morning_cover(g,t:float)->void:
	show()
	groups.Morning.show()
	g.room.groups.shop_camera.hide()
	g.room.groups.camera_strap.hide()
	var move:float=.0 if g.opts.reduced else g.opts.shake
	var p:=Vector3(-2.529+.021*cos(t*.357)*move,1.376+.018*sin(t*.371)*move,4.371+.027*sin(t*.289)*move)
	point_camera(g,p,POST+Vector3(-.198,-.026,.012),30.865)
	g.title_disturbance=.0

func drama(g,index:int,t:float)->void:
	shadows.hide()
	people.show()
	people.brightness(.568 if compatibility else 1.)
	people.groups.Markers.hide()
	groups.Repair.hide()
	groups.Reflected.hide()
	groups.Blank.hide()
	match index:
		0:fill_seat(g,t)
		1:daybreak(g,t)
		2:hold_hand(g,t)
	people.groups.Markers.hide()

func mirror_hand(age:float,heavy:bool,reduced:bool)->void:
	var touch:=1.-smoothstep(.055,.235 if heavy else .16,age)
	var hand:Node3D=groups.BehindGlass
	hand.position=Vector3(-.07,-.133,.046+.009*touch)
	hand.rotation=Vector3(-.252+.352*touch,.0,-.166-.13*touch)
	var pad:=hand.transform*Vector3(-.009,.115,.016)
	last_pane.set_shader_parameter("mark",Vector2(.5+pad.x/.285,.5-pad.y/.542))
	last_pane.set_shader_parameter("age",age)
	last_pane.set_shader_parameter("weight",float(heavy)*(.34 if reduced else 1.))
	last_pane.set_shader_parameter("contact",touch)

func fill_seat(g,t:float)->void:
	if t<5.74:
		people.capture("corrected")
		var weight:=smoothstep(.0,5.13,t)
		var mother=people.family[0]
		mother.face_light(.519*weight,.516*weight)
		mother.head.rotation.z-=weight*.321
		people.family[1].scale=Vector3.ONE*lerpf(1.123,1.,weight)
		point_camera(g,Group.CAMERA.lerp(Vector3(1.688,1.679,-4.537),weight),Vector3(1.711,1.532,-5.658),31.7)
	elif t<8.17:
		people.capture("official")
		point_camera(g,Group.CAMERA,Group.SUBJECT,32.)
	else:
		people.hide()
		groups.Reflected.show()
		var f:=smoothstep(8.17,17.816,t)
		var anchor:Node3D=groups.Reflected
		point_camera(g,anchor.to_global(Vector3(-.139+.71*f,.007,1.891-.891*f)),anchor.to_global(Vector3(-.12+.68*f,.021,.0)),39.8-11.*f)

func daybreak(g,t:float)->void:
	if t<4.172:
		people.hide()
		var a:=Vector3(-4.17,1.731,-1.326)
		var b:=Vector3(-2.261,1.832,-1.181)
		point_camera(g,a+Vector3(.048*t,.0,-.024*t),b,51.2)
	elif t<9.06:
		people.capture("corrected")
		var f:=smoothstep(4.1,8.968,t)
		people.brightness(1.+24.*f)
		point_camera(g,Group.CAMERA,Group.SUBJECT,32.2-8.3*f)
	else:
		people.capture("empty")
		people.brightness(.689 if compatibility else 1.421)
		var f:=smoothstep(10.17,17.214,t)
		var p:=Vector3(1.664,1.411,-2.295).lerp(Vector3(1.783,1.076,-3.973),f)
		var at:=Vector3(1.713,1.011,-5.186).lerp(Vector3(1.747,.361,-4.61),f)
		point_camera(g,p,at,42.1-11.*f)
		groups.Blank.show()
		groups.Blank.position.y=.331+.119*f

func hold_hand(g,t:float)->void:
	if t<6.64:
		people.capture("test")
		people.brightness(.457 if compatibility else .788)
		var m=people.family[0]
		var ease:=smoothstep(.41,5.823,t)
		var blink:=1.-smoothstep(.016,.134,absf(t-3.191))
		m.face_light(.74*(1.-ease),.89*ease,blink)
		m.head.rotation.y=lerpf(.218,-.556,ease)
		m.head.rotation.z=-.106-.013*ease
		m.head.rotation.x=-.119
		m.limbs(1,Vector3(.166,.834,.318),Vector3(.271,-.194,.167))
		var p:=Group.CAMERA.lerp(Vector3(1.392,1.382,-4.48),smoothstep(.0,4.57,t))
		point_camera(g,p,Group.SUBJECT.lerp(Vector3(1.113,1.261,-5.249),smoothstep(.0,4.594,t)),31.43)
		return
	people.capture("morning")
	groups.Repair.show()
	var father=people.family[2]
	var f:=smoothstep(8.,13.1,t)
	var check:=smoothstep(16.2,19.67,t)
	var took:=smoothstep(20.17,21.639,t)
	father.position=Group.FATHER+Z*.218
	father.face_light(.0,.024+.379*took)
	father.head.rotation.x=.064+.373*f-.317*took
	father.head.rotation.y=-.448+.278*f-.243*took
	father.head.rotation.z=-.066+.064*check
	father.chest.rotation.x=.19+.111*f
	people.brightness(.392 if compatibility else .548)
	var brush:Vector3=Vector3(.091,.164,-.162).lerp(Vector3(.013,.081,-.081),check)+Y*.019*took
	groups.Paintbrush.position=brush
	groups.Paintbrush.rotation=Vector3(-.287,.0,-.316-.17*took)
	var wrist:Vector3=groups.Paintbrush.to_global(GRIP)
	father.hands[1].hide()
	father.hold(1,wrist,V)
	father.hold(0,DESK+Vector3(-.172,.056,-.211),Vector3(.217,.407,.19))
	var approach:=smoothstep(18.82,20.217,t)
	groups.NingHand.position=wrist-DESK+Vector3(.049,.047,.042)+Vector3(.186,.156,.536)*(1.-approach)
	groups.NingHand.rotation=Vector3(-.198,.861,.044)
	groups.NingHand.visible=approach>.01
	var look:=smoothstep(13.274,18.924,t)
	var release:=smoothstep(21.417,25.012,t)
	var p:=Vector3(2.571,1.416,-4.051).lerp(Vector3(2.093,1.341,-4.118),look)+Vector3(-.054,.146,.091)*release
	var target:=Vector3(2.36,1.326,-5.012).lerp(DESK+Vector3(.058,.134,-.092),look)-Vector3(.039,.099,-.041)*release
	point_camera(g,p,target,37.1-8.416*look+6.832*release)
