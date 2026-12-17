extends "res://scripts/film37/foyer.gd"
## Both exposures share the original 3D studio. The camera stays locked for
## registration. The slight lean of the proof comes from its paper mount.
const Sitter=preload("res://scripts/film37/sitter.gd")
const CAMERA=Vector3(1.729,1.293,-1.972)
const SUBJECT=Vector3(1.762,1.184,-5.441)
const MOTHER=Vector3(1.057,.012,-5.316)
const DAUGHTER=Vector3(1.69,.011,-5.761)
const FATHER=Vector3(2.381,.011,-5.423)
var family:Array[Node3D]=[]
var made:=false
var built:=0
var camera:Camera3D

func build(level)->void:
	while not made:part(level)

func part(level)->void:
	if made:return
	if built==0:
		start(level.lib)
		name="Proof1996"
		make_lights()
		make_tags()
	else:
		var actor=Sitter.new()
		add_child(actor)
		actor.dress(lib,built-1)
		family.append(actor)
		if built==3:
			made=true
			capture("official")
	built+=1

func make_tags()->void:
	begin("Markers")
	for p in [Vector3(.668,.921,-5.018),Vector3(2.811,1.029,-5.011)]:
		brick("walnut",p.x,p.y*.5,p.z,.024,p.y,.024,Color("5d3d2a"))
		cylinder("brass",Vector3(p.x,.031,p.z),.082,.051,PATINA)
		brick("brass",p.x,p.y,p.z,.141,.026,.022,WARM)
		brick("brass",p.x,p.y,p.z,.026,.142,.021,WARM)
		ell("paint",p+Z*.013,Vector3(.009,.009,.007),CHERRY_HUE)
	finish()

const CHERRY_HUE=Color("954c27")

func make_lights()->void:
	begin("StudioBulbs")
	lamp("bulb96",Vector3(.262,2.541,-3.717),Color("ffe0b1"),2.527,5.318,true,SUBJECT,56.)
	lamp("second96",Vector3(3.278,2.183,-3.689),Color("f4c38a"),1.616,5.071,true,SUBJECT,53.)
	lamp("veil96",Vector3(1.881,2.321,-6.209),Color("ffd57e"),1.379,4.316)
	lamp("grey96",Vector3(1.507,1.273,-3.655),Color("bce8ef"),.441,3.436)
	finish()

func brightness(scale_light:float)->void:
	for l in lamps:l.light_energy=l.get_meta("base")*scale_light

func sit(camera_node:Camera3D,angle:float=31.3)->void:
	camera=camera_node
	camera_node.global_position=CAMERA
	camera_node.look_at(SUBJECT)
	camera_node.fov=angle

func capture(kind:String,t:=.0,amount:=.0)->void:
	var ruin:=kind in ["corrected","missing","altered"]
	var normal:=kind in ["test","rescue","laugh"]
	var q:=smoothstep(.0,1.,amount)
	var m=family[0]
	var c=family[1]
	var d=family[2]
	d.hands[0].show()
	d.hands[1].show()
	for a in family:
		a.visible=true
		a.scale=Vector3.ONE
	m.position=MOTHER
	c.position=DAUGHTER
	d.position=FATHER
	groups.Markers.visible=true
	if kind=="missing":d.hide()
	if kind=="alone":m.hide();c.hide()
	if kind=="empty":
		for a in family:a.hide()
	m.rotation.y=.09
	c.rotation.y=-.086
	d.rotation.y=-.213
	m.seat(.653,Vector3(.014,.0,.0),Vector3(.0,.016,-.034),.0)
	c.seat(.791,Vector3(.037,.0,.0),Vector3(.061,.061,.039),.0,.0,1.)
	d.seat(.643,Vector3(.006,.0,.0),Vector3(.019,.14,.048),.0)
	m.face_light(.753 if ruin else .0,.0)
	d.face_light(.421 if ruin else .0,.0)
	c.face_light(.563 if ruin else .0,.0)
	for k in 2:
		var s:=float(2*k-1)
		m.limbs(k,Vector3(.077*s,.771,.296),Vector3(.211,-.531*s,-.19*s))
		d.limbs(k,Vector3(.122*s,.774,.328),Vector3(.116,-.286*s,-.091*s))
	c.hold(0,m.near_shoulder(1),Vector3(.133,-.212,-.122))
	c.hold(1,d.near_shoulder(0),Vector3(.191,.243,.053))
	if kind=="corrected":
		d.limbs(0,Vector3(-.192,1.287,.287),Vector3(-1.49,.032,.259))
		d.head.rotation.y=-.082
		c.head.rotation.y=.126
	if kind=="altered":
		m.head.rotation.y=-.411
		d.head.rotation.y=-.269
		c.head.rotation.y=-.386
	if normal:
		var travel:float=q if kind=="rescue" else 1.
		var step:float=.81*sin(t*10.35+1.166)
		var bounce:=.033*sin(t*20.7+.041)
		m.rotation.y=.368
		m.seat(.654,Vector3(.177,.136,-.102),Vector3(-.285,.272,-.223),.0)
		m.face_light(.0,.98,.135)
		c.position=DAUGHTER+Vector3(.064,.0,.076)
		c.rotation.y=.217
		c.seat(.779,Vector3(.029,.239,-.114),Vector3(-.111,.569,-.053),.0,.0,1.)
		c.face_light(.0,.847)
		c.hold(0,m.near_shoulder(1),Vector3(.251,-.372,.0))
		d.position=Vector3(lerpf(3.831,2.554,travel),bounce+.011,-4.928-.125*travel)
		d.rotation.y=-.978+.343*travel
		d.seat(.928+.013*step,Vector3(.238,-.165,.21),Vector3(.081,-.181,.091),step,1.,1.)
		d.face_light(.0,.721)
		d.limbs(0,Vector3(-.489,1.217-.211*(1.-travel),.243),Vector3(.051,-.813,.014))
		d.limbs(1,Vector3(.193,1.417,.326-.035*step),Vector3(-.586,-.74,-.543))
		var target:Vector3=d.hands[0].global_position
		c.hold(1,target+Vector3(-.138,-.022,-.045),Vector3(-.229,1.031,.157))
		m.limbs(1,Vector3(.218,1.188,.232),Vector3(-.743,-.919,.138))
		m.limbs(0,Vector3(-.121,.771,.357),Vector3(.178,.566,.119))
	elif kind=="rise":
		var l:=q
		d.position=FATHER+Vector3(.132*l,.0,.559*l)
		d.seat(lerpf(.69,.973,l),Vector3(.346*sin(PI*l),-.122*l,.0),Vector3(.042,-.237*l,.073),.0,.0,l)
		d.limbs(0,Vector3(-.253,1.187+.202*l,.351),Vector3(-1.027,.158,-.11))
		d.limbs(1,Vector3(.263,.871+.128*l,.097),Vector3(.9,.0,-.062))
		m.face_light(.76,.03)
		c.face_light(.86,.03)
		m.head.rotation.y=.937*l
		c.head.rotation.y=1.216*l
	elif kind=="morning":
		m.hide()
		c.hide()
		d.position=FATHER
		d.seat(.69,Vector3(.257,-.165,.0),Vector3(.379,-.119,.087),.0)
		d.limbs(0,Vector3(-.134,.919,.358),Vector3(.19,.36,.0))
		d.limbs(1,Vector3(.099,.929,.381),Vector3(.23,-.48,.06))
