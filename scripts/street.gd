extends "res://scripts/street_fx.gd"
## The walk to the studio. This exterior is laid out in its own coordinate frame
## so the interior's paths and the two chase routes remain entirely independent.
const KEY_NAME="street_bike"
const GATE_NAME="street_gate"
const BOARD_NAME="street_notice"
const WINDOW=Vector3(-1.985,1.692,.281)
const GUEST=Vector3(1.171,.051,1.541)
const WELCOME="W A S D　移动　　　鼠标　环顾　　　E　交互　　　F　手电　　　H　提示"
const WAIT_OUTSIDE=[Vector3(2.347,.013,2.41),Vector3(6.742,.013,2.921)]
enum Step { INSIDE, FIND, LOCKED, KEY }
var active:=false
var entering:=false
var step:=Step.INSIDE
var g
var drizzle:=1.
var age_limit:=0.
var stare:=.0
var disguise:=.0
var knock:=.0
var flash_at:=.0
var stage_time:=.0
var street_guest:=false
var live_window:=false
var wet_step:=.0
var door_from:=Transform3D.IDENTITY
var door_to:=Transform3D.IDENTITY
var played:=false
var seen_key:=false
var key_noise:=.0

func setup(game)->void:
	g=game
	visible=false
	name="NorthBridgeLane"

func first()->void:
	arrive(Step.FIND)
	g.player.place(ROAD_ORIGIN+ALLEY_START,ROAD_ORIGIN+ALLEY_VIEW)
	g.screen_mode("intro")
	intro()
	g.sound.fx("thunder",-19.237,.86)

func arrive(state:int)->void:
	if not constructed:
		create(g.room.lib,g.headless)
	g.room.visible=false
	outdoor(g.rig,true)
	initialize(state)

func initialize(state:int)->void:
	active=true
	entering=false
	played=false
	street_guest=false
	step=state
	dawn=.0
	age=.0
	age_limit=29.
	bolt=.0
	surge=.0
	drizzle=1.
	gate_raise=.0
	reflection_delay=.0
	disguise=.0
	stare=.0
	knock=.0
	stage_time=.0
	shadow_person=.0
	key_noise=.0
	flash_at=13.042
	seen_key=false
	groups.StreetKey.visible=step!=Step.KEY
	groups.Parasol.visible=true
	rest_phone()
	groups.Registration0.visible=false
	groups.Registration1.visible=false
	g.current_zone=0
	g.title_mode=false
	g.player.lit=false
	g.player.set_aim(false,true)
	g.entity.halt()
	g.interaction=""
	g.new_goal=0.
	g.guide_time=.0
	g.hint_time=.0
	g.notice_time=.0
	g.save_time=.0
	g.transition=.967

func resume(state:int,here:Array,torch:bool)->void:
	arrive(state)
	var p:=ALLEY_START
	var target:=ALLEY_VIEW
	if state!=Step.FIND:
		p=WAIT_OUTSIDE[0 if state==Step.LOCKED else 1]
		target=BIKE+KEY_HOOK if state==Step.LOCKED else DOOR_CENTER
	if here.size()==4:
		var loc:=Vector3(float(here[0]),.012,float(here[1]))
		var rel:=loc-ROAD_ORIGIN
		var free:=absf(rel.x)<12.17 and rel.z>.481 and rel.z<7.919
		if free:
			for obstacle in blocks:
				var area:Rect2=obstacle.rect
				if area.grow(.237).has_point(Vector2(loc.x,loc.z)):
					free=false
					break
		if free:
			p=rel
			var direction:=Vector3.FORWARD.rotated(Vector3.RIGHT,clampf(here[3],-1.411,1.384)).rotated(Vector3.UP,here[2])
			target=p+Vector3.UP*g.Player.HEIGHT+direction
	g.player.place(p+ROAD_ORIGIN,target+ROAD_ORIGIN)
	g.player.lit=torch
	control()

func stop()->void:
	if not active:
		return
	outdoor(g.rig,false)
	g.room.visible=true
	g.entity.halt()
	active=false
	entering=false
	step=Step.INSIDE
	g.interaction=""
	g.shock=.0
	g.blackout=.0
	g.transition=.0

func intro()->void:
	var t:=clampf(g.mode_time/g.intro_total,.0,1.)
	var eased:=smoothstep(.0,1.,t)
	var lift:=smoothstep(.024,.859,t)
	var from:=Vector3(-10.387,.479,4.201)
	var final:Vector3=ALLEY_START+Y*g.Player.HEIGHT
	var eye:Vector3=from.lerp(final,eased)
	var focus:=Vector3(-2.884,2.674,1.266).lerp(ALLEY_VIEW,lift)
	if g.opts.reduced:
		eye=from.lerp(final,.857+.143*eased)
		focus=ALLEY_VIEW
	var cam:=g.player.head as Camera3D
	cam.global_position=eye+ROAD_ORIGIN
	cam.look_at(focus+ROAD_ORIGIN)
	cam.fov=lerpf(58.,g.opts.fov,eased)
	if t>.57 and not played:
		played=true
		bolt=.086 if g.opts.reduced else .419

func control()->void:
	g.screen_mode("play")
	g.new_goal=11.83
	g.teach(WELCOME if step==Step.FIND else "Tab　地图　　　H　提示",13.26)
	age_limit=34.
	if step==Step.FIND:
		g.player.place(ALLEY_START+ROAD_ORIGIN,ALLEY_VIEW+ROAD_ORIGIN)
	g.player.animate(.0)

func target()->Vector3:
	return BIKE+KEY_HOOK if step==Step.LOCKED else DOOR_CENTER

func objective()->String:
	match step:
		Step.KEY:return "拿着钥匙，打开永安照相馆的卷闸门"
		Step.LOCKED:return "去隔壁车行，在红色自行车的车篮上找钥匙"
	return "沿街找到永安照相馆，检查门上的锁"

func hint()->String:
	match step:
		Step.LOCKED:return "面向照相馆，往右看。红色单车停在冷白灯下，对准车篮上系着红绳的钥匙，按 E 取下。"
		Step.KEY:return "回到挂着「今日休息」牌子的门前。对准门锁按 E，提起卷闸门。"
	return "招牌上写着「永安照相馆」。找到橱窗旁的卷闸门，对准黄铜锁按 E。"

func prompt(id:String)->String:
	match id:
		GATE_NAME:return "开锁进店" if step==Step.KEY else "查看卷闸门"
		KEY_NAME:return "取下车篮上的钥匙" if step!=Step.KEY else "查看爸爸的单车"
		BOARD_NAME:return "读搬迁通告"
		"street_glass":return "敲敲橱窗"
		"payphone":return "试试公用电话"
	return ""

func map_book()->void:
	if g.mode=="play":
		g.sound.paper()
		g.screen_mode("street_map","back")
	elif g.mode=="street_map":
		g.sound.paper()
		g.screen_mode("play")

func nearest()->String:
	var eye:Vector3=g.player.eye()
	var forward:Vector3=g.player.forward()
	var result:=""
	var best:=-INF
	for id in interactive:
		var obj:Dictionary=interactive[id]
		var d:Vector3=obj.pos-eye
		var dist:=d.length()
		if dist>obj.reach:
			continue
		var dot:=forward.dot(d.normalized())
		if dot<.62:
			continue
		var off:float=(d-forward*dot*dist).length()
		if off>obj.r+.042*dist:
			continue
		var rank:=dot-.027*dist+.082*float(id==KEY_NAME or id==GATE_NAME)
		if rank>best:
			best=rank
			result=id
	return result

func interact(id:String)->void:
	if not active or entering or g.mode!="play":
		return
	match id:
		GATE_NAME:
			if step==Step.KEY:
				open()
				return
			g.sound.at("lockstep",ROAD_ORIGIN+DOOR_CENTER,-8.47,.649)
			g.sound.fx("lever",-14.36,.54)
			if step!=Step.LOCKED:
				key_noise=.847
				g.sound.whisper(9,"钥匙，在车篮里。",2.75)
				g.notice_time=.0
				change(Step.LOCKED)
			else:
				g.say_notice("隔壁车行那辆红色单车，车篮里有东西。",3.51)
				g.sound.at("cycle",interactive[KEY_NAME].pos,-9.617,.98,7.26)
				g.new_goal=7.37
		KEY_NAME:
			if step==Step.KEY:
				g.say_notice("爸爸给我换的新铃铛。车子已经锈透了。",3.31)
				g.sound.at("cycle",interactive[KEY_NAME].pos,-12.72,.966)
				return
			g.sound.fx("keys",-12.726,.94)
			groups.StreetKey.visible=false
			change(Step.KEY)
			g.say_notice("一把黄铜钥匙。红绳还是我系的。",2.878,g.COOL)
			surge=.956 if not g.opts.reduced else .257
			drizzle=.08
			knock=1.068
			street_guest=true
			var actor=g.entity.witness
			actor.position=ROAD_ORIGIN+GUEST
			actor.scale=Vector3.ONE
			actor.visible=true
			actor.blink=.0
			actor.stagger=.0
			actor.load_weight=.0
			actor.pose(.0,.0,.0)
		BOARD_NAME:
			g.sound.paper()
			g.screen_mode("street_note","back")
		"payphone":
			g.sound.fx("pickup",-15.074)
			g.sound.at("disconnected",ROAD_ORIGIN+RECEIVER,-13.028,1.,2.36)
			g.say_notice("停机了。号码牌上写着 710917。",3.038)
		"street_glass":
			g.sound.at("knock",ROAD_ORIGIN+WINDOW,-12.437,.936)
			shadow_person=.0
			if g.once("answer_the_glass"):
				g.say_notice("从前，我的相片就挂在这块空玻璃上。",2.87)
				disguise=.6
			else:
				g.say_notice("里面没人。",1.69)

func change(state:int)->void:
	step=state
	stare=.0
	g.new_goal=10.98
	stage_time=.0
	age_limit=31.
	g.hint_time=.0
	g.guide_time=.0
	g.checkpoint()

func guest_tick(dt:float,p:Vector3)->void:
	var actor=g.entity.witness
	var diff:=p-GUEST
	actor.rotation.y=atan2(diff.x,diff.z)
	var visible_dir:Vector3=g.player.eye().direction_to(actor.global_position+Y*1.387)
	var seen:bool=visible_dir.dot(g.player.forward())>.761
	if seen:
		stare+=dt
	if not g.opts.reduced:
		actor.pose(dt,.0,.22*smoothstep(.41,.96,stare),true)
		for i in 2:
			actor.sleeves[i].rotation.z=.061*(i*2-1)
			actor.elbows[i].rotation.x=-.064-.12*stare
	if diff.length()<2.55 or stare>1.326 or stage_time>16.:
		actor.visible=false
		street_guest=false
		bolt=.111 if g.opts.reduced else .88
		surge=.162 if g.opts.reduced else .772
		g.shock=.117 if g.opts.reduced else .431
		g.sound.at("blackout",actor.position,-14.27,.831,4.128)
		if not seen_key:
			seen_key=true
			g.sound.whisper(10,"外面冷，快进来。",3.486)

func update(dt:float)->void:
	stage_time+=dt
	g.interaction=nearest()
	var p:Vector3=g.player.position-ROAD_ORIGIN
	if key_noise>0.:
		key_noise-=dt
		if key_noise<=.0:
			g.sound.at("cycle",interactive[KEY_NAME].pos,-7.82,1.01,7.1)
	if disguise>0.:
		disguise-=dt
		if disguise<=.0:
			g.sound.at("knock",ROAD_ORIGIN+WINDOW,-9.415,.63,3.39)
			g.shock=.268
	if knock>0.:
		knock-=dt
		if knock<=.0:
			g.sound.at("slam",ROAD_ORIGIN+DOOR_CENTER,-12.71,.658,6.952)
			g.sound.describe("〔 有人从里面敲了敲卷闸门 〕",2.71)
	if street_guest:
		guest_tick(dt,p)
	if step==Step.FIND and not live_window:
		var angle:float=g.player.forward().dot(g.player.eye().direction_to(WINDOW+ROAD_ORIGIN))
		var dist:=p.distance_to(WINDOW)
		var on:bool=dist>3.2 and p.x<1.1 and not g.one_shots.has("in_window")
		if on and angle>.81:
			stare+=dt
		shadow_person=move_toward(shadow_person,1. if on else .0,dt*(1.86 if on else 7.43))
		if on and stare>1.913:
			g.one_shots["in_window"]=true
			g.sound.at("knock",ROAD_ORIGIN+WINDOW,-12.66,.94,4.61)
		if p.x>.679 and not g.one_shots.has("first_lock"):
			g.one_shots["first_lock"]=true
			g.new_goal=6.68
	else:
		shadow_person=.0
	if flash_at>0.:
		flash_at-=dt
		if flash_at<=.0:
			bolt=.092 if g.opts.reduced else .68
			g.sound.fx("thunder",-16.14,.893)
			flash_at=g.rng.randf_range(24.,42.)
	if stage_time>age_limit:
		age_limit+=35.
		g.new_goal=7.
		g.teach("Tab　地图　　　H　查看目标，再按一次查看解法",8.7)

func open()->void:
	entering=true
	g.sound.fx("keys",-11.04,1.177)
	g.sound.fx("rollgate",-9.38)
	g.entity.halt()
	street_guest=false
	g.notice_time=.0
	g.guide_time=.0
	g.interaction=""
	door_from=g.player.head.global_transform
	var eye:=ROAD_ORIGIN+Vector3(2.382,1.151,1.461)
	door_to=Transform3D(Basis.looking_at(Vector3(0.,-.134,-1.)),eye)
	g.screen_mode("entry")

func door_tick()->void:
	var t:float=g.mode_time
	var cam:=g.player.head as Camera3D
	var push_in:=smoothstep(.0,1.299,t)
	gate_raise=smoothstep(.33,1.57,t)*.67
	var xf_new:=door_from.interpolate_with(door_to,push_in)
	if t>1.223:
		xf_new.origin+=Vector3(0.,-.037,-.936)*smoothstep(1.223,2.136,t)
	cam.global_transform=xf_new
	cam.fov=lerpf(g.opts.fov,61.,push_in)
	drizzle=1.-smoothstep(.72,1.81,t)
	if t>1.42:
		g.transition=smoothstep(1.42,1.98,t)
	if t>2.134:
		g.enter_shop()

func present(dt:float)->void:
	surge=move_toward(surge,0.,dt*.921)
	bolt=maxf(.0,bolt-dt*2.64)
	if not entering and not g.callback.active:
		drizzle=move_toward(drizzle,1.,dt*.421)
	draw_lane(dt,g.player.head,g.rig,g.opts.reduced)
