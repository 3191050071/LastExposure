extends "res://scripts/film37/performance.gd"
## Chapter three. Starting in the same darkroom, recover four memories, an
## impossible interview and finally a physical object from a photograph.
const Bench=preload("res://scripts/film37/bench.gd")
const Threshold=preload("res://scripts/film37/threshold.gd")
const TapeJoin=preload("res://scripts/film37/tape_join.gd")
const Safelight=preload("res://scripts/film37/safelight.gd")
const DEVICES=["cuts","wheels","splice","reels","pair"]
const GLASS_EYE=Vector3(1.539,1.583,-2.19)
const GLASS_FACE=Vector3(3.87,.0,-3.718)
const TRIPOD_VIEW=Vector3(.33,1.38,-2.143)
var bench=Bench.new()
var splice_box=TapeJoin.new()
var sill
var threshold
var picked:=""
var proof_elapsed:=.0
var trial_turn:=.0
var hidden_mark:=0
var layered:=.0
var vanish:=.0
var confirm_wait:=.0

func before_start(data:Dictionary,retry:bool)->void:
	super.before_start(data,retry)
	if not story():return
	bench.init(g,facts,stage if retry else "")
	if retry and stage=="reverse":plate.reset()
	proof_elapsed=.0
	confirm_wait=.0
	vanish=.0
	trial_turn=.0
	picked=""
	if stage=="splice" and bench.layer>=4 and (retry or data.get("work","")!="separated"):bench.layer=3

func state()->Dictionary:
	if story() and Guide.chapter(stage)>=3:bench.snapshot(facts)
	if work=="align37":splice_box.snapshot(self)
	return super.state()

func stop()->void:
	if is_instance_valid(sill):sill.clear(g)
	splice_box.stop(self)
	if is_instance_valid(threshold):threshold.reset(g)
	bench.stop()
	super.stop()

func after_start(data:Dictionary,retry:bool)->void:
	super.after_start(data,retry)
	if not story() or retry:return
	var id:String=data.get("work","")
	if id=="align37" and splice_box.available(self):
		book(1)
		splice_box.open(self)
	if id=="separated" and stage=="splice" and bench.layer>0:
		panel("separated","take")
		voice(Bench.RECORDS[bench.layer-1])
	if id!="" and id in DEVICES and id==work_for_stage():
		if id=="pair":enter_work(id)
		else:station(id)

func work_for_stage()->String:
	match stage:
		"fragments":return "cuts"
		"index37":return "wheels"
		"splice","reels":return stage
		"reverse":return "pair"
	return super.work_for_stage()

func anchor()->Array:
	match stage:
		"index37":return [Vector3(1.46,.014,-1.145),point("index2").pos]
		"splice","reels":return [Vector3(-4.114,.013,-5.532),point("board" if stage=="splice" else "recorder").pos]
		"reverse":return [g.RED_LIGHT,g.TRAY_VIEW]
		"release37":return [Vector3(-3.301,.012,-2.038),Props.TIMER]
		"dryrun":return [Vector3(1.327,.013,-1.357),point("large_camera").pos]
		"glass37":return [Vector3(3.418,.014,-3.637),point("mirror").pos]
		"passage37":return [Vector3(6.29,.014,-3.6),point("home").pos]
	return super.anchor()

func world_phase()->int:
	match stage:
		"fragments":return P.SECOND_BATH
		"index37":return P.LOCK
		"passage37":return P.HALL
	return P.TAPE

func show_archive(instant:bool)->void:
	g.phase=world_phase()
	g.room.sync(g.phase,0,g.notes,instant)
	if stage in ["reverse","release37","dryrun","glass37"]:
		g.room.set_gate("secret",true,instant)
		if instant:g.room.update_nav()
	g.room.groups.echo_portrait.hide()

func prepare_sill()->void:
	if is_instance_valid(sill):return
	sill=Safelight.new()
	g.room.add_child(sill)
	sill.make(g)

# The operator takes 1.114 s to connect. Build one hidden prop at a time
# while the switchboard covers the room. Direct restores still build on demand.
func prepare_return()->void:
	if timeout<.112:return
	if not is_instance_valid(shears):prepare_shears()
	elif timeout>=.318 and not is_instance_valid(sill):prepare_sill()
	elif timeout>=.536 and not is_instance_valid(retouch):prepare_sitting()
	elif timeout>=.764 and lamps.material==null:lamps.prepare(g.room)

func apply_stage(instant:bool)->void:
	if is_instance_valid(sill):sill.clear(g)
	super.apply_stage(instant)
	if story() and stage in ["lights37","apparition","flight"]:prepare_sill()
	if not story() or Guide.chapter(stage)<3:return
	if not is_instance_valid(threshold) and stage in ["fragments","index37","passage37"]:
		threshold=Threshold.new()
		g.room.add_child(threshold)
		threshold.build(g)
	if is_instance_valid(threshold):threshold.arm(self)
	show_archive(instant)
	g.saved_sanctuary=true
	props.groups.timer.visible=stage=="release37"
	props.groups.timer.position=Props.TIMER
	props.fixtures.easel37.light_energy=.417 if stage=="release37" else .0
	g.room.recorder_on=false
	bench.stop()
	g.entity.sitting.hide()
	if stage=="splice":
		g.entity.sitting.visible=true
	if stage=="passage37":
		for node in g.room.hall_faces+g.room.hall_bad:node.hide()
		g.room.set_gate("mirror",false,true)
		g.room.update_nav()
	if stage=="reels" and not instant:g.sound.at("motor",point("recorder").pos,-11.)
	if stage=="release37":dropping=not instant

func task_targets()->Dictionary:
	if not story():return super.task_targets()
	var tasks:=super.task_targets()
	if stage in ["index37","fragments","splice","reels"]:
		for id in ["index0","index1","index2"]:tasks[id]="查阅底片索引"
	match stage:
		"fragments":tasks["trays"]="透光台　·　检查残片"
		"index37":tasks["records"]="档案室　·　柜号锁"
		"splice","reels":
			tasks["board"]="分离合成照片" if stage=="splice" else "再看一眼空椅"
			tasks["recorder"]="播放采访录音"
		"reverse":tasks["trays"]="校准底片　·　分离发条"
		"release37":
			tasks["base37"]="取走十秒发条"
			tasks["trays"]="再看一眼原底"
		"dryrun":tasks["large_camera"]="给老座机装发条　·　试拍"
		"glass37":tasks["mirror"]="打开镜门"
		"passage37":tasks["home"]="回家"
	return tasks

func focus_target()->Vector3:
	if is_instance_valid(sill) and sill.scene_point.is_finite():return sill.scene_point
	if is_instance_valid(threshold) and threshold.scene_point.is_finite():return threshold.scene_point
	return super.focus_target()

func result()->void:
	if is_instance_valid(sill) and sill.scene_point.is_finite():
		sill.take(self)
		return
	if is_instance_valid(threshold) and threshold.scene_point.is_finite():
		threshold.take(self)
		return
	super.result()

func goal_point()->Vector3:
	var key:String={"fragments":"trays","index37":"records","splice":"board","reels":"recorder","reverse":"trays","release37":"base37","dryrun":"large_camera","glass37":"mirror","passage37":"home"}.get(stage,"")
	if stage=="index37" and g.hint_level>0:
		for id in ["index2","index0","index1"]:
			if not journal.has(id):key=id;break
	if key!="":return point(key).get("pos",g.TRAY_VIEW)
	return super.goal_point()

func activate(id:String)->void:
	if not story():
		super.activate(id)
		return
	if not task_targets().has(id):return
	match id:
		"trays":
			if stage=="fragments":station("cuts")
			elif stage=="reverse":enter_work("pair")
			elif stage=="release37":g.say_notice("相纸上只剩下一个圆印子。",3.)
			else:super.activate(id)
		"index0","index1","index2":
			add(id)
			picked=id
			show_work("card37")
		"records":
			if stage=="index37":station("wheels")
		"board":
			if stage=="splice":station("splice")
			else:g.say_notice("拆到最后，椅子底下只剩两条胶带。",2.67)
		"recorder":
			if stage=="reels":station("reels")
			else:g.say_notice("录音带压在上面的合成照背后。",3.53)
		"base37":
			if stage=="release37":
				g.sound.fx("r37_brass",-6.,1.2)
				add("clockwork")
				advance("dryrun")
				play_event("clockwork","go_studio")
		"large_camera":
			if stage=="dryrun":start_proof()
			else:super.activate(id)
		_:super.activate(id)

func station(id:String)->void:
	if is_instance_valid(sill):sill.clear(g)
	bench.progress=.0
	bench.placing=false
	bench.age=.0
	proof_elapsed=.0
	confirm_wait=.0
	show_work(id)
	g.ui.chosen="try37"
	if id=="cuts" and not "cut37" in journal:voice("arcstart")
	if id=="reels":preview_sound()
	if id=="splice":g.sound.fx("lift",-16.,1.071)

func preview_sound()->void:
	bench.sample(g)
	g.scene_refresh=3
	warning_time=.0

func after_words(id:String)->void:
	match id:
		"open_lock":
			advance("index37")
			g.sound.at("lockstep",point("records").pos,-9.,.926)
			g.teach("索引卡分散在前厅和影棚。记住三个柜号的个位。",7.)
		"listen":
			advance("reels")
			g.sound.describe("〔 磁带从照片后掉了下来 〕",3.)
		"unwind":
			g.room.recorder_on=false
			g.entity.main.hide()
			g.sound.fx("r37_shear0",-12.,1.17)
			play_event("operation","shortcut")
		"shortcut":
			plate.open("timer")
			advance("reverse")
			g.sound.at("creak",Vector3(-6.229,1.33,-4.),-8.,.66)
			g.say_notice("档案室的侧门开了。红灯在门后。",4.7)
			if splice_box.pending(self):g.teach("调查手册　·　声音回放　　X　比对磁带",8.)
		"go_studio":g.say_notice("十秒。从前爸爸总是来不及跑进来。",4.1)
		"exit_proof":
			g.player.place(Vector3(1.521,.017,-2.688),point("mirror").pos)
			g.current_zone=2
			advance("glass37")
			g.room.flicker=.356
			g.sound.at("glass",point("mirror").pos,-13.,.76)
			g.say_notice("镜子后面多了一道门。",3.4)
		_:super.after_words(id)

func next_line(skip:bool)->void:
	var was:String=line_event
	super.next_line(skip)
	if was=="questions" and g.mode=="dialogue" and not replaying and after_speech=="unwind":
		if g.line_index==2:
			g.room.recorder_on=false
			g.sound.fx("tape_on",-12.,.506)
		if g.line_index==3:
			g.sound.at("knock",g.player.position+g.player.head.global_basis.z*1.49+Vector3.UP,-8.4,.81)
			g.room.flicker=.152
			g.shock=.063 if g.opts.reduced else .227

func start_proof()->void:
	show_work("proof37")
	proof_elapsed=.0
	trial_turn=.0
	g.player.viewmodel.hide()
	g.player.fill.hide()
	g.player.torch.hide()
	var actor=g.entity.main
	actor.position=GLASS_FACE
	actor.rotation=Vector3(.0,-2.736,.0)
	actor.visible=true
	actor.scale=Vector3.ONE
	actor.stagger=.0
	actor.blink=.0
	actor.load_weight=.0
	actor.pose(.0,.0,.0,true)
	g.player.head.global_position=GLASS_EYE
	g.player.head.look_at(GLASS_FACE+Vector3.UP*1.29)
	g.player.head.fov=55.
	g.scene_refresh=4
	g.sound.fx("lever",-9.,.781)

func proof_tick(dt:float)->void:
	var old:=proof_elapsed
	proof_elapsed+=dt
	g.scene_refresh=3
	var t:=proof_elapsed
	if floori(old)<floori(t) and t<10.:
		g.sound.at("tock" if int(t)%2==0 else "tick",TRIPOD_VIEW,-9.,1.172)
	if old<10. and t>=10.:
		g.sound.at("r37_release0",TRIPOD_VIEW,-4.,.906)
		g.flash=.327 if g.opts.reduced else .72
		g.shock=.059 if g.opts.reduced else .236
	var actor=g.entity.main
	actor.pose(dt,.0,.0,true)
	var vec:Vector3=TRIPOD_VIEW-actor.position
	trial_turn=smoothstep(10.077,10.616,t)
	actor.rotation.y=lerp_angle(-2.736,atan2(vec.x,vec.z),smoothstep(10.282,11.036,t))
	actor.head.rotation.y=1.29*sin(trial_turn*PI)
	actor.head.rotation.z=-.274+.513*trial_turn
	g.player.head.fov=55.-13.*smoothstep(8.67,11.51,t)
	if old<11.21 and t>=11.21:
		prints.dryrun=g.capture(true)
	if t>=11.97:end_proof()

func end_proof()->void:
	g.entity.main.hide()
	resume()
	g.player.animate(.0)
	proof_elapsed=.0
	add("pivot")
	play_event("pivot","exit_proof")

func work_tick(dt:float)->void:
	super.work_tick(dt)
	if not story():return
	if work=="switchboard":prepare_return();return
	if work=="align37":splice_box.tick(self,dt);return
	if work=="proof37":proof_tick(dt);return
	if work not in DEVICES:return
	bench.tick(dt)
	if work=="reels":
		g.scene_refresh=3
		g.room.recorder_on=bench.spinning
		if confirm_wait>0.:
			confirm_wait+=dt
			if confirm_wait>.679:
				confirm_wait=.0
				bench.stop()
				play_event("tape37","unwind")
	if work=="splice" and bench.placing:
		bench.progress+=dt
		if bench.progress>=.434:
			var id:String=bench.complete()
			add(id)
			panel("separated","take")
			voice(id)
			save(false)
	if work=="pair":
		var old:float=plate.elapsed
		plate.tick(dt)
		if plate.printed:
			if old<1.07 and plate.elapsed>=1.07:
				g.sound.at("lockstep",Props.TIMER,-5.,.832)
				g.sound.at("tock",Props.TIMER,-10.,.56)
			if plate.elapsed>1.96:
				resume()
				advance("release37")
				g.say_notice("咔哒。相片空了。",3.5)

func survived()->void:
	# Keep the pursuer's last position before stage setup disarms the figure.
	if stage!="flight" or not g.entity.main.visible:
		super.survived()
		return
	var origin:Vector3=g.entity.main.position
	var lag:float=maxf(.0,maxf(g.entity.wait,g.entity.stun))
	g.entity.main.hide()
	super.survived()
	sill.enter(g,origin,lag)

func gameplay(dt:float)->void:
	super.gameplay(dt)
	if is_instance_valid(sill) and sill.active:sill.step(self,dt)
	if is_instance_valid(threshold):threshold.step(self,dt)
	if stage=="release37":
		var t:float=g.elapsed_step if dropping else 1.
		var height:float=.22*maxf(.0,1.-pow(t/.235,2.))
		if t>.235 and t<.471:height=.039*sin((t-.235)/.236*PI)
		if t>=.235 and t-dt<.235:
			g.sound.at("r37_brass",Props.TIMER,-5.7,.935)
			g.sound.describe("〔 放大机上传来铜器碰响 〕",3.1)
		props.groups.timer.position=Props.TIMER+Vector3.UP*height
		props.groups.timer.rotation.y=.19+height*3.31
		props.fixtures.easel37.light_energy=.48+.11*sin(t*4.12)
	if stage=="reels" and not facts.has("tempo"):
		if g.current_zone==3 and g.elapsed_step>.98:
			facts.tempo=true
			g.sound.at("r37_tap",point("recorder").pos,-11.,.85)

func light_tick(dt:float)->void:
	super.light_tick(dt)
	if not story():return
	if is_instance_valid(sill) and sill.active:sill.lights(g)
	if is_instance_valid(threshold):threshold.lights(g)
	if stage in ["reels","splice"]:
		var lx=g.room.fixtures
		lx.tape_light.light_energy=1.21 if stage=="splice" else 2.48+.28*sin(5.687*sim_time)
		lx.records_key.light_energy=2.427 if stage=="splice" else .867
	if work=="proof37":
		g.room.fixtures.mirror_glow.light_energy=.83+trial_turn*.519
		g.room.fixtures.studio_fill.light_energy=.52
		g.room.fixtures.studio_key.light_energy=3.06

func adjust(v:Vector2i)->bool:
	if work=="align37":
		if v.y:splice_box.listen(self,"call" if v.y<0 else "tape")
		else:splice_box.shuttle(self,v.x)
		return true
	if work=="pair":return super.adjust(v)
	if work not in DEVICES:return super.adjust(v)
	if bench.placing or confirm_wait>0.:return true
	warning_time=.0
	match work:
		"cuts":
			bench.move_cut(v)
			g.sound.paper()
		"wheels":
			bench.dial(v)
			g.sound.fx("lockstep",-13.,.893+.082*bench.pin)
		"splice":
			bench.set_piece(bench.loc+v)
			g.sound.fx("focus" if bench.aligned_layer() else "lockstep",-15.,.894)
		"reels":
			bench.detent(v)
			if v.y:preview_sound()
			else:g.sound.fx("lockstep",-13.,.87)
	return true

func turn(n:int)->bool:
	match work:
		"align37":splice_box.switch(self,n)
		"cuts":
			bench.index=posmod(bench.index+n,3)
			g.sound.fx("ui",-17.)
		"wheels":adjust(Vector2i(0,-n))
		"splice":
			if not bench.placing:
				bench.walk_source(n)
				g.sound.paper()
				warning_time=.0
		"reels":adjust(Vector2i(0,n))
		_:return super.turn(n)
	return true

func primary()->bool:
	if work=="align37":splice_box.attempt(self);return true
	if work in ["card37","separated"]:action("take")
	elif work in ["proof37","cuts","wheels","splice","reels"]:action("try37")
	else:return super.primary()
	return true

func attempt()->void:
	match work:
		"cuts":
			if bench.first_error()>=0:
				warn("画面没接上。检查片边方向和接缝上的墨迹。")
			else:
				add("cut37")
				g.sound.fx("dip",-12.,1.37)
				speak(["arcdoor","arcbird"],"open_lock")
		"wheels":
			if bench.digits!=Bench.SLOTS:
				warn("锁芯没动。燕子、茉莉、金鱼，取三个柜号的个位。")
				g.sound.fx("wrong",-13.,.859)
			else:
				resume()
				advance("splice")
				g.sound.at("unlock",point("records").pos,-7.,.848)
				g.say_notice("门后有一台双盘机。",3.)
		"splice":
			if not bench.aligned_layer():
				warn("这张原片里找不到这处细节。" if bench.source!=Bench.MATCH[bench.current()] else "像是在这张底片上。把轮廓合起来。")
			else:
				g.sound.fx("r37_shear0",-11.,.774)
				bench.placing=true
				bench.progress=.0
				warning_time=.0
		"reels":
			if bench.reels!=Bench.TUNED:
				preview_sound()
				warn(bench.report())
			else:
				confirm_wait=.001
				bench.stop()
				g.sound.fx("tape_on",-9.,.723)
				warning_time=.0

func action(id:String)->void:
	if not story():super.action(id);return
	if work=="book" and id=="align37" and splice_box.available(self):
		splice_box.open(self)
		return
	if work=="align37":
		splice_box.action(self,id)
		return
	if work=="proof37":
		if id in ["try37","back"] and proof_elapsed>.651 and proof_elapsed<9.8:proof_elapsed=9.67
		elif proof_elapsed>=11.3:end_proof()
		return
	if work=="separated":
		if id in ["back","take","try37"]:
			g.sound.voice.stop()
			if bench.layer>=4:play_event("cutout","listen")
			elif id=="back":
				resume()
				save(false)
			else:station("splice")
		return
	if work=="card37":
		if id in ["back","take"]:
			resume()
			save(false)
		return
	if work not in ["cuts","wheels","splice","reels"]:
		super.action(id)
		return
	if id=="" or bench.placing or confirm_wait>0.:return
	if id=="back":
		bench.stop()
		g.room.recorder_on=false
		resume()
		save(false)
		return
	if id=="hint37":prompt_hint();return
	if id=="reset37":
		bench.reset(stage)
		if work=="reels":preview_sound()
		warning_time=.0
		return
	if id=="try37":attempt();return
	if id=="play37":preview_sound();return
	if id.begins_with("cut_"):bench.index=int(id.right(1));return
	if id.begins_with("sheet_"):turn(int(id.right(1))-bench.source);return
	if id.begins_with("tile_"):
		var tile:=int(id.substr(5))
		bench.set_piece(Vector2i(tile%7-3,tile/7-2))
		g.sound.fx("lockstep",-13.)
		warning_time=.0
		return
	if id.begins_with("rotor_"):
		bench.pin=int(id.right(1))
		adjust(Vector2i.UP if "up" in id else Vector2i.DOWN)
		return
	if id.begins_with("reel_"):
		bench.cur=int(id.right(1))
		adjust(Vector2i.UP if "up" in id else Vector2i.DOWN)
		return
	match id:
		"slide_left":adjust(Vector2i.LEFT)
		"slide_right":adjust(Vector2i.RIGHT)
		"angle_ccw":adjust(Vector2i.UP)
		"angle_cw":adjust(Vector2i.DOWN)
