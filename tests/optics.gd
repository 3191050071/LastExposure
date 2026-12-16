extends SceneTree
const World=preload("res://scripts/world.gd")
const Player=preload("res://scripts/player.gd")
const LightRig=preload("res://scripts/lighting.gd")
const P=preload("res://scripts/story.gd").Step
var scene
var who
var stage
var rig
var timing:=false
var args:PackedStringArray

func _initialize()->void:
	args=OS.get_cmdline_user_args()
	run.call_deferred()

func run()->void:
	Engine.max_fps=170
	stage=Node3D.new()
	root.add_child(stage)
	rig=LightRig.new()
	stage.add_child(rig)
	rig.setup()
	scene=World.new()
	stage.add_child(scene)
	scene.build()
	who=Player.new()
	stage.add_child(who)
	who.setup(scene.lib)
	who.camera_owned=true
	await process_frame
	await physics_frame
	if "perf" in args:
		await measure()
	elif "spirit" in args:
		await ghost_check()
	else:
		await take("held",Player.START,Player.START_TARGET,P.PORTRAIT)
		await take("negative",Vector3(2.971,0.,3.313),Vector3(5.181,1.781,3.803),P.PORTRAIT,true)
		await take("mirror",Vector3(2.52,0.,-3.629),Vector3(5.339,1.229,-3.643),P.STUDIO)
		await take("offset",Vector3(3.12,0.,-2.302),Vector3(5.339,1.784,-3.648),P.STUDIO)
		await take("hall_bloom",Vector3(8.392,0.,-3.82),Vector3(8.226,1.697,-2.541),P.HALL,true)
		await take("tv_signal",Vector3(21.721,0.,-3.844),Vector3(23.671,1.159,-3.48),P.TV,true)
		await take("cloth",Vector3(21.853,.016,-3.492),Vector3(21.159,.811,-1.19),P.THIRD_BATH)
	quit()

func take(id:String,at:Vector3,target:Vector3,step:int,aim:=false)->void:
	if not id in args and "all" not in args and not "spirit" in args:
		return
	who.place(at,target)
	who.set_aim(aim,true)
	scene.sync(step,0,{},true)
	for i in 16:
		who.animate(.031)
		scene.play(.031,who.head,who.aim,0.)
		rig.adapt(i*.031)
		await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	image.save_png("res://captures/"+id+".png")
	print("shot ",id," mirror ",scene.mirror_active,"  ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," calls")

func ghost_check()->void:
	var phantom=load("res://scripts/figure.gd").new()
	stage.add_child(phantom)
	phantom.build(scene.lib)
	phantom.position=Vector3(1.78,.0,-.312)
	for i in 7:
		phantom.pose(.087,.49,.194)
	await take("stalk",Vector3(1.772,0.,2.417),Vector3(1.8,1.278,-.313),P.SECOND_BATH)
	phantom.position=Vector3(3.442,.0,3.776)
	phantom.rotation.y=-PI*.5
	who.toggle_light(true)
	await take("mask",Vector3(2.412,0.,3.742),Vector3(3.417,1.644,3.768),P.SECOND_BATH,true)
	for i in 13:
		phantom.pose(.05,.955,1.)
	await take("attack",Vector3(2.482,.0,3.742),Vector3(3.292,1.508,3.769),P.SECOND_BATH)
	who.toggle_light(true)
	phantom.position=Vector3(13.187,0.,-3.589)
	await take("chase",Vector3(9.661,0.,-3.619),Vector3(13.431,1.216,-3.662),P.THIRD_BATH)
	var echo=load("res://scripts/figure.gd").new()
	stage.add_child(echo)
	echo.build(scene.lib,2,true)
	echo.position=Vector3(1.054,.014,-5.331)
	echo.rotation.y=.18
	echo.pose(.58,0.,0.)
	await take("sitter",Vector3(1.671,.0,-2.616),Vector3(1.076,1.288,-5.383),P.STUDIO,true)

func measure()->void:
	scene.sync(P.STUDIO,0,{},true)
	who.place(Player.START,Player.START_TARGET)
	var levels:=[2,1,0]
	for level in levels:
		scene.quality(level)
		rig.options(level)
		for i in 40:
			scene.play(.016,who.head,0.,.1)
			await process_frame
		var start:=Time.get_ticks_usec()
		var frames:=180
		for i in frames:
			who.animate(.016)
			scene.play(.016,who.head,0.,.1)
			rig.adapt(.016*i)
			await RenderingServer.frame_post_draw
		var length:float=(Time.get_ticks_usec()-start)*.000001
		print("quality ",level,"  ",root.size,"   ",snappedf(frames/length,.1)," fps   ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," calls")
