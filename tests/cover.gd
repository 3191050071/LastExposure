extends SceneTree
## Square sleeve and reverse for the six-piece score. Native game rendering.
const Game=preload("res://scripts/game.gd")

class Sleeve extends "res://scripts/ui_base.gd":
	var side:="front"
	const CELLS=[
		["留影","Last Exposure","01:12"],
		["底片上的人","Afterimage","01:36"],
		["空椅","The Empty Chair","00:46"],
		["全家福","Homecoming","01:02"],
		["午夜加洗","Night Shift","01:20"],
		["回拨","The Last Coin","01:21"]]
	func _draw()->void:
		var k:=minf(size.x,size.y)/1200.
		var base:=Transform2D(Vector2.RIGHT*k,Vector2.DOWN*k,Vector2.ZERO)
		draw_set_transform_matrix(base)
		if side=="back":
			fill(.0,.0,1200.,1200.,palette(BLACK,.628))
			gradient(Rect2(.0,.0,1200.,1200.),palette(Color("061012"),.881),palette(BLACK,.208),true)
			letter("留影",125.,104.,56,13.,CREAM,heading)
			rule(127.,221.,1087.,221.,palette(GOLD,.738),1.4)
			letter("ORIGINAL SOUNDTRACK",1091.,141.,18,5.38,GOLD,MONO,RIGHT)
			for i in CELLS.size():
				var r:Array=CELLS[i]
				var y:=284.+i*103.
				txt("%02d"%(i+1),133.,y+8.,23,SIGNAL if i==2 else GOLD,MONO)
				letter(r[0],228.,y-2.,32,4.,CREAM,heading)
				letter(r[1],542.,y+6.,23,1.08,PALE,SERIF)
				txt(r[2],1085.,y+6.,23,GOLD,MONO,RIGHT)
				rule(128.,y+72.,1088.,y+72.,palette(PALE,.309),1.08)
			letter("永安照相馆   ·   六首游戏配乐",129.,980.,23,2.197,CREAM,SERIF)
			letter("LAST EXPOSURE     /     STEREO     /     YA – 0917",130.,1042.,16,2.471,PALE)
			aperture(Vector2(1037.,1022.),39.,GOLD,.023)
		else:
			gradient(Rect2(0.,.0,794.,1200.),palette(Color("010909"),.626),palette(BLACK,.0),true)
			gradient(Rect2(.0,784.,1200.,416.),palette(BLACK,.0),palette(BLACK,.948))
			gradient(Rect2(.0,.0,1200.,262.),palette(BLACK,.612),palette(BLACK,.0))
			letter("永安照相馆",115.,113.,23,8.,GOLD,heading)
			rule(327.,132.,461.,132.,palette(GOLD,.732),1.417)
			letter("09  /  17",501.,115.,16,4.,GOLD)
			var y:=356. if side=="front" else 304.
			crop(style_title,Rect2(99.,y,575.,276.),CREAM,true)
			var tr:=Transform2D(-.079,Vector2(638.,y+156.))
			draw_set_transform_matrix(base*tr)
			stamp(Vector2.ZERO,"永安",46.,89.,Color("a72416"))
			draw_set_transform_matrix(base)
			letter("LAST EXPOSURE",126.,y+276.,23,13.,CREAM,SERIF)
			letter("游戏原声",116.,982.,34,9.,CREAM,heading)
			letter("ORIGINAL SOUNDTRACK",120.,1063.,18,6.662,GOLD)
			letter("YA – 0917",1094.,1031.,16,3.,GOLD,MONO,RIGHT)
			letter("STEREO",1094.,1063.,16,3.,PALE,MONO,RIGHT)
		fill(.0,.0,43.,1200.,palette(BLACK,.935))
		for i in 24:
			fill(11.,i*51.+4.,19.,27.,palette(Color("ad9a77"),.237 if i%4!=2 else .414))
			if i%4==2:
				rule(43.,i*51.+17.,71.,i*51.+17.,palette(GOLD,.641),1.38)
		rule(43.,.0,43.,1200.,palette(GOLD,.28))
		stroke(72.,49.,1076.,1103.,palette(GOLD,.266),1.4)

func _initialize()->void:
	run.call_deferred()

func run()->void:
	var g=Game.new()
	g.sandbox="cover"
	g.testing=true
	root.add_child(g)
	g.ui.visible=false
	g.frozen=true
	g.opts.quality=2
	g.opts.resolution=1.
	g.apply_settings()
	var art=Sleeve.new()
	g.add_child(art)
	art.setup(g)
	var lane=g.street
	var cam:Camera3D=g.player.head
	var args=OS.get_cmdline_user_args()
	for style in ["front","back","lane"]:
		if style not in args and "all" not in args:
			continue
		art.side=style
		var street:bool=style!="front"
		if street:
			lane.arrive(lane.Step.KEY)
			lane.shadow_person=1.
			cam.global_position=lane.ROAD_ORIGIN+Vector3(-6.476,1.466,5.307)
			cam.look_at(lane.ROAD_ORIGIN+Vector3(-2.526,2.112,1.188))
			cam.fov=62.
		else:
			g.title_mode=true
			cam.global_position=Vector3(2.581,1.479,4.723)
			cam.look_at(Vector3(5.147,1.563,2.95))
			cam.fov=46.8
		art.queue_redraw()
		for i in 28:
			g.elapsed+=1./60.
			g.film_tick(1./60.)
			if street:
				lane.draw_lane(1./60.,cam,g.rig)
			else:
				g.room.play(1./60.,cam,.0,.0,false)
			await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		image.save_png("res://captures/album_"+style+".png")
		image.save_jpg("res://captures/album_"+style+".jpg",.965)
		print("SLEEVE ",style," ",image.get_size())
	g.leave()
