extends "res://tests/reel_run.gd"
## Continuous play through public input. Physics, gates, time and focus run at
## their normal rate. No position, mode, save, chapter, inventory or AI writes.
var meters:=.0
var movement_frames:=0
var last_target:Vector3
var running_time:=0.
var started:=0.
var threat_min:=999.
var chases:=0
var safe_frames:=0
var shot_count:=0
var interrupted:=false

func elapsed(seconds:float)->void:
	if interrupted:return
	var stop:float=g.elapsed+seconds
	while g.elapsed<stop and not g.stop_requested:await physics_frame

func step()->void:
	var old:Vector3=g.player.position
	await physics_frame
	meters+=g.player.position.distance_to(old)
	movement_frames+=1
	if g.entity.active():
		threat_min=minf(threat_min,g.entity.main.position.distance_to(g.player.position))

func look(to:Vector3,frames:=12)->void:
	if interrupted:return
	for j in frames:
		var p=g.player
		var dir:Vector3=p.eye().direction_to(to)
		var yaw:=wrapf(atan2(-dir.x,-dir.z)-p.yaw,-PI,PI)
		var pitch:float=clampf(asin(dir.y),-1.395,1.376)-p.pitch
		var rate:float=.00231*p.sensitivity*lerpf(1.,.676,p.aim)
		var ev:=InputEventMouseMotion.new()
		ev.screen_relative=Vector2(-yaw,-pitch)/rate/float(frames-j)
		g._input(ev)
		await physics_frame
	await physics_frame

func walk(x:float,z:float,run:=false,exact:=true)->void:
	if interrupted:return
	var to:=Vector3(x,.0,z)
	if g.street.active:to+=g.street.ROAD_ORIGIN
	if r.in_hospital():to+=r.Ward.ROOT
	var path:PackedVector3Array=PackedVector3Array([to]) if g.street.active or r.in_hospital() else g.room.nav.path(g.player.position,to)
	if path.is_empty():
		verify(false,"Path to "+str(to))
		interrupted=true
		return
	var stagnant:=0
	var last:=100.
	var count:=0
	g.player.test_run=run
	while path.size()>0 and g.mode=="play" and stagnant<60 and count<1500:
		var delta:Vector3=path[0]-g.player.position
		delta.y=0.
		var d:=delta.length()
		if d<(.097 if path.size()>1 else .066):
			path.remove_at(0)
			last=100.
			continue
		stagnant=stagnant+1 if d>=last-.00031 else 0
		last=d
		var dir:=delta.normalized()
		var yaw:=wrapf(atan2(-dir.x,-dir.z)-g.player.yaw,-PI,PI)
		var event:=InputEventMouseMotion.new()
		event.screen_relative=Vector2(-yaw,(g.player.pitch+.086))*.14/(.00231*g.player.sensitivity)
		g._input(event)
		var local:Vector3=g.player.global_basis.inverse()*dir
		g.player.test_move=Vector2(local.x,local.z)*clampf(d*(3.41 if run else 4.64),.13,1.)
		await step()
		count+=1
	g.player.test_move=Vector2.ZERO
	g.player.test_run=false
	await elapsed(.138)
	if exact and (g.mode!="play" or g.player.position.distance_to(to)>.348):
		verify(false,"Walk to "+str(to)+" route "+str(path))
		interrupted=true
	elif "verbose" in options:print("WALK ",r.stage," ",g.player.position," ",g.mode)

func visit(key_id:String,x:float,z:float,run:=false)->void:
	if interrupted:return
	await walk(x,z,run)
	if interrupted:return
	await look(r.point(key_id).pos)
	if g.interaction!=key_id:
		verify(false,"Touch "+key_id)
		interrupted=true
		return
	key(KEY_E)
	await elapsed(.083)

func route()->void:
	g.execute("roll37")
	g.execute("begin37")
	if r.work=="replace":g.execute("begin37")
	key(KEY_E)
	await elapsed(.47)
	key(KEY_ESCAPE)
	await elapsed(.28)
	await walk(4.2,5.62)
	await look(g.street.ROAD_ORIGIN+r.Wheel.VIEW)
	key(KEY_Q)
	await elapsed(1.47)
	verify(r.work=="matched","Recreate photo in motion")
	key(KEY_E)
	await visit("key37",7.94,2.65)
	await visit("street_gate",2.34,1.98)
	await elapsed(2.32)
	await visit("fuse37",1.641,6.011)
	key(KEY_E)
	key(KEY_D)
	key(KEY_E)
	key(KEY_D)
	key(KEY_E)
	await elapsed(.46)
	await visit("phone",-1.24,4.616)
	key(KEY_ESCAPE)
	await visit("camera",-2.51,4.57)
	await visit("shoes37",4.063,1.683)
	key(KEY_ESCAPE)
	await walk(3.67,3.87)
	await look(r.Foyer.CLIPS[1])
	key(KEY_Q)
	await elapsed(.312)
	key(KEY_Z)
	key(KEY_Z)
	await elapsed(.57)
	key(KEY_E)
	verify(r.stage=="crop","In play capture")
	await visit("trays",-4.18,-2.025)
	key(KEY_E)
	await elapsed(1.54)
	for j in 4:key(KEY_Q)
	for j in 3:key(KEY_A)
	key(KEY_E)
	await elapsed(1.54)
	key(KEY_E)
	key(KEY_ESCAPE)
	await look(Vector3(-3.74,1.31,-.08))
	await look(g.TRAY_VIEW)
	key(KEY_E)
	await elapsed(.12)
	key(KEY_E)
	await elapsed(.12)
	key(KEY_E)
	for j in 3:
		key(KEY_E)
		await elapsed(1.54)
	key(KEY_E)
	key(KEY_ESCAPE)
	verify(r.stage=="birthday","Two prints to second chapter")
	await elapsed(1.38)
	await walk(1.632,-1.258)
	verify(g.current_zone==2,"Pass studio curtain")
	if not interrupted:await act_two()

func keys(list:Array)->void:
	for k in list:key(k)

func act_two()->void:
	await visit("large_camera",1.578,-1.784)
	keys([KEY_A,KEY_W,KEY_R,KEY_A,KEY_S,KEY_R,KEY_W,KEY_E])
	verify(g.mode=="dialogue" and r.stage=="candles","Restore birthday")
	key(KEY_ESCAPE)
	await visit("candles37",2.186,-3.125)
	await elapsed(3.75)
	verify(r.stage=="ward","Enter county hospital")
	if interrupted or not r.in_hospital():return
	await visit("roster37",-.32,3.529)
	key(KEY_E)
	await walk(-.368,.097)
	await walk(-3.24,.061)
	await visit("bed37",-4.113,-2.26)
	key(KEY_E)
	await walk(-3.271,-.048)
	await walk(-.336,.022)
	await walk(.184,-7.473)
	await visit("ward_note",1.557,-7.515)
	key(KEY_E)
	await visit("jack37",1.541,-8.13)
	keys([KEY_S,KEY_S,KEY_D,KEY_S,KEY_D,KEY_W,KEY_E])
	await elapsed(1.28)
	verify(g.mode=="dialogue","County telephone call")
	key(KEY_ESCAPE)
	if interrupted or r.in_hospital():return
	await visit("large_camera",1.404,-1.674)
	keys([KEY_W,KEY_W,KEY_E,KEY_D,KEY_S,KEY_S,KEY_E,KEY_D,KEY_W,KEY_E])
	await elapsed(1.69)
	await look(r.lamps.TARGET)
	key(KEY_Q)
	await elapsed(.862)
	key(KEY_E)
	verify(g.mode=="dialogue","Photograph the impostor")
	key(KEY_ESCAPE)
	await elapsed(.46)
	verify(g.entity.active(),"Evade the figure")
	chases+=1
	if "flash" in options:
		await look(g.entity.main.global_position+Vector3.UP*1.45)
		key(KEY_E)
		verify(g.entity.stun>1. and g.cooldown>0.,"Stun with a head-on flash")
		shot_count+=1
	await walk(g.RED_LIGHT.x,g.RED_LIGHT.z,true)
	verify(r.stage=="fragments" and not g.entity.active(),"Safe in the lab")
	if "verbose" in options:print("Closest during flight ",threat_min)
	if r.stage!="fragments":interrupted=true

func go()->void:
	await setup_game()
	started=g.elapsed
	await route()
	print("WALK_37 ",movement_frames," frames, %.1f m, %.1f s, %d failures"%[meters,g.elapsed-started,errors])
	g.leave(0 if errors==0 and not interrupted else 1)
