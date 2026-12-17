extends "res://tests/reel_run.gd"
## Advance the captured view to exact instants. Waiting for a screenshot must
## not advance the animation, even on a slow renderer.
var shot

func instant(t:float,name_:="")->void:
	while shot.elapsed<t-.00001:g._process(minf(1./60.,t-shot.elapsed))
	if name_!="":await photo(name_)

func stick(x:float)->void:
	var ev:=InputEventJoypadMotion.new()
	ev.axis=JOY_AXIS_RIGHT_X
	ev.axis_value=x
	ev.device=3
	g._input(ev)

func go()->void:
	await setup_game()
	r.start("flight")
	await physics_frame
	g.set_process(false)
	g.set_physics_process(false)
	for i in 700:
		if g.mode!="play":break
		g.entity.tick(1./60.)
	verify(g.mode=="death","Chase capture")
	if g.mode!="death":g.leave(1);return
	shot=r.retouch
	verify(shot.initiated and g.sound.score_scene=="quiet","Cut the chase score")
	await instant(.109,"grab")
	verify(g.player.head.global_position.distance_to(g.entity.main.head.global_position)>.283,"Face clear of the lens")
	verify(shot.grip_hand.visible!=g.opts.reduced,"Hand enters from the pursuit side except in reduced mode")
	await instant(.144,"blindfold")
	await instant(.461,"wake")
	verify(not shot.grip_hand.visible,"Clear the hand after the blink")
	await instant(1.037,"edge")
	key(KEY_E)
	verify(g.mode=="death","First capture needs the full reveal")
	stick(.88)
	await instant(1.36,"look_right")
	verify(g.last_pad==3 and shot.hand_x>.234 and shot.turn.x>.137,"Use the active right stick")
	stick(.0)
	var mouse:=InputEventMouseMotion.new()
	mouse.screen_relative=Vector2(-191.,41.)
	g._input(mouse)
	verify(shot.hand_x<.163,"Mouse can answer the gesture")
	await instant(2.48,"approach")
	await instant(3.44,"tear")
	await instant(3.977,"snap")
	await instant(4.263,"before_click")
	verify(shot.edge.visible and not shot.contents.visible,"Keep the face until the click")
	await instant(4.634,"bath")
	verify(not shot.edge.visible and shot.contents.visible,"Move to the tray")
	await instant(5.027,"spot")
	verify(shot.spotting.playing,"Brush foley follows the tray cue")
	var brush=shot.brush
	verify(brush.visible and brush.tool.position.y<.004 and brush.tool.position.x>.039,"Dab near the mole")
	await instant(5.438,"start_smile")
	var a:float=brush.tool.position.x
	await instant(5.714,"pencil")
	await instant(6.003,"complete_smile")
	verify(a<-.021 and brush.tool.position.x>.031 and shot.wet_print.get_shader_parameter("stroke")>.991,"Stroke crosses the mouth")
	await instant(6.54,"retry")
	verify(shot.can_retry() and not brush.visible and shot.played,"Hand exits before choosing")
	g.title()
	verify(not shot.initiated and g.sound.score_scene=="" and g.room.visible,"Normal title after death")
	r.start("bell37")
	await physics_frame
	var guard=r.lookout
	var pos:Vector3=guard.actor.global_position+Vector3.BACK*.788
	g.player.place(pos,guard.actor.global_position+Vector3.UP*1.46)
	guard.rush(g)
	verify(g.mode=="death" and r.death_stage=="bell37","Vault capture")
	await instant(.104,"vault_grab")
	await instant(.984,"vault_wake")
	verify(not r.cold_store.visible and g.room.visible and shot.can_retry(),"Skip on second capture")
	key(KEY_E)
	verify(g.mode=="play" and r.in_vault() and g.sound.score_scene=="","Vault retry and ambience")
	verify(not shot.crease.playing and not shot.spotting.playing and not g.sound.voice.playing,"No deferred tear, pencil or whisper over the next attempt")
	verify(shot.original.get_surface_override_material(shot.surface_id)==null,"Restore the chase skin")
	g.title()
	verify(before==g.store.read_dict("last"),"Original story slot intact")
	print("EXPOSURE ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)
