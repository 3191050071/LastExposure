extends SceneTree
## Render the two matching plates with the mechanical viewfinder aperture.
## Run with tools/preview.ps1 -Script reference -Shots print -Size 1600x900
const Game=preload("res://scripts/game.gd")

func _initialize()->void:
	shoot.call_deferred()

func shoot()->void:
	var args:=OS.get_cmdline_user_args()
	var g=Game.new()
	g.testing=true
	g.sandbox="proofs"
	root.add_child(g)
	g.frozen=true
	g.clean_transients()
	g.ui.visible=false
	g.opts.quality=2
	g.opts.resolution=1.
	g.apply_settings()
	var lane=g.street
	lane.arrive(lane.Step.KEY)
	g.screen_mode("play")
	g.player.camera_owned=true
	g.player.set_aim(true,true)
	var cam:=g.player.head as Camera3D
	var ghost=g.entity.witness
	for i in 3:
		if i<2:
			cam.global_position=lane.ROAD_ORIGIN+lane.STATIONS[i]+Vector3.UP*g.Player.HEIGHT
			cam.look_at(lane.ROAD_ORIGIN+lane.SUBJECTS[i])
			cam.fov=48.-lane.FOCAL[i]
		else:
			cam.global_position=lane.ROAD_ORIGIN+Vector3(6.471,1.639,6.196)
			cam.look_at(lane.ROAD_ORIGIN+lane.RECEIVER)
			cam.fov=52.
		lane.shadow_person=1. if i==0 else .0
		lane.dawn=.499 if i<2 else .0
		ghost.visible=i==1
		ghost.position=lane.ROAD_ORIGIN+Vector3(8.298,.061,7.5)
		ghost.scale=Vector3.ONE*.919
		ghost.rotation.y=-2.411
		ghost.pose(.0,.0,.0)
		for j in 28:
			g.elapsed+=.016
			g.film_tick(.016)
			lane.draw_lane(.016,cam,g.rig)
			await RenderingServer.frame_post_draw
		var img:Image=g.view.get_texture().get_image()
		if i<2:
			var box:=Rect2i(g.finder_rect())
			assert(img.get_size()==Vector2i(1600,900))
			img=img.get_region(box)
			if "print" in args:
				img.save_png("res://art/prints/memory"+str(i)+".png")
		img.save_png("res://captures/memory"+str(i)+".png")
		print("CONTACT PLATE ",i," ",img.get_size())
	g.leave()
