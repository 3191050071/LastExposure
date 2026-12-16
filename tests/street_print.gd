extends SceneTree
## Generate the historical view from the player's optical centre on the mark.
## .\tools\preview.ps1 -Script street_print -Size 1536x864 -Shots print
const Game=preload("res://scripts/game.gd")
const Wheel=preload("res://scripts/film37/street_items.gd")

func _initialize()->void:go.call_deferred()

func go()->void:
	var g=Game.new()
	g.testing=true
	g.sandbox="streetprint"
	root.add_child(g)
	g.opts.quality=2
	g.opts.resolution=1.
	g.apply_settings()
	g.ui.visible=false
	g.frozen=true
	g.street.arrive(g.street.Step.LOCKED)
	g.street.groups.StreetKey.hide()
	g.street.groups.Detour0.hide()
	g.street.groups.Detour1.hide()
	var wh=Wheel.new()
	g.street.add_child(wh)
	wh.create(g.room.lib)
	wh.past(g.room.lib)
	g.street.dawn=.91
	g.street.shadow_person=.0
	var cam:Camera3D=g.player.head
	cam.global_position=g.street.ROAD_ORIGIN+wh.MARK+Vector3.UP*g.Player.HEIGHT
	cam.look_at(g.street.ROAD_ORIGIN+wh.VIEW)
	cam.fov=wh.FOV
	g.player.viewmodel.hide()
	g.player.fill.hide()
	for i in 16:
		g.street.draw_lane(.016,cam,g.rig)
		g.rig.env.fog_density=.014
		g.rig.env.volumetric_fog_density=.018
		await RenderingServer.frame_post_draw
	var image:Image=g.view.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	image.save_png("res://captures/37_lane.png")
	if "print" in OS.get_cmdline_user_args():
		assert(image.save_png("res://art/prints/r37_lane.png")==OK)
	print("OLD STREET ",image.get_size())
	g.leave()
