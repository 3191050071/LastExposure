extends "res://tests/family_negatives.gd"
## Same lens, tripod and view as the first double print. This generates
## display variants only. Never replace the source or a player's captures.
func go()->void:
	opts=Array(OS.get_cmdline_user_args())
	g=Main.new()
	g.testing=true
	g.sandbox="visit_art37"
	root.add_child(g)
	g.frozen=true
	g.clean_transients()
	g.ui.hide()
	g.opts.quality=3
	g.opts.resolution=1.
	g.apply_settings()
	g.title_mode=false
	g.screen_mode("play")
	cam=g.player.head
	cam.cull_mask=35
	g.player.viewmodel.hide()
	g.player.fill.hide()
	camera(Vector3(1.631,1.456,-1.832),Vector3(1.735,1.056,-5.311),42.)
	g.room.play(.06,cam,0.,.0,true)
	g.room.groups.veil.hide()
	g.entity.sitting.hide()
	var witness=g.entity.main
	witness.show()
	witness.plate.set_shader_parameter("print_light",.177)
	for k in 3:
		var angle:float=[-.218,.411,-.718][k]
		var p:Vector3=[Vector3(1.479,.0,-4.715),Vector3(2.022,.0,-3.756),Vector3(1.75,-.425,-2.672)][k]
		witness.position=p
		witness.rotation=Vector3(.0,angle,.0)
		witness.pose(.131,.024,.0,true)
		witness.head.rotation=Vector3([.363,.233,.0][k],-angle*.914,[-.246,.312,-.596][k])
		witness.plate.set_shader_parameter("hunger",.08+k*.296)
		if k==2:
			witness.body.rotation.x=.056
			witness.sleeves[0].rotation.x=-1.249
			witness.elbows[0].rotation.x=-.36
		await photograph("approach"+str(k))
	g.leave()
