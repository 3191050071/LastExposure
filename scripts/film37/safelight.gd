extends "res://scripts/props.gd"
## The first chase ends as soon as Ning crosses the sill. Keep only the
## figure, without the pursuer's physics, to finish her run on the other side.
const SILL=Vector3(-3.7,.0,.0)
const STOP=Vector3(-3.7,.0,.695)
const TARGET=Vector3(-3.7,1.568,.167)
const PALM=preload("res://shaders/fogged_print.gdshader")
var ink:Array[ShaderMaterial]=[]
var route:=PackedVector3Array()
var active:=false
var paused_for:=.0
var arrived:=-1.
var travel:=.0
var stride:=.0
var touched:=0
var retreat:=false
var scene_point:=Vector3.INF
var leaves:Array[Transform3D]=[]

func make(g)->void:
	name="Safelight"
	start(g.room.lib)
	for i in 2:
		var side:=1.-2.*i
		var key:="Palm"+str(i)
		var material:=ShaderMaterial.new()
		material.shader=PALM
		material.set_shader_parameter("reverse_hand",-side)
		lib.cache[key]=material
		ink.append(material)
		begin(key,SILL+Vector3(.226*side,1.455-i*.094,.09))
		plane(key,V,-X*.234,Y*.49)
		finish().get_node("Geometry").cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp("contact",SILL+Vector3(-.368,1.65,-.19),Color("ff6136"),.0,1.794,false)
	lamp("rim",SILL+Vector3(.648,2.28,1.186),Color("a6cbc6"),.0,2.663,false)
	hide()

func clear(g)->void:
	if not active:return
	active=false
	g.entity.main.hide()
	g.entity.main.blink=.0
	g.entity.main.stagger=.0
	g.entity.main.load_weight=.0
	g.entity.main.plate.set_shader_parameter("print_light",.317)
	g.room.groups.lab_l.transform=leaves[0]
	g.room.groups.lab_r.transform=leaves[1]
	leaves.clear()
	route.clear()
	scene_point=Vector3.INF
	hide()

func enter(g,old_pos:Vector3,lag:float)->void:
	clear(g)
	route=g.room.nav.path(old_pos,STOP)
	if route.is_empty():return
	route[-1]=STOP
	leaves=[g.room.groups.lab_l.transform,g.room.groups.lab_r.transform]
	var actor=g.entity.main
	actor.position=old_pos
	actor.visible=true
	actor.stagger=.0
	actor.blink=.0
	actor.load_weight=.0
	paused_for=lag
	arrived=-1.
	travel=.0
	stride=.0
	touched=0
	retreat=false
	for material in ink:material.set_shader_parameter("pressure",.0)
	for lamp_node in lamps:lamp_node.light_energy=.0
	active=true
	show()

func closing(g,dt:float)->void:
	var actor=g.entity.main
	if paused_for>.0:
		paused_for-=dt
		actor.pose(dt,.0,.0)
		return
	var point:=route[0]
	var from:Vector3=actor.position
	var remaining:=from.distance_to(STOP)
	var pace:=3.66+.68*smoothstep(.587,3.191,remaining)
	if g.opts.assist:pace*=.783
	var next:=from.move_toward(point,dt*pace)
	var ray:=next-from
	actor.position=next
	var yaw:=atan2(ray.x,ray.z) if ray.length()>.0001 else PI
	yaw=lerp_angle(PI,yaw,smoothstep(.0,.732,remaining))
	actor.rotation.y=lerp_angle(actor.rotation.y,yaw,1.-exp(-dt*17.))
	actor.pose(dt,1.,1.-smoothstep(.0,1.51,remaining))
	stride-=ray.length()
	if stride<=.0:
		g.sound.at("r37_hem"+str(int(travel*3.)%2),next,-10.8,1.021,3.936)
		stride=.938
	if next.distance_to(point)<.033:
		route.remove_at(0)
		if route.is_empty():arrived=.0

func step(r,dt:float)->void:
	if not active:return
	var g=r.g
	var hero:Vector3=g.player.position
	travel+=dt
	if hero.z>-.132 or hero.x> -2.1 or travel>13.:
		clear(g)
		return
	if arrived<.0:
		closing(g,dt)
		return
	arrived+=dt
	var t:=arrived
	if t>=5.337:
		clear(g)
		return
	var actor=g.entity.main
	var hit:=smoothstep(.0,.113,t)*(1.-smoothstep(.12,.362,t))
	var pull:=smoothstep(2.413,3.416,t)
	var lowering:=smoothstep(1.436,2.563,t)
	var cover:=smoothstep(2.872,3.724,t)*(1.-smoothstep(4.323,5.293,t))
	var focus:=smoothstep(.316,1.368,t)
	actor.position=STOP+Z*(pull*.415-hit*.081)
	actor.rotation.y=PI
	actor.pose(dt,.0,.23+.45*hit)
	actor.head.rotation.z=lerpf(-.353,.279,focus)
	actor.head.rotation.y=clampf(atan2(STOP.x-hero.x,STOP.z-hero.z),-.521,.521)*focus
	actor.plate.set_shader_parameter("print_light",.317-.24*pull)
	for i in 2:
		var side:=1.-i*2.
		var since:=t-.136*i
		var open:=smoothstep(-.046,.134,since)*(1.-smoothstep(2.14,2.897,since))
		var resting:Vector3=actor.to_global(Vector3(-.327*side,.893,.244))
		var goal:=SILL+Vector3(.226*side,1.318-i*.094-.287*lowering,.13)
		var hand:Basis=actor.global_basis*Basis(Z,(PI-.126)*side*open)
		actor.reach_hand(i,resting.lerp(goal,open),Vector3(side*.864,-.84,.033),hand)
		var stain:=smoothstep(.123,.341,since)*(1.-smoothstep(2.267,3.577,since))
		ink[i].set_shader_parameter("pressure",stain)
		groups["Palm"+str(i)].position.y=1.455-i*.094-.212*lowering
		ink[i].set_shader_parameter("slip",.077*lowering)
		if since>=.108 and touched==i:
			touched+=1
			g.sound.at("knock",goal,-9.7-i*1.416,.686+i*.197,3.79)
			if i==0:
				g.shock=.024 if g.opts.reduced else .112
				g.sound.describe("〔 两声闷响，停在门外 〕",2.261)
		var leaf:Node3D=g.room.groups.lab_l if i==0 else g.room.groups.lab_r
		leaf.transform=leaves[i]
		leaf.scale.x=lerpf(leaf.scale.x,1.031,cover)
	if t>2.88 and not retreat:
		retreat=true
		g.sound.at("curtain",SILL+Y*1.43,-12.,.722,4.)
	if t>3.779:actor.hide()
	if t>.142 and t<2.746 and not r.journal.has("sill37"):scene_point=TARGET
	else:scene_point=Vector3.INF

func lights(g)->void:
	if not active:return
	var weight:=smoothstep(.0,.572,travel)*(1.-smoothstep(3.763,5.187,arrived))
	var contact:=smoothstep(.0,.218,arrived)*(1.-smoothstep(.21,.942,arrived))
	fixtures.contact.light_energy=weight*(.585+contact*(.153 if g.opts.reduced else .806))
	fixtures.rim.light_energy=weight*1.125
	for key in ["return","safelight","lab_gate"]:
		var lamp_node:Light3D=g.room.fixtures[key]
		lamp_node.light_energy=lamp_node.get_meta("base")*(1.+.23*weight)

func take(r)->void:
	r.prints.sill37=r.prints.get("fragments","")
	r.prints.erase("fragments")
	r.add("sill37")
	scene_point=Vector3.INF
	r.g.say_notice("没有玻璃。那双手是按在什么上面的？",3.2)
	r.save()
