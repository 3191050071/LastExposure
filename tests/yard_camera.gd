extends "res://tests/reel_run.gd"
## Frame the nine panes, check parallax and make the notebook photograph.
const Court=preload("res://scripts/film37/yard_set.gd")

func go()->void:
	await setup_game()
	r.start("rain")
	key(KEY_E)
	key(KEY_ESCAPE)
	var room=Court.new()
	g.view.add_child(room)
	room.setting(g.room.lib)
	g.set_process(false)
	g.set_physics_process(false)
	if g.street.rain_node:
		g.street.rain_node.global_position=room.ROOT-Vector3.BACK*5.897
		g.street.rain_node.scale=Vector3(.403,1.,1.49)
	g.ui.hide()
	for frame in [
		["washgate",Vector3(-1.325,.01,2.91)+g.street.ROAD_ORIGIN,Vector3(-1.766,1.712,7.971)+g.street.ROAD_ORIGIN],
		["washentry",room.ROOT+room.START,room.ROOT+room.VIEW],
		["washleft",room.ROOT+Vector3(-4.417,.02,6.899),room.ROOT+Vector3(-2.833,1.65,1.417)],
		["washwide",room.ROOT+Vector3(-4.353,.02,4.915),room.ROOT+Vector3(.463,2.44,1.244)],
		["washlight",room.ROOT+Vector3(-.311,.02,5.346),room.ROOT+Vector3(.44,1.364,3.611)],
		["washdoor",room.ROOT+Vector3(-1.926,.02,7.331),room.ROOT+Vector3(-2.331,1.44,9.289)]]:
		if frame[0] not in options and "all" not in options:continue
		place(frame[1],frame[2])
		room.update(.05,0,false,g.opts.quality)
		await photo(frame[0])
	for n in [0,-1,1]:
		room.align(n)
		room.update(.05,n,false,g.opts.quality)
		g.player.head.global_position=room.ROOT+room.POSITION
		g.player.head.look_at(room.ROOT+room.AIM)
		g.player.head.fov=49.5
		for i in 3:g.street.present(.051)
		await photo(["washfront","washright","washwest"][n])
	if "print" in options:
		room.groups.Hoist.hide()
		room.groups.CrankPost.hide()
		room.fixtures.shade8.light_energy=.181
		g.player.head.global_position=room.ROOT+Vector3(.0,4.024,4.321)
		g.player.head.look_at(room.ROOT+room.pane_center(5))
		g.player.head.fov=46.31
		for i in 7:await RenderingServer.frame_post_draw
		var photo_:Image=g.view.get_texture().get_image()
		var size:=Vector2i(int(photo_.get_height()*1.32),photo_.get_height())
		photo_=photo_.get_region(Rect2i((photo_.get_size()-size)/2,size))
		photo_.convert(Image.FORMAT_RGB8)
		verify(photo_.save_png("res://art/prints/r37_yard.png")==OK,"Save print")
	room.queue_free()
	print("YARD_CAMERA ",errors," failures")
	g.leave(1 if errors else 0)
