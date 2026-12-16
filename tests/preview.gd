extends SceneTree

const LightRig=preload("res://scripts/lighting.gd")
const Kit=preload("res://scripts/kit.gd")
var path:="res://captures/"
var stage:Node3D
var cam:Camera3D
var light_rig:WorldEnvironment
var shots:Dictionary={}
var args:PackedStringArray

func _initialize() -> void:
	args=OS.get_cmdline_user_args()
	boot.call_deferred()

func boot() -> void:
	Engine.max_fps=90
	stage=Node3D.new()
	root.add_child(stage)
	light_rig=LightRig.new()
	stage.add_child(light_rig)
	light_rig.setup()
	cam=Camera3D.new()
	stage.add_child(cam)
	cam.near=.04
	cam.far=70
	cam.fov=68
	cam.current=true
	if "sample" in args:
		sample()
	else:
		populate()
	await process_frame
	for id in shots:
		if args.size()>0 and not id in args and "all" not in args:
			continue
		var shot:Array=shots[id]
		cam.position=shot[0]
		cam.look_at(shot[1])
		cam.fov=shot[2] if shot.size()>2 else 68.
		for i in 16:
			await process_frame
		await RenderingServer.frame_post_draw
		var img:=root.get_texture().get_image()
		var err:=img.save_png(path+id+".png")
		print("shot ",id,"  ",img.get_size(),"  ",error_string(err),"  ",Engine.get_frames_per_second()," fps, ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," calls")
	await process_frame
	quit()

func sample() -> void:
	var k:=Kit.new()
	stage.add_child(k)
	k.start()
	k.begin("materials")
	k.brick("lime",0,1.55,-2.3,10,3.1,.2,Color("e6deca"))
	k.brick("floor",0,-.11,0,10,.22,6)
	k.brick("enamel",0,.5,-2.16,10,1.,.08,Color("67948c"))
	k.brick("walnut",0,1,-2.08,10,.08,.08)
	k.brick("walnut",-.6,.5,-1,1.5,1,.7)
	k.poster("shop",Vector3(-.6,1.99,-2.02),3.6,.92)
	k.plane("portrait_main",Vector3(2.,1.63,-2.03),Vector3.RIGHT,Vector3.UP*1.26)
	k.poster("price",Vector3(-3.,1.63,-2.03),.92,1.27)
	k.ell("brass",Vector3(-.6,1.29,-1),Vector3.ONE*.29,Color.WHITE,32,16)
	k.cylinder("iron",Vector3(.719,.5,-1),.39,1.,Color.WHITE,24)
	k.tube("leather",Vector3(1.68,0,-.8),Vector3(1.88,1.23,-1),.37,Color("963e33"),32,.27)
	k.box("silk",Vector3(-2,.47,-.76),Vector3(.6,.94,.6),Color("ad2124"))
	k.lamp("lamp",Vector3(-1.4,2.78,-.6),Color("ffbb76"),2.82,5.,true)
	k.lamp("window",Vector3(2.1,2.98,.4),Color("63cff6"),4.74,6.,true,Vector3(1.4,1.7,-2.),50.,2.)
	k.finish()
	shots.sample=[Vector3(.38,1.6,2.95),Vector3(0,1.32,-.96),55.]

func populate() -> void:
	var scene=load("res://scripts/home.gd").new()
	stage.add_child(scene)
	scene.start()
	scene.structure()
	scene.reception()
	scene.darkroom()
	scene.studio()
	scene.archive()
	scene.passage()
	scene.bedroom()
	shots.records=[Vector3(-2.361,1.571,-5.334),Vector3(-5.514,1.15,-6.277),64.]
	shots.tape=[Vector3(-4.719,1.586,-5.83),Vector3(-4.57,1.061,-6.994),63.]
	shots.passage=[Vector3(6.365,1.589,-3.556),Vector3(18.551,1.516,-3.588),67.]
	shots.hall_frame=[Vector3(8.474,1.58,-2.83),Vector3(7.898,1.592,-4.679),61.]
	shots.bedroom=[Vector3(19.039,1.593,-3.625),Vector3(23.907,1.106,-3.575),68.]
	shots.tv=[Vector3(22.407,1.562,-3.867),Vector3(23.81,1.215,-3.599),57.]
	shots.letter=[Vector3(20.511,1.604,-3.531),Vector3(21.903,1.364,-6.606),62.]
	shots.pillow=[Vector3(21.811,1.612,-3.339),Vector3(21.061,.689,-1.273),63.]
	shots.studio=[Vector3(1.726,1.591,-.653),Vector3(1.68,1.212,-4.992),64.]
	shots.chair=[Vector3(1.768,1.591,-2.569),Vector3(1.68,1.12,-5.34),52.]
	shots.boxcam=[Vector3(-1.053,1.616,-3.859),Vector3(.392,1.297,-1.999),55.]
	shots.behind=[Vector3(1.923,1.551,-4.252),Vector3(1.887,1.337,-.299),64.]
	shots.aisle=[Vector3(.743,1.591,-3.547),Vector3(-1.339,1.287,-5.28),61.]
	shots.menustudio=[Vector3(-.084,1.317,-3.173),Vector3(1.232,1.231,-5.651),56.]
	shots.lab=[Vector3(-3.68,1.582,-.235),Vector3(-4.562,1.536,-3.54),69.]
	shots.trays=[Vector3(-4.233,1.588,-2.13),Vector3(-4.238,1.02,-3.273),64.]
	shots.towardlab=[Vector3(-.18,1.612,1.636),Vector3(-3.662,1.651,0),64.]
	print("Meshes ",scene.stat_verts, " vertices  /  ",scene.stat_draws," surfaces")
	cam.cull_mask=1
	shots.entry=[Vector3(1.18,1.585,6.411),Vector3(-1.022,1.273,2.869),64.]
	shots.desk=[Vector3(-1.63,1.571,4.67),Vector3(-1.919,1.144,3.204),64.]
	shots.gallery=[Vector3(1.62,1.614,2.992),Vector3(5.21,1.67,3.749),58.]
	shots.window=[Vector3(.224,1.564,1.184),Vector3(-1.72,1.415,7.16),60.]
	shots.clock=[Vector3(2.009,1.515,3.273),Vector3(3.051,1.74,.162),63.]
	shots.portrait=[Vector3(3.964,1.64,3.175),Vector3(5.092,1.78,3.773),59.]
