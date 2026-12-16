extends SceneTree
## No teleporting or direct progression calls. One continuous trip from the main
## menu to the family portrait, through the same character and physics as play.
const Game=preload("res://scripts/game.gd")
const P=Game.P
const S=Game.Story
var g
var cmd:PackedStringArray
var failed:=false
var checks:=0
var walked:=0.
var last:=Vector3.ZERO
var poses:Array=[]
var record:=""
var frame:=0
var started:=0
var verbose:=false
var cinematic:=false
var speedrun:=false
var hints:=false
var test_name:=""
var min_ghost_gap:=100.
var play_time:=0.
var chases:=0

func _initialize()->void:
	cmd=OS.get_cmdline_user_args()
	verbose="verbose" in cmd
	cinematic="cinema" in cmd
	speedrun="fast" in cmd
	hints="hints" in cmd
	go.call_deferred()

func expect(ok:bool,why:String)->bool:
	checks+=1
	if ok or failed:
		return ok
	failed=true
	push_error("Continuous playthrough: "+why+"  stage "+str(g.phase)+"  "+g.mode+"  at "+str(g.player.position)+" action "+str(g.interaction))
	if not g.headless:
		var img:=root.get_texture().get_image()
		img.save_png("res://captures/walk_failure.png")
	g.leave(1)
	return false

func stamp(label:String)->void:
	print("%7.2f s  %6.1f m    %s"%[play_time,walked,label])

func trigger(key:Key,down:bool)->void:
	if failed:
		return
	var e:=InputEventKey.new()
	e.keycode=key
	e.physical_keycode=key
	e.pressed=down
	g._input(e)

func tap(key:Key)->void:
	trigger(key,true)
	trigger(key,false)

func frame_tick()->void:
	await physics_frame
	play_time+=1./Engine.physics_ticks_per_second
	frame+=1
	if g.mode=="play":
		if not last.is_zero_approx():
			walked+=last.distance_to(g.player.position)
		last=g.player.position
		if g.entity.active() and g.entity.main.visible:
			var d:float=g.entity.main.position.distance_to(g.player.position)
			min_ghost_gap=minf(d,min_ghost_gap)
		expect(g.player.position.y>-.212,"lost ground")
	if frame>45000:
		expect(false,"timeout")

func wait_for(t:float)->void:
	if failed:
		return
	var to:float=g.elapsed+t
	while g.elapsed<to-.00003 and not failed:
		await frame_tick()

func wait_gate(key:String)->void:
	var to:float=g.elapsed+2.3
	while not g.room.gates[key].block.disabled and not failed and g.elapsed<to:
		await frame_tick()
	expect(g.room.gates[key].block.disabled,"door stayed locked "+key)

func turn(dir:Vector3,k:float)->void:
	var target_yaw:=atan2(-dir.x,-dir.z)
	var target_pitch:=clampf(asin(clampf(dir.y,-1.,1.)),-1.36,1.37)
	var rotate:=wrapf(target_yaw-g.player.yaw,-PI,PI)
	var change:float=target_pitch-g.player.pitch
	var sensitivity:float=.00231*g.player.sensitivity*lerpf(1.,.676,g.player.aim)
	var motion:=InputEventMouseMotion.new()
	motion.screen_relative=Vector2(-rotate,-change)*k/sensitivity
	g._input(motion)

func look_at_point(target:Vector3,duration:=.574)->void:
	if failed:
		return
	var count:=maxi(3,roundi(Engine.physics_ticks_per_second*(duration if not speedrun else .168)))
	for i in count:
		var progress:float=clampf((i+1.)/count,0.,1.)
		var last_progress:=float(i)/count
		var a:=smoothstep(.0,1.,progress)
		var b:=smoothstep(.0,1.,last_progress)
		turn(g.player.eye().direction_to(target),clampf((a-b)/maxf(1.-b,.00001),.0,1.))
		await frame_tick()
	await wait_for(.081)

func walk(x:float,z:float,run:=false,look_at:Vector3=Vector3.ZERO)->void:
	if failed:
		return
	if not expect(g.mode=="play","cannot move"):
		return
	var pos:=Vector3(x,.0,z)
	var path:PackedVector3Array=PackedVector3Array([pos]) if g.street.active else g.room.nav.path(g.player.position,pos)
	if not expect(not path.is_empty(),"no route to "+str(pos)):
		return
	g.player.test_run=run
	var stagnant:=0
	var n:=0
	var old:=100.
	if verbose:
		print("Move ",g.player.position," -> ",path)
	while not path.is_empty() and n<1230 and stagnant<49 and not failed:
		if g.mode!="play":
			break
		var next:=path[0]
		var dist:Vector3=next-g.player.position
		dist.y=.0
		var d:=dist.length()
		if d<(.092 if path.size()>1 else .071):
			path.remove_at(0)
			old=100.
			continue
		if d>old-.00035:
			stagnant+=1
		else:
			stagnant=0
		old=d
		var global_dir:=dist.normalized()
		var aim_dir:=global_dir
		aim_dir.y=-.081 if not run else -.043
		if path.size()==1 and look_at!=Vector3.ZERO and d<2.3:
			aim_dir=aim_dir.lerp(g.player.eye().direction_to(look_at),smoothstep(.0,2.21,2.3-d)).normalized()
		elif path.size()>1 and d<1.216:
			var ahead:=path[1]-next
			ahead.y=-.05
			aim_dir=aim_dir.lerp(ahead.normalized(),(1.-d/1.216)*.471).normalized()
		turn(aim_dir.normalized(),.214 if run else .113)
		var local:Vector3=g.player.global_basis.inverse()*global_dir
		g.player.test_move=Vector2(local.x,local.z)*clampf(d*(3.53 if run else 4.658),.115,1.)
		await frame_tick()
		n+=1
	g.player.test_run=false
	g.player.test_move=Vector2.ZERO
	await wait_for(.182)
	if not expect(g.mode=="play" and pos.distance_to(g.player.position)<.339,"stopped walking to "+str(pos)+" remaining "+str(path)):
		return
	if verbose:
		stamp("arrived "+str(pos))

func use(id:String,x:float,z:float,mode:String)->void:
	if failed:
		return
	var target:Vector3=g.room.interactive[id].pos
	await walk(x,z,false,target)
	await look_at_point(target)
	expect(g.interaction==id,"expected to be able to use "+id)
	await wait_for(.26 if speedrun else .612)
	stamp("use "+id)
	tap(KEY_E)
	await wait_for(.116)
	expect(g.mode==mode,"after "+id+" expected "+mode)

func take_note(id:String,x:float,z:float)->void:
	await use(id,x,z,"info")
	if failed:
		return
	expect(g.notes.has(id),"note "+id+" not collected")
	await wait_for(1.97 if not speedrun else .289)
	tap(KEY_E)
	await wait_for(.27)

func dialogue()->void:
	if failed:
		return
	if speedrun:
		tap(KEY_ESCAPE)
	else:
		var to:float=g.elapsed+35.
		while g.mode=="dialogue" and g.elapsed<to and not failed:
			await frame_tick()
	expect(g.mode=="play","dialogue timed out")

func photograph(x:float,z:float,phase:int)->void:
	if failed:
		return
	var target:Vector3=g.room.target_point()
	if g.player.aiming:
		tap(KEY_Q)
	await walk(x,z,false,target)
	await look_at_point(target,.428)
	await wait_for(.18 if speedrun else .812)
	tap(KEY_Q)
	await wait_for(2.71 if g.phase==P.MIRROR else (.72 if speedrun else 1.671))
	if g.cooldown>0.:
		await wait_for(g.cooldown+.043)
	if not expect(g.focus_data.get("valid",false) and g.focus_level>=.93,"bad focus "+str(g.focus_data)):
		return
	tap(KEY_SPACE)
	await wait_for(.27)
	expect(g.phase==phase,"shutter did not advance")
	stamp("exposure "+str(phase)+"  flowers "+str(g.flowers))

func develop(i:int)->void:
	if failed:
		return
	await use("trays",-4.241,-2.108,"develop")
	await wait_for(.338)
	trigger(KEY_E,true)
	var until:float=g.elapsed+4.78
	var band:Vector2=g.develop_band()
	while g.develop_value<(band.x+band.y)*.5 and g.elapsed<until and not failed:
		await frame_tick()
	trigger(KEY_E,false)
	expect(g.mode=="photo" and g.photo_id==i,"development failed")
	await wait_for(.718 if speedrun else 3.17)
	tap(KEY_E)
	await wait_for(.334)
	expect(g.mode=="play","cannot leave print")

func pursue(final:bool)->void:
	if failed:
		return
	chases+=1
	min_ghost_gap=100.
	await wait_for(.653)
	expect(g.entity.active(),"hunt did not begin")
	if not final:
		await look_at_point(g.entity.main.head.global_position,.218)
		tap(KEY_E)
		expect(g.entity.counted==1,"flash did not connect")
		await wait_for(.233)
	elif hints:
		await wait_for(.6)
		await look_at_point(g.entity.main.head.global_position,.217)
		tap(KEY_E)
		await wait_for(.163)
	if not failed:
		await walk(-4.241,-2.108,true,g.TRAY_VIEW)
	if not failed:
		expect(g.saved_sanctuary,"chase did not end")
		stamp("escaped %d   nearest ghost %.2f m"%[chases,min_ghost_gap])
		await wait_for(1.21)

func street_walk(skip_lock:=false)->void:
	var lane=g.street
	if not expect(lane.active,"street not loading"):
		return
	var base:Vector3=lane.ROAD_ORIGIN
	var lock:Vector3=base+lane.DOOR_CENTER
	var key:Vector3=lane.interactive.street_bike.pos
	await walk(base.x-1.413,3.66,false,lock)
	if not skip_lock:
		await walk(base.x+2.352,1.981,false,lock)
		await look_at_point(lock)
		if not expect(g.interaction=="street_gate","door too far"):
			return
		tap(KEY_E)
		await wait_for(.731 if speedrun else 2.49)
		expect(lane.step==2,"lock checked")
		await walk(base.x+4.28,2.81,false,key)
	await walk(base.x+6.882,2.411,true,key)
	await look_at_point(key)
	if not expect(g.interaction=="street_bike","basket unreachable"):
		return
	tap(KEY_E)
	await wait_for(.471 if speedrun else 1.013)
	expect(lane.step==3,"key not retrieved")
	await look_at_point(lane.GUEST+base+Vector3.UP*1.6)
	await wait_for(.367 if speedrun else 1.68)
	await walk(base.x+2.323,1.911,false,lock)
	await look_at_point(lock)
	if not expect(g.interaction=="street_gate","lock unavailable"):
		return
	tap(KEY_E)
	expect(g.mode=="entry","door won't open")
	last=Vector3.ZERO
	await wait_for(2.518)
	expect(g.mode=="play" and not g.street.active and g.player.position.distance_to(g.Player.START)<.081,"interior not loading")
	stamp("entered the studio")

func go()->void:
	started=Time.get_ticks_msec()
	g=Game.new()
	g.testing=true
	g.sandbox="continuous"
	root.add_child(g)
	g.store.checkpoint={}
	g.opts=g.Store.DEFAULTS.duplicate(true)
	if "assist" in cmd:
		g.opts.assist=true
	g.store.prefs=g.opts
	g.apply_settings()
	await wait_for(.927)
	g.ui.chosen="new"
	tap(KEY_ENTER)
	await wait_for(.261)
	expect(g.mode=="intro","cannot begin")
	if speedrun:
		tap(KEY_E)
	else:
		await wait_for(g.intro_total)
	if not expect(g.mode=="play","intro"):
		return
	await street_walk("bike_first" in cmd)
	if failed:
		return
	await use("phone",-1.18,4.332,"dialogue")
	await dialogue()
	await use("camera",-2.649,4.315,"play")
	await take_note("token_ticket",-3.335,5.774)
	await photograph(2.764,3.541,P.FIRST_BATH)
	await develop(0)
	await use("clock",4.109,1.722,"puzzle")
	for i in 3:
		tap(KEY_DOWN)
		await wait_for(.153)
	tap(KEY_RIGHT)
	for i in 5:
		tap(KEY_DOWN)
		await wait_for(.137)
	tap(KEY_E)
	await wait_gate("studio")
	await take_note("token_spool",-.374,-1.314)
	await photograph(1.71,-2.55,P.SECOND_BATH)
	await pursue(false)
	await develop(1)
	await take_note("index0",-4.114,1.511)
	await take_note("index1",4.147,-1.33)
	await take_note("index2",-.474,-1.018)
	await use("records",-.734,-5.32,"puzzle")
	for key in [KEY_9,KEY_6,KEY_2]:
		tap(key)
		await wait_for(.311)
	tap(KEY_E)
	await wait_gate("records")
	await use("recorder",-4.556,-5.92,"dialogue")
	await dialogue()
	await photograph(2.868,-3.617,P.HALL)
	await wait_gate("mirror")
	await walk(4.34,-3.584,false,Vector3(16.183,1.461,-3.6))
	if not failed:
		for j in 3:
			var hit:Vector3=g.room.target_point()
			await photograph(hit.x,-3.589,P.HALL if j<2 else P.TUNING)
	await wait_gate("home")
	await take_note("token_flower",20.46,-2.54)
	await take_note("letter",21.61,-5.13)
	await use("tv",22.267,-3.538,"puzzle")
	await wait_for(.76 if speedrun else 3.831)
	for j in 2:
		for i in 5:
			tap(KEY_UP)
			await wait_for(.17 if speedrun else .518)
		if j==0:
			tap(KEY_RIGHT)
	await wait_for(.561)
	tap(KEY_E)
	await wait_for(.27)
	await photograph(21.214,-3.532,P.THIRD_BATH)
	await pursue(true)
	await develop(2)
	await use("large_camera",.838,-1.224,"end_choice")
	expect(g.token_count()==3,"missing keepsakes")
	await wait_for(.663)
	if g.headless and g.ui.buttons.is_empty():
		g.ui.chosen="timer"
	else:
		tap(KEY_DOWN)
		tap(KEY_DOWN)
	tap(KEY_E)
	await wait_for(.21)
	expect(g.phase==P.TIMER,"timer selection")
	await walk(1.72,-5.11,true,g.room.interactive.large_camera.pos)
	await look_at_point(g.room.interactive.large_camera.pos)
	expect(g.in_place(),"missed the center")
	await wait_for(g.countdown+6.11)
	expect(g.mode=="ending" and g.ending==2,"no family portrait")
	if not failed:
		stamp("FAMILY ENDING")
		print("WALK_OK ",checks," checks, ",chases," chases, ",snappedf(walked,.01)," m, ",snappedf(play_time,.01)," s, wall time ",Time.get_ticks_msec()-started," ms")
		g.leave(0)
