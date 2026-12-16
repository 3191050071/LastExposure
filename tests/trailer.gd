extends SceneTree
## All photography comes from the playable sets, optics and actor rigs.
## Frame numbers live on a 30 Hz editing timeline, including sound cuts.
const Game=preload("res://scripts/game.gd")
const P=Game.P
const S=Game.Story
const FPS=30
const END=2025
const CUTS=[0,82,168,302,381,464,581,727,820,895,1012,1106,1175,1306,1388,1442,1529,1563,1617,1667,1737,1802,2025]
const PHASES=[P.PHONE,P.PHONE,P.PHONE,P.PHONE,P.PHONE,P.PHONE,P.PORTRAIT,P.FIRST_BATH,P.CLOCK,P.TAPE,P.MIRROR,P.CLOCK,P.HALL,P.TUNING,P.STUDIO,P.SECOND_BATH,P.SECOND_BATH,P.PORTRAIT,P.CLOCK,P.THIRD_BATH,P.PHONE,P.PHONE]
const STILLS=[47,121,231,345,418,548,680,788,871,951,1078,1137,1245,1378,1421,1509,1540,1607,1652,1720,1774,1880]
var g
var cam:Camera3D
var lane
var titling:Leaders
var wet_plate:=""
var dest:="res://captures/reel/"
var args:PackedStringArray
var render:=false

class Leaders extends "res://scripts/ui_base.gd":
	var frame:=0
	var shot:=0
	var ratio:=.0
	var wide:=.0
	func rise(a:float,b:float)->float:
		return smoothstep(a,b,frame)
	func spoken(a:int,b:int,msg:String)->void:
		var alpha:=rise(a,a+5)*(1.-rise(b-5,b))
		if alpha<.001:
			return
		centered(msg,800.,866.,30,palette(WHITE,alpha),heading,2)
	func _draw()->void:
		begin_paint()
		var k:=ratio
		var bars:=60.
		var black:=Color("020303")
		match shot:
			0:
				fill(.0,.0,1600.,900.,palette(black,1.-rise(0,29)+rise(71,82)))
			1:
				fill(.0,.0,1600.,900.,black)
				var a:=rise(83,96)*(1.-rise(148,167))
				letter("这部电话，已经停了十年。",800.,413.,39,7.3+k*3.3,palette(CREAM,a),heading,MID)
				rule(771.,532.,829.,532.,palette(RED,.76*a),2.4)
			2:
				fill(.0,.0,1600.,900.,palette(black,1.-rise(168,187)))
				var a:=rise(190,214)*(1.-rise(266,294))
				gradient(Rect2(.0,483.,1600.,368.),palette(BLACK,0.),palette(BLACK,.521*a))
				letter("北桥巷  ·  十七号",118.,671.,31,6.9,palette(CREAM,a),heading)
				letter("2006     /     09     /     17",121.,738.,18,2.5,palette(GOLD,a))
			4:fill(.0,.0,1600.,900.,palette(black,rise(432,460)))
			5:fill(.0,.0,1600.,900.,palette(black,1.-rise(464,494)))
			6:fill(.0,.0,1600.,900.,palette(black,rise(722,727)))
			7:bars=42.
			14:fill(.0,.0,1600.,900.,palette(black,rise(1425,1433)))
			16:fill(.0,.0,1600.,900.,palette(black,rise(1540,1552)))
			20:fill(.0,.0,1600.,900.,black)
			21:
				gradient(Rect2(.0,.0,1112.,900.),palette(Color("010708"),.836),palette(BLACK,.0),true)
				gradient(Rect2(.0,592.,1600.,308.),palette(BLACK,.0),palette(BLACK,.753))
				var a:=rise(1804,1831)
				letter("永安照相馆",177.,215.,20,8.,palette(GOLD,a),heading)
				rule(351.,232.,446.,232.,palette(GOLD,a*.656),1.3)
				letter("09  /  17",472.,216.,16,3.8,palette(GOLD,a))
				rotate_page(Vector2(422.,423.),.0,.982+k*.054)
				crop(style_title,Rect2(121.,276.,584.,281.),palette(CREAM,a),true)
				rotate_page(Vector2(670.,438.),-.085)
				stamp(Vector2(670.,438.),"永安",43.,87.,Color("9d2719"))
				restore()
				letter("LAST EXPOSURE",178.,574.,22,12.7,palette(CREAM,a),SERIF)
				letter("第一人称恐怖解谜游戏",179.,685.,21,5.3,palette(GOLD,rise(1845,1872)),SERIF)
				fill(.0,.0,1600.,900.,palette(black,1.-rise(1802,1821)+rise(1978,2014)))
		fill(.0,.0,1600.,bars,black)
		fill(.0,900.-bars,1600.,bars,black)
		spoken(62,106,"……宁宁。")
		spoken(571,632,"替我拍一张。")
		spoken(636,716,"看着墙上的白花。")
		spoken(896,996,"宁宁，要是店里电话响了……")
		spoken(996,1045,"千万别信。")
		spoken(1738,1801,"再拍一张。")

func _initialize()->void:
	go.call_deferred()

func track(pos:Vector3,point:Vector3,angle:float,roll:=.0)->void:
	var delta:Vector3=lane.ROAD_ORIGIN if lane.active else Vector3.ZERO
	g.player.position=pos+delta-Vector3.UP*1.588
	cam.global_position=pos+delta
	cam.look_at(point+delta)
	cam.fov=angle
	if roll!=.0:
		cam.rotate_object_local(Vector3.BACK,roll)

func prepare(shot:int)->void:
	g.clean_transients()
	g.title_mode=shot==21
	g.transition=.0
	g.opts.guides=false
	g.phase=PHASES[shot]
	g.flowers=3 if g.phase>P.HALL else 0
	g.notes={}
	g.one_shots={}
	g.exposures=[wet_plate] if shot==7 else []
	g.room.sync(g.phase,g.flowers,g.notes,true)
	g.entity.sync(g.phase)
	g.player.camera_owned=g.phase>=P.PORTRAIT
	g.player.show_camera=shot==6
	g.player.animate(.0,false)
	g.screen_mode("play")
	g.ui.visible=shot in [6,7]
	if shot in [2,3,4]:
		lane.arrive(lane.Step.KEY if shot==4 else lane.Step.FIND)
	if shot==7:
		g.open_bath()
		g.dip("mouse")
	if shot==9:
		g.room.recorder_on=true
	if shot==10 or shot==18:
		g.player.set_aim(true,true)
	if shot==13:
		g.room.tv_dials=[4,2]
		track(Vector3(22.02,1.56,-3.671),S.TARGETS[2],57.)
		g.open_tuner()
	if shot==17:
		g.echoes.bell_time=22.
		g.echoes.change(0)
	if shot==18:
		g.echoes.change(1)
	if shot in [15,16,19]:
		g.entity.main.visible=true
		g.entity.main.load_weight=.0
	print("CAMERA ",shot,"  frame ",CUTS[shot])

func haunt(p:Vector3,dt:float,reach:float,speed:float)->void:
	var actor=g.entity.main
	actor.position=p
	var direction:Vector3=cam.global_position-p
	actor.rotation.y=atan2(direction.x,direction.z)
	actor.pose(dt,clampf(speed*.54,.0,1.),reach)
	g.entity.fear=.416+.452*reach

func animate_shot(shot:int,frame:int,dt:float)->void:
	var start:int=CUTS[shot]
	var u:float=float(frame-start)/float(CUTS[shot+1]-start)
	var s:=smoothstep(.0,1.,u)
	var w:=u*.724+s*.276
	var sec:=float(frame-start)/FPS
	g.elapsed=frame/float(FPS)
	g.mode_time=sec
	titling.frame=frame
	titling.shot=shot
	titling.ratio=u
	match shot:
		0,1:
			var phone:Vector3=g.room.interactive.phone.pos
			g.room.phone_ring=1. if frame<62 else .0
			track(phone+Vector3(.652-.489*w,.355+.074*w,.775-.151*w),phone+Vector3(-.06+.06*w,.027,.0),41.-3.5*w,-.047+.035*w)
		2:
			track(Vector3(-7.51+3.341*w,.417+1.032*w,4.137+1.491*w),Vector3(-1.338+.867*w,2.074-.158*w,.882),57.71+2.3*w)
			lane.shadow_person=smoothstep(.265,.617,w)*(1.-smoothstep(.718,.81,w))
			lane.bolt=smoothstep(.718,.74,w)*(1.-smoothstep(.74,.84,w))*.413
		3:
			track(Vector3(6.335+.903*w,1.173+.31*w,2.526-.432*w),Vector3(7.158+.194*w,.804+.058*w,1.161),47.2-6.3*w,.021-.057*w)
		4:
			lane.gate_raise=smoothstep(.19,.847,u)*.67
			track(Vector3(2.751-.371*w,1.522-.508*s,3.281-2.383*w),Vector3(2.376,1.176-.104*w,.194),58.+7.*w)
		5:
			track(Vector3(1.596-1.836*w,1.578+.016*sin(sec*8.492),6.762-2.123*w),Vector3(-1.059-.497*w,1.773-.527*w,2.157+.836*w),63.-5.6*w)
			g.room.phone_ring=1. if frame<542 else .0
			g.room.listening=frame>556
		6:
			g.player.set_aim(sec>1.823)
			g.player.animate(dt,true)
			var pan:=smoothstep(.12,2.43,sec)
			var eye:=Vector3(1.475+1.218*w,1.604+.012*sin(sec*4.2),4.185-.329*w)
			var target:=S.TARGETS[0]+Vector3(.0,-.462,-3.629)*(1.-pan)
			track(eye,target,65.-17.*smoothstep(.0,1.,g.player.aim))
			g.current_zone=0
			g.focus_tick(dt)
			if frame>=716 and wet_plate.is_empty():
				wet_plate=g.capture(true)
			if frame>=718:
				g.flash=maxf(.0,1.-(frame-718)/6.5)
				g.shut=maxf(.0,1.-(frame-718)/4.)
		7:
			track(Vector3(-4.233,1.588,-2.13),g.TRAY_VIEW,64.)
			g.bath_wet=smoothstep(.019,.134,u)
			g.develop_value=lerpf(.0,g.develop_band().x+.102,minf(1.,sec/2.913))
		8:
			track(Vector3(-3.868-.713*w,1.49-.291*w,-.774-1.384*w),Vector3(-4.662+.247*w,1.973-.462*s,-3.412),61.-7.58*w,.034*w)
		9:
			var p:Vector3=g.room.interactive.recorder.pos
			track(p+Vector3(-.663+.927*w,.418+.299*w,.91-.35*w),p+Vector3(.0,.021,-.076),48.-2.69*w,-.062+.088*w)
		10:
			track(Vector3(2.36+.625*w,1.587-.112*w,-3.281-.312*w),S.HAND_PRINT,43.-3.7*w)
			g.room.palm_progress=smoothstep(.0,.94,u)
			g.entity.haunting(dt)
			if absf(u-.58)<.037:
				g.shock=.421
		11:
			var p:Vector3=g.room.interactive.clock.pos
			g.room.clock_minute=5*floori(lerpf(1.,9.,u))
			track(p+Vector3(-.653+.651*w,-.272+.151*w,1.456-.359*w),p+Vector3(.0,.097,.0),43.6-4.31*w,.0-.117*w)
		12:
			var x:=6.417+w*7.957
			track(Vector3(x,1.515+.031*sin(sec*9.172),-3.538+.219*sin(w*4.83)),Vector3(21.,1.51,-3.54),61.+4.1*w,.013*sin(sec*3.2))
			for j in 8:
				g.room.hall_frames[j].rotation.z=PI*smoothstep(.115+.083*(j/2),.316+.087*(j/2),u)
			g.entity.witness.visible=u<.729
			g.entity.witness.position=Vector3(17.966,.005,-3.595)
			g.entity.witness.rotation.y=-PI*.5
			g.entity.witness.pose(dt,.0,.067)
			if absf(u-.723)<.042:
				g.room.flicker=.871
		13:
			g.mode_time=sec+.486
			g.tune_tick(dt)
			cam.look_at(Vector3(23.702,1.168,-3.453-w*.069))
			cam.fov-=7.17*w
			cam.rotate_object_local(Vector3.BACK,.024*s)
		14:
			track(Vector3(1.693,1.456,-1.69-w*.731),Vector3(1.533,1.211,-5.339),49.-3.*w)
		15:
			track(Vector3(1.707+.09*sin(sec*5.2),1.565+.041*cos(sec*12.2),-2.105+3.74*w),Vector3(1.402,1.364,-5.297+w*5.212),57.52+6.*w,.026*sin(sec*6.8))
			haunt(Vector3(1.063+.51*w,.001,-4.871+4.98*w),dt,.031+.93*s,1.84)
		16:
			track(Vector3(1.628,1.51,1.83+.71*w),Vector3(1.552,1.524,.0),48.-3.*s,.057*u)
			haunt(Vector3(1.563,.011,.177+w*.89),dt,.872,1.71)
			g.flash=maxf(.0,1.-sec*3.74)
		17:
			track(Vector3(-.032+1.367*w,1.557+.042*w,4.166-.267*w),Vector3(2.306,1.447,6.339),56.-6.*w,-.042*w)
			g.echoes.birth=sec+.279
			g.echoes.age=sec
			g.echoes.queue_tick(dt)
		18:
			track(Vector3(-4.497+.292*w,1.486+.089*w,-2.03-.531*w),g.echoes.TRAY+Vector3.UP*(.123+.231*s),47.-6.84*w,.033-.091*w)
			g.echoes.age=sec
			g.echoes.wash_tick(dt)
		19:
			var x:=10.27-w*3.861
			track(Vector3(x,1.563+.044*cos(sec*18.5),-3.536+.047*sin(sec*7.22)),Vector3(x+3.37,1.546,-3.625),63.-9.*w,.037*sin(sec*8.572))
			haunt(Vector3(15.784-w*7.833-u*u*u*.538,.0,-3.582),dt,clampf(.31+u*.919,.0,1.),1.84)
			var strike:Vector3=g.entity.main.head.global_position+g.entity.main.head.global_basis.z*.112
			cam.look_at(strike+Vector3(.0,-.158,.051)*(1.-s))
			cam.rotate_object_local(Vector3.BACK,.037*sin(sec*8.572))
			if frame>=1734:
				g.flash=.81
		20,21:
			g.elapsed=10.41+sec
			g.cover_camera()
			cam.fov=42.549-3.771*w
			if frame>1912 and frame<1931:
				var a:=smoothstep(1912.,1916.,frame)*(1.-smoothstep(1921.,1931.,frame))
				g.title_disturbance=a
				g.room.lib.cache.portrait_main.set_shader_parameter("ruin",a*.972)
				g.room.lib.cache.portrait_main.set_shader_parameter("fear",a*.81)
	if not lane.active:
		g.room.play(dt,cam,g.player.aim,g.entity.fear,not g.title_mode)
	g.film_tick(dt)
	if lane.active:
		lane.draw_lane(dt,cam,g.rig)
	if g.ui.visible:
		g.ui.queue_redraw()
	titling.queue_redraw()

func go()->void:
	args=OS.get_cmdline_user_args()
	render="render" in args
	g=Game.new()
	g.testing=true
	g.sandbox="trailer"
	root.add_child(g)
	g.frozen=true
	cam=g.player.head
	lane=g.street
	g.opts.quality=2
	g.opts.resolution=1.
	g.opts.captions=false
	g.apply_settings()
	Engine.max_fps=0
	titling=Leaders.new()
	g.add_child(titling)
	titling.setup(g)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dest))
	var begun:=Time.get_ticks_msec()
	var count:=0
	var span:=1 if render else 4
	for i in PHASES.size():
		prepare(i)
		var a:int=CUTS[i]
		var b:int=CUTS[i+1]
		var f:=a
		while f<b:
			animate_shot(i,f,span/float(FPS))
			await RenderingServer.frame_post_draw
			var key:int=STILLS[i]
			var still:=f<=key and f+span>key
			if render or still:
				var img:=root.get_texture().get_image()
				if render:
					if img.get_size()!=Vector2i(1920,1080):
						print("Unexpected movie dimensions ",img.get_size())
						g.leave(5)
						return
					var error:=img.save_jpg(dest+"frame_%05d.jpg"%f,.98)
					if error!=OK:
						g.leave(error)
						return
					count+=1
				if still:
					img.save_png("res://captures/cut_%02d.png"%i)
			f+=span
	print("EXPOSED ",count," frames in ",(Time.get_ticks_msec()-begun)/1000.," s")
	g.leave(1 if render and count!=END else 0)
