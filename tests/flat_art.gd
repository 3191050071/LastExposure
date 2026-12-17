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
	var home=preload("res://scripts/film37/flat_set.gd").new()
	g.view.add_child(home)
	var durations:=[]
	while not home.prepared:
		var start_time:=Time.get_ticks_msec()
		home.generate_part(g.room.lib,2)
		durations.append(Time.get_ticks_msec()-start_time)
	print("BUILT ",durations," surfaces ",home.stat_draws," verts ",home.stat_verts)
	var b:Vector3=home.ROOT
	var album:bool="album" in opts
	if album:opts.append("print")
	for desc in [
		["firsthome",home.START+Vector3.UP*1.62,home.VIEW,67.],
		["kitchen",Vector3(-4.891,1.612,-1.103),home.BOWL+Vector3.UP*.32,58.],
		["home_sink",Vector3(-2.534,1.639,-4.714),home.FAUCET,54.],
		["basin",Vector3(-2.57,1.661,-5.543),home.FAUCET-Vector3.UP*.156,48.],
		["dinner",Vector3(-2.694,1.644,3.438),home.TABLE+Vector3.UP*.87,49.],
		["carp",Vector3(-3.127,1.484,2.638),home.TABLE+Vector3(.077,.855,.079),38.],
		["flipping",Vector3(-3.127,1.484,2.638),home.TABLE+Vector3(.077,.946,.079),38.],
		["porcelain",Vector3(-3.127,1.484,2.638),home.TABLE+Vector3(.077,.855,.079),38.],
		["home_couch",Vector3(2.321,1.611,.369),home.SOFA+Vector3.UP*.948,52.],
		["home_door",Vector3(1.668,1.624,.363),Vector3(2.423,1.287,-1.381),57.],
		["daughter",Vector3(2.87,1.628,-3.024),Vector3(3.123,1.079,-4.74),54.],
		["home_photo",Vector3(6.061,1.392,1.55),home.MANTEL,35.],
		["mirror",Vector3(4.873,1.624,4.811),Vector3(4.873,1.628,6.683),51.],
		["peel37",Vector3(5.543,1.633,-.124),Vector3(-.2,1.191,6.773),67.],
	]:
		if album and desc[0] not in opts:continue
		camera(b+desc[1],b+desc[2],desc[3])
		cam.cull_mask=3 if desc[0]=="mirror" else 1
		var step:="wash37"
		if desc[0] in ["daughter","home_photo"]:step="seat37"
		if desc[0] in ["mirror","peel37"]:step="escape37"
		if desc[0]=="home_sink":home.drips=1.25
		if desc[0]=="basin":
			home.drips=.0
			home.ink_on_water=3.547
		elif desc[0]=="dinner":home.ink_on_water=.0
		home.tick_room(.11,cam.global_position,{},step,.0,[.0,.0,.0],true)
		if desc[0]=="home_photo":
			home.knock(true)
			home.press_glass(.022,true,false)
		if desc[0]=="flipping":home.alter("fish",.419)
		if desc[0]=="porcelain":home.alter("fish",1.)
		await photograph(desc[0])
	g.leave()
