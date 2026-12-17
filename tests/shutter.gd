extends "res://tests/reel_run.gd"

func go()->void:
	await setup_game()
	r.start("shoes")
	await physics_frame
	g.set_process(false)
	g.set_physics_process(false)
	var parts=g.mechanism
	place(Vector3(2.057,.014,5.483),Vector3(2.057,1.6,.741))
	g.aim(true)
	tick(.919)
	g.shutter()
	verify(parts.armed and parts.shutter.playing and parts.advance.playing and parts.charge.playing,"Button, lever and capacitor run")
	verify(absf(parts.charge.stream.get_length()-g.SHUTTER_DELAY)<.002,"Capacitor spans cooldown")
	verify(parts.distance>.3 and parts.distance<6. and absf(parts.delay-parts.distance*2./343.)<.0001,"Round trip to scenery")
	var lobby:float=parts.distance
	var old:Vector3=parts.bounce.global_position
	var first=parts.shutter.stream
	g.shutter()
	verify(parts.shutter.stream==first and parts.variation==1,"No second exposure while winding")
	g._process(.079)
	verify(parts.delay<.0,"Consume one reflection")
	await physics_frame
	await physics_frame
	verify(parts.bounce.playing,"Spatial click")
	key(KEY_P)
	var t:float=g.cooldown
	tick(3.671)
	verify(g.mode=="pause" and g.cooldown==t and parts.charge.stream_paused,"No phantom charge in pause")
	key(KEY_ESCAPE)
	tick(.205)
	verify(g.mode=="play" and not parts.charge.stream_paused,"Resume capacitor")
	key(KEY_TAB)
	t=g.cooldown
	tick(2.921)
	verify(g.mode=="work" and g.cooldown==t and parts.charge.stream_paused,"Freeze charge while reading")
	key(KEY_TAB)
	for k in 56:
		if g.cooldown<=.105:break
		g._process(.05)
	verify(not parts.relay.playing and parts.armed,"No early relay")
	g._process(.062)
	g._process(.062)
	verify(parts.relay.playing and not parts.armed and g.cooldown==.0,"Ready at zero")
	r.advance("crop")
	place(g.RED_LIGHT,g.TRAY_VIEW)
	g.aim(true)
	tick(.921)
	g.shutter()
	verify(parts.shutter.stream!=first and parts.variation==2,"Another mechanical take")
	verify(not parts.bounce.global_position.is_equal_approx(old) and parts.distance<lobby,"A closer wall in the darkroom")
	print("REFLECTION shop %.3f m  darkroom %.3f m"%[lobby,parts.distance])
	r.advance("flight")
	tick(.041)
	verify(not parts.armed and not parts.charge.playing and not parts.relay.playing,"Chase reset clears the old charge")
	g.shutter()
	verify(parts.armed and parts.shutter.pitch_scale<1. and parts.variation==0,"Defensive burst")
	tick(.15)
	g.caught()
	tick(.144)
	verify(not parts.armed and not parts.charge.playing and not parts.shutter.playing,"Caught mid-shot")
	g.title()
	verify(not parts.armed and not parts.relay.playing and before==g.store.read_dict("last"),"Title leaves the classic slot intact")
	print("SHUTTER ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)
