extends "res://tests/shadow_lab.gd"

func motor_blades(enable:bool)->void:
	for blade in g.room.spins:
		for node:MeshInstance3D in blade[0].find_children("*","MeshInstance3D",true,false):
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if enable else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func go()->void:
	args=OS.get_cmdline_user_args()
	g=Game.new()
	g.testing=true
	g.sandbox="test_blades"
	root.add_child(g)
	Engine.max_fps=0
	samples=149 if "accurate" in args else 90
	RenderingServer.viewport_set_measure_render_time(g.view.get_viewport_rid(),true)
	g.title_mode=false
	g.opts.quality=2
	g.apply_settings()
	g.screen_mode("play")
	g.transition=.0
	g.new_goal=.0
	g.guide_time=.0
	g.lightning_at=500.
	for row in [
		["entry",P.STUDIO,Track.START,Track.START_TARGET],
		["cabinet",P.PHONE,Vector3(-1.02,.01,4.517),Vector3(-1.113,1.083,3.243)],
		["lab",P.LOCK,Vector3(-3.688,.01,-.83),Vector3(-4.352,1.473,-3.176)],
		["studio",P.STUDIO,Vector3(1.71,.01,-2.55),Vector3(1.05,1.274,-5.36)],
		["shelf",P.LAST,Vector3(-4.333,.01,-5.678),Vector3(-4.535,1.05,-6.897)]
	]:
		g.phase=row[1]
		g.room.sync(g.phase,0,{},true)
		g.entity.sync(g.phase)
		g.player.place(row[2],row[3])
		for j in 9:await RenderingServer.frame_post_draw
		g.room.flicker=.0
		motor_blades(true)
		await record(row[0]+"_on")
		motor_blades(false)
		await record(row[0]+"_off")
		freeze(true)
		motor_blades(true)
		var old:=await take(row[0]+"_on")
		motor_blades(false)
		var fused:=await take(row[0]+"_off")
		compare(old,fused)
		freeze(false)
	print("ROTATING_SHADOWS ",failures," views beyond threshold")
	g.title()
	g.leave()
