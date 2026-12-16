extends "res://tests/family_negatives.gd"

func go()->void:
	opts=Array(OS.get_cmdline_user_args())
	g=Main.new()
	g.testing=true
	g.sandbox="party37"
	root.add_child(g)
	g.frozen=true
	g.clean_transients()
	g.ui.hide()
	g.opts.quality=2
	g.opts.resolution=1.
	g.apply_settings()
	g.title_mode=false
	g.room.sync(g.P.STUDIO,0,{},true)
	g.screen_mode("play")
	cam=g.player.head
	cam.cull_mask=1
	g.player.viewmodel.hide()
	g.player.fill.hide()
	var party=preload("res://scripts/film37/birthday.gd").new()
	g.room.add_child(party)
	party.build(g.room)
	party.mount({},true)
	camera(Vector3(2.311,1.609,-1.623),Vector3(2.121,1.167,-5.381),42.)
	g.room.play(.05,cam,0.,.0,true)
	party.tick(2.18,false,true,true)
	await photograph("party")
	camera(Vector3(3.913,1.331,-2.232),Vector3(2.342,.742,-4.966),39.)
	party.tick(.18,true,true,true)
	await photograph("corner")
	camera(Vector3(2.247,2.92,-4.021),Vector3(2.247,.072,-5.079),54.)
	await photograph("floor")
	g.leave()
