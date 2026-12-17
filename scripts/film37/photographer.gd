extends "res://scripts/props.gd"
## A second camera on the other side of the shop. The same rig is used for
## the family sitting. Keep its face and hands independent of the final scene.
const Sitter=preload("res://scripts/film37/sitter.gd")
const MARK=Vector3(-1.234,.006,1.942)
const RELEASE=1.843
var man=Sitter.new()
var camera:Node3D
var negative:Node3D
var age:=.0
var leaving:=.0
var armed:=false
var released:=false
var bearing:=.0
var target:=Vector3.INF

func build(g)->void:
	name="OtherCamera"
	start(g.room.lib)
	negative=begin("Exposure",MARK)
	negative.add_child(man)
	man.dress(lib,2)
	camera=camera_prop(V,.0,"SecondCamera",1.127)
	begin("Pin",V)
	ell("ice",V,Vector3(.0046,.0046,.0017),Color("c6eee7"),9,5)
	finish()
	shadow(Vector3(.0,.0,.033),.784,.453,.72)
	finish()
	lamp("side",MARK+Vector3(-.385,1.964,-.498),Color("96c7ce"),.0,1.588,false)
	lamp("flash",MARK+Vector3(.38,1.77,.161),Color("c0e1e5"),.0,4.133,false)
	g.sound.get_clip("r37_release1")
	stop()

func stop()->void:
	hide()
	age=.0
	leaving=.0
	armed=false
	released=false
	target=Vector3.INF
	negative.scale=Vector3.ONE
	fixtures.flash.light_energy=.0
	fixtures.side.light_energy=.0

func arm(g)->void:
	stop()
	if g.current_zone!=0 or g.player.forward().dot(g.player.eye().direction_to(MARK+Y*1.7))>-.31:return
	armed=true
	var to:Vector3=g.player.eye()-MARK
	bearing=atan2(to.x,to.z)
	negative.rotation.y=bearing
	show()
	pose(g)

func pose(g)->void:
	var follow:Vector3=g.player.eye()-MARK
	var yaw:=clampf(wrapf(atan2(follow.x,follow.z)-bearing,-PI,PI),-.524,.524)
	var raise:=smoothstep(.176,1.535,age)
	var settle:=smoothstep(4.17,5.91,age)
	var high:=raise*(1.-settle)
	var eyes:=.035+.071*high-.138*settle
	var recoil:=smoothstep(RELEASE,RELEASE+.07,age)*(1.-smoothstep(RELEASE+.07,RELEASE+.34,age))
	var lean:=.046+.021*high+.004*sin(age*2.41)
	man.seat(1.019,Vector3(lean,yaw*.42,.0),Vector3(eyes-lean,yaw*.58,.092*high),.28,.0,1.)
	man.face_light(.017+.253*settle,.0,.92*recoil)
	var body:Basis=Basis(Y,yaw)
	var lens:Vector3=body*Vector3(.031,1.301+.393*high,.328-.076*high-.021*recoil)
	camera.position=lens
	camera.rotation=Vector3(.381-.342*high-.102*recoil,yaw,-.044*high)
	var b:=camera.basis.orthonormalized()
	man.limbs(0,lens+b*Vector3(-.112,-.028,-.06),Vector3(-.617,yaw+.15,-1.274))
	man.limbs(1,lens+b*Vector3(.069,-.067,.001),Vector3(camera.rotation.x-.079,yaw-.745,-.167))
	groups.Pin.position=lens+b*Vector3(.011,.007,.116)
	groups.Pin.scale=Vector3.ONE*(1.+recoil*.94)
	if released and leaving==.0:target=camera.global_position.lerp(man.head.global_position,.32)

func tick(g,dt:float)->void:
	if not armed:return
	age+=dt
	var eye:Vector3=g.player.eye()
	var at:=MARK+Y*1.62
	if g.current_zone!=0 or eye.distance_to(at)<.748 or not g.room.line_open(eye,at,.21):
		stop()
		return
	if not released and age>=RELEASE:
		released=true
		g.sound.at("r37_release1",camera.global_position,-4.6,.756,5.1)
		g.sound.describe("〔 柜台后，另一声快门 〕",2.82)
	if age>(11.3 if g.opts.assist else 8.93) or eye.distance_to(at)<1.44 or leaving>.0:
		target=Vector3.INF
		leaving+=dt
		if leaving>=1.01 or g.player.forward().dot(eye.direction_to(at))<.12:
			stop()
			return
		# Seen edge on, it is only as thick as a print.
		negative.scale.z=1.-.997*smoothstep(.0,.497,leaving)
		var ahead:=atan2(eye.x-at.x,eye.z-at.z)
		negative.rotation.y=lerp_angle(bearing,ahead-TAU_4,smoothstep(.373,.99,leaving))
	pose(g)
	var energy:=smoothstep(.0,.183,age)*(1.-smoothstep(.0,.834,leaving))
	var burst:=smoothstep(RELEASE-.033,RELEASE+.056,age)*(1.-smoothstep(RELEASE+.056,RELEASE+.32,age))
	fixtures.side.light_energy=energy*1.161
	fixtures.flash.light_energy=energy*burst*(.293 if g.opts.reduced else 2.28)

func light_tick(lights:Dictionary,reduced:bool)->void:
	if not armed:return
	# The bulb behind him loses voltage. Keep the little green desk lamp on.
	var dim:=smoothstep(.794,1.721,age)*(1.-smoothstep(.0,.907,leaving))
	var weight:=dim*(.54 if reduced else .932)
	for id in ["counter","counter_fill","shopname"]:
		var light:Light3D=lights[id]
		light.light_energy=light.get_meta("base")*(1.-weight)

func take(r)->void:
	stop()
	r.prints.reverse37=r.prints.get("crop","")
	r.prints.erase("crop")
	r.add("reverse37")
	r.g.say_notice("他那台相机，怎么会在我手里？",3.2)
	r.save()
