extends "res://tests/playthrough.gd"
const Trial=preload("res://tests/night.gd")
var protecting:=false
var lock_look:=false
var response:=0
var first_face:=false

func frame_tick()->void:
	await super()
	if verbose and frame%9==0 and g.entity.active():
		print("%6.2f s   %s    gap %.2f  sight %s  move %d  charge %.2f  aim %.2f  dot %.2f  face %s"%[play_time,g.player.position,g.entity.distance,g.entity.sight,g.entity.state,g.cooldown,g.player.aim,g.entity.face_dot,g.entity.main.position])
	if not protecting or g.mode!="play" or not g.entity.active() or g.entity.state!=g.Entity.Mode.HUNT:
		return
	if g.cooldown>.0 or g.player.aiming or lock_look:
		return
	if g.entity.sight and g.entity.distance<3.636:
		turn(g.player.eye().direction_to(g.entity.main.head.global_position),1.)
		g.player.test_move=Vector2.ZERO
		response+=1
		await physics_frame
		if g.entity.can_stun():
			tap(KEY_E)
			if verbose:stamp("flash")

func shot(key:String)->void:
	if failed:
		return
	var pos:Vector3=Trial.FOOT[key]
	var pt:Vector3=g.night.targets[key]
	await walk(pos.x,pos.z,true,pt)
	await look_at_point(pt,.316)
	lock_look=true
	await look_at_point(pt,.236)
	tap(KEY_Q)
	await wait_for(maxf(.633,g.cooldown+.038))
	if not expect(g.focus_level>.93 and g.focus_data.get("key")==key,"cannot photograph "+key+" "+str(g.focus_data)):
		return
	tap(KEY_E)
	await wait_for(.163)
	lock_look=false
	# Face the way back and let the capacitor top up before crossing the
	# pursuer's path. Use the stationary viewfinder if it is already close.
	if protecting and g.entity.state==g.Entity.Mode.HUNT and g.entity.distance<6.15:
		turn(g.player.eye().direction_to(g.entity.main.head.global_position),1.)
		tap(KEY_Q)
		await wait_for(g.cooldown+.102)
		if g.entity.can_stun():
			tap(KEY_E)
		if g.player.aiming:
			tap(KEY_Q)
	expect(g.night.picked.has(key),"missed "+key)
	stamp("photo "+key+" remaining "+str(snappedf(g.night.remaining,.1)))

func go()->void:
	var salt:=17440
	for param in cmd:
		if param.is_valid_int():
			salt=int(param)
	started=Time.get_ticks_msec()
	g=Game.new()
	g.testing=true
	g.sandbox="night_trip"
	root.add_child(g)
	g.opts=g.Store.DEFAULTS.duplicate(true)
	g.opts.assist="assist" in cmd
	g.store.prefs=g.opts
	g.apply_settings()
	g.night.start(salt)
	await wait_for(.92)
	tap(KEY_E)
	protecting=not "reckless" in cmd
	print("seed ",salt," jobs ",g.night.pairs)
	for i in 3:
		await wait_for(.36)
		tap(KEY_E)
		await wait_for(.26)
		for key in g.night.current():
			await shot(key)
		if failed:return
		await walk(-4.25,-2.117,true,g.TRAY_VIEW)
		await look_at_point(g.TRAY_VIEW)
		if not expect(g.interaction=="trays" and g.night.ready(),"not ready at trays"):
			return
		tap(KEY_E)
		await wait_for(.347)
		trigger(KEY_E,true)
		var band:Vector2=g.develop_band()
		var to:float=g.elapsed+4.25
		while g.develop_value<(band.x+band.y)*.5 and g.elapsed<to and not failed:
			await frame_tick()
		trigger(KEY_E,false)
		expect(g.night.number==i+1,"order not cleared")
		stamp("delivered "+str(i+1))
	await wait_for(.44)
	if expect(g.mode=="night_end" and g.night.success,"failed final"):
		print("NIGHT_WALK_OK ",checks," checks, ",snappedf(walked,.01)," m, ",snappedf(play_time,.01)," s. Defended ",g.night.flashed," times. Score ",g.night.score)
		g.leave()
