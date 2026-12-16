extends SceneTree
const Stage=preload("res://scripts/stage.gd")
const P=Stage.P
var g
var failures:=0

func _initialize()->void:
	go.call_deferred()

func shoot(key:String,n:=7)->void:
	if not "all" in OS.get_cmdline_user_args() and not key in OS.get_cmdline_user_args():
		return
	for j in n:
		g.elapsed+=.023
		g.mode_time+=.023
		g.player.animate(.018,not g.title_mode)
		if g.title_mode:
			g.cover_camera()
		g.room.play(.018,g.player.head,g.player.aim,g.entity.fear,not g.title_mode)
		g.film_tick(.018)
		g.ui.queue_redraw()
		await RenderingServer.frame_post_draw
	print(key," ",g.ui.size," ",g.ui.visible_area," ",g.room.interactive.size()," buttons ",g.ui.buttons.size())
	root.get_texture().get_image().save_png("res://captures/"+key+".png")

func go()->void:
	g=Stage.new()
	g.testing=true
	g.sandbox="ui_design"
	root.add_child(g)
	g.setup_stage()
	g.screen_mode("title")
	await shoot("menu",12)
	g.screen_mode("settings")
	g.settings_tab=0
	await shoot("settings")
	g.settings_tab=2
	await shoot("assist")
	g.screen_mode("gallery")
	await shoot("gallery_menu")
	g.title_mode=false
	g.player.place(g.Player.START,g.Player.START_TARGET)
	g.new_goal=4.
	g.screen_mode("play")
	await shoot("game_start")
	g.screen_mode("pause")
	await shoot("pause")
	g.screen_mode("info")
	g.info_key="letter"
	await shoot("letter")
	g.screen_mode("album")
	g.phase=P.LAST
	g.notes=g.Story.NOTES.duplicate(true)
	for i in 4:
		g.page=i
		await shoot("album_"+str(i))
	g.phase=P.CLOCK
	g.screen_mode("puzzle")
	g.dial=[11,40]
	await shoot("dial")
	g.phase=P.LOCK
	g.dial=[1,4,0]
	await shoot("lock")
	g.screen_mode("end_choice")
	await shoot("choice")
	for i in 3:
		g.screen_mode("ending")
		g.ending=i
		g.mode_time=9.
		await shoot("ends_"+str(i))
	g.screen_mode("photo")
	g.photo_id=2
	g.mode_time=1.
	await shoot("postcard")
	g.screen_mode("develop")
	g.phase=P.FIRST_BATH
	g.exposures=[""]
	g.bath_hold=true
	g.bath_wet=1.
	g.develop_value=.621
	await shoot("bath")
	quit()
