extends RefCounted
## State shared by the story and the independent darkroom / studio workshops.
## A stage is a recoverable state. Camera poses and in-flight effects are transient.
const Storage=preload("res://scripts/film37/storage.gd")
const LampBoard=preload("res://scripts/film37/projection.gd")
const Props=preload("res://scripts/film37/props.gd")
const Plate=preload("res://scripts/film37/register.gd")
const Story=preload("res://scripts/story.gd")
const P=Story.Step
const GOALS={
	"lamps":["在影棚入口的座机上试灯","椅子和座机的影子各有一条金线。","让每条金线对准幕布上的铜钉，再把三盏灯都关掉。"],
	"shadow":["举起相机，拍下两把椅子中间的人","收起相机时，她只是一道影子。","站在座机旁，右键取景。对准椅子中间的人，等对焦框合上再按左键。"],
	"pair":["回暗房，把两张底片叠在一起","红灯下面的水盘旁，有一对定位销。","从影棚退回前厅，向照相馆西侧的红灯走。在显影台上对齐两张底片的圆孔。"],
	"brass":["从放大机底座拿起发条","相片里不见的东西……掉在哪儿了？","水盘右方，放大机的白色底板上有一枚铜制发条。靠近后按 E 拿取。"],
	"done":["发条回来了","它只认快门声。",""]
}
var g
var active:=false
var stage:=""
var work:=""
var slot:=""
var journal:Dictionary={}
var prints:Dictionary={}
var trial_save:Dictionary={}
var lamps=LampBoard.new()
var plate=Plate.new()
var props:Node3D
var hint:=0
var dropping:=false
var ui_timer:=0.
var last_mode:=""

func prepare()->void:
	if is_instance_valid(props):return
	props=Props.new()
	props.name="Workshops"
	g.room.add_child(props)
	props.start(g.room.lib)
	props.release_unit()
	props.pins()
	props.lamp("easel37",Props.TIMER+Vector3(.0,.29,.143),Color("ffd175"),0.,.72,false)

func load_menu()->void:
	trial_save=g.store.read_dict(Storage.TRIAL)
	panel("roll","continue37" if not trial_save.is_empty() else "light37")

func panel(id:String,first:="")->void:
	work=id
	hint=0
	ui_timer=.0
	g.screen_mode("work",first)
	g.sound.fx("button",-17.3)

func start(first:String,data:Dictionary={},retry:=false,visit:=false)->void:
	if visit and first not in Storage.RETURN_STAGES:return
	g.clean_transients()
	prepare()
	active=true
	g.store.in_lab=true
	slot=Storage.STORY if Storage.Guide.STEPS.has(first) else Storage.TRIAL
	# The explicit entry point owns the destination. Save data cannot choose it.
	if visit:slot=Storage.VISIT
	stage=first
	g.title_mode=false
	g.playtime=float(data.get("seconds",0.))
	g.flowers=0
	g.notes={"token_spool":true,"token_flower":true,"token_ticket":true}
	g.exposures=[]
	g.snapshots=[]
	g.visited={}
	g.one_shots={}
	g.saved_sanctuary=false
	g.entity.attempts=0
	g.store.cache.clear()
	prints=data.get("prints",{}).duplicate()
	journal=data.get("journal",{}).duplicate()
	lamps.reset()
	plate.open("timer")
	if not data.is_empty():
		lamps.restore(data.lamps)
		plate.restore(data.plate)
		if retry:
			if stage=="lamps":lamps.reset()
			if stage=="pair":plate.reset()
		g.player.lit=data.lit
	dropping=false
	before_start(data,retry)
	apply_stage(true)
	var here:=anchor()
	g.player.place(here[0],here[1])
	if not retry and data.has("place") and valid_place(data.place):
		var pt:Array=data.place
		var target:=Vector3(pt[0],pt[1],pt[2])
		var v:=Basis(Vector3.UP,pt[3])*Basis(Vector3.RIGHT,clampf(pt[4],-1.43,1.39))*Vector3.FORWARD
		g.player.place(target,target+Vector3.UP*g.Player.HEIGHT+v)
	g.current_zone=Story.room(g.player.position)
	g.new_goal=8.
	g.transition=.89
	g.hint_level=0
	resume()
	g.teach(g.WELCOME,7.5)
	after_start(data,retry)
	g.sound.acoustics.tick(g,.0)
	if not retry and data.get("work","") in ["lamps","pair"] and stage==data.work:
		enter_work(stage)
	if stage=="done":panel("done","back")
	if data.is_empty():save(false)

func valid_place(_place:Array)->bool:return true

func before_start(_data:Dictionary,_retry:bool)->void:pass

func after_start(_data:Dictionary,_retry:bool)->void:pass

func stop()->void:
	g.sound.acoustics.restore()
	g.store.finish_pending(true)
	g.store.in_lab=false
	g.store.notify_saved=false
	lamps.unmount()
	if is_instance_valid(props):props.hide()
	plate.slip=false
	work=""
	stage=""
	active=false

func restart(retry:bool)->void:
	var previous:Dictionary=g.store.read_dict(slot)
	if previous.is_empty():previous=state()
	start(previous.stage,previous,retry,slot==Storage.VISIT)

func anchor()->Array:
	match stage:
		"lamps":return [Vector3(1.326,.016,-1.167),g.room.interactive.large_camera.pos]
		"shadow":return [Vector3(1.616,.016,-1.705),lamps.TARGET]
		"brass","done":return [Vector3(-3.234,.016,-2.235),Props.TIMER]
	return [g.RED_LIGHT,g.TRAY_VIEW]

func apply_stage(instant:bool)->void:
	g.phase=P.STUDIO
	g.player.camera_owned=true
	g.room.sync(g.phase,0,g.notes,instant)
	g.entity.sync(P.PHONE)
	props.show()
	props.groups.timer.visible=stage=="brass"
	props.groups.timer.position=Props.TIMER
	props.fixtures.easel37.light_energy=0.
	if stage in ["lamps","shadow"]:
		lamps.mount(g.room)
		if stage=="shadow":
			var figure=g.entity.main
			figure.position=lamps.WITNESS
			figure.rotation=Vector3(0.,.0,.0)
			figure.scale=Vector3.ONE
			figure.stagger=.0
			figure.blink=.0
			figure.load_weight=.0
			figure.pose(0.,0.,0.)
	else:
		lamps.unmount()
	g.scene_refresh=4

func state()->Dictionary:
	var p:Vector3=g.player.position
	return {"version":1,"stage":stage,"seconds":g.playtime,"place":[p.x,p.y,p.z,g.player.yaw,g.player.pitch],
		"lit":g.player.lit,"plate":plate.snapshot(),"lamps":lamps.snapshot(),"prints":prints.duplicate(),
		"journal":journal.duplicate(true),"work":work}

func save(feedback:=true)->void:
	if not active or g.entity.active():return
	g.autosave=.0
	var draft:bool=not feedback and g.mode=="work" and not g.stop_requested and not g.frozen
	g.store.record(slot,state(),feedback,draft)

func advance(id:String)->void:
	stage=id
	dropping=stage=="brass"
	g.elapsed_step=.0
	g.new_goal=7.8
	g.hint_level=0
	g.hint_time=.0
	g.interaction=""
	g.focus_data={}
	g.focus_level=.0
	g.player.focused=false
	g.guide_time=0.
	apply_stage(false)
	save()

func resume()->void:
	work=""
	plate.slip=false
	g.screen_mode("play")
	g.player.animate(0.)
	g.interaction=""

func enter_work(id:String)->void:
	g.player.set_aim(false,true)
	g.player.animate(.0)
	g.focus_level=.0
	g.focus_data={}
	g.notice_time=.0
	g.hint_time=.0
	g.guide_time=.0
	g.new_goal=.0
	if id=="lamps":
		lamps.view(g)
		panel(id,"bulb"+str(lamps.channel))
	elif id=="pair":
		g.sound.paper()
		panel(id,"expose")

func chapter()->String:
	return "影棚试片" if stage in ["lamps","shadow"] else "暗房试片"

func objective()->Array:
	return GOALS.get(stage,["","",""])

func hint_text()->String:
	return objective()[clampi(g.hint_level,0,2)]

func prompt_hint()->void:
	if g.mode=="work":
		hint=posmod(hint+1,3)
	elif g.mode=="play":
		g.hint_level=0 if g.hint_time<=0. else g.hint_level+1
		g.hint_time=0. if g.hint_level>2 else 14.
		g.guide_time=0.
		g.new_goal=0.
	g.sound.fx("ui",-17.4)

func task_targets()->Dictionary:
	match stage:
		"lamps":return {"large_camera":"试灯　·　三路开关","chairs":"检查幕布"}
		"shadow":return {"chairs":"查看幕布","large_camera":"查看座机"}
		"pair":return {"trays":"叠印　·　取回发条","base37":"查看放大机"}
		"brass":return {"base37":"拿起十秒发条","trays":"检查水盘"}
	return {}

func point(id:String)->Dictionary:
	if id=="base37":return {"pos":Props.TIMER+Vector3.UP*.081,"r":.362,"reach":2.18}
	return g.room.interactive.get(id,{})

func nearest(eye:Vector3,direction:Vector3)->String:
	var best:=-.03
	var result:=""
	for id in task_targets():
		var info:=point(id)
		if info.is_empty():continue
		var diff:Vector3=info.pos-eye
		var along:=diff.dot(direction)
		if along<=.01 or along>info.reach:continue
		var off:=diff.distance_to(direction*along)
		var score:float=1.-off/(info.r+.049*along)-along*.022
		if score>best and g.room.line_open(eye,info.pos,.285):
			best=score
			result=id
	return result

func focus_target()->Vector3:
	if stage=="shadow":return lamps.TARGET
	return Vector3.INF

func focus_tick(dt:float)->void:
	var player=g.player
	g.focus_data={}
	g.interaction=""
	var eye:Vector3=player.eye()
	var ray:Vector3=player.forward()
	var f:=focus_target()
	var ok:=false
	if not player.aiming:
		g.interaction=nearest(eye,ray)
	elif f.is_finite():
		var diff:=f-eye
		var d:=diff.length()
		var proj:=diff.dot(ray)
		if proj>.0 and diff.distance_to(proj*ray)<.36+d*.089 and g.room.line_open(eye,f,.33):
			ok=player.aim>.51 and d<6.05
			g.focus_data={"valid":ok,"near":d>=6.05,"message":"靠近些"}
	g.focus_level=move_toward(g.focus_level,float(ok),dt*(2.279 if ok else 4.73))
	var closed:bool=ok and g.focus_level>=.973
	if closed and not player.focused:g.sound.fx("focus",-14.,1.02)
	player.focused=closed

func activate(id:String)->void:
	if not task_targets().has(id):return
	match id:
		"large_camera":
			if stage=="lamps":enter_work("lamps")
			else:g.say_notice("没有人站在这儿。把相机举起来试试。",3.)
		"chairs":g.say_notice("只有两把椅子。幕上怎么多了一个人？",3.3)
		"trays":
			if stage=="pair":enter_work("pair")
			else:g.say_notice("听起来，像是落在了水盘右手边。",3.)
		"base37":
			if stage=="brass":
				g.sound.fx("found",-10.1)
				journal.timer=true
				advance("done")
				panel("done","back")
			else:g.say_notice("取回相片里的东西，得先在左边的显影台上叠印。",4.)

func shot()->void:
	if g.mode!="play" or not g.player.camera_owned or g.cooldown>0.:return
	if not g.player.aiming:return
	var good:bool=g.player.focused and g.focus_data.get("valid",false)
	var file:String=g.capture(good)
	g.flash_shot(false)
	if not good:
		g.snapshot(file)
		if focus_target().is_finite():g.say_notice("等对焦框合拢。",1.7)
		return
	prints[stage]=file
	g.preview_tex=g.store.photo(file)
	g.preview_label="试片"
	g.preview_time=3.7
	g.player.set_aim(false)
	if stage=="shadow":
		g.sound.at("creak",lamps.WITNESS,-10.,.61)
		advance("pair")
		g.say_notice("她手里攥着的，是爸爸的发条。",3.7)

func adjust(v:Vector2i)->bool:
	match work:
		"lamps":
			if v.x!=0:
				lamps.channel=posmod(lamps.channel+v.x,3)
				g.ui.chosen="bulb"+str(lamps.channel)
				g.ui.keyboard=true
				g.sound.fx("ui",-16.)
			elif v.y!=0:lamps.touch(g,lamps.channel,-v.y)
			return true
		"pair":
			plate.move(Vector2(v)*plate.STEP)
			plate.release()
			g.sound.fx("lockstep",-23.,1.36)
			return true
	return false

func turn(n:int)->bool:
	if work=="pair":
		plate.rotate(n)
		plate.release()
		g.sound.fx("lockstep",-14.,1.1)
		return true
	if work=="lamps":
		lamps.touch(g,lamps.channel,n)
		return true
	return false

func primary()->bool:
	match work:
		"lamps":action("bulb"+str(lamps.channel))
		"pair":action("expose")
		"done":action("back")
		_:return false
	return true

func action(id:String)->void:
	trial_tools(id)

func trial_tools(id:String)->void:
	if id=="":return
	match work:
		"roll":
			match id:
				"back":g.title()
				"light37":start("lamps")
				"pair37":start("pair")
				"continue37":
					if not trial_save.is_empty():start(trial_save.stage,trial_save)
			return
		"done":
			if id=="back":
				g.title()
				load_menu()
			return
		"lamps":
			if lamps.ready():return
			if id.begins_with("bulb"):lamps.touch(g,int(id.right(1)),0)
			if id.begins_with("left"):lamps.touch(g,int(id.right(1)),-1)
			if id.begins_with("right"):lamps.touch(g,int(id.right(1)),1)
			if id=="reset37":lamps.reset()
		"pair":
			if plate.printed:return
			if id=="reset37":plate.reset()
			if id=="turn_left":turn(-1)
			if id=="turn_right":turn(1)
			if id=="drag":plate.lift(g.ui.pointer)
			if id=="expose":
				if plate.expose():
					g.sound.fx("lever",-11.,.85)
				else:g.sound.fx("button",-16.,.55)
	if id=="hint37":prompt_hint()
	if id=="back":
		g.sound.paper()
		resume()
		save(false)

func work_tick(dt:float)->void:
	ui_timer+=dt
	if work=="lamps":
		g.scene_refresh=3
		if lamps.rise>=1.:
			resume()
			g.player.face(lamps.TARGET)
			g.player.animate(.0)
			advance("shadow")
			g.say_notice("灯全灭了。那道影子却站起来了。",3.8)
			g.teach("右键　取景　　　左键　拍照",6.9)
	if work=="pair":
		var old:float=plate.elapsed
		plate.tick(dt)
		if plate.printed:
			if old<1.07 and plate.elapsed>=1.07:
				g.sound.at("lockstep",Props.TIMER,-5.,.832)
				g.sound.at("tock",Props.TIMER,-10.,.56)
			if plate.elapsed>1.96:
				resume()
				advance("brass")
				g.say_notice("咔哒。相片空了。",3.5)

func gameplay(dt:float)->void:
	if stage=="shadow":
		var shadow=g.entity.main
		shadow.visible=g.player.aim>.473
		if shadow.visible:
			shadow.pose(dt,.0,.0)
			shadow.rotation.y=lerp_angle(shadow.rotation.y,atan2(g.player.position.x-shadow.position.x,g.player.position.z-shadow.position.z),1.-exp(-dt*.65))
	if stage=="brass":
		var t:float=g.elapsed_step if dropping else 1.0
		var height:float=.224*maxf(.0,1.-pow(t/.215,2.))
		if t>.215 and t<.416:height=.041*sin((t-.215)/.201*PI)
		if t>=.215 and t-dt<.215:
			g.sound.at("r37_brass",Props.TIMER,-6.,1.03)
			g.sound.describe("〔 放大机上传来金属碰响 〕",2.8)
		props.groups.timer.position=Props.TIMER+Vector3.UP*height
		props.groups.timer.rotation.y=.283+height*3.1
		props.fixtures.easel37.light_energy=.39+.062*cos(t*3.2)

func light_tick(dt:float)->void:
	if stage in ["lamps","shadow"]:
		lamps.update(g,dt,work=="lamps",stage=="shadow")
