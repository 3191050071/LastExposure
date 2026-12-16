extends "res://tests/family_negatives.gd"

func go()->void:
	opts=Array(OS.get_cmdline_user_args())
	g=Main.new()
	g.testing=true
	g.sandbox="interior_art"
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
	var b:=Vector3(30.,.0,27.)
	for i in 3:
		var person=preload("res://scripts/film37/relative.gd").new()
		g.view.add_child(person)
		person.position=b
		var before:=Time.get_ticks_msec()
		person.create_person(g.room.lib,i)
		print("BUILT ",i," ",Time.get_ticks_msec()-before," ms")
		person.lamp("key",Vector3(-.55,1.946,1.1),Color("ffd4a0"),1.3,3.86)
		person.lamp("rim",Vector3(.43,1.871,-.63),Color("72cfee"),1.1,2.67)
		var p:Vector3=b+Vector3(0.,person.shoulder+.164,.0)
		camera(p+Vector3(-.016,.104,1.062),p-Vector3.UP*.194,47.)
		person.pose(2.,cam.global_position,.0,.0)
		await photograph("relative"+str(i))
		camera(p+Vector3(.004,.015,.611),p,36.)
		person.pose(2.,cam.global_position,1.,.0)
		await photograph("look"+str(i))
		camera(p+Vector3(-.401,.129,.588),p,32.)
		person.pose(2.,cam.global_position,.36,.841)
		await photograph("ask"+str(i))
		person.hide()
	g.leave()
