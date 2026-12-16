extends SceneTree
## .\tools\preview.ps1 -Script family_negatives -Size 1440x960 -Shots print
const Main=preload("res://scripts/game.gd")
const Setting=preload("res://scripts/film37/sitting.gd")
var g
var cam:Camera3D
var opts:Array

func _initialize()->void:go.call_deferred()

func photograph(name:String)->void:
	if not "print" in opts and not name in opts:return
	for i in 12:await RenderingServer.frame_post_draw
	var img:Image=g.view.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var file:="r37_"+name+".png"
	img.save_png("res://captures/37_"+name+".png")
	if "print" in opts:assert(img.save_png("res://art/prints/"+file)==OK)
	print("PRINT ",name," ",img.get_size())

func camera(p:Vector3,to:Vector3,angle:float)->void:
	cam.global_position=p
	cam.look_at(to)
	cam.fov=angle

func go()->void:
	opts=Array(OS.get_cmdline_user_args())
	g=Main.new()
	g.testing=true
	g.sandbox="family_negatives"
	root.add_child(g)
	g.frozen=true
	g.clean_transients()
	g.ui.hide()
	g.opts.quality=3
	g.opts.resolution=1.
	g.apply_settings()
	g.title_mode=false
	g.room.sync(g.P.TAPE,0,{},true)
	g.screen_mode("play")
	cam=g.player.head
	cam.cull_mask=33
	g.player.viewmodel.hide()
	g.player.fill.hide()
	camera(Vector3(1.631,1.456,-1.832),Vector3(1.735,1.056,-5.311),42.)
	g.room.play(.06,cam,0.,.0,true)
	g.room.groups.veil.show()
	await photograph("empty")
	g.entity.sitting.show()
	g.room.groups.veil.hide()
	cam.cull_mask=35
	g.entity.sitting.pose(.036,.0,.0)
	await photograph("extra")
	g.entity.sitting.hide()
	cam.cull_mask=33
	var actor=preload("res://scripts/photographer.gd").new()
	g.view.add_child(actor)
	actor.setup(g.room.lib)
	actor.position=Vector3(-4.205,0.,-2.366)
	actor.configure(1,-.281,false)
	camera(Vector3(-3.661,1.684,-.916),Vector3(-4.369,1.352,-2.287),39.)
	g.room.play(.06,cam,0.,.0,true)
	await photograph("back")
	actor.hide()
	g.room.hide()
	var set_piece:=Setting.new()
	g.view.add_child(set_piece)
	set_piece.jasmines(g.room.lib)
	camera(Vector3(-.132,1.583,1.986),Vector3(-.131,1.381,-.176),30.8)
	await photograph("jasmine")
	g.leave()
