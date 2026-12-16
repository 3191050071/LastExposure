extends "res://tests/family_negatives.gd"

func go()->void:
	opts=Array(OS.get_cmdline_user_args())
	g=Main.new()
	g.testing=true
	g.sandbox="vault_art"
	root.add_child(g)
	g.frozen=true
	g.clean_transients()
	g.ui.hide()
	g.opts.quality=2
	g.opts.resolution=1.
	g.apply_settings()
	g.title_mode=false
	g.room.hide()
	g.screen_mode("play")
	cam=g.player.head
	cam.cull_mask=1
	g.player.viewmodel.hide()
	g.player.fill.hide()
	var set37=preload("res://scripts/film37/vault_set.gd").new()
	g.view.add_child(set37)
	var start_time:=Time.get_ticks_msec()
	set37.construct(g.room.lib,2)
	print("SET ",Time.get_ticks_msec()-start_time," ms ",set37.stat_draws," surfaces ",set37.stat_verts," verts")
	set37.show()
	set37.update_room(.13,g,.0,.0,.0,false)
	var b:Vector3=set37.ROOT
	camera(b+Vector3(.0,1.587,8.084),b+Vector3(-.28,1.47,-.136),62.)
	await photograph("vault")
	camera(b+Vector3(-2.411,1.673,6.974),b+set37.ALARM+Vector3(.0,.203,.0),58.)
	await photograph("alarm")
	camera(b+Vector3(3.74,1.623,2.288),b+set37.CAMERA,58.)
	await photograph("sample")
	camera(b+Vector3(-.45,1.633,3.299),b+Vector3(.04,1.361,-6.237),57.)
	await photograph("stacks")
	camera(b+Vector3(4.237,1.623,-4.739),b+set37.EXIT,59.)
	await photograph("north")
	camera(b+Vector3(3.682,1.599,-1.323),b+Vector3(-.236,1.363,-1.328),48.)
	await photograph("crossing")
	g.leave()
