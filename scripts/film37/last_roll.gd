extends "res://scripts/film37/flat.gd"
## Chapter five. There is no ending selector in the investigation. A door,
## a chair and a double exposure are separate acts in the physical world.
const Negatives=preload("res://scripts/film37/negative_bench.gd")
const LastProps=preload("res://scripts/film37/last_props.gd")
const DEV37=["tail","proofs","basket","zero","bind"]
const LAB_WORK={"film37":"tail","negative37":"proofs","refuse37":"basket","proof00":"zero","join37":"bind"}
const INTRO={"tail":"advance37","proofs":"card0","basket":"inspect37","zero":"print00","bind":"expose"}
var negatives=Negatives.new()
var final_items
var fork:Dictionary={}
var visit_save:Dictionary={}
var rewind_card:=false
var medals:=0
var ink_time:=.0
var decision:=-1
var attempt_failed:=""
var preview_side:=-1
var preview_time:=.0
var preview_line:=""

func last_roll()->bool:return story() and stage in LAB_WORK

func load_menu()->void:
	fork=g.store.read_dict(Storage.FORK)
	visit_save=g.store.read_dict(Storage.VISIT)
	medals=g.store.collected()
	super.load_menu()

func before_start(data:Dictionary,retry:bool)->void:
	super.before_start(data,retry)
	decision=-1
	ink_time=.0
	preview_side=-1
	attempt_failed=""
	medals=g.store.collected()
	if not last_roll():return
	negatives.restore(facts,stage)
	if retry:negatives.reset(stage)
	if stage=="join37":
		plate.key="union"
		if retry or data.is_empty():install_plates()

func after_start(data:Dictionary,retry:bool)->void:
	super.after_start(data,retry)
	if not last_roll():return
	var desk:String=data.get("work","")
	if not retry and g.mode=="play" and desk==work_for_stage() and desk in DEV37:station37(desk)
	if stage=="negative37" and data.is_empty():backup_fork()

func backup_fork()->void:
	var mark:=state()
	mark["work"]=""
	mark["place"]=[g.RED_LIGHT.x,g.RED_LIGHT.y,g.RED_LIGHT.z,.0,-.194]
	if g.store.write_dict(Storage.FORK,mark):fork=mark
	else:g.say_notice("分支记录没有写入。请检查存档目录的写入权限。",6.)

func request_fork()->void:
	visit_save=g.store.read_dict(Storage.VISIT)
	if visit_save.is_empty():
		restore_fork()
		return
	rewind_card=work=="cardend"
	panel("rewind37","back")

func restore_fork()->void:
	fork=g.store.read_dict(Storage.FORK)
	if fork.is_empty():
		warn("没有找到保存下来的原底。")
		return
	start("negative37",fork,false,true)
	save(false)
	g.teach("重访第 37 张　　　重访进度单独保存，继续调查仍会回到原来的进度。",7.)

func stop()->void:
	if is_instance_valid(final_items):final_items.hide()
	decision=-1
	super.stop()

func state()->Dictionary:
	if last_roll():negatives.snapshot(facts)
	var data:=super.state()
	if last_roll() and work in ["transfer","interrupted","branch","show37","cardend","slipprint"]:
		data.work="bind" if stage=="join37" else ""
	return data

func save(feedback:=true)->void:
	if work in ["show37","cardend","slipprint","rewind37","transfer","interrupted","branch"]:return
	super.save(feedback)

func world_phase()->int:
	if last_roll():return P.THIRD_BATH
	return super.world_phase()

func anchor()->Array:
	match stage:
		"film37","proof00","join37":return [g.RED_LIGHT,g.TRAY_VIEW]
		"negative37":return [g.RED_LIGHT,Vector3(-6.19,1.53,-4.927)]
		"refuse37":return [Vector3(-4.622,.015,-5.415),LastProps.BASKET]
	return super.anchor()

func prepare_last()->void:
	if is_instance_valid(final_items):return
	final_items=LastProps.new()
	g.room.add_child(final_items)
	final_items.prepare(g.room)
	final_items.hide()

func apply_stage(instant:bool)->void:
	super.apply_stage(instant)
	if not story():return
	if not last_roll():
		if is_instance_valid(final_items):final_items.hide()
		return
	prepare_last()
	final_items.show()
	g.room.set_gate("home",false,true)
	g.room.update_nav()
	g.room.recorder_on=false
	g.entity.sync(P.PHONE)
	props.groups.timer.hide()
	g.saved_sanctuary=true
	if stage=="join37":plate.key="union"
	final_items.update(stage,sim_time,-1,.0)

func work_for_stage()->String:
	if last_roll():return LAB_WORK[stage]
	return super.work_for_stage()

func station37(id:String)->void:
	g.player.set_aim(false,true)
	g.focus_level=.0
	g.focus_data={}
	g.notice_time=.0
	g.guide_time=.0
	g.new_goal=.0
	g.hint_time=.0
	g.interaction=""
	warning_time=.0
	plate.slip=false
	ink_time=.0
	attempt_failed=""
	panel(id,INTRO.get(id,""))
	match id:
		"tail":
			add("blue37")
			if not negatives.loaded:voice("dawnroll")
		"proofs":
			g.room.recorder_on=true
			g.sound.fx("motor",-19.)
		"basket","zero":g.sound.paper()
		"bind":g.sound.fx("r37_brass",-12.,.824)
	save(false)

func task_targets()->Dictionary:
	if not last_roll():return super.task_targets()
	var t:Dictionary={"trays":"透光台　·　装入胶卷","rules":"查看暗房守则"}
	if stage=="film37":return t
	t.shade37="查看遮光板"
	t.chairs="查看影棚的空位"
	t.large_camera="看看座机里的影像"
	t.recorder="重听爸爸的录音"
	t.basket37="看看废片桶"
	match stage:
		"negative37":
			t.trays="看看第三十七张"
			t.recorder="最后一段录音　·　辨认海棠"
		"refuse37":
			t.trays="看看第三十七张"
			t.basket37="查找试机底片"
		"proof00":t.trays="放大　·　第 00 张"
		"join37":t.trays="双层放大机　·　救回爸爸"
	return t

func point(id:String)->Dictionary:
	if last_roll() and id in ["shade37","basket37"]:return final_items.interactive[id]
	return super.point(id)

func goal_point()->Vector3:
	if last_roll():
		var key:String={"negative37":"recorder","refuse37":"basket37"}.get(stage,"trays")
		return point(key).pos
	return super.goal_point()

func activate(id:String)->void:
	if not last_roll():super.activate(id);return
	if not task_targets().has(id):return
	match id:
		"trays":
			if stage in ["negative37","refuse37"]:station37("tail")
			else:station37(work_for_stage())
		"recorder":
			if stage=="negative37":
				g.room.recorder_on=true
				g.sound.fx("motor",-14.)
				play_event("finaltape","face37")
			else:play_event("finaltape","end_tape")
		"basket37":
			if stage=="refuse37":station37("basket")
			elif stage=="negative37":g.say_notice("这里面全是打了叉的废片。桌上还有一段录音。",3.57)
			else:g.say_notice("那张试机片已经在我手里了。",2.83)
		"shade37":view_price(1)
		"chairs","large_camera":view_price(0)
		_:super.activate(id)

func view_price(side:int)->void:
	if not last_roll() or stage=="film37":return
	decision=side
	negatives.reset_relay()
	negatives.side_shown=side
	g.player.set_aim(false,true)
	g.sound.fx("lockstep",-14.,.817)
	g.teach("",.0)
	warning_time=.0
	add("place37" if side==0 else "window37")
	save(false)
	panel("branch","back")
	preview_line="dawnchair" if side==0 else "dawnwindow"
	preview_time=voice(preview_line)
	preview_side=side

func answer_preview()->void:
	preview_side=-1
	preview_line="dawnsmall" if decision==0 else "dawnsun"
	preview_time=voice(preview_line)

func after_words(id:String)->void:
	match id:
		"silence37":
			g.new_goal=7.
			g.teach("回到红灯下，把卷在一起的底片放到透光台。",6.)
			save(false)
		"choice37":
			g.new_goal=7.
			g.teach("档案室的录音机还在转。影棚和遮光板也能查看。",8.3)
			save(false)
		"face37":
			station37("proofs")
			save(false)
		"end_tape":g.room.recorder_on=false
		"memory37":
			advance("refuse37")
			play_event("before01","see_scrap")
		"see_scrap":
			g.teach("桌子左边，打了红叉的废片桶。",5.867)
			save(false)
		"zero37":
			advance("proof00")
			g.teach("回暗房，把这张废片完整地印出来。",6.34)
		"on_plate":
			install_plates()
			advance("join37")
			play_event("transfer37","pin37")
		"pin37":
			g.teach("放大机上有两层底片，摆好它们再开灯。",6.38)
			save(false)
		_:super.after_words(id)

func install_plates()->void:
	plate.open("union")
	plate.offset=Vector2(-72.,48.)
	plate.turn=2

func turn(n:int)->bool:
	match work:
		"tail":
			if stage!="film37":return true
			if not negatives.loaded:warn("先把相框里那卷胶片穿进放大机。")
			elif negatives.wind(n):
				g.sound.fx("lockstep",-13.,1.061)
				if negatives.frame==36:voice("dawntail")
				warning_time=.0
			elif negatives.removed:warn("胶片已经在手里，投影却还在。")
		"proofs":negatives.sample=posmod(negatives.sample+n,2)
		"basket":
			negatives.date=posmod(negatives.date+n,Negatives.SLIPS.size())
			negatives.inspected=false
			g.sound.paper()
			warning_time=.0
		"zero":
			negatives.calibrate(n)
			g.sound.fx("lockstep",-16.,.974)
			warning_time=.0
		"bind":
			plate.rotate(n)
			plate.release()
			g.sound.fx("lockstep",-16.,1.11)
		"transfer":nudge(n)
		"branch":
			negatives.agree=not negatives.agree
			g.ui.chosen="agree37" if negatives.agree else "back"
			g.ui.keyboard=true
			g.sound.fx("ui",-14.)
		_:return super.turn(n)
	return true

func adjust(v:Vector2i)->bool:
	var step:=v.x if v.x!=0 else -v.y
	match work:
		"tail","proofs","basket","branch","transfer":return turn(step)
		"zero":
			if v.y!=0:
				negatives.row=posmod(negatives.row+v.y,3)
				g.sound.fx("ui",-16.)
			else:return turn(v.x)
		"bind":
			plate.move(Vector2(v)*plate.STEP)
			plate.release()
			g.sound.fx("lockstep",-19.,1.117)
			warning_time=.0
		_:return super.adjust(v)
	return true

func primary()->bool:
	match work:
		"tail":action("advance37")
		"proofs":action("identify37")
		"basket":action("inspect37")
		"zero":action("print00")
		"bind":action("expose")
		"transfer":action("separate")
		"interrupted":action("tryagain")
		"branch":action("agree37" if negatives.agree else "back")
		_:return super.primary()
	return true

func exit_final_work()->void:
	plate.slip=false
	g.room.recorder_on=false
	g.sound.paper()
	preview_side=-1
	decision=-1
	negatives.reset_relay()
	resume()
	save(false)

func action(id:String)->void:
	if work=="rewind37":
		if id=="confirm_visit":restore_fork()
		elif id=="back":
			if rewind_card:panel("cardend","fork37")
			else:
				load_menu()
				g.ui.reset_focus("visit37")
		return
	if work=="roll" and id=="visit37":
		if not visit_save.is_empty():start(visit_save.stage,visit_save,false,true)
		return
	if work=="roll" and id=="return_fork":
		request_fork()
		return
	if work not in DEV37 and work not in ["transfer","interrupted","branch"]:super.action(id);return
	if id=="back":
		if work in ["transfer","interrupted"]:end_projection()
		exit_final_work()
		return
	if id=="hint37":prompt_hint();return
	if id=="reset37" and work in DEV37:
		if work==work_for_stage():negatives.reset(stage)
		warning_time=.0
		if work=="bind":install_plates()
		g.sound.paper()
		save(false)
		return
	if id in ["less37","more37","turn_left","turn_right"]:
		turn(-1 if id in ["less37","turn_left"] else 1)
		return
	match work:
		"tail":
			if id=="advance37":feed()
		"proofs":
			if id=="replay37":voice("dawntrim")
			elif id in ["card0","card1"]:
				negatives.sample=int(id.right(1))
				g.sound.paper()
			elif id=="identify37":choose_feature()
		"basket":
			if id=="inspect37":retrieve()
			elif id.begins_with("strip37_"):
				negatives.date=clampi(int(id.right(1)),0,Negatives.SLIPS.size()-1)
				negatives.inspected=false
				warning_time=.0
				g.sound.paper()
		"zero":
			if id.begins_with("set37_"):negatives.row=clampi(int(id.right(1)),0,2)
			elif id.begins_with("dial37_"):
				negatives.row=clampi(int(id.substr(7,1)),0,2)
				turn(1 if id.ends_with("p") else -1)
			elif id=="print00":make_proof()
		"bind":
			if id=="drag":plate.lift(g.ui.pointer)
			elif id=="expose":
				if plate.aligned():
					plate.release()
					save(false)
					begin_projection()
				else:warn("左、右两处铜十字都要合成一个。")
		"transfer":
			if id=="separate":
				if negatives.allowed:separate()
				elif negatives.seconds>.431:lost_project("揭早了。等十秒灯走到零，响过快门再揭片。")
		"interrupted":
			if id=="tryagain":
				end_projection()
				station37("bind")
		"branch":
			if id=="agree37":
				if negatives.taking<1.:warn("先看清这一步的后果。");return
				if decision in [0,1]:
					g.sound.voice.stop()
					commit_choice(decision)
			elif id=="replay37":answer_preview()

func feed()->void:
	var n=negatives
	if stage!="film37":
		exit_final_work()
		return
	if not n.loaded:
		n.loaded=true
		n.developed=.0
		g.sound.fx("r37_brass",-10.,1.073)
	elif n.frame<37:turn(1)
	elif not n.removed:
		n.removed=true
		n.developed=.0
		g.sound.fx("r37_shear1",-9.,.746)
		voice("dawnlight")
	elif n.developed>=.873:
		g.sound.voice.stop()
		resume()
		add("over37")
		advance("negative37")
		backup_fork()
		speak(["dawnmail","dawnvoice"],"choice37")
		return
	save(false)

func choose_feature()->void:
	var n=negatives
	if n.sample!=n.CHOICES[n.level]:
		n.last_selection=n.sample
		warn(["笑起来，眼角会有细纹。","石榴树的枝子划过她的脸。","妈妈做的花，有一瓣短了一截。"][n.level])
		return
	g.sound.paper()
	warning_time=.0
	n.last_selection=-1
	if n.level<2:
		voice(n.BITS[n.level])
		n.level+=1
		n.sample=0
		save(false)
	else:
		g.room.recorder_on=false
		add("skin37")
		speak(["dawnpetal"],"memory37")

func retrieve()->void:
	var n=negatives
	if not n.inspected:
		n.inspected=true
		warning_time=.0
		g.sound.paper()
		save(false)
	elif n.date==3:
		g.sound.fx("found",-13.,1.08)
		play_event("crossed37","zero37")
	elif n.SLIPS[n.date][1]!=0:warn("这是正式编号。再往前，找试机用的那张。")
	elif n.date==2:
		voice("dawnnot")
		warn("九月，妈妈已经住院了。找春天的片子。")
	else:warn("这是在巷口拍的。找影棚里的那一张。")

func make_proof()->void:
	if negatives.exposed:
		if negatives.drying>=1.286:play_event("candid37","on_plate")
		return
	var reason:String=negatives.check()
	if reason!="":
		ink_time=1.34
		g.sound.fx("dip",-12.,1.3)
		warn(reason)
		return
	warning_time=.0
	negatives.exposed=true
	negatives.drying=.0
	g.sound.fx("liquid",-10.,1.25,1.632)
	save(false)

func begin_projection()->void:
	g.sound.voice.stop()
	g.sound.fx("lever",-9.,.741)
	negatives.prepare_run(g.opts.assist)
	attempt_failed=""
	warning_time=.0
	g.scene_refresh=4
	panel("transfer","separate")

func end_projection()->void:
	soundtrack("")
	plate.printed=false
	plate.slip=false
	g.sound.voice.stop()
	negatives.reset_relay()
	g.scene_refresh=4

func nudge(n:int)->void:
	if negatives.allowed or negatives.complete:return
	if negatives.adjust(n):
		g.sound.fx("focus" if negatives.displace==0 else "lockstep",-13.,1.127)

func lost_project(reason:String)->void:
	g.sound.fx("r37_shear0",-11.,.621)
	end_projection()
	attempt_failed=reason
	panel("interrupted","tryagain")

func separate()->void:
	if not negatives.allowed or negatives.complete:return
	negatives.complete=true
	negatives.allowed=false
	end_projection()
	commit_choice(2)

func commit_choice(_side:int)->void:
	# The projection controller supplies three different final shots.
	pass

func work_tick(dt:float)->void:
	super.work_tick(dt)
	if not last_roll():return
	if work in DEV37 or work=="branch":
		negatives.advance(dt)
		ink_time=maxf(.0,ink_time-dt)
		if work=="proofs":g.scene_refresh=2
		if work=="branch":
			preview_time=maxf(.0,preview_time-dt)
			if preview_time<=.0 and preview_side!=-1:answer_preview()
	elif work=="transfer":
		g.scene_refresh=4
		var e:int=negatives.advance_timer(dt)
		if e==1:g.sound.fx("r37_shear1",-12.,.661)
		if e==-1:lost_project("最后的铜十字错开了。把底片拨回中线，保持到灯灭。");return
		if e==-2:lost_project("灯已经灭了。听到最后一下快门，立刻分离两张片。");return
		var left:=ceili(negatives.time_left())
		if left<negatives.tick_until:
			negatives.tick_until=left
			if left>0:g.sound.fx("tock",-13.,.832+left*.032)
			match left:
				9:g.sound.fx("r37_door1",-9.,.786)
				8:voice("dawnknock")
				5:voice("dawnalmost")
				3:voice("dawnkeep")
				0:g.sound.fx("r37_release2",-6.,.918)

func light_tick(dt:float)->void:
	super.light_tick(dt)
	if not last_roll():return
	final_items.update(stage,sim_time,decision,negatives.taking)
	if work=="branch":g.scene_refresh=3
	if stage=="negative37":
		g.room.fixtures.tape_light.light_energy=2.19+.419*sin(sim_time*2.417)
