extends "res://tests/second_reel.gd"

func go()->void:
	await setup_game()
	r.start("fragments")
	await physics_frame
	var lab=g.room.gates.lab
	var open:Transform3D=g.room.groups.lab_l.transform
	var nav:=g.room.gate_code() as int
	use("trays",g.RED_LIGHT)
	keys([KEY_Q,KEY_A,KEY_A,KEY_W,KEY_R,KEY_S,KEY_R,KEY_W,KEY_W,KEY_E])
	skip_dialogue()
	var scene=r.threshold
	verify(scene.event=="under37","Available on leaving the tray")
	place(g.RED_LIGHT,scene.DOOR+Vector3.UP*.321)
	key(KEY_TAB)
	tick(2.71)
	verify(not scene.spoken and scene.age<.1,"Do not interrupt reading")
	key(KEY_TAB)
	tick(1.43)
	verify(lab.open and lab.block.disabled and g.room.gate_code()==nav,"Cloth cannot trap the player")
	await photo("hem")
	tick(.94)
	verify(scene.spoken and r.facts.get("heard_under37",false),"Waiting outside")
	verify(scene.groups.Heel0.global_position.z>.18 and scene.groups.Heel1.global_position.z>.18,"Neither shoe crosses the threshold")
	verify(g.sound.caption.contains("洗好了吗"),"Subtitled offstage line")
	verify(g.opts.speech or not scene.voice.playing,"Speech setting respected")
	await photo("under")
	await physics_frame
	await physics_frame
	var talking:bool=scene.voice.playing
	key(KEY_P)
	var saved:float=scene.age
	tick(.66)
	verify(scene.age==saved and g.mode=="pause","Freeze the encounter in pause")
	verify(not talking or scene.voice.stream_paused,"Pause an active line")
	key(KEY_ESCAPE)
	g.player.face(scene.scene_point)
	g.aim(true)
	tick(.96)
	verify(g.player.focused,"Focus on the toes")
	await photo("under_lens")
	g.shutter()
	verify(r.journal.has("under37") and r.prints.has("under37") and not r.prints.has("index37"),"Optional evidence has a separate file")
	tick(1.12)
	verify(g.room.groups.lab_l.transform.is_equal_approx(open) and not scene.visible,"Opens the curtain")
	reload_stage()
	verify(r.stage=="index37" and scene.event=="" and r.journal.has("under37"),"No restart on reload")
	key(KEY_TAB)
	await photo("under_book")
	key(KEY_TAB)
	r.advance("passage37")
	await physics_frame
	var from:=Vector3(6.783,.014,-3.46)
	place(from,g.room.interactive.home.pos)
	var cap:String=g.sound.caption
	for k in 6:
		g.player.position=from+Vector3.RIGHT*k*.647
		g.player.velocity=Vector3.RIGHT*2.447
		g.player.footstep.emit(.77)
		tick(.263)
	verify(not scene.spoken and scene.heel>=3 and g.sound.caption!=cap,"Second pair keeps pace")
	g.player.velocity=Vector3.ZERO
	tick(.518)
	verify(scene.spoken and scene.event=="step37" and scene.scene_point.is_finite(),"One more step when standing still")
	verify(g.sound.caption.contains("你已经停下"),"Caption in the corridor")
	var spot:Vector3=scene.scene_point
	verify(spot.x<g.player.position.x and spot.x>6.43,"Prints on actual path")
	g.player.face(spot)
	tick(.42)
	await photo("foot")
	g.aim(true)
	tick(.93)
	verify(g.player.focused,"Focusable footprints")
	await photo("foot_lens")
	g.shutter()
	verify(r.journal.has("step37") and r.prints.has("step37"),"Keep a photo of the extra step")
	use("home",Vector3(16.871,.015,-3.611))
	verify(not scene.visible and scene.event=="","End at the front door")
	skip_dialogue()
	use("tap",r.Flat.ROOT+Vector3(-2.491,.017,-5.238))
	verify(r.journal.has("washvoice") and r.line_event=="tracewash" and g.lines.size()==5,"Complete the same line at the sink")
	verify(scene.voice.stream==g.sound.get_clip("r37_tracewash"),"Same performance in both rooms")
	var sink=r.apartment.water
	tick(.41)
	verify(r.apartment.groups.Stream.visible and sink.get_shader_parameter("running")>.9,"Water hits the basin")
	await photo("fingers")
	key(KEY_E)
	tick(1.17)
	verify(g.lines[g.line_index][3]=="tracefingers" and sink.get_shader_parameter("ink")>.8,"A child's ink stain appears on the cue")
	await photo("ink")
	tick(5.28)
	verify(sink.get_shader_parameter("ink")==.0 and not r.apartment.groups.Stream.visible,"The hand dissolves and the water stops")
	skip_dialogue()
	reload_stage()
	verify(r.apartment.ink_on_water==.0 and r.apartment.drips==.0,"No ink stain on reload")
	verify(r.journal.has("washvoice") and r.stage=="call37","Recall the voice on the next day")
	r.start("index37")
	place(g.RED_LIGHT,scene.DOOR)
	tick(1.11)
	place(Vector3(-3.792,.012,-.41),scene.DOOR+Vector3.UP)
	verify(not scene.visible and g.room.groups.lab_l.transform.is_equal_approx(open),"Walk out before the voice")
	r.start("passage37")
	place(from,g.room.interactive.home.pos)
	g.player.footstep.emit(.75)
	tick(1.68)
	verify(not scene.spoken,"No extra step after a single footfall")
	await physics_frame
	g.player.test_move=Vector2.UP
	for k in 171:
		await physics_frame
		if g.player.position.x>11.8:break
	g.player.test_move=Vector2.ZERO
	for k in 53:await physics_frame
	tick(.72)
	verify(scene.spoken and scene.steps.size()>=5 and g.player.position.x>11.73,"Footsteps from walking input")
	verify(scene.scene_point.x<g.player.position.x-1.1 and absf(scene.scene_point.z-g.player.position.z)<.27,"Tracks follow the player down the corridor")
	reload_stage()
	verify(scene.event=="step37" and not scene.spoken and scene.steps.is_empty(),"Can retake a missed print on reload")
	g.title()
	verify(not scene.visible and not scene.voice.playing and before==g.store.read_dict("last"),"Clean title and classic slot")
	print("THRESHOLD ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)
