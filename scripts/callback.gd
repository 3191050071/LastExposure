extends RefCounted
## A small story in the same lane, on its own save slot. The coordinates and
## lenses below are shared with the proof camera in tests/reference.gd.
const DIALOGUE=[
	["听筒里","宁宁。外头还在下雨吗？",4.81,"v_memory1"],
	["周宁","……下了好久了。",2.344,""],
	["听筒里","去年买的那件黄衫，还合身吗？",4.197,"v_memory2"],
	["妈妈","答应你的毕业照，等妈出院了，咱们再拍。",5.133,"v_memory3"],
	["妈妈","红伞在橱窗底下。回家的时候，记得带上。",6.533,"v_memory4"],
	["周宁","妈。",2.138,""]
]
const GOALS=[
	"在路南的白圈里，重拍永安照相馆的橱窗",
	"在车行前的白圈里，重拍对面亮绿灯的公用电话",
	"走近小食堂门前的公用电话，接起听筒",
	"回到照相馆的橱窗前，带上红伞"
]
const HINTS=[
	"去照相馆对面，站到路边的白圈上。右键取景，对准两扇橱窗之间的立柱，用初始焦距拍照。",
	"走到车行和照相馆之间的路面白圈上。面对小食堂的电话亭，右键取景，滚轮向上两格。",
	"放下相机。走到小食堂门口绿色雨棚下，对准黑色听筒按 E。",
	"放下相机。面向照相馆，去左边橱窗底下，对准掉在地上的红伞按 E。"
]
const STATION_NAMES=["永安照相馆","平安小食堂","公用电话","红伞"]
const GUIDE="右键　比对旧照　　　滚轮　变焦　　　Tab　照片与地图　　　H　提示"
var g
var lane
var active:=false
var stage:=0
var age:=.0
var bell_delay:=.0
var photos:Array=[]
var actor_time:=.0
var snap_done:=false
var rain_at_pickup:=.0
var lift_start:=Transform3D.IDENTITY
var lift_end:=Transform3D.IDENTITY
var stand_d:=0.
var turn_angle:=0.
var zoom_diff:=0
var distance_axis:=Vector2.ZERO
var look_axis:=Vector2.ZERO
var valid_pose:=false
var aligned:=false
var matched:=false
var score:=0.
var halo:=.0
var pulse:=.0
var age_wake:=0.
var made_sound:=false

func setup(game)->void:
	g=game
	lane=game.street

func start(reset:=false)->void:
	g.clean_transients()
	active=true
	g.title_mode=false
	g.phase=g.P.LAST
	g.playtime=.0
	g.player.camera_owned=true
	g.player.strain=.0
	g.player.fatigue=.0
	g.store.cache.clear()
	lane.arrive(lane.Step.KEY)
	var save:Dictionary=g.store.interlude
	photos=save.photos.duplicate() if not reset else []
	stage=save.step if not reset else 0
	if reset:
		save_point()
	g.player.set_aim(false,true)
	reposition()
	set_stage(stage)
	if stage==3:
		lane.dawn=.828
		lane.drizzle=.109
	g.player.animate(.0)
	g.sound.paper()
	g.screen_mode("memory_intro","memory_start")

func stop()->void:
	if not active:
		return
	active=false
	g.sound.phone.stop()
	for file in photos:
		g.store.cache.erase(file)
	photos=[]
	stage=0

func reposition()->void:
	var p:Vector3=lane.ALLEY_START
	var to:Vector3=lane.ALLEY_VIEW
	if stage==1:
		p=lane.STATIONS[0]
		to=lane.SUBJECTS[0]
	elif stage==2:
		p=lane.STATIONS[1]
		to=lane.SUBJECTS[1]
	elif stage==3:
		p=Vector3(6.904,.029,6.185)
		to=lane.PARASOL
	g.player.place(lane.ROAD_ORIGIN+p,lane.ROAD_ORIGIN+to)

func begin_walk()->void:
	g.screen_mode("play")
	g.new_goal=11.
	g.teach(GUIDE if stage<2 else "Tab　地图　　　H　提示",12.7)
	g.transition=.566
	g.sound.fx("raise",-15.433,.76)
	if stage==0:
		g.say_notice("同样的街。照片里的人呢？",3.319)
	if stage==1:
		g.say_notice("第二张拍的是对面。",2.143)

func save_point(finished:=false)->void:
	g.store.interlude.step=0 if finished else stage
	g.store.interlude.photos=[] if finished else photos.duplicate()
	g.store.interlude.finished=finished or g.store.interlude.finished
	if finished:
		g.store.interlude.album=photos.duplicate()
	g.save_time=1.6 if g.store.save_options() else 4.71

func set_stage(next:int)->void:
	stage=next
	age=.0
	bell_delay=.781
	actor_time=.0
	halo=.0
	pulse=.0
	made_sound=false
	age_wake=32.
	snap_done=false
	g.player.set_aim(false,true)
	g.interaction=""
	g.focus_data={}
	g.focus_level=.0
	g.new_goal=10.16
	g.hint_time=.0
	g.guide_time=.0
	g.notice_time=.0
	g.entity.witness.visible=false
	lane.groups.Registration0.visible=stage==0
	lane.groups.Registration1.visible=stage==1
	lane.shadow_person=.0
	if stage<2:
		measure()

func goal()->String:
	return GOALS[stage]

func hint()->String:
	if stage==1 and g.opts.assist:
		return "走到车行和照相馆之间的白圈上。右键取景，对准小食堂前的电话亭，镜头会自动变焦。"
	return HINTS[stage]

func target()->Vector3:
	if stage<2:
		return lane.STATIONS[stage]
	return lane.RECEIVER if stage==2 else lane.PARASOL

func book()->void:
	g.sound.paper()
	if g.mode=="memory_book":
		g.screen_mode("play")
	elif g.mode=="play":
		g.player.set_aim(false,true)
		g.screen_mode("memory_book","back")

func measure()->void:
	var p:Vector3=g.player.position-lane.ROAD_ORIGIN
	var goal_pos:Vector3=lane.STATIONS[stage]
	var d:Vector3=(goal_pos-p)*Vector3(1.,.0,1.)
	var step_axis:Vector3=g.player.global_basis.inverse()*d
	distance_axis=Vector2(step_axis.x,step_axis.z)
	stand_d=d.length()
	var want:Vector3=g.player.eye().direction_to(lane.ROAD_ORIGIN+lane.SUBJECTS[stage])
	var bare:Vector3=g.player.head.global_basis.inverse()*want
	look_axis=Vector2(atan2(bare.x,-bare.z),-asin(clampf(bare.y,-1.,1.)))
	turn_angle=g.player.forward().angle_to(want)
	zoom_diff=roundi((lane.FOCAL[stage]-g.player.zoom)/3.5)
	var threshold:float=1.164 if g.opts.assist else .649
	var degrees:float=deg_to_rad(7.617 if g.opts.assist else 3.797)
	valid_pose=stand_d<threshold
	aligned=turn_angle<degrees
	matched=valid_pose and aligned and zoom_diff==0
	var station:=1.-smoothstep(threshold*.39,4.43,stand_d)
	var angle:=1.-smoothstep(degrees*.29,deg_to_rad(31.),turn_angle)
	var zoom:=1.-clampf(absf(zoom_diff)*.47,.0,1.)
	score=clampf(.43*station+.388*angle+.182*zoom,.0,.985) if not matched else 1.

func cue()->String:
	if not valid_pose:
		var axis:=distance_axis
		var where:="向右横移" if axis.x>0. else "向左横移"
		if absf(axis.y)>absf(axis.x):
			where="向后退" if axis.y>0. else "往前走"
		return "找机位　·　%s  %.1f 米"%[where,stand_d]
	if not aligned:
		if absf(look_axis.y)>absf(look_axis.x):
			return "低下镜头" if look_axis.y>0. else "抬起镜头"
		return "向右转动镜头" if look_axis.x>0. else "向左转动镜头"
	if zoom_diff!=0:
		return "滚轮　拉近 %d 格"%zoom_diff if zoom_diff>0 else "滚轮　拉远 %d 格"%absi(zoom_diff)
	return "保持机位"

func exposure_tick(dt:float)->void:
	var hero=g.player
	if hero.aim>.0:
		# The aperture stays 3:2 even if the monitor is taller than 16:9.
		var factor:float=lerpf(1.,maxf(1.,g.ui.visible_area.size.y/900.),hero.aim)
		hero.head.fov=rad_to_deg(2.*atan(tan(deg_to_rad(hero.head.fov*.5))*factor))
	if g.opts.assist and hero.aiming and hero.aim>.45:
		hero.zoom=lane.FOCAL[stage]
	measure()
	var up:bool=hero.aiming and hero.aim>.821
	if up and g.notice=="机位对了。举起相机，比对旧照。":
		g.notice_time=.0
	var ready:bool=up and matched
	g.focus_data={"valid":ready,"near":up,"message":cue()}
	g.focus_level=move_toward(g.focus_level,1. if ready else .0,dt*(2.29 if ready else 5.3))
	if ready and not hero.focused and g.focus_level>=.93:
		hero.focused=true
		g.sound.fx("focus",-12.813)
	elif not ready:
		hero.focused=false
	halo=move_toward(halo,float(valid_pose),dt*2.917)
	pulse=move_toward(pulse,float(matched),dt*3.)
	if valid_pose and not made_sound:
		g.sound.fx("timer",-15.174,1.036)
		made_sound=true
		if not up:
			g.say_notice("机位对了。举起相机，比对旧照。",2.337,g.COOL)
	if stage==0:
		lane.shadow_person=move_toward(lane.shadow_person,1. if up and score>.74 else .0,dt*1.39)
	elif stage==1:
		var actor=g.entity.witness
		actor.visible=up and score>.694
		if actor.visible:
			actor.position=lane.ROAD_ORIGIN+Vector3(8.298,.061,7.5)
			actor.scale=Vector3.ONE*.919
			actor.rotation.y=-2.411
			var bend:=pulse*(.296 if g.opts.reduced else 1.)
			actor.pose(dt,.0,bend,true)

func update(dt:float)->void:
	age+=dt
	if age>age_wake:
		age_wake+=39.
		g.new_goal=7.47
		g.teach(GUIDE if stage<2 else "Tab　地图　　　H　提示",8.3)
	if stage<2:
		exposure_tick(dt)
		if stage==1:
			lane.dawn=move_toward(lane.dawn,.176,dt*.079)
			lane.drizzle=move_toward(lane.drizzle,.661,dt*.22)
			if not snap_done and age>1.329:
				snap_done=true
				g.sound.at("bell",lane.ROAD_ORIGIN+lane.RECEIVER,-12.21,1.153,6.655)
	else:
		g.focus_data={}
		var interaction:Vector3=target()+lane.ROAD_ORIGIN
		var offset:Vector3=interaction-g.player.eye()
		var dist:=offset.length()
		var cross:float=offset.normalized().dot(g.player.forward())
		var can:bool=dist<2.47 and cross>.58 and dist*sqrt(maxf(.0,1.-cross*cross))<.692
		g.interaction=("payphone" if stage==2 else "parasol") if can else ""
		if stage==2:
			ringing(dt)
		else:
			lane.dawn=move_toward(lane.dawn,1.,dt*.144)
			lane.drizzle=move_toward(lane.drizzle,.0,dt*.196)

func ringing(dt:float)->void:
	var actor=g.entity.witness
	if actor_time>.0:
		actor_time-=dt
		var v:Vector3=g.player.position-actor.position
		actor.rotation.y=atan2(v.x,v.z)
		var fade:=smoothstep(.0,1.346,actor_time)
		actor.pose(dt,.0,1.-fade,true)
		if not g.opts.reduced and v.length()>2.44:
			actor.position+=v.normalized()*(.29+1.18*(1.-fade))*dt
		if actor_time<=.0 or v.length()<1.914:
			actor.visible=false
			actor_time=.0
			lane.surge=.926 if not g.opts.reduced else .214
			g.sound.fx("blackout",-15.14,.769)
			g.shock=.328 if not g.opts.reduced else .087
	bell_delay-=dt
	if bell_delay<=.0:
		bell_delay=3.823
		var bell=g.sound.phone
		bell.position=lane.ROAD_ORIGIN+lane.RECEIVER
		bell.stream=g.sound.get_clip("ring")
		bell.volume_db=-10.729
		bell.pitch_scale=1.08
		bell.play()
		g.sound.describe("〔 电话铃声从小食堂门口传来 〕",2.123)
	lane.groups.Receiver.rotation.z=.018*sin(age*68.) if bell_delay>2.658 else .0

func strike()->void:
	if not g.player.aiming or g.player.aim<.84 or g.cooldown>.0:
		return
	if stage>1:
		g.say_notice("先放下相机。",1.472)
		return
	measure()
	if not matched or g.focus_level<=.93:
		g.sound.fx("button",-18.228,.71)
		g.say_notice("还没重合。" if not matched else "等对焦框合拢。",1.033,g.AMBER)
		return
	var file:String=g.capture(true)
	photos.append(file)
	g.flash_shot(false)
	g.cooldown=.819
	g.sound.fx("found",-14.341,.84+stage*.341)
	set_stage(stage+1)
	if stage==1:
		lane.bolt=.206 if g.opts.reduced else .74
		g.say_notice("玻璃上，那只手不见了。",2.917)
		g.teach("Tab　第二张旧照　　　右键　取景　　　滚轮　变焦",7.71)
	else:
		var actor=g.entity.witness
		actor.visible=true
		actor_time=1.517
		bell_delay=1.653
		lane.drizzle=.077
		g.sound.at("drag1",actor.position,-11.067,.726,4.751)
		g.teach("E　交互　　　Tab　地图",6.94)
	save_point()

func interact(id:String)->void:
	if not active or g.mode!="play" or g.player.aiming or id=="" or id!=g.interaction:
		return
	if stage==2 and id=="payphone":
		answer()
	elif stage==3 and id=="parasol":
		finish()

func answer()->void:
	g.sound.phone.stop()
	g.entity.witness.visible=false
	g.sound.fx("pickup",-12.68,.923)
	g.notice_time=.0
	g.hint_time=.0
	g.guide_time=.0
	g.interaction=""
	g.player.lit=false
	g.player.set_aim(false,true)
	g.lines=DIALOGUE
	g.line_index=0
	g.line_elapsed=.0
	g.from_album=false
	g.reel=false
	g.line_from=g.player.head.global_transform
	var eye:Vector3=lane.ROAD_ORIGIN+Vector3(6.664,1.604,6.206)
	var aim:Vector3=lane.ROAD_ORIGIN+lane.RECEIVER
	g.line_target=Transform3D(Basis.looking_at(eye.direction_to(aim)),eye)
	lift_start=Transform3D(Basis.IDENTITY,Vector3(-.166,1.436,.411))
	lift_end=Transform3D(Basis.from_euler(Vector3(-.354,-.687,-.155)),Vector3(-.097,1.508,.749))
	rain_at_pickup=lane.drizzle
	g.screen_mode("dialogue")
	g.sound.say(g.lines[0][3])

func dialogue_tick()->void:
	var t:float=g.mode_time
	var lift:=smoothstep(.391,1.533,t)
	var turn:=smoothstep(10.53,20.771,t)
	var eye:Vector3=lane.ROAD_ORIGIN+Vector3(6.131,1.711,5.771)
	var aim:Vector3=lane.ROAD_ORIGIN+Vector3(-2.801,1.36,1.194)
	var toward:=Transform3D(Basis.looking_at(eye.direction_to(aim)),eye)
	g.player.head.global_transform=g.player.head.global_transform.interpolate_with(toward,turn)
	var ear:Transform3D=g.player.head.global_transform*Transform3D(Basis.from_euler(Vector3(-.27,1.312,-.08)),Vector3(-.234,-.146,-.056))
	var local:Transform3D=lane.groups.StreetPhone.global_transform.affine_inverse()*ear
	var pose:=lift_start.interpolate_with(lift_end,lift)
	lane.groups.Receiver.transform=pose.interpolate_with(local,smoothstep(1.44,2.718,t))
	lane.follow_receiver(g.player.head)
	var fraction:float=(g.line_index+clampf(g.line_elapsed/g.lines[g.line_index][2],.0,1.))/g.lines.size()
	lane.dawn=lerpf(.176,.895,smoothstep(.348,.985,fraction))
	lane.drizzle=lerpf(rain_at_pickup,.0,smoothstep(.15,.923,fraction))

func hangup()->void:
	g.sound.fx("hangup",-13.09,.816)
	lane.rest_phone()
	lane.dawn=maxf(lane.dawn,.323)
	lane.drizzle=.086
	set_stage(3)
	g.player.place(lane.ROAD_ORIGIN+Vector3(6.131,.012,5.771),lane.ROAD_ORIGIN+lane.PARASOL)
	g.player.animate(.0)
	g.screen_mode("play")
	g.transition=.253
	g.say_notice("橱窗底下。她连这都还记得。",3.58)
	save_point()

func finish()->void:
	g.player.set_aim(false,true)
	g.player.lit=false
	g.player.animate(.0,false)
	g.sound.fx("curtain",-14.673,1.21)
	g.sound.fx("release",-10.873,.95)
	lane.groups.Parasol.visible=false
	lane.dawn=1.
	lane.drizzle=.0
	g.interaction=""
	g.transition=.537
	g.screen_mode("memory_end","memory_return")
	save_point(true)
