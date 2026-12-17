extends "res://tests/pursuit.gd"
## No invisible wall or stun is introduced in the sanctuary. The ghost is
## still the one in the studio, following the actual path into the foyer.
const OBSERVER=Vector3(-3.791,.014,-2.127)
var act

func flee(lag:=false)->void:
	r.start("flight")
	await physics_frame
	act=r.sill
	advance(.641)
	if lag:
		g.player.face(g.entity.main.position+Vector3.UP*1.437)
		advance(.059)
		key(KEY_E)
		verify(g.entity.stun>2.,"Stunned before reaching lab")
	var previous:Vector3=g.entity.main.position
	g.player.place(OBSERVER,act.TARGET)
	advance(.04)
	verify(r.stage=="fragments" and not g.entity.active() and act.active,"Safe the instant we enter")
	verify(not g.sound.pursuit.running and g.entity.state==g.entity.Mode.QUIET,"Disarmed")
	verify(g.entity.main.position.distance_to(previous)<.04 and act.paused_for>1.3,"Wait at real location")
	verify(g.room.gates.lab.block.disabled and g.room.gates.lab.open,"Curtain is passable")

func go()->void:
	await setup_game()
	g.set_process(false)
	g.set_physics_process(false)
	await flee(true)
	if not act.active:g.leave(1);return
	advance(act.paused_for+.28)
	await photo("sill_wait")
	var limit:=0
	var ok:=true
	while act.active and act.arrived<.0 and limit<305:
		var previous:Vector3=g.entity.main.position
		advance(.016)
		if previous.distance_to(g.entity.main.position)>.109:ok=false
		limit+=1
	verify(ok and act.arrived>=.0,"Continuous movement to doorway")
	advance(.386)
	verify(act.touched==2 and act.scene_point.is_finite(),"Two palms in the light")
	for hand in g.entity.main.palms:verify(hand.global_position.z>.058,"No reaching through the doorway")
	await photo("sill_impact")
	key(KEY_ESCAPE)
	var time:float=act.arrived
	advance(9.3)
	verify(time==act.arrived,"Pause freezes handprints")
	key(KEY_ESCAPE)
	key(KEY_Q)
	advance(.748)
	verify(g.player.focused and g.focus_data.get("valid",false),"Focus on the palms")
	await photo("sill_hands")
	key(KEY_E)
	verify(r.journal.has("sill37") and r.prints.has("sill37") and not r.prints.has("fragments"),"Optional separate photo")
	verify(g.preview_label=="现场记录" and r.update_time>2.,"Evidence label and fresh update")
	verify(r.stage=="fragments" and not g.entity.active() and g.saved_sanctuary,"No hunt during photo")
	advance(1.39)
	verify(act.groups.Palm0.position.y<1.29 and act.groups.Palm1.position.y<1.23,"Impressions slide with the wrists")
	await photo("sill_slide")
	advance(1.41)
	verify(not g.entity.main.visible and act.active and g.room.groups.lab_l.scale.x>.94,"Both leaves close")
	await photo("sill_shut")
	advance(1.899)
	verify(r.update_time<=.0,"Ordinary save cannot redisplay an old update")
	verify(not act.active and g.room.groups.lab_l.scale.x<.21 and not act.visible,"Open again")
	verify(g.room.gates.lab.block.disabled and not r.focus_target().is_finite(),"No hidden obstruction or target")
	await photo("sill_empty")
	key(KEY_Q)
	advance(.86)
	key(KEY_E)
	verify(g.preview_label=="随拍" and r.prints.has("shot1"),"Ordinary photo restores normal label")
	reload_stage()
	verify(r.journal.has("sill37") and not act.active and not g.entity.main.visible,"Print kept without replaying the scare")
	await flee()
	advance(act.paused_for+3.354)
	r.activate("trays")
	verify(r.work=="cuts" and not act.active and not g.entity.main.visible,"Tray available immediately")
	key(KEY_ESCAPE)
	await flee()
	g.player.place(Vector3(-3.7,.014,.028),r.DEPART)
	advance(.046)
	verify(not act.active and g.room.gates.lab.block.disabled,"Leaving the lab clears the scare")
	await flee()
	g.title()
	verify(not act.active and not g.entity.main.visible and not r.active,"No scene on title")
	verify(g.store.read_dict("last")==before,"Classic save unchanged")
	print("SAFELIGHT ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)
