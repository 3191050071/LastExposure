extends "res://tests/reel_run.gd"
## Step physics and audiovisual clocks together at precise points. The room
## and player are real. Use the continuous walk test for both escape paths.
var mix

func advance(seconds:float)->void:
	for i in ceili(seconds*60.):
		if g.mode=="play":g.entity.tick(1./60.)
		g._process(1./60.)

func go()->void:
	await setup_game()
	r.start("flight")
	await physics_frame
	g.set_process(false)
	g.set_physics_process(false)
	mix=g.sound.pursuit
	verify(mix.running and mix.first and mix.beat==0,"Studio mix armed")
	verify(mix.score("chase",-9.)==-80. and mix.score("rain",-17.)==-17.,"First sound is not the chase score")
	advance(.627)
	verify(mix.blades.playing and mix.cue.contains("剪刀") and mix.direction()=="身后","Scissors behind before any steps")
	verify(not mix.indirect and mix.where.distance_to(g.entity.main.position)<.1,"Direct source in studio")
	await photo("flee")
	# 3D players join the mixer on the next physics frame, even on Dummy.
	await physics_frame
	key(KEY_ESCAPE)
	advance(.24)
	var left:float=mix.next_caption
	verify(g.mode=="pause" and mix.blades.stream_paused,"Pause the metal scrape")
	advance(4.38)
	verify(mix.next_caption==left and mix.beat==0,"Pause keeps timing")
	key(KEY_ESCAPE)
	advance(.28)
	verify(not mix.blades.stream_paused and g.mode=="play","Resume on same sound")
	g.player.face(g.entity.main.position+Vector3.UP*1.41)
	advance(.09)
	verify(mix.direction()=="前方" and g.sound.caption.contains("前方"),"Caption changes side with the listener")
	verify(r.shears.visible and not r.shears.original.visible and r.shears.spread>.39,"Bent fingers and open blades")
	verify(mix.blades.global_position.distance_to(r.shears.to_global(r.shears.RIVET))<.002,"Hinge is the sound source")
	await photo("turnaround")
	advance(.4)
	verify(r.shears.spread<.006,"Close the blades on the sound")
	await photo("snipped")
	key(KEY_E)
	advance(.12)
	verify(g.entity.stun>1. and mix.muted_by_flash and not mix.blades.playing,"Flash interrupts the blades")
	await photo("stunned")
	advance(g.entity.stun+.052)
	verify(not mix.muted_by_flash and mix.blades.playing,"Audible recovery")
	advance(.276)
	verify(mix.beat==1 and mix.skirt.playing and mix.scrape.playing,"Feet and fabric at separate heights")
	verify(mix.skirt.global_position.y>mix.scrape.global_position.y and mix.score("chase",-9.)==-80.,"Score waits until next step")
	advance(.463)
	verify(mix.inhale.playing and mix.cue.contains("吸气"),"Breath reached the listener")
	verify(mix.inhale.global_position.distance_to(g.entity.main.head.global_position)<.06,"Moving close breath follows head")
	await photo("near")
	advance(5.)
	verify(g.mode=="death" and not mix.running and not mix.inhale.playing,"No overlap with retouch")
	verify(not r.shears.visible and r.shears.original.visible,"Restore original right hand before capture")
	r.start("corridor37")
	await physics_frame
	advance(.584)
	verify(mix.running and not mix.first and mix.score("chase",-12.)==-14.,"Longer return journey")
	await photo("reversal")
	place(Vector3(-3.68,.016,1.04),Vector3(1.73,1.652,1.04))
	mix.foot(Vector3(1.5,.0,-2.32))
	verify(mix.indirect and mix.meters>5.7 and mix.where.z>-.37,"Apparent sound enters from the curtain")
	verify(mix.skirt.attenuation_filter_cutoff_hz<3000. and mix.skirt.volume_db<-16.,"Muffle through the opening")
	place(g.RED_LIGHT,g.TRAY_VIEW)
	advance(.032)
	verify(r.stage=="film37" and not mix.running and not mix.skirt.playing,"Leave behind the pursuit")
	g.title()
	verify(not mix.running and mix.score("chase",-12.)==-12.,"Restore classic mix")
	g.sound.scream(Vector3(1.,.0,1.))
	verify(g.sound.caption.contains("底片"),"Classic scream still available")
	print("PURSUIT ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)
