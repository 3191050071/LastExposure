extends "res://scripts/props.gd"
## The other end of the call, ten years earlier. The camera can visit the
## shop but the player and the whole exterior checkpoint remain in the lane.
const Sitter=preload("res://scripts/film37/sitter.gd")
const POSITION=Vector3(-1.341,.0,2.362)
const GRASP=Vector3(-.047,.048,.052)
const SIZE=.754
const RELIGHT={"counter":1.77,"counter_fill":.73,"desk":.959,"shopname":.91}
var father=Sitter.new()
var previous:Dictionary={}
var old_camera:=false
var old_strap:=false
var old_room:=false
var old_lane:=true
var active:=false

func build(g)->void:
	start(g.room.lib)
	name="Sunday"
	add_child(father)
	father.dress(lib,2)
	father.position=POSITION
	father.rotation.y=-.054
	father.hands[1].hide()
	grip()
	lamp("rim",Vector3(-1.914,1.884,1.983),Color("ffc77c"),.873,1.489,false)
	lamp("bounce",Vector3(-.715,1.515,2.881),Color("d0e6de"),.451,1.327,false)
	hide()

func grip()->void:
	# Model the contact points around the curved bakelite handle in its
	# own axes. The open hand used to hold the camera would cut into it.
	begin("Grasp")
	var skin:=Color("ce9670")
	ell("skin37",GRASP,Vector3(.035,.023,.034),skin,16,9)
	ell("skin37",Vector3(-.004,.047,.023),Vector3(.046,.021,.044),skin,20,12)
	for i in 4:
		var x:=.027-i*.019
		var a:=Vector3(x,.051,.004)
		var b:=Vector3(x+.004,.043,-.026+.005*absf(1.-i))
		var c:=Vector3(x+.005,.019,-.036)
		var d:=Vector3(x+.002,-.009+.004*absf(1.-i),-.027)
		var rad:=.0097 if i!=3 else .0085
		tube("skin37",a,b,rad,skin,10)
		tube("skin37",b,c,rad*.94,skin,10)
		tube("skin37",c,d,rad*.861,skin,10)
		for p in [a,b,c,d]:ell("skin37",p,Vector3.ONE*rad,skin,11,7)
	var thumb:=Vector3(.027,.023,.042)
	var tip:=Vector3(.048,-.014,.023)
	tube("skin37",GRASP+X*.027,thumb,.017,skin,13,.014)
	ell("skin37",thumb,Vector3.ONE*.014,skin)
	tube("skin37",thumb,tip,.014,skin,12,.011)
	ell("skin37",tip,Vector3.ONE*.011,skin)
	finish()

func show_shop(g)->void:
	active=true
	old_room=g.room.visible
	old_lane=g.street.visible
	old_camera=g.room.groups.shop_camera.visible
	old_strap=g.room.groups.camera_strap.visible
	g.room.groups.shop_camera.show()
	g.room.groups.camera_strap.show()
	for k in RELIGHT:
		var lamp_node:Light3D=g.room.fixtures[k]
		previous[k]=lamp_node.light_energy
		lamp_node.light_energy=RELIGHT[k]
	g.street.hide()
	g.room.show()
	show()

func close(g)->void:
	if not active:return
	hide()
	active=false
	g.room.lifted=.0
	g.room.call_target=g.room.cradle
	g.room.receive(.0,g.player.head)
	g.room.groups.shop_camera.visible=old_camera
	g.room.groups.camera_strap.visible=old_strap
	for k in previous:g.room.fixtures[k].light_energy=previous[k]
	previous.clear()
	g.room.visible=old_room
	g.street.visible=old_lane
	g.scene_refresh=4

func listen(g,seconds:float,known:float,smile:float)->void:
	var breath:=sin(1.65*seconds)
	var towards:float=.197+.007*breath-.061*known
	var yaw:float=.147*known-.146-.034*cos(.823*seconds)
	var nod:=.041*sin(3.105*seconds)*smile
	father.seat(.964+.003*breath,Vector3(towards,.019*breath,-.021),Vector3(.254-.391*known+nod,yaw,-.105),.146,.0,1.)
	var blink:=1.-smoothstep(.017,.138,absf(fposmod(seconds,4.867)-2.657))
	father.face_light(.0,.407*smile,blink)
	father.follow_eye(Vector2(sin(seconds*.726)*.042,-.16+.16*known),blink,.0)
	father.speak_curve(g.lines[g.line_index][3],g.line_elapsed)
	# The earpiece follows the head. Its weight pulls the cord tight at the
	# mouthpiece, while the left wrist follows the centre of the grip.
	var axis:=Vector3(.343,.558,-.77).normalized()
	var normal:=Vector3(1.,-.134,.252).slide(axis).normalized()
	var offset:=Vector3(.149,.069,.036)-.135*axis*SIZE
	var hand:Transform3D=father.head.global_transform*Transform3D(Basis(axis,normal,axis.cross(normal)),offset)
	var phone:=Transform3D(hand.basis.scaled(Vector3.ONE*SIZE),hand.origin)
	g.room.lifted=1.
	g.room.call_target=phone
	g.room.receive(.0,g.player.head)
	groups.Grasp.global_transform=hand
	father.hold(1,hand*GRASP,V)
	var pause:=.026*sin(seconds*1.271)
	father.hold(0,Vector3(-1.55+pause,1.013,2.764+.022*known),Vector3(-.039,.564,-.036))

func shot(g)->void:
	if not active:show_shop(g)
	var cam:Camera3D=g.player.head
	var seconds:float=g.line_elapsed
	var i:int=g.line_index
	var now:=seconds
	for j in i:now+=g.lines[j][2]
	var known:=smoothstep(.32,1.812,seconds) if i==3 else float(i>3)
	var smile:=smoothstep(1.948,3.048,seconds) if i==3 else float(i>3)
	var still:bool=g.opts.reduced
	var p:Vector3
	var q:Vector3
	var fov:float
	if i<3:
		# Sunday, seen across the counter at the eye level of a child.
		var a:=.39 if still else smoothstep(3.,12.,now)
		p=Vector3(-.261,1.348,5.177).lerp(Vector3(-.694,1.361,4.471),a)
		q=Vector3(-1.624,1.399,2.517)
		fov=34.
	else:
		# Lean in with his quiet recognition of the two whistles.
		var a:=.5 if still else smoothstep(11.87,30.,now)
		p=Vector3(-.131,1.757,3.235).lerp(Vector3(-.437,1.71,3.178),a)
		q=Vector3(-1.404,1.641,2.494)
		fov=33.
	cam.global_transform=Transform3D(Basis.looking_at(p.direction_to(q)),p)
	cam.fov=fov
	listen(g,now,known,smile)
