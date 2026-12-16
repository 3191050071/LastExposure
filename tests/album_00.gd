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
	var old=preload("res://scripts/film37/original.gd").new()
	g.view.add_child(old)
	g.room.show()
	g.room.sync(g.P.TAPE,0,{},true)
	old.build(g.room)
	old.sit(cam)
	g.room.play(.06,cam,.0,.0,true)
	g.room.groups.veil.hide()
	var grade:=ColorRect.new()
	var layer:=CanvasLayer.new()
	g.view.add_child(layer)
	layer.add_child(grade)
	grade.size=g.view.size
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://shaders/trial_print.gdshader")
	grade.material=mat
	for label in ["official","corrected","missing","test","emptyroom","alone","altered"]:
		mat.set_shader_parameter("shake",1. if label=="test" else .0)
		old.capture("empty" if label=="emptyroom" else label)
		await photograph("zero" if label=="test" else label)
	g.leave()
