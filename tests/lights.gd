extends "res://tests/performance.gd"
## Isolate each local shadow map in one reproducible view before tuning its caster mask.
func go()->void:
	args=OS.get_cmdline_user_args()
	samples=144 if "accurate" in args else 63
	g=Game.new()
	g.testing=true
	g.sandbox="test_lights"
	root.add_child(g)
	Engine.max_fps=0
	RenderingServer.viewport_set_measure_render_time(g.view.get_viewport_rid(),true)
	g.title_mode=false
	g.opts.quality=2
	g.apply_settings()
	g.screen_mode("play")
	g.phase=P.STUDIO
	g.exposures=[""]
	g.room.sync(P.STUDIO,0,{},true)
	g.transition=.0
	g.new_goal=.0
	g.guide_time=.0
	g.lightning_at=500.
	g.player.place(Track.START,Track.START_TARGET)
	await record("entry")
	for key in g.room.fixtures.keys():
		var f:Light3D=g.room.fixtures[key]
		if f.visible and f.shadow_enabled:
			f.shadow_enabled=false
			await record("-"+key)
			f.shadow_enabled=true
	for l in g.room.lamps:l.shadow_enabled=false
	await record("no shadows")
	g.room.quality(2)
	await record("entry'")
	g.title()
	g.leave()
