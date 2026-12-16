extends RefCounted
## The attendant listens along the aisles and travels around the same physical
## shelves that block sight. The timer points her at a real camera in the set.
const FLOOR=preload("res://scripts/film37/vault_set.gd")
const FLOOR_VISIT=Vector3(-.207,.01,-1.427)
const HANDSET=Vector3(-3.797,.01,6.093)
const WATCH=Vector3(.08,.01,1.89)
const NORTH=Vector3(4.119,.01,-4.328)
const POINTS=[Vector3(.0,.01,2.89),FLOOR_VISIT,Vector3(3.972,.01,-1.337),FLOOR_VISIT,FLOOR.VISITOR]
var plan
var actor
var to:=Vector3.INF
var route:=PackedVector3Array()
var phase:=0
var wait:=.0
var time:=.0
var count:=0
var alert:=.0
var lit:=.0
var locked:=false
var fast:=false
var distance:=.0
var clear_view:=false
var mobile:=true
var clatter:=.0
var alarm:=.0
var abandoned:=false
var grace:=.0
var held:=.0
var ticking:=.0
var cue:=.0
var incited:=false
var notice:=.0
var watching:=false
var flash:=.0
var update_in:=.0
var attempts:=0
var cadence:=.0
var patrol_delay:=.0
var last:=.0
var afterglow:=.0
var focus:=Vector3.INF
var aiming_when_seen:=false
var reached:=false
var hint:=""

func reset(room,stage:String,done:bool,assisted:bool)->void:
	actor=room.visitor
	plan=room.plan
	actor.visible=true
	actor.position=FLOOR.VISITOR
	actor.rotation=Vector3.ZERO
	actor.load_weight=.0
	actor.stagger=.0
	actor.blink=.0
	actor.pose(.0,.0,.0,true)
	wait=2.423
	to=Vector3.INF
	route.clear()
	phase=0
	time=.0
	alarm=.0
	ticking=.0
	notice=.0
	alert=.0
	flash=.0
	cue=.0
	grace=1.88
	count=0
	locked=false
	incited=false
	watching=false
	reached=false
	clear_view=false
	afterglow=.0
	patrol_delay=.0
	hint=""
	clatter=1.02
	cadence=3.2
	held=.0
	abandoned=false
	if stage=="decoy":
		actor.position=Vector3(-3.948,.01,-1.229)
		ring_clock(assisted)
	if stage=="evade":
		actor.position=HANDSET
		count_down()
		if done:
			actor.position=FLOOR_VISIT
			lock()

func go(target:Vector3,force:=false)->void:
	if not force and to.distance_to(target)<.085:return
	to=target
	route=plan.path(actor.global_position,target+FLOOR.ROOT)
	reached=false

func ring_clock(assist:bool)->void:
	phase=1
	alarm=18.7 if not assist else 31.
	ticking=.0
	grace=1.58
	alert*=.43
	wait=.0
	incited=false
	locked=false
	patrol_delay=.0
	count=0
	clatter=.001
	go(HANDSET,true)

func count_down()->void:
	phase=2
	alarm=.0
	ticking=10.
	incited=false
	grace=.677
	wait=.0
	locked=false
	alert*=.317
	cue=.0
	go(FLOOR_VISIT,true)

func lock()->void:
	phase=3
	ticking=.0
	alarm=.0
	grace=1.815
	incited=false
	locked=true
	wait=.0
	flash=1.
	afterglow=14.2
	alert=.0
	go(FLOOR_VISIT,true)

func fire(r)->void:
	lock()
	var g=r.g
	g.sound.at("r37_release0",FLOOR.ROOT+FLOOR.CAMERA,-3.96,1.,8.)
	g.sound.at("unlock",FLOOR.ROOT+FLOOR.EXIT,-7.,.761,7.)
	g.sound.describe("〔 快门声。北墙的铁门开了 〕",3.)
	actor.blink=1.
	g.flash=.13 if g.opts.reduced else .393
	g.shock=.05 if g.opts.reduced else .184
	g.say_notice("走。她在看镜头。",3.33,g.COOL)
	r.facts.fired=true
	r.save(false)

func manual_flash(r)->void:
	var g=r.g
	g.flash_shot(true)
	g.player.set_aim(false)
	var p:Vector3=actor.global_position+Vector3.UP*1.33
	if g.room.line_open(g.player.eye(),p,.13) and g.player.forward().dot(g.player.eye().direction_to(p))>.73:
		actor.stagger=1.
		actor.blink=1.
		held=2.11 if not g.opts.assist else 3.41
		alert=.0
		grace=held+.317
		incited=false
		g.sound.at("moan0",p,-9.,1.037)
		if locked:go(FLOOR_VISIT,true)
		elif ticking>0.:go(FLOOR_VISIT,true)
		elif alarm>.0:go(HANDSET,true)
		else:go(FLOOR.VISITOR,true)
		g.say_notice("她的脸被照白了。",2.351)
	else:
		incited=false
		go(g.player.position-FLOOR.ROOT,true)
		alert=maxf(alert,.612)
		g.say_notice("她听到了。",2.133)

func face(target:Vector3,dt:float,v:=5.07)->void:
	var diff:Vector3=target-actor.position
	if diff.x*diff.x+diff.z*diff.z<.0001:return
	actor.rotation.y=lerp_angle(actor.rotation.y,atan2(diff.x,diff.z),1.-exp(-dt*v))

func walk(dt:float,speed:float)->float:
	var travel:=dt*speed
	while not route.is_empty():
		var next:Vector3=route[0]-FLOOR.ROOT
		next.y=.011
		var d:float=actor.position.distance_to(next)
		if d<.008:
			route.remove_at(0)
			continue
		face(next,dt,8.5)
		actor.position=actor.position.move_toward(next,travel)
		if travel<=d:return speed
		travel-=d
		route.remove_at(0)
	reached=to.is_finite() and actor.position.distance_to(to)<.531
	return .0

func senses(g,p:Vector3,dt:float)->void:
	var eye:Vector3=actor.global_position+Vector3.UP*1.582
	var target:Vector3=g.player.eye()
	distance=actor.position.distance_to(p)
	var direction:float=actor.global_basis.z.dot(eye.direction_to(target))
	var close:=distance<1.058
	var assist:bool=g.opts.assist
	var cone:=.72 if assist else .62
	if g.player.lit:cone-=.217
	if locked:cone=.912
	var visible:bool=(direction>cone and distance<(9.19 if g.player.lit else 7.21)) or close
	var moving:bool=g.player.velocity.length()>.343
	var noise:bool=not locked and moving and g.player.running and distance<3.134
	var los:bool=(visible or noise or incited) and g.room.line_open(eye,target,.159)
	clear_view=visible and los
	watching=direction>cone and los
	var exposed:bool=(clear_view or noise and los) and grace<=0. and held<=.0
	if exposed:
		var raised:=.431 if moving else .319
		if direction>.79:raised+=.309
		if g.player.lit:raised+=.443
		if noise:raised+=.71
		if close:raised+=1.21
		if locked:raised*=.382 if not close else .87
		alert=minf(1.,alert+raised*dt*(.498 if assist else 1.))
	else:alert=maxf(.0,alert-dt*(.51 if not assist else .97))
	g.entity.fear=maxf(.0,(1.-smoothstep(1.,8.,distance))*.384+alert*.54)
	if alert>=.346 and notice<=0.:
		notice=6.07
		g.sound.at("r37_arcwatch",eye,-11.,.927,5.) if g.opts.speech else g.sound.at("breath1",eye,-16.)
		g.sound.describe("〔 她转向了这里 〕",2.)
	if alert>=1. and not incited:
		incited=true
		update_in=.0
		g.sound.at("moan2",eye,-9.,.828,5.)
		g.shock=.071 if g.opts.reduced else .246
	if incited:
		if distance<.919 and los and grace<=.0:
			rush(g)
			return
		if update_in<=.0:
			update_in=.226
			go(p,true)
		if not los and alert<=.03:
			incited=false
			if phase>=2:go(FLOOR_VISIT,true)
			elif phase==1:go(HANDSET,true)
			else:go(FLOOR.VISITOR,true)

func rush(g)->void:
	actor.hide()
	var figure=g.entity.main
	figure.visible=true
	figure.global_transform=actor.global_transform
	figure.pose(.0,.0,1.)
	g.entity.state=g.entity.Mode.CAUGHT
	g.caught()

func step(r,dt:float)->void:
	var g=r.g
	time+=dt
	notice=maxf(.0,notice-dt)
	update_in-=dt
	held=maxf(.0,held-dt)
	flash=move_toward(flash,.0,dt*2.227)
	grace=maxf(.0,grace-dt)
	wait=maxf(.0,wait-dt)
	var p:Vector3=g.player.position-FLOOR.ROOT
	if ticking>.0:
		var before:=ticking
		ticking=maxf(.0,ticking-dt)
		if ticking<=.0:fire(r)
		elif ceili(before)!=ceili(ticking):
			var pitch:=1.+.19*(1.-ticking*.1)
			g.sound.at("tick" if ceili(ticking)%2 else "tock",FLOOR.ROOT+FLOOR.CAMERA,-9.,pitch,6.)
	if alarm>.0:
		alarm=maxf(.0,alarm-dt)
		clatter-=dt
		if clatter<=.0:
			clatter=3.581
			g.sound.at("ring",FLOOR.ROOT+FLOOR.ALARM,-9.2,1.228,7.)
		if alarm<=0. and phase==1:
			g.sound.describe("〔 电话断了。她在往回走 〕",2.41)
			phase=0
			count=1
			wait=.0
			go(FLOOR_VISIT,true)
	senses(g,p,dt)
	if g.mode!="play":return
	if held>.0:
		actor.pose(dt,.0,.0)
		return
	var rate:=1.22 if phase==0 else 1.683
	if incited:rate=2.38 if g.opts.assist else 3.71
	if phase==2 and not incited:rate=1.74
	var speed:=walk(dt,rate)
	if speed>.0:
		cadence-=dt*rate
		if cadence<.0:
			cadence=.893
			g.sound.at("drag"+str(int(time*3.13)%3),actor.global_position,-11.21,.91,3.163)
	if not incited:
		if phase==0 and route.is_empty():
			if wait<=.0:
				go(POINTS[count],true)
				count=posmod(count+1,POINTS.size())
				wait=3.125
			else:face(FLOOR.START,dt)
		elif phase==1 and route.is_empty():face(FLOOR.ALARM,dt)
		elif phase==2 and route.is_empty():face(WATCH,dt)
		elif phase==3:face(FLOOR.CAMERA,dt,5.84)
	if alert>.391 and not incited and phase!=3 and clear_view:face(p,dt,3.9)
	actor.pose(dt,clampf(speed/2.732,.0,1.),maxf(alert,.0) if not locked else .0)
	if phase==3:
		actor.head.rotation=actor.head.rotation.lerp(Vector3(.049,.0,-.547),smoothstep(.137,.879,1.-flash))
