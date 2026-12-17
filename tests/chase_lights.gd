extends "res://tests/pursuit.gd"

func look(at:Vector3,name_:String)->void:
	g.player.face(at)
	advance(.062)
	await photo(name_)

func go()->void:
	await setup_game()
	var before_bulbs:Array=[]
	for bulb in g.room.hall_bulbs:
		before_bulbs.append([bulb.emission_enabled,bulb.emission,bulb.emission_energy_multiplier,bulb.albedo_color])
	g.set_process(false)
	g.set_physics_process(false)
	r.start("flight")
	await physics_frame
	var fade=r.chase_lights
	advance(1.037)
	verify(fade.active and fade.studio and fade.projector.visible and fade.route.visible,"Studio backlight and spill")
	await photo("spill")
	await look(Vector3(1.84,.029,.886),"shadow_down")
	await look(g.entity.main.global_position+Vector3.UP*1.56,"scissors_rim")
	place(Vector3(1.804,.016,1.132),Vector3(-3.19,1.26,.734))
	await photo("red_corner")
	place(Vector3(-1.347,.016,.918),Vector3(-3.774,1.184,.0))
	await photo("red_door")
	place(g.RED_LIGHT,g.TRAY_VIEW)
	advance(.03)
	verify(not fade.active and not fade.projector.visible and not fade.route.visible,"Safe lights independent")
	r.start("corridor37")
	await physics_frame
	advance(.94)
	verify(fade.active and not fade.studio and fade.snaps==0 and not fade.route.visible,"No spill down the long hallway")
	await photo("hall_away")
	await look(Vector3(13.13,.1,-3.617),"hall_floor")
	g.player.place(Vector3(10.329,.015,-3.623),Vector3(17.1,1.4,-3.638))
	advance(maxf(.0,g.entity.wait))
	for i in 90:
		if fade.snaps>0:break
		advance(.016)
	verify(fade.snaps==1 and fade.passed==[false,false,false,true],"First fixture sees her")
	key(KEY_ESCAPE)
	var stopped:Array=fade.power.duplicate()
	advance(4.)
	verify(stopped==fade.power,"Pause holds bulb and light")
	key(KEY_ESCAPE)
	advance(.254)
	verify(fade.power[3]>.52 if g.opts.reduced else fade.power[3]<.18,"Gradual dimming in reduced mode")
	await photo("hall_last")
	key(KEY_E)
	verify(g.entity.stun>1.,"Flash can stop her between lights")
	advance(g.entity.stun-.18)
	verify(fade.snaps==1 and fade.power[3]<=.0 and fade.power[2]==1.,"No timers ahead of the actor")
	verify(g.room.hall_bulbs[3].emission_energy_multiplier<.01 and g.room.hall_bulbs[2].emission_energy_multiplier>3.,"Filament follows illumination")
	await photo("hall_halt")
	g.player.place(Vector3(4.357,.012,-3.59),Vector3(11.,1.493,-3.605))
	for k in range(2,5):
		for i in 117:
			if fade.snaps==k:break
			advance(.016)
		verify(fade.snaps==k,"Exactly one click for lamp "+str(k))
		advance(.263)
		await photo("passing_"+str(k))
	verify(fade.passed==[true,true,true,true],"Every lamp in sequence")
	g.player.place(Vector3(-3.649,.017,-5.38),Vector3(-6.204,1.54,-4.38))
	advance(.18)
	await photo("archive_exit")
	verify(g.room.fixtures.secret.light_energy>1.7 and g.room.fixtures.safelight.light_energy>5.,"Side entrance remains lit")
	place(g.RED_LIGHT,g.TRAY_VIEW)
	advance(.064)
	verify(not fade.active and not fade.projector.visible,"Stop before dialogue")
	for i in 4:
		var bulb=g.room.hall_bulbs[i]
		verify(before_bulbs[i]==[bulb.emission_enabled,bulb.emission,bulb.emission_energy_multiplier,bulb.albedo_color],"Restore bulb "+str(i))
	r.start("corridor37")
	advance(.15)
	verify(fade.active and fade.snaps==0 and fade.power==[1.,1.,1.,1.],"Restart has fresh bulbs")
	g.title()
	verify(not fade.active and not fade.route.visible and not fade.projector.visible,"No light leaks in menus")
	print("CHASE_LIGHTS ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)
