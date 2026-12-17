extends "res://scripts/film37/roll.gd"
## Campaign and workshop share registration, focus and brass release mechanisms.
## Keep the story notebook and inventory separate from original game globals.
const Guide=preload("res://scripts/film37/guide.gd")
const Dialog=preload("res://scripts/film37/lines.gd")
const Wheel=preload("res://scripts/film37/street_items.gd")
const Showcase=preload("res://scripts/film37/showcase.gd")
const Foyer=preload("res://scripts/film37/foyer.gd")
const Sleeve=preload("res://scripts/film37/sleeve.gd")
const Photographer=preload("res://scripts/film37/photographer.gd")
const LanePlan=preload("res://scripts/film37/floorplan.gd")
const Sight=preload("res://scripts/paths.gd")
const PENCIL_CLEARANCE=.258
# The western cordon zigzags. Behind it there is a strip of floor between
# the wooden barricades and the end wall, unreachable from the street.
const PAVEMENT=Rect2(-12.386,.559,24.48,7.277)
var sleeve=Sleeve.new()
var alley=LanePlan.new()
var pencilled:=PackedVector3Array()
var wheel
var display_case
var foyer
var photographer
var story_save:Dictionary={}
var facts:Dictionary={}
var library:=""
var leaf:=0
var section:=0
var page_id:=""
var map_trace:=false
var in_call:=false
var line_event:=""
var after_speech:=""
var history:=""
var replaying:=false
var use_photo:=false
var comparison:=.0
var wheel_match:=.0
var photo_tip:=""
var reached:=false
var board_index:=0
var warning:=""
var warning_time:=.0
var goal_open:=false
var still_behind:=false
var tray_wait:=.0
var next_frames:=0
var answer:=0
var detail_phase:=0.
var fader:=0.
var badge:=0
var update_time:=.0
var sim_time:=.0
var review=preload("res://scripts/film37/play_record.gd").new()

func story()->bool:
	return active and (slot==Storage.STORY or slot==Storage.VISIT)

func revisiting()->bool:
	return active and slot==Storage.VISIT

func load_menu()->void:
	story_save=g.store.read_dict(Storage.STORY)
	g.sound.plan_for(story_save.get("stage","rain"))
	if Guide.exterior(story_save.get("stage","rain")):
		Showcase.Kits.warm("studio0")
		Showcase.Kits.warm("showcase")
	trial_save=g.store.read_dict(Storage.TRIAL)
	panel("roll","begin37" if story_save.is_empty() else "read37")

func before_start(data:Dictionary,retry:bool)->void:
	review.restore(data)
	if not story():return
	if not is_instance_valid(foyer):
		foyer=Foyer.new()
		g.room.add_child(foyer)
		foyer.create(g.room.lib)
	foyer.show()
	facts=data.get("facts",{}).duplicate()
	if Guide.exterior(stage):
		g.street.arrive(g.street.Step.KEY if stage=="gate" else g.street.Step.FIND)
		if not is_instance_valid(wheel):
			wheel=Wheel.new()
			g.street.add_child(wheel)
			wheel.create(g.room.lib)
		wheel.show()
		if not is_instance_valid(display_case):
			display_case=Showcase.new()
			g.street.add_child(display_case)
			display_case.build(g.room.lib)
		display_case.install(self)
		g.street.groups.StreetKey.hide()
		g.player.lit=data.get("lit",false)
	library=""
	leaf=maxi(0,int(facts.get("book_page",0)))
	section=clampi(int(facts.get("tab",0)),0,3)
	badge=0
	update_time=.0
	page_id=""
	use_photo=false
	reached=false
	comparison=0.
	wheel_match=0.
	photo_tip=""
	board_index=0
	tray_wait=0.
	history=""
	replaying=false
	in_call=false
	warning=""
	warning_time=0.
	map_trace=false
	answer=0
	detail_phase=.0
	sim_time=.0
	if retry:
		if stage=="power":facts.breakers=0
		if stage=="crop":reset_crop()
		if stage=="double":facts.proofs=0
		plate.reset()

func after_start(data:Dictionary,retry:bool)->void:
	if not story():return
	if g.street.active:g.current_zone=0
	if stage=="rain" and (data.is_empty() or data.get("work")=="letter"):
		add("letter")
		panel("letter","accept")
		voice("mail")
		g.transition=1.
		return
	if stage=="rain":g.teach("右键　举起旧照　　　　Tab　调查手册　　　　H　提示",10.)
	elif stage=="clip":g.teach("右键　取景　　　滚轮　放大　　　左键　拍照",7.)
	else:g.teach("Tab　调查手册　　　　H　提示",5.)
	if not retry:
		var desk:String=data.get("work","")
		if desk in ["book","sleeve37","inspect37"]:
			book(section)
			if desk=="sleeve37" and sleeve.available(self):sleeve.open(self,true)
			elif desk=="inspect37" and not entries().is_empty():action("enlarge37")
		elif desk in ["fuse","crop","double","backphoto"] and desk==work_for_stage():
			show_work(desk)
		elif stage=="ring" and data.get("facts",{}).get("listening",false):
			play_event("phone","hangup")

func valid_place(values:Array)->bool:
	if not story():return true
	var x:float=values[0]
	var z:float=values[2]
	var box:=Rect2(-7.7,-8.1,33.,16.25)
	if g.street.active:
		box=PAVEMENT.grow(.04)
		box.position.x+=g.street.ROAD_ORIGIN.x
	if not box.has_point(Vector2(x,z)):return false
	if not g.street.active:
		if stage in ["rain","hook","gate"]:return false
		if Guide.chapter(stage)<2 and Story.room(Vector3(x,.0,z))>1:return false
	var walls:Array=g.street.blocks if g.street.active else g.room.blocks
	for block in walls:
		if not block.node.disabled and block.rect.grow(.145).has_point(Vector2(x,z)):return false
	return true

func state()->Dictionary:
	var data:=super.state()
	if not story():return data
	data.review=review.snapshot()
	data.facts=facts.duplicate()
	data.facts.tab=section
	data.facts.listening=in_call
	data.facts.book_page=leaf
	if work=="sleeve37":data.facts.visit_page=sleeve.selected
	if replaying:data.work="book"
	return data

func stop()->void:
	review.opened=false
	if is_instance_valid(display_case):display_case.uninstall(g.street)
	if is_instance_valid(photographer):photographer.stop()
	g.room.counter_bulb.emission_energy_multiplier=4.6
	if is_instance_valid(wheel):wheel.hide()
	if is_instance_valid(foyer):foyer.hide()
	g.room.listening=false
	g.room.recorder_on=false
	in_call=false
	use_photo=false
	comparison=.0
	g.intro_total=9.47
	super.stop()

func anchor()->Array:
	if not story():return super.anchor()
	var road:Vector3=g.street.ROAD_ORIGIN
	match stage:
		"rain":return [road+g.street.ALLEY_START,road+g.street.ALLEY_VIEW]
		"hook":return [road+Wheel.MARK,road+Wheel.VIEW]
		"gate":return [road+Vector3(7.92,.015,2.463),road+g.street.DOOR_CENTER]
		"power":return [Vector3(2.311,.014,6.237),Foyer.BOX]
		"ring":return [Vector3(.394,.015,5.763),g.room.interactive.phone.pos]
		"rangefinder":return [Vector3(-1.14,.015,4.527),g.room.interactive.camera.pos]
		"shoes":return [Vector3(3.38,.015,2.662),Foyer.SHOES]
		"clip":return [Vector3(3.52,.015,3.849),Foyer.CLIPS[1]]
		"birthday":return [Vector3(1.817,.015,1.26),g.BACK_VIEW]
	return [g.RED_LIGHT,g.TRAY_VIEW]

func apply_stage(instant:bool)->void:
	if not story():
		super.apply_stage(instant)
		return
	g.sound.plan_for(stage)
	if is_instance_valid(photographer):photographer.stop()
	elif stage=="clip":
		photographer=Photographer.new()
		g.room.add_child(photographer)
		photographer.build(g)
	var n:=Guide.chapter(stage)
	g.phase=P.STUDIO if n>=2 else P.PORTRAIT
	if stage in ["power","rangefinder"]:g.phase=P.CAMERA
	elif stage=="ring":g.phase=P.PHONE
	elif stage in ["crop","offscreen","double"]:g.phase=P.FIRST_BATH
	if g.street.active:
		wheel.groups.Hook.visible=stage=="hook"
		wheel.groups.Footprint.visible=stage=="rain"
		wheel.fixtures.KeyLamp.light_energy=.56 if stage=="hook" else .0
		g.street.step=g.street.Step.KEY if stage=="gate" else g.street.Step.FIND
		g.street.groups.StreetKey.hide()
	g.player.camera_owned=g.phase>=P.PORTRAIT and not g.street.active
	props.visible=not g.street.active
	props.groups.timer.hide()
	props.fixtures.easel37.light_energy=.0
	foyer.set_switches(int(facts.get("breakers",7 if stage!="power" else 0)))
	foyer.groups.Standby.visible=stage=="power"
	g.room.sync(g.phase,0,g.notes,instant)
	g.room.groups.echo_portrait.hide()
	g.entity.sync(P.PHONE)
	g.scene_refresh=4
	answer=0
	warning_time=.0
	tray_wait=.0

func advance(id:String)->void:
	if story():
		assert(Guide.STEPS.has(id))
		if id=="crop":reset_crop()
		facts.erase("listening")
	super.advance(id)

func chapter()->String:
	return Guide.TITLES[Guide.chapter(stage)] if story() else super.chapter()

func restart(retry:bool)->void:
	if not story() or not retry:
		super.restart(retry)
		return
	# Roll back the game world, not the time spent on a failed attempt.
	var previous:Dictionary=g.store.read_dict(slot)
	if previous.is_empty():previous=state()
	previous.review=review.snapshot()
	previous.seconds=g.playtime
	start(previous.stage,previous,true,revisiting())

func prompt_hint()->void:
	super.prompt_hint()
	if not story():return
	if g.mode=="play" and g.hint_time>.0:review.clue(stage,g.hint_level+1)
	elif g.mode=="work" and work in review.DESKS and hint>0:
		review.clue(stage,2 if work in ["double","tail"] else hint+1)

func objective()->Array:
	if not story():return super.objective()
	return Guide.STEPS[stage].slice(1)

func resume()->void:
	if story():
		warning_time=.0
		detail_phase=.0
		g.sound.voice.stop()
	super.resume()

func add(id:String)->void:
	if not Guide.RECORDS.has(id) or journal.has(id):return
	journal[id]=true
	badge=journal.size()
	update_time=3.16

func photo_keys()->Array:
	# The file names include time and a padded serial. JSON sorts the
	# dictionary keys alphabetically and would put shot9 ahead of shot10.
	var keys:Array=[]
	# Dot assignment produces StringName keys until a JSON round trip.
	for id in prints:keys.append(String(id))
	keys.sort_custom(func(a,b):return prints[a]>prints[b] if prints[a]!=prints[b] else a.naturalnocasecmp_to(b)>0)
	return keys

func entries()->Array:
	var keys:Array=[]
	if section==3:return keys
	if section==2:return photo_keys()
	# JSON save keys are sorted, but the notebook should always follow the story.
	for id in Guide.RECORDS:
		if not id in journal:continue
		if section==1 and Guide.RECORDS[id][3].is_empty():continue
		keys.push_front(id)
	return keys

func book(tab:=-1)->void:
	if not story():return
	if g.mode=="work" and work=="book" and tab<0:
		action("back")
		return
	g.player.set_aim(false,true)
	hold_picture(false)
	g.sound.paper()
	var requested:=tab
	if requested<0:requested=0 if badge>0 or section==3 else section
	if requested!=section or (badge>0 and tab<0):leaf=0
	section=clampi(requested,0,3)
	leaf=clampi(leaf,0,maxi(0,entries().size()-1))
	g.hint_time=0.
	if section==0:badge=0
	reopen_book()

func book_button()->String:
	return ["enlarge37","replay37","enlarge37","trace"][section]

func reopen_book()->void:
	trace_lane()
	panel("book",book_button())

func change_tab(tab:int)->void:
	section=posmod(tab,4)
	leaf=0
	if section==0:badge=0
	g.ui.chosen=book_button()
	trace_lane()
	g.sound.paper()

func trace_lane()->void:
	pencilled.clear()
	if not g.street.active or section!=3:return
	if alley.revision==0:alley.build(g.street.ROAD_ORIGIN,[PAVEMENT],g.street.blocks,PENCIL_CLEARANCE)
	if map_trace:pencilled=lane_path(g.player.position,lane_approach())

# On the rectangular street the pencil can skip grid turns if the entire
# shortcut clears the stalls, including the width of the player's capsule.
func lane_path(origin:Vector3,target:Vector3)->PackedVector3Array:
	var raw:PackedVector3Array=alley.path(origin,target)
	var line:=PackedVector3Array()
	var previous:=LanePlan.xz(origin)
	var i:=0
	while i<raw.size():
		var j:=raw.size()-1
		while j>i and not Sight.clear_segment(previous,LanePlan.xz(raw[j]),alley.obstacles,PENCIL_CLEARANCE):
			j-=1
		line.append(raw[j])
		previous=LanePlan.xz(raw[j])
		i=j+1
	return line

func lane_approach()->Vector3:
	if stage=="hook":return g.street.ROAD_ORIGIN+Vector3(7.826,.015,2.421)
	if stage=="gate":return g.street.ROAD_ORIGIN+Vector3(2.37,.015,1.896)
	return goal_point()

func voice(name:String)->float:
	var id:="r37_"+name
	var take=g.sound.get_clip(id)
	if take==null:return 3.
	g.sound.say(id)
	return maxf(1.65,take.get_length()+.18)

func play_event(id:String,follow:="",as_replay:=false)->void:
	if not as_replay:add(id)
	speak(Guide.RECORDS[id][3],follow,as_replay)
	history=id

func speak(clips:Array,follow:="",as_replay:=false)->void:
	if clips.is_empty():return
	replaying=as_replay
	line_event=clips.front()
	after_speech=follow
	in_call=follow=="hangup"
	g.notice_time=.0
	g.player.set_aim(false,true)
	hold_picture(false)
	work=""
	g.lines=[]
	for token in clips:
		var definition:Array=Dialog.LINES[token]
		var audio=g.sound.get_clip("r37_"+token)
		var duration:float=audio.get_length()+.22 if audio else 3.
		g.lines.append([definition[0],definition[1],maxf(duration,1.77),token])
	g.line_from=g.player.head.global_transform
	g.line_target=g.line_from
	if in_call:
		g.room.listening=true
		g.sound.phone.stop()
		g.sound.fx("pickup",-11.)
		g.room.phone_ring=.0
	g.line_index=0
	g.line_elapsed=.0
	g.screen_mode("dialogue")
	voice(line_event)

func next_line(skip:bool)->void:
	if not skip and g.line_index+1<g.lines.size():
		g.line_index+=1
		g.line_elapsed=.0
		voice(g.lines[g.line_index][3])
		return
	g.sound.voice.stop()
	g.room.listening=false
	g.room.phone_ring=.0
	in_call=false
	if replaying:
		replaying=false
		reopen_book()
		return
	var end_action:=after_speech
	after_speech=""
	resume()
	after_words(end_action)

func after_words(id:String)->void:
	match id:
		"hangup":
			g.sound.fx("button",-12.,.71)
			advance("rangefinder")
			g.teach("Tab　调查手册可以回听刚才的电话",5.)
		"stitch":
			advance("clip")
			g.teach("右键　取景　　　滚轮　放大　　　左键　拍照",8.)
		"turn":
			advance("offscreen")
			facts.turned=false
			g.sound.at("r37_release1",Vector3(-3.89,1.25,-.177),-6.,.883,4.)
			g.sound.describe("〔 背后响起快门声 〕",3.4)
			g.room.flicker=.31
		"enter_studio":
			advance("birthday")
			g.sound.at("creak",g.room.interactive.studio.pos,-8.,.71)
			g.say_notice("影棚的门开了。",3.)
		_:g.new_goal=4.

func step_outside()->void:
	g.sound.voice.stop()
	work=""
	g.street.first()
	g.street.groups.StreetKey.hide()
	g.street.groups.Parasol.visible=false
	g.intro_total=8.1
	g.transition=.51
	voice("mail2")

func finish_intro()->void:
	g.sound.voice.stop()
	g.street.control()
	g.current_zone=0
	g.new_goal=9.
	g.teach("右键　举起旧照　　　Tab　调查手册　　　H　提示",13.)
	save(false)

func enter_shop()->void:
	display_case.uninstall(g.street)
	g.street.stop()
	g.player.place(Vector3(2.311,.014,6.237),Foyer.BOX)
	g.player.lit=false
	g.player.set_aim(false,true)
	g.current_zone=0
	g.visited={"0":true}
	resume()
	advance("power")
	g.transition=.986
	g.sound.fx("slam",-12.6,.792)
	g.teach("F　手电　　　E　交互　　　H　提示",7.)
	g.say_notice("电闸还在老地方。",2.7)

func hold_picture(active_photo:bool)->void:
	if not story() or not g.street.active or stage!="rain":return
	if active_photo==use_photo:return
	use_photo=active_photo
	g.sound.paper()
	g.hint_time=.0
	g.guide_time=.0
	g.new_goal=.0

func road_tick(dt:float)->void:
	g.current_zone=0
	display_case.tick(self,dt)
	if stage=="hook":
		var at:Vector3=g.street.ROAD_ORIGIN+Wheel.HOOK
		var delta:Vector3=at-g.player.eye()
		if delta.length()<=2.53 and delta.normalized().dot(g.player.forward())>.887 and g.room.line_open(g.player.eye(),at,.23):
			g.interaction="key37"
		return
	if stage!="rain":return
	comparison=move_toward(comparison,float(use_photo),dt*4.8)
	if comparison<=.0:return
	g.interaction=""
	g.player.head.fov=lerpf(g.player.head.fov,Wheel.FOV,smoothstep(.0,1.,comparison))
	var p:Vector3=g.player.position-g.street.ROAD_ORIGIN
	var delta:Vector3=Wheel.MARK-p
	var angle:float=g.player.forward().angle_to((Wheel.VIEW-(Wheel.MARK+Vector3.UP*g.Player.HEIGHT)).normalized())
	var dist:=Vector2(delta.x,delta.z).length()
	reached=dist<(.93 if g.opts.assist else .723)
	var aimed:=angle<(.16 if g.opts.assist else .121)
	if reached and aimed and use_photo and comparison>.94:
		wheel_match=move_toward(wheel_match,1.,dt*1.19)
		photo_tip="别动。让我看看这是谁……"
	else:
		wheel_match=move_toward(wheel_match,.0,dt*2.8)
		if reached:photo_tip="站在这儿，转向周记自行车行"
		else:
			var local:Vector3=g.player.global_basis.inverse()*delta
			var direction:=("向右" if local.x>0. else "向左") if absf(local.x)>absf(local.z) else ("后退" if local.z>0. else "向前")
			photo_tip="旧机位　%s　约 %.1f 米"%[direction,dist]
	if wheel_match>=1.:
		use_photo=false
		comparison=.0
		wheel_match=.0
		advance("hook")
		g.sound.fx("focus",-11.)
		show_work("matched")

func task_targets()->Dictionary:
	if not story():return super.task_targets()
	if g.street.active:
		return {"key37":"取下车轮招牌上的钥匙","street_gate":"开锁进店" if stage=="gate" else "查看门锁","street_bike":"按响车铃","street_glass":"敲橱窗","street_notice":"读搬迁通告","payphone":"试拨电话"}
	var tasks:Dictionary={}
	match stage:
		"power":tasks["fuse37"]="查看电闸"
		"ring":tasks["phone"]="接起电话"
		"rangefinder":tasks["camera"]="拿起旧相机"
		"shoes","clip":
			tasks["shoes37"]="查看舞鞋和发夹"
			tasks["portrait"]="查看妈妈的照片"
		"crop":tasks["trays"]="放大　·　白花"
		"offscreen":tasks["trays"]="再看一眼停显盘"
		"double":tasks["trays"]="重印　·　空椅"
	if stage!="power":
		tasks.merge({"receipt":"查看取件联","bell":"按柜台铃","studio":"查看影棚门","calendar":"翻看日历","rules":"查看暗房守则","clock":"检查挂钟"})
		if journal.has("phone"):tasks["phone"]="听听电话"
		if journal.has("stitch"):tasks["shoes37"]="看旧舞鞋"
		if not g.player.camera_owned:tasks["camera"]="查看相机"
	return tasks

func point(id:String)->Dictionary:
	match id:
		"fuse37":return {"pos":Foyer.BOX-Vector3.BACK*.176,"r":.442,"reach":2.71}
		"shoes37":return {"pos":Foyer.SHOES+Vector3.UP*.12,"r":.466,"reach":2.534}
		"key37":return {"pos":g.street.ROAD_ORIGIN+Wheel.HOOK,"r":.315,"reach":2.51}
	if g.street.active:return g.street.interactive.get(id,{})
	return super.point(id)

func goal_point()->Vector3:
	if stage=="rain":return g.street.ROAD_ORIGIN+Wheel.MARK
	var id:String={"power":"fuse37","ring":"phone","rangefinder":"camera","shoes":"shoes37","clip":"portrait","hook":"key37","gate":"street_gate","birthday":"large_camera"}.get(stage,"trays")
	return point(id).get("pos",g.TRAY_VIEW)

func activate(id:String)->void:
	if not story():
		super.activate(id)
		return
	if not task_targets().has(id):return
	match id:
		"street_gate":
			if stage=="gate":g.street.open()
			else:
				g.sound.fx("lockstep",-12.,.87)
				g.say_notice("钥匙还在老地方。看看爸爸寄来的街景照。",3.)
		"key37":
			add("key")
			advance("gate")
			g.sound.fx("keys",-12.,.86)
			g.street.surge=.32
			g.street.knock=.846
			g.say_notice("红绳还是我当年系的。",3.)
		"street_notice":
			add("notice")
			g.screen_mode("street_note","back")
		"street_bike":
			g.sound.fx("cycle",-10.)
			g.say_notice("车铃还响。再往上看……",2.7)
		"street_glass":
			display_case.vanish(self)
			g.sound.fx("knock",-13.,.712)
			g.street.disguise=.61
			if facts.get("saw_comb",false) and not journal.has("comb37"):
				add("comb37")
				save(false)
			g.say_notice("只挂着一件绿上衣。",2.6)
		"payphone":g.street.interact(id)
		"fuse37":show_work("fuse")
		"phone":
			if stage=="ring":play_event("phone","hangup")
			else:g.say_notice("线是断的。刚才那通电话……",3.5)
		"camera":
			if stage=="rangefinder":
				g.sound.fx("raise",-11.)
				advance("shoes")
				g.teach("右键　取景　　　滚轮　放大　　　左键　拍照",7.)
			else:g.say_notice("先接电话。",2.)
		"shoes37":
			if stage=="shoes":play_event("stitch","stitch")
			else:g.say_notice("鞋尖剪去一小块。她拿来做了第五片花瓣。",3.8)
		"portrait":g.say_notice("大相框右上别着一枚白花。旁边几张也有。",3.4)
		"trays":
			if stage=="offscreen" and not facts.get("turned",false):
				g.say_notice("刚才，有人在我背后。",2.6)
			else:show_work(work_for_stage())
		"receipt":
			panel("ticket","back")
			g.sound.paper()
		"bell":
			g.sound.fx("bell",-11.)
			g.say_notice("爸，以前听见这个你总会应一声的。",3.7)
			if not facts.has("bell"):facts.bell=true
		"studio":g.say_notice("帘子后面的锁还没开。",2.3)
		"calendar":g.say_notice("一九九六年九月十七日。十二岁生日。",3.)
		"rules":g.say_notice("红灯亮着的时候，哪怕听见有人喊你的名字，也别出去。",4.)
		"clock":g.say_notice("十年前的钟。走得时快时慢。",3.)

func focus_target()->Vector3:
	if not story():return super.focus_target()
	if stage=="clip":return Foyer.CLIPS[1]
	if stage=="crop" and is_instance_valid(photographer):return photographer.target
	return Vector3.INF

func focus_tick(dt:float)->void:
	if story() and stage=="clip" and g.player.aiming:
		flower_focus(dt)
	else:super.focus_tick(dt)

func flower_focus(dt:float)->void:
	g.interaction=""
	g.focus_data={}
	var eye:Vector3=g.player.eye()
	var ray:Vector3=g.player.forward()
	var found:=-1
	for i in 3:
		var v:Vector3=Foyer.CLIPS[i]-eye
		if v.length()<4.35 and v.dot(ray)>.0 and v.distance_to(v.dot(ray)*ray)<.153+v.length()*.045:
			found=i
			break
	var d:=eye.distance_to(Foyer.CLIPS[1])
	var small:bool=g.player.zoom<3. and d>1.071
	var ok:bool=found==1 and g.player.aim>.51 and not small and d<2.63
	g.focus_data={"valid":ok,"wrong":found in [0,2],"near":found==1 and not ok,"message":""}
	if found in [0,2]:g.focus_data.message="不是这朵。花瓣太多了。"
	elif found==1 and not ok:g.focus_data.message="靠近些" if d>=2.63 else "滚轮　放大看针脚"
	g.focus_level=move_toward(g.focus_level,float(ok),dt*(2.18 if ok else 4.8))
	if ok and not g.player.focused and g.focus_level>.973:g.sound.fx("focus",-13.)
	g.player.focused=ok and g.focus_level>.973

func shot()->void:
	if not story():
		super.shot()
		return
	if g.mode!="play" or not g.player.camera_owned or g.cooldown>0.:return
	if g.entity.active():
		g.flash_shot(true)
		if not g.entity.repel():g.say_notice("闪光要照到它的脸。",1.62)
		g.player.set_aim(false)
		return
	if not g.player.aiming or g.player.aim<.81:return
	var good:bool=g.player.focused and g.focus_data.get("valid",false) and focus_target().is_finite()
	var file:String=g.capture(good)
	g.flash_shot(false)
	if good:
		prints[stage]=file
		g.preview_tex=g.store.photo(file)
		g.preview_label="现场记录"
		g.preview_time=3.21
		g.player.set_aim(false)
		result()
	else:
		g.snapshot(file)
		if not file.is_empty():
			var seq:int=int(facts.get("seq",0))+1
			facts.seq=seq
			prints["shot"+str(seq)]=file
			prints.erase("shot"+str(seq-12))
		if g.focus_data.get("wrong",false) or g.focus_data.get("near",false):g.say_notice(g.focus_data.message,2.2)
		elif focus_target().is_finite():g.say_notice("对准目标，等对焦框合拢。",1.7)

func result()->void:
	if stage=="clip":
		add("flower")
		advance("crop")
		g.say_notice("是她做的。",1.763)
		if not journal.has("reverse37"):photographer.arm(g)
	elif stage=="crop" and is_instance_valid(photographer) and photographer.target.is_finite():
		photographer.take(self)

func gameplay(dt:float)->void:
	if not story():
		super.gameplay(dt)
		return
	sim_time+=dt
	if not g.player.aiming:update_time=maxf(.0,update_time-dt)
	if stage=="crop" and is_instance_valid(photographer):photographer.tick(g,dt)
	if stage=="offscreen" and not facts.get("turned",false):
		var away:Vector3=(g.player.eye()-g.TRAY_VIEW).normalized()
		if g.player.forward().dot(away)>.284 or g.current_zone!=1:
			facts.turned=true
			g.sound.at("liquid",g.TRAY_VIEW,-12.,1.48)
			g.say_notice("……没人。水盘里多了张相纸。",3.)
			save(false)
	if facts.get("bell",false) and not facts.has("answer") and g.elapsed_step>3. and g.current_zone==1:
		facts.answer=true
		g.sound.at("bell",g.room.interactive.bell.pos,-9.,.873,7.)

func light_tick(dt:float)->void:
	if not story():super.light_tick(dt);return
	if g.street.active:return
	var lights=g.room.fixtures
	if stage=="crop" and is_instance_valid(photographer):photographer.light_tick(lights,g.opts.reduced)
	var warm:float=1.
	var counter:=1.
	var lab:=1.
	if stage=="power":
		var state1:=int(facts.get("breakers",0))
		warm=1. if state1&1 else .026
		counter=1. if state1&4 else .0
		lab=1. if state1&2 else .0
		for key in ["neon","neon_west","wall_key","photos","shopname","door","clock","west"]:
			lights[key].light_energy=lights[key].get_meta("base")*warm
		for key in ["counter","counter_fill","desk"]:
			lights[key].light_energy=lights[key].get_meta("base")*counter
		for key in ["return","lab_sign","safelight","dev_glow","lab_west","lab_gate"]:
			if lights.has(key):lights[key].light_energy=lights[key].get_meta("base")*lab
	if stage=="ring" and g.elapsed_step<1.6:
		lights.desk.light_energy=.05+smoothstep(.0,.75,g.elapsed_step)*.96
		lights.counter.light_energy=smoothstep(.21,1.21,g.elapsed_step)*2.61
	var counter_power:=clampf(lights.counter.light_energy/2.61,.0,1.)
	g.room.counter_bulb.emission_energy_multiplier=4.6*counter_power*counter_power
	foyer.fixtures.fuses.light_energy=.5 if stage=="power" else .039
	foyer.fixtures.silk.light_energy=warm*(1.55 if stage=="shoes" else .512)
	foyer.fixtures.flower.light_energy=.031+(.26+.083*sin(sim_time*3.17))*g.player.aim if stage=="clip" else .0

func work_for_stage()->String:
	return {"power":"fuse","crop":"crop","double":"double","offscreen":"backphoto"}.get(stage,"")

func show_work(id:String)->void:
	g.player.set_aim(false,true)
	g.player.animate(0.)
	g.focus_level=0.
	g.guide_time=.0
	g.new_goal=.0
	g.hint_time=.0
	g.notice_time=.0
	g.interaction=""
	plate.slip=false
	warning_time=.0
	detail_phase=.0
	if id=="backphoto":add("watch")
	if id=="fuse":
		board_index=0
		g.player.head.global_position=Foyer.BOX+Vector3(.0,.032,-1.337)
		g.player.head.look_at(Foyer.BOX+Vector3(-.47,.0,-.021))
		g.player.head.fov=47.
		g.player.viewmodel.hide()
		g.player.fill.hide()
		g.player.torch.hide()
	else:g.sound.paper()
	panel(id,{"matched":"take","fuse":"circuit0","crop":"expose","double":"expose","backphoto":"take"}.get(id,"back"))

func warn(msg:String)->void:
	warning=msg
	warning_time=3.
	g.sound.fx("button",-15.3,.69)

func reset_crop()->void:
	facts.cropx=3
	facts.cropy=0
	facts.enlarge=4
	facts.grade=1
	facts.developed=false

func crop_step(direction:Vector2i)->void:
	if not facts.get("developed",false):return
	facts.cropx=clampi(int(facts.cropx)+direction.x,-6,6)
	facts.cropy=clampi(int(facts.cropy)+direction.y,-4,4)
	g.sound.fx("lockstep",-17.,1.21)

func crop_zoom(direction:int)->void:
	if not facts.get("developed",false):return
	facts.enlarge=clampi(int(facts.enlarge)+direction,0,5)
	g.sound.fx("lockstep",-15.,.95)

func print_action()->void:
	if detail_phase>0.:return
	if work=="crop" and facts.get("developed",false):
		if facts.enlarge!=0:
			warn("还有人被挡在边框外面。再缩小一格。")
			return
		if facts.cropx!=0 or facts.cropy!=0:
			warn("把整圈黑边移入白色的裁框。")
			return
	detail_phase=.001
	g.sound.fx("lever",-10.,.957)

func work_tick(dt:float)->void:
	if not story():
		super.work_tick(dt)
		return
	ui_timer+=dt
	warning_time=maxf(.0,warning_time-dt)
	if work=="fuse":g.scene_refresh=2
	if detail_phase>.0 and work in ["crop","double"]:
		var prev:=detail_phase
		detail_phase+=dt
		if prev<.524 and detail_phase>=.524:g.sound.fx("liquid",-17.,1.172,1.46)
		if detail_phase>=1.41:
			g.sound.paper()
			detail_phase=0.
			if work=="crop":
				if not facts.get("developed",false):
					facts.developed=true
					ui_timer=.0
					save(false)
				else:
					add("whole")
					panel("whole","take")
			elif work=="double":
				facts.proofs=mini(3,int(facts.get("proofs",0))+1)
				if int(facts.proofs)==2:
					g.sound.fx("r37_shear1",-17.,.64)
				if int(facts.proofs)==3:add("repeat")
				save(false)

func switch_circuit(n:int)->void:
	if n not in [0,1,2]:return
	board_index=n
	var b:=int(facts.get("breakers",0))
	if n==2 and b!=3:
		warn("柜台没亮。台灯要等两路都通了才能亮。")
		g.sound.fx("blackout",-12.,1.287)
		facts.breakers=0
	else:
		facts.breakers=b^(1<<n)
		g.sound.fx("lever",-11.,.84+.13*n)
		warning_time=.0
	foyer.set_switches(int(facts.breakers))
	if facts.breakers==7:
		resume()
		g.sound.ring_cool=1.49
		advance("ring")
		g.say_notice("取件联上……写着今天的日期。",3.8)

func adjust(v:Vector2i)->bool:
	match work:
		"sleeve37":return turn(v.x+v.y)
		"book":
			if v.y!=0:turn(v.y)
			else:change_tab(section+v.x)
			return true
		"fuse":
			board_index=posmod(board_index+v.x+v.y,3)
			g.ui.chosen="circuit"+str(board_index)
			g.ui.keyboard=true
			g.sound.fx("ui",-15.)
			return true
		"crop":
			if detail_phase<=.0:crop_step(v)
			return true
	return super.adjust(v)

func turn(n:int)->bool:
	if work=="sleeve37":
		sleeve.select(self,sleeve.selected+n)
		return true
	if work=="book":
		leaf=posmod(leaf+n,maxi(1,entries().size()))
		g.sound.paper()
		return true
	if work=="crop":
		if detail_phase<=.0:crop_zoom(n)
		return true
	return super.turn(n)

func primary()->bool:
	match work:
		"letter":action("accept")
		"matched","backphoto","whole":action("take")
		"fuse":switch_circuit(board_index)
		"crop","double":action("expose")
		"book":action(book_button())
		"sleeve37":turn(1)
		"inspect37","ticket":action("back")
		_:return super.primary()
	return true

func action(id:String)->void:
	if id=="":return
	if work=="roll":
		match id:
			"begin37":
				if story_save.is_empty():start("rain")
				else:panel("replace","back")
			"read37":
				if not story_save.is_empty():start(story_save.stage,story_save)
			"trial_menu":panel("trials","continue37" if not trial_save.is_empty() else "light37")
			_:super.action(id)
		return
	if work=="trials":
		if id=="back":load_menu()
		else:
			work="roll"
			super.action(id)
		return
	if work=="replace":
		if id=="begin37":start("rain")
		else:load_menu()
		return
	if not story():super.action(id);return
	if id=="hint37":prompt_hint();return
	match work:
		"letter":
			if id in ["accept","back"]:step_outside()
			return
		"matched":
			if id in ["take","back"]:
				resume()
				g.sound.fx("cycle",-15.,.828)
				g.new_goal=8.
			return
		"fuse":
			if id.begins_with("circuit"):switch_circuit(int(id.right(1)))
			if id=="reset37":
				facts.breakers=0
				foyer.set_switches(0)
				warning_time=.0
		"crop":
			if detail_phase>0.:return
			if id=="expose":print_action()
			elif id=="reset37":reset_crop()
			elif id=="wider":crop_zoom(-1)
			elif id=="closer":crop_zoom(1)
			elif id=="panleft":crop_step(Vector2i.LEFT)
			elif id=="panright":crop_step(Vector2i.RIGHT)
			elif id=="panup":crop_step(Vector2i.UP)
			elif id=="pandown":crop_step(Vector2i.DOWN)
		"whole":
			if id in ["back","take"]:play_event("whole","turn")
			return
		"backphoto":
			if id in ["back","take"]:
				resume()
				facts.proofs=0
				advance("double")
			return
		"double":
			if detail_phase>0.:return
			if id=="expose":
				if int(facts.get("proofs",0))==3:play_event("repeat","enter_studio")
				else:print_action()
			elif id=="reset37":facts.proofs=0
		"book":
			if id=="page_next":turn(1)
			elif id=="page_prev":turn(-1)
			elif id=="sleeve37" and sleeve.available(self):
				sleeve.open(self)
			elif id.begins_with("tab37_"):change_tab(int(id.right(1)))
			elif id=="trace":
				map_trace=not map_trace
				trace_lane()
			elif id in ["replay37","enlarge37","photo37"] and not entries().is_empty():
				var record:String=entries()[clampi(leaf,0,entries().size()-1)]
				if id=="replay37" and section!=2 and not Guide.RECORDS[record][3].is_empty():play_event(record,"",true)
				else:
					page_id=record
					panel("inspect37","back")
		"sleeve37":
			if id=="back":reopen_book()
			elif id.begins_with("impression"):sleeve.select(self,int(id.right(1)))
			return
		"inspect37":
			if id=="back":reopen_book()
			return
	if id=="back":
		g.sound.paper()
		resume()
		save(false)
