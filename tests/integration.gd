extends SceneTree
## A real main scene driven via input events. Each critical interaction uses the
## player's view ray. For long travel the continuous physical test is hunt.gd.
const Game=preload("res://scripts/game.gd")
const Story=preload("res://scripts/story.gd")
const P=Story.Step
const Store=preload("res://scripts/store.gd")
var g
var video:=false
var checks:=0
var failures:=0
var last_shot:=""
var targets:PackedStringArray
var started:int
var counts:Dictionary={}

func _initialize()->void:
	go.call_deferred()

func validate(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error("FAILED "+label+"   ["+str(g.phase)+", "+g.mode+"]")

func keys(code:Key,down:bool)->void:
	var e:=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=down
	g._input(e)

func tap(code:Key)->void:
	keys(code,true)
	keys(code,false)

func button(which:MouseButton,down:bool,xy:=Vector2(800.,450.))->void:
	var event:=InputEventMouseButton.new()
	event.button_index=which
	event.position=g.ui.original*xy
	event.pressed=down
	g._input(event)

func click(which:MouseButton,xy:=Vector2(800.,450.))->void:
	button(which,true,xy)
	button(which,false,xy)

func pad(key:JoyButton,down:bool)->void:
	var e:=InputEventJoypadButton.new()
	e.button_index=key
	e.pressed=down
	g._input(e)

func frames(n:int)->void:
	for i in n:
		await process_frame

func seconds(t:float)->void:
	var to:float=g.elapsed+t
	while g.elapsed<to-.0001:
		await process_frame

func shot(label:String)->void:
	if not video or not ("all" in targets or label in targets):
		return
	last_shot=label
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	var result:=image.save_png("res://captures/play_"+label+".png")
	print("capture ",label," ",image.get_size(),"   ",snappedf(g.playtime,.01)," s")
	validate(result==OK and image.get_size()==root.size,"photo "+label)

func at(pos:Vector3,target:Vector3)->void:
	g.player.test_move=Vector2.ZERO
	g.player.test_run=false
	var p:=pos
	p.y=.011
	g.player.place(p,target)
	await physics_frame
	await frames(3)

func interact(id:String,pos:Vector3,still:="")->void:
	var target:Vector3=g.room.interactive[id].pos
	await at(pos,target)
	if still!="":
		await shot(still)
	validate(g.interaction==id,"interaction "+id+" found "+g.interaction+" p="+str(pos)+" target="+str(target))
	if g.interaction!=id:
		g.activate(id)
	else:
		tap(KEY_E)
	await frames(2)

func read_note(id:String,pos:Vector3,still:="")->void:
	await interact(id,pos)
	validate(g.mode=="info" and g.notes.has(id),id+" collected")
	await seconds(.38)
	if still!="":
		await shot(still)
	tap(KEY_E)
	validate(g.mode=="play","resume from note "+id)

func shoot(pos:Vector3,label:String)->void:
	if g.player.aiming:
		click(MOUSE_BUTTON_RIGHT)
	if g.cooldown>0.:
		await seconds(g.cooldown+.033)
	await at(pos,g.room.target_point())
	click(MOUSE_BUTTON_RIGHT)
	await seconds(2.554 if g.phase==P.MIRROR else .566)
	validate(g.player.aiming and g.focus_level>.93 and g.focus_data.get("valid",false),"focused "+label+" "+str(g.focus_data))
	await shot(label)
	click(MOUSE_BUTTON_LEFT)
	await frames(2)

func wash(ordinal:int)->void:
	if g.player.aiming:
		click(MOUSE_BUTTON_RIGHT)
	await seconds(.357)
	await interact("trays",g.RED_LIGHT,"darkroom" if ordinal==0 else "")
	validate(g.mode=="develop","open bath "+str(ordinal))
	if ordinal==0:
		keys(KEY_SPACE,true)
		await seconds(.21)
		keys(KEY_SPACE,false)
		validate(g.mode=="develop" and g.bath_error!="","too short")
		await seconds(.42)
		button(MOUSE_BUTTON_LEFT,true,Vector2(702.,445.))
		await seconds(3.99)
		button(MOUSE_BUTTON_LEFT,false,Vector2(702.,445.))
		validate(g.mode=="develop" and g.bath_error!="" and not g.bath_hold,"overdeveloped")
		await seconds(.532)
	var band:Vector2=g.develop_band()
	keys(KEY_E,true)
	var until:float=g.elapsed+5.42
	while g.develop_value<(band.x+band.y)*.5 and g.elapsed<until and g.mode=="develop":
		await process_frame
	await shot("wash"+str(ordinal))
	keys(KEY_E,false)
	await seconds(.667)
	validate(g.mode=="photo" and g.photo_id==ordinal,"develop plate "+str(ordinal))
	await shot("print"+str(ordinal))
	tap(KEY_E)
	validate(g.mode=="play","return from plate")
	await frames(2)

func test_saves()->void:
	var loaded=Store.new()
	loaded.setup(g.sandbox)
	validate(loaded.has_save(),"disk checkpoint valid")
	validate(int(loaded.checkpoint.get("phase",-1))==g.phase,"disk stage")
	validate(loaded.checkpoint.exposures==g.exposures,"disk photographs")
	for file in g.exposures:
		var texture:Texture2D=loaded.photo(file)
		validate(texture!=null and texture.get_size().x>96,"JPEG "+file)
		if video and texture!=null:
			var data:=texture.get_image()
			var lo:=1.
			var high:=0.
			for x in 22:
				for y in 16:
					var v:=data.get_pixel(x*data.get_width()/22,y*data.get_height()/16).v
					lo=minf(v,lo)
					high=maxf(v,high)
			validate(high-lo>.16,"JPEG has content")
			validate(absf(texture.get_size().x/texture.get_size().y-1.5)<.01,"JPEG aspect")
	g.restore_session()
	await seconds(.68)
	validate(g.mode=="play","resume after load")

func hunt_scenes()->void:
	validate(g.entity.active(),"first hunt")
	await seconds(.9)
	await shot("confront")
	click(MOUSE_BUTTON_LEFT)
	validate(g.entity.counted==1,"stun without finder")
	await seconds(.16)
	tap(KEY_ESCAPE)
	var at:Vector3=g.entity.main.position
	var charge:float=g.cooldown
	await seconds(.67)
	validate(g.mode=="pause" and g.entity.main.position.is_equal_approx(at) and is_equal_approx(charge,g.cooldown),"pause freezes hunt and charge")
	tap(KEY_ESCAPE)
	await seconds(4.8)
	validate(g.mode=="death","caught once")
	await shot("caught")
	await seconds(1.72)
	await shot("lost")
	g.execute("retry_now")
	await seconds(.758)
	validate(g.mode=="play" and g.entity.active() and g.cooldown<=.0 and g.phase==P.SECOND_BATH,"retry from chase")
	await at(g.RED_LIGHT,g.TRAY_VIEW)
	validate(g.saved_sanctuary and not g.entity.active(),"lab safe")
	await test_saves()
	validate(not g.entity.active() and g.current_zone==1,"escape remembered")

func go()->void:
	started=Time.get_ticks_msec()
	targets=OS.get_cmdline_user_args()
	video=DisplayServer.get_name()!="headless"
	g=Game.new()
	g.testing=true
	g.sandbox="integration_gpu" if video else "integration_headless"
	root.add_child(g)
	g.store.checkpoint={}
	g.store.endings=[]
	g.opts=Store.DEFAULTS.duplicate(true)
	g.store.prefs=g.opts
	g.apply_settings()
	await seconds(.89)
	validate(g.mode=="title" and g.ready_for_input,"initial title")
	await shot("title")
	if video:
		click(MOUSE_BUTTON_LEFT,Vector2(309.,499.))
	else:
		g.execute("new")
	validate(g.mode=="intro","begin")
	await seconds(1.87)
	await shot("intro")
	tap(KEY_E)
	await frames(4)
	validate(g.mode=="play" and g.phase==P.PHONE,"intro skip")
	validate(g.street.active and g.street.step==1,"street entrance")
	await seconds(.81)
	await shot("outside")
	var base:Vector3=g.street.ROAD_ORIGIN
	await at(base+Vector3(2.356,.01,1.994),base+g.street.DOOR_CENTER)
	validate(g.interaction=="street_gate","padlock hotspot")
	tap(KEY_E)
	validate(g.street.step==2,"check padlock")
	tap(KEY_TAB)
	await frames(6)
	validate(g.mode=="street_map","street map")
	await shot("street_map")
	tap(KEY_TAB)
	await at(base+Vector3(6.887,.0,2.472),g.street.interactive.street_bike.pos)
	validate(g.interaction=="street_bike","bike hotspot")
	await shot("bike")
	tap(KEY_E)
	validate(g.street.step==3 and not g.street.groups.StreetKey.visible,"get key")
	await at(base+Vector3(7.21,.0,2.844),base+g.street.GUEST+Vector3.UP*1.34)
	await seconds(.567)
	await shot("stranger")
	await test_saves()
	validate(g.street.active and g.street.step==3,"street key persisted")
	await at(base+Vector3(2.427,.01,2.236),base+g.street.DOOR_CENTER)
	tap(KEY_E)
	await seconds(2.93)
	validate(g.mode=="play" and not g.street.active,"inside")
	await shot("start")
	var prev:float=g.player.yaw
	var mot:=InputEventMouseMotion.new()
	mot.screen_relative=Vector2(177.,22.)
	g._input(mot)
	validate(g.player.yaw<prev,"look through relative mouse input")
	tap(KEY_F)
	validate(g.player.lit,"torch on")
	tap(KEY_F)
	tap(KEY_H)
	tap(KEY_H)
	validate(g.hint_level==1,"hint")
	tap(KEY_H)
	await interact("phone",Vector3(-1.17,0.,4.252),"desk")
	validate(g.mode=="dialogue" and not g.reel,"phone")
	await seconds(1.237)
	await shot("call")
	tap(KEY_E)
	validate(g.line_index==1,"advance line")
	tap(KEY_ESCAPE)
	validate(g.phase==P.CAMERA,"phone finished")
	await interact("camera",Vector3(-2.692,0.,4.28))
	validate(g.player.camera_owned and g.phase==P.PORTRAIT,"camera picked up")
	await seconds(.348)
	await shot("camera")
	await read_note("token_ticket",Vector3(-3.33,.0,5.805),"ticket")
	await at(Vector3(.603,.0,4.922),Vector3(-1.822,1.261,1.928))
	click(MOUSE_BUTTON_RIGHT)
	await seconds(.557)
	click(MOUSE_BUTTON_WHEEL_UP)
	validate(g.player.zoom>0.,"zoom in")
	await frames(3)
	click(MOUSE_BUTTON_LEFT)
	validate(g.snapshots.size()==1 and g.phase==P.PORTRAIT,"personal photo")
	click(MOUSE_BUTTON_RIGHT)
	await seconds(.413)
	await shot("thumb")
	await shoot(Vector3(2.781,0.,3.613),"portrait")
	validate(g.phase==P.FIRST_BATH,"first plate")
	await seconds(1.077)
	await shot("after")
	await test_saves()
	await wash(0)
	validate(g.phase==P.CLOCK,"start clock")
	await interact("clock",Vector3(4.023,0.,1.695),"clock")
	validate(g.mode=="puzzle","clock open")
	tap(KEY_E)
	validate(g.puzzle_error>0.,"clock wrong")
	for i in 3:tap(KEY_DOWN)
	tap(KEY_RIGHT)
	for i in 5:tap(KEY_DOWN)
	await shot("clock_ok")
	tap(KEY_E)
	validate(g.phase==P.STUDIO,"clock solved")
	await seconds(1.339)
	validate(g.room.gates.studio.block.disabled,"curtain fully open")
	await read_note("token_spool",Vector3(-.377,.0,-1.318))
	await at(Vector3(3.69,.0,-3.581),Vector3(5.412,1.28,-3.616))
	await seconds(.521)
	await shot("glass")
	await at(Story.BRASS_X,Story.TARGETS[1])
	await seconds(.259)
	await shot("studio")
	await shoot(Story.BRASS_X,"chair")
	validate(g.phase==P.SECOND_BATH,"second plate")
	await hunt_scenes()
	await wash(1)
	validate(g.phase==P.LOCK,"start copper lock")
	await read_note("index0",Vector3(-4.123,0.,1.514))
	await read_note("index1",Vector3(4.131,0.,-1.261))
	await read_note("index2",Vector3(-.481,.0,-.987))
	await interact("records",Vector3(-.741,.0,-5.312))
	validate(g.mode=="puzzle","copper lock")
	tap(KEY_E)
	validate(g.puzzle_error>0.,"scripted bad code")
	tap(KEY_9)
	tap(KEY_6)
	tap(KEY_2)
	await shot("cabinet")
	tap(KEY_E)
	validate(g.phase==P.TAPE,"lock solved")
	await seconds(1.249)
	await interact("recorder",Vector3(-4.591,.0,-5.963),"reel")
	validate(g.mode=="dialogue" and g.room.recorder_on,"tape")
	await seconds(1.4)
	await shot("tape")
	tap(KEY_ESCAPE)
	await seconds(.421)
	validate(g.phase==P.MIRROR and not g.room.gates.mirror.block.disabled,"mirror closed")
	await at(Vector3(2.486,0.,-3.648),Story.HAND_PRINT)
	g.player.test_move=Vector2(0.,-.21)
	click(MOUSE_BUTTON_RIGHT)
	await seconds(.51)
	validate(g.focus_level<.114,"mirror requires steady stance")
	g.player.test_move=Vector2.ZERO
	click(MOUSE_BUTTON_RIGHT)
	await shoot(Vector3(2.841,0.,-3.596),"handprint")
	await seconds(1.85)
	validate(g.phase==P.HALL and g.room.gates.mirror.block.disabled and g.room.gates.secret.block.disabled,"mirror and hatch")
	await at(Vector3(4.43,.0,-3.6),Vector3(18.12,1.41,-3.583))
	await shot("corridor")
	var wrong:Vector3=g.room.hall_targets[0]
	await at(Vector3(wrong.x,.0,-3.617),wrong)
	click(MOUSE_BUTTON_RIGHT)
	await seconds(.406)
	validate(g.focus_data.get("wrong",false),"false flower detection")
	click(MOUSE_BUTTON_LEFT)
	validate(g.flowers==0 and g.phase==P.HALL,"wrong flower recoverable")
	for j in 3:
		var target:Vector3=g.room.target_point()
		await shoot(Vector3(target.x,0.,-3.55),"flower"+str(j))
		validate(g.flowers==j+1,"flower "+str(j))
		if j==1:
			await test_saves()
			validate(g.flowers==2,"hall saved progress")
	validate(g.phase==P.TUNING,"bedroom open")
	await seconds(1.18)
	await at(Vector3(19.616,.0,-3.655),Vector3(22.85,1.094,-3.482))
	await shot("home")
	await read_note("token_flower",Vector3(20.46,.0,-2.521))
	validate(g.token_count()==3,"all tokens")
	await interact("tv",Vector3(22.31,.0,-3.671))
	validate(g.mode=="puzzle" and g.room.tuning,"tuner")
	await seconds(2.516)
	await shot("feed")
	tap(KEY_E)
	validate(g.puzzle_error>0.,"signal absent")
	tap(KEY_ESCAPE)
	validate(not g.room.tuning and g.mode=="play","cancel tuning")
	await interact("tv",Vector3(22.31,.0,-3.671))
	for i in 5:tap(KEY_UP)
	await seconds(.724)
	await shot("untuned")
	tap(KEY_RIGHT)
	for i in 5:tap(KEY_UP)
	await seconds(.442)
	await shot("tuned")
	tap(KEY_E)
	validate(g.phase==P.TV and not g.room.tuning,"signal locked")
	await shoot(g.TV_FLOOR,"tv")
	validate(g.phase==P.THIRD_BATH and g.entity.active(),"third plate")
	await seconds(.913)
	await shot("last_hunt")
	await test_saves()
	validate(g.entity.active() and g.cooldown<=.0,"repeat hunt with flash")
	await at(g.RED_LIGHT,g.TRAY_VIEW)
	await seconds(.823)
	await wash(2)
	validate(g.phase==P.LAST,"final choice ready")
	tap(KEY_TAB)
	await frames(3)
	validate(g.mode=="album","album opens")
	await shot("album")
	tap(KEY_R)
	await frames(2)
	await shot("notes")
	g.execute("note_tape")
	await frames(4)
	tap(KEY_ESCAPE)
	validate(g.mode=="album" and g.phase==P.LAST and g.page==1,"replay tape in book")
	tap(KEY_R)
	await shot("personal")
	g.execute("shot_0")
	await shot("shot")
	tap(KEY_ESCAPE)
	tap(KEY_R)
	await shot("map")
	tap(KEY_TAB)
	validate(g.mode=="play","album exits")
	await interact("large_camera",Vector3(.814,.0,-1.246),"final_cam")
	validate(g.mode=="end_choice","choose")
	await shot("choice")
	for i in 2:
		g.execute("manual" if i==0 else "expose")
		await seconds(1.24)
		await shot("film"+str(i))
		g.skip_ending()
		await frames(3)
		validate(g.mode=="ending" and i in g.store.endings,"ending "+str(i))
		await shot("end"+str(i))
		g.execute("end_load")
		await seconds(.763)
		await interact("large_camera",Vector3(.814,.0,-1.246))
	g.execute("timer")
	validate(g.phase==P.TIMER,"delayed shutter")
	g.countdown=.099
	await seconds(.279)
	validate(g.phase==P.LAST and g.mode=="play","missed photo")
	await interact("large_camera",Vector3(.814,.0,-1.246))
	g.execute("timer")
	await at(Vector3(1.727,0.,-5.111),g.room.interactive.large_camera.pos)
	validate(g.in_place(),"between chairs")
	await shot("timer")
	g.countdown=.24
	await seconds(.872)
	validate(g.mode=="ending" and g.ending==2,"family")
	g.skip_ending()
	await shot("end2")
	var loaded=Store.new()
	loaded.setup(g.sandbox)
	validate(loaded.endings.size()==3 and loaded.checkpoint.phase==P.LAST,"gallery persists")
	g.execute("end_title")
	await seconds(.83)
	await shot("continue")
	g.execute("collection")
	await shot("gallery")
	g.execute("ending_1")
	validate(g.mode=="ending" and g.replay,"gallery replay")
	g.back()
	validate(g.mode=="gallery","gallery returns")
	g.back()
	g.execute("continue")
	validate(g.phase==P.LAST and g.mode=="play","continue")
	pad(JOY_BUTTON_START,true)
	pad(JOY_BUTTON_START,false)
	validate(g.mode=="pause","controller start")
	g.execute("settings")
	g.choose_settings(2)
	g.set_option("hold")
	g.set_option("assist")
	validate(g.opts.hold and g.player.assist and g.entity.assist,"assist applied")
	tap(KEY_ESCAPE)
	pad(JOY_BUTTON_B,true)
	pad(JOY_BUTTON_B,false)
	button(MOUSE_BUTTON_RIGHT,true)
	await seconds(.36)
	validate(g.player.aiming,"hold aim")
	button(MOUSE_BUTTON_RIGHT,false)
	validate(not g.player.aiming,"release aim")
	print("INTEGRATION ",checks," assertions, ",failures," failures; elapsed ",Time.get_ticks_msec()-started," ms. Last capture ",last_shot)
	g.leave(1 if failures>0 else 0)
