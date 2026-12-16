extends "res://tests/family_negatives.gd"

func go()->void:
	opts=Array(OS.get_cmdline_user_args())
	g=Main.new()
	g.testing=true
	g.sandbox="ward_art"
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
	var set37=preload("res://scripts/film37/ward.gd").new()
	g.view.add_child(set37)
	set37.build_ward(g.room.lib,2)
	set37.show()
	set37.play(.022,g,false)
	var b:Vector3=set37.ROOT
	camera(b+Vector3(.0,1.441,7.83),b+set37.VIEW,61.)
	await photograph("ward")
	camera(b+Vector3(-2.749,1.621,-1.128),b+Vector3(-6.402,1.109,-2.411),63.)
	await photograph("room")
	camera(b+Vector3(-4.925,1.56,-2.978),b+Vector3(-6.651,.982,-2.24),43.)
	await photograph("bed")
	camera(b+Vector3(-.61,1.561,-6.044),b+Vector3(3.021,1.284,-8.218),58.)
	await photograph("desk_ward")
	g.leave()
