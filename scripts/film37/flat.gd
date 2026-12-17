extends "res://scripts/film37/vault.gd"
## Chapter four. Record physical experiments, rather than counting visits.
const Flat=preload("res://scripts/film37/flat_set.gd")
const Taps=preload("res://scripts/film37/tapping.gd")
const FLAT_STAGES=["wash37","call37","greet37","verify37","seat37","watch37","knock37","escape37"]
const ALTER={"fish":"把鱼翻个面","news":"把报纸翻过来","tv":"拔掉电视插头","bowl":"把碗移开","letters":"翻开新的一页"}
const SIGNS={"fish":"空盘子","news":"空白的报纸","tv":"还在播放的电视","bowl":"妈妈的勺子","letters":"写满的作业纸"}
const FALLBACK=Vector3(16.753,.018,-3.624)
const LAB=Vector3(1.258,1.302,-3.614)
const STAND_POINT=Vector3(-1.936,.016,2.786)
const BEHIND_SEAT=Vector3(5.782,.016,1.726)
var apartment
var taps=Taps.new()
var watch:=.0
var watch_span:=10.
var look_for:=""
var spoon_tick:=.0
var knock_t:=.0
var music_tv:=.0
var last_word:=""
var last_mark:=.0
var flash_home:=.0
var stepped_in:=false
var last_alert:=.0
var frame_lens:Camera3D

func in_flat()->bool:return story() and stage in FLAT_STAGES

func offsite_zone()->int:return 5 if in_flat() else super.offsite_zone()

func prepare_flat()->void:
	if not is_instance_valid(apartment):
		apartment=Flat.new()
		g.view.add_child(apartment)
		taps.glass.connect(apartment.knock)
		apartment.hide()

func before_start(data:Dictionary,retry:bool)->void:
	super.before_start(data,retry)
	if not story():return
	taps.reset(facts)
	watch=.0
	look_for=""
	flash_home=.0
	knock_t=1.
	spoon_tick=1.
	music_tv=.0
	last_alert=.0
	last_mark=.0
	last_word=""
	stepped_in=false
	if stage=="watch37":stage="seat37"
	if in_flat():
		var idx:=int(facts.get("looking_for",-1))
		if idx>=0 and idx<Flat.CURTAIN.size() and facts.get("tried_"+Flat.CURTAIN[idx],false):
			look_for=Flat.CURTAIN[idx]
	if stage=="corridor37":prepare_sitting()

func after_start(data:Dictionary,retry:bool)->void:
	super.after_start(data,retry)
	if not story():return
	if in_flat():
		g.current_zone=5
		if stage=="knock37" and g.mode=="play":at_frame()
	elif stage=="corridor37":
		g.teach("Shift　快跑到红灯下　　　左键　闪光",5.4)

func stop()->void:
	close_lens()
	if is_instance_valid(apartment):apartment.hide()
	stepped_in=false
	taps.queue.clear()
	super.stop()

func state()->Dictionary:
	if in_flat():
		taps.snapshot(facts)
		facts.looking_for=Flat.CURTAIN.find(look_for)
	var info:=super.state()
	if stage=="watch37":
		# An interrupted timer restarts beside the camera, with no evidence lost.
		var here:=Flat.ROOT+STAND_POINT
		info.stage="seat37"
		info.place=[here.x,here.y,here.z,.87,-.377]
		info.work=""
	return info

func anchor()->Array:
	var p:Vector3=Flat.START
	var to:Vector3=Flat.VIEW
	match stage:
		"wash37":pass
		"call37":
			p=Vector3(-4.963,.017,-.779)
			to=Vector3(2.431,1.41,-1.378)
		"greet37":
			p=Vector3(2.392,.017,-.484)
			to=Flat.CLASS
		"verify37":
			p=Vector3(2.413,.012,-3.356)
			to=Vector3(2.369,1.443,.394)
		"seat37","watch37":
			p=STAND_POINT
			to=Flat.WATCH
		"knock37":
			p=BEHIND_SEAT
			to=Flat.MANTEL
		"escape37":
			p=BEHIND_SEAT
			to=Vector3(2.073,1.339,6.593)
		"corridor37":return [FALLBACK,LAB]
		_:return super.anchor()
	return [Flat.ROOT+p,Flat.ROOT+to]

func valid_place(values:Array)->bool:
	if stage=="corridor37":return false
	if in_flat():return apartment.plan.clear(Vector3(values[0],values[1],values[2]),.178)
	return super.valid_place(values)

func world_phase()->int:
	if stage in ["corridor37","film37"]:return P.THIRD_BATH
	return super.world_phase()

func apply_stage(instant:bool)->void:
	super.apply_stage(instant)
	if not story():return
	if stage=="passage37":
		prepare_flat()
	if in_flat():
		prepare_flat()
		apartment.construct(g.room.lib,g.opts.quality)
		g.room.hide()
		apartment.show()
		g.current_zone=5
		if instant or not stepped_in:
			apartment.reset_room()
			spoon_tick=.794
			music_tv=.0
			knock_t=1.
		stepped_in=true
		g.player.camera_owned=stage not in ["watch37","knock37"]
		if not g.player.camera_owned:g.player.set_aim(false,true)
		if stage=="watch37":
			watch_span=16. if g.opts.assist else 10.
			watch=watch_span
		elif stage!="knock37":watch=.0
		if instant:apartment.tick_room(.0,g.player.eye(),facts,stage,watch,[.0,.0,.0],true)
		soundtrack("broken" if stage=="escape37" else "evening",-16. if stage=="escape37" else -17.,true,"Weather")
	else:
		if is_instance_valid(apartment):apartment.hide()
		stepped_in=false
	if stage=="corridor37":
		soundtrack("")
		prepare_sitting()
		g.saved_sanctuary=false
		g.room.sync(P.THIRD_BATH,0,g.notes,true)
		g.room.update_nav()
		g.player.strain=.0
		g.player.fatigue=.0
		g.player.set_aim(false,true)
		g.player.camera_owned=true
		g.preview_time=.0
		g.cooldown=.0
		g.shock=.064 if g.opts.reduced else .225
		g.entity.sync(P.THIRD_BATH,not instant)
		g.entity.last_start=Vector3(19.578,.01,-3.637)
		g.entity.main.position=g.entity.last_start
		g.entity.main.rotation.y=-PI*.5
		g.entity.wait+=.263
		g.teach("Shift　快跑到红灯下　　　左键　闪光",5.4)

func save(feedback:=true)->void:
	if stage=="corridor37":return
	super.save(feedback)

func advance(id:String)->void:
	super.advance(id)
	if id=="corridor37":g.store.record(slot,state(),false)

func point(id:String)->Dictionary:
	if in_flat():return apartment.interactive.get(id,{})
	return super.point(id)

func one_sided()->bool:return journal.has("fish") or journal.has("news")
func repeating()->bool:return journal.has("bowl") or journal.has("tv") or journal.has("letters")

func inspect_home()->String:
	if not look_for.is_empty() and not journal.has(look_for):return look_for
	if not one_sided():return "fish"
	if not repeating():return "bowl"
	return "mounted"

func objective()->Array:
	if in_flat() and stage=="verify37":
		var goal:=super.objective()
		if look_for!="":
			goal[0]="举起相机，拍下"+SIGNS[look_for]
			goal[1]="刚才碰过的东西变了。"
			goal[2]="靠近"+SIGNS[look_for]+"，右键取景，准星对准刚才的位置，等框合拢后按左键。"
		elif one_sided():
			goal[0]="试试他们能不能停下来，拍下证据"
			goal[1]="电视还开着。妈妈还在搅碗，宁宁还在写字。"
			goal[2]="在厨房按 E 挪开妈妈手里的碗，或在客厅拔掉电视插头。取景拍下结果。"
		elif repeating():
			goal[0]="找一找，什么东西没有背面"
			goal[1]="爸爸在看报，盘里的鱼也还没翻过来。"
			goal[2]="到餐桌前按 E 翻鱼，或者请爸爸把报纸翻过来，对着它拍张照。"
		return goal
	return super.objective()

func goal_point()->Vector3:
	if in_flat():
		var key:String={"wash37":"tap","call37":"flat_room","greet37":"little","verify37":inspect_home(),"seat37":"mounted","watch37":"framed","knock37":"framed","escape37":"exit37_1"}[stage]
		if stage=="escape37" and g.hint_level>=2:key="exit37_2"
		return point(key).get("pos",Flat.ROOT+Flat.START)
	if stage in ["corridor37","film37"]:return g.TRAY_VIEW
	return super.goal_point()

func task_targets()->Dictionary:
	if stage=="corridor37":return {}
	if not in_flat():return super.task_targets()
	var tasks:Dictionary={"tap":"拧开水龙头","melon":"看看挖好的瓜心","mum":"看看妈妈","dad":"看看爸爸的报纸"}
	match stage:
		"wash37","call37":tasks.flat_room="叫宁宁吃饭" if stage=="call37" else "敲门"
		"greet37":tasks.little="叫她吃饭"
		"verify37","seat37":
			tasks.erase("dad")
			for key in ALTER:
				if journal.has(key):tasks[key]="再看看"+SIGNS[key]
				else:tasks[key]="查看变化　·　取景拍照" if facts.get("tried_"+key,false) else ALTER[key]
			tasks.framed="看一眼沙发后的相框"
			tasks.mounted="在这里放相机" if stage=="verify37" else "摆好相机　·　延时快门"
		"watch37","knock37":return {"framed":"敲一敲玻璃","mounted":"取回相机" if stage=="watch37" else "相机还没拍完"}
		"escape37":return {"exit37_0":"推开 301","exit37_1":"推开 301","exit37_2":"推开 301"}
	if stage=="seat37" and look_for!="":tasks.mounted="放下相机　·　延时快门"
	return tasks

func activate(id:String)->void:
	if stage=="passage37" and id=="home":
		g.player.place(Flat.ROOT+Flat.START,Flat.ROOT+Flat.VIEW)
		g.player.lit=false
		g.transition=.99
		g.sound.fx("unlock",-9.,.696)
		advance("wash37")
		add("meal37")
		speak(["flatdoor"],"supper")
		return
	if not in_flat():super.activate(id);return
	if not task_targets().has(id):return
	match id:
		"tap":
			apartment.drips=1.53
			g.sound.at("r37_water",Flat.ROOT+Flat.FAUCET,-9.,1.,4.)
			if stage=="wash37":
				if facts.get("heard_under37",false):add("washvoice")
				add("flowerpot")
				advance("call37")
				if journal.has("washvoice"):
					speak(Guide.RECORDS.washvoice[3]+Guide.RECORDS.flowerpot[3],"dinner")
				else:play_event("flowerpot","dinner")
			else:g.say_notice("我把手伸进水里，手背还是干的。",3.)
		"melon":speak(["flatnews"])
		"mum":speak(["flathello"])
		"dad":speak(["flatnote","flatgame","flatlearn","flatsmart"]);add("secret37")
		"flat_room":
			if stage=="wash37":
				g.sound.fx("r37_door1",-11.)
				g.say_notice("先去厨房把手洗了吧。",2.66)
			else:
				g.sound.fx("creak",-12.,1.19)
				advance("greet37")
				g.player.face(Flat.ROOT+Flat.CLASS+Vector3.UP*.348)
				speak(["flatpage"])
		"little":
			g.player.face(Flat.ROOT+Flat.CHAIRS[1]+Vector3.UP*1.114)
			advance("verify37")
			add("stranger")
			speak(["flatwho","flatstay","flatstare"],"notice37")
		"framed":
			if stage=="watch37":
				watch=.0
				g.sound.fx("r37_frame1",-8.)
				g.player.face(Flat.ROOT+Flat.MANTEL)
				advance("knock37")
				apartment.knock(true)
				play_event("glasshand","listen37")
			elif stage=="knock37":at_frame()
			else:sent_back()
		"mounted":
			if stage=="verify37":
				g.say_notice("爸爸把桌布绣了个十字。我还要用相机拍照。",3.02)
			elif stage=="seat37":
				if journal.has("secret37"):set_timer()
				else:hear_signal("ready37")
			elif stage=="watch37":take_back(false)
		"exit37_0","exit37_1","exit37_2":
			if id=="exit37_2" and facts.get("found_door",false):
				g.player.place(FALLBACK,LAB)
				g.player.lit=false
				g.transition=.823
				g.sound.fx("r37_shear1",-10.,.671)
				advance("corridor37")
				voice("flattear")
			elif id=="exit37_2":
				g.say_notice("门锁着。用取景器看清镜子里的花。",2.9)
			else:
				g.player.place(Flat.ROOT+STAND_POINT,Flat.ROOT+Vector3(.346,1.676,6.69))
				g.transition=.761
				g.sound.fx("r37_shear0",-11.,.726)
				g.say_notice("门背后，还是这张桌子。举起相机，找那片短花瓣。",4.4)
				voice("flatwrong")
				save(false)
		_:
			if id in ALTER:experiment(id)

func sent_back()->void:
	if last_alert>.0:return
	last_alert=2.172
	g.player.place(Flat.ROOT+Vector3(1.924,.01,3.944),Flat.ROOT+Flat.SOFA+Vector3.UP*1.2)
	g.transition=.588
	g.sound.fx("r37_release1",-9.,.684)
	g.say_notice("三个人都在盯着我手里的相机。",3.127)
	voice("flatcaught")

func hear_signal(follow:String)->void:
	facts.door_game=true
	add("secret37")
	save(false)
	speak(["flatknocking","flatgame","flatlearn","flatsmart"],follow)

func set_timer()->void:
	look_for=""
	g.sound.fx("r37_brass",-9.,1.193)
	g.player.face(Flat.ROOT+Flat.SOFA+Vector3.UP*1.118)
	advance("watch37")
	g.player.strain=.0
	g.player.fatigue=.0
	voice("flatpose")

func take_back(expired:bool)->void:
	watch=.0
	if expired:
		facts.retry_watch=true
		flash_home=1.
		g.sound.fx("r37_release0",-7.,.873)
		g.player.place(Flat.ROOT+STAND_POINT,Flat.ROOT+Flat.WATCH)
		g.transition=.714
		g.say_notice("快门响了。再试一次，沿着沙发外侧绕过去。",4.363)
		voice("flatcaught")
	advance("seat37")

func experiment(id:String)->void:
	if journal.has(id):
		g.say_notice(Guide.RECORDS[id][1],4.56)
		return
	look_for=id
	if not facts.get("tried_"+id,false):
		facts["tried_"+id]=true
		match id:
			"bowl","fish":g.sound.fx("r37_ceramic",-8.,.862)
			"tv":g.sound.fx("button",-8.,.788)
			"letters","news":g.sound.paper()
	else:g.sound.fx("focus",-14.,.827)
	g.new_goal=6.
	g.teach("右键　举起相机　　　　左键　拍下"+SIGNS[id],6.171)
	save(false)

func focus_target()->Vector3:
	if in_flat():
		if look_for!="" and stage in ["verify37","seat37"] and float(apartment.shown.get(look_for,.0))>.751:
			return point(look_for).pos
		return Vector3.INF
	return super.focus_target()

func result()->void:
	if not in_flat() or look_for=="":super.result();return
	var k:=look_for
	look_for=""
	prints[k]=prints.get(stage,"")
	prints.erase(stage)
	add(k)
	voice(Guide.RECORDS[k][3][0])
	g.say_notice("拍下了"+SIGNS[k]+"。",2.64,g.COOL)
	if one_sided() and repeating() and stage=="verify37":
		knock_t=1.99
		facts.door_game=journal.has("secret37")
		advance("seat37")
	else:
		g.new_goal=6.723
		save()

func after_words(id:String)->void:
	match id:
		"supper":g.teach("妈妈在厨房等我。　　　　M　地图",5.813)
		"dinner":g.teach("宁宁住在山水画右边的房间。",5.)
		"notice37":g.teach("试着碰一碰餐桌上的鱼，或动动厨房里的碗。",6.3)
		"ready37":set_timer()
		"game37":
			g.teach("把旧相机安在餐桌的铜十字上。",6.49)
			g.new_goal=6.194
			save(false)
		"listen37":at_frame()
		"again37":at_frame()
		"stolen37":
			g.player.place(Flat.ROOT+Vector3(1.992,.014,1.534),Flat.ROOT+Vector3(3.901,1.161,1.67))
			apartment.attention.fill(.0)
			g.sound.fx("r37_release2",-8.3,.724)
			g.transition=.497
			advance("escape37")
			play_event("stolen37","doors37")
		"doors37":
			g.player.face(Flat.ROOT+Vector3(2.431,1.337,6.53))
			save(false)
			g.teach("右键取景　·　找出缺了一小截的那朵白花",7.4)
		"silence37":
			g.new_goal=7.4
			save(false)
		_:super.after_words(id)

func gameplay(dt:float)->void:
	super.gameplay(dt)
	if not in_flat():return
	last_alert=maxf(.0,last_alert-dt)
	if stage=="watch37":
		var old:=watch
		watch=maxf(.0,watch-dt)
		if ceili(watch)<ceili(old):g.sound.fx("r37_door0",-15.,1.721)
		if watch<=.0:take_back(true)
	elif stage=="seat37":
		knock_t-=dt
		if knock_t<=.0:
			knock_t=3.041
			apartment.knock(true)
			g.sound.at("r37_frame1",Flat.ROOT+Flat.MANTEL,-6.,.837,15.)
			g.sound.describe("〔 沙发背后，有人在敲玻璃 〕",2.571)
			if not journal.has("secret37"):
				hear_signal("game37")
				return
		var dist:float=g.player.position.distance_to(Flat.ROOT+Flat.MANTEL*Vector3(1.,.0,1.))
		if dist<1.523:sent_back()
	elif stage=="escape37" and g.player.aiming and g.player.aim>.487:
		var p:Vector3=point("exit37_2").pos
		var away:Vector3=p-g.player.eye()
		var ray:Vector3=g.player.forward()
		if away.dot(ray)>.0 and away.distance_to(away.dot(ray)*ray)<.397+away.length()*.102 and g.room.line_open(g.player.eye(),p,.24):
			if not facts.get("found_door",false):
				facts.found_door=true
				g.sound.fx("focus",-12.)
				g.say_notice("五瓣，有一片短了。",2.617,g.COOL)
				save(false)

func light_tick(dt:float)->void:
	super.light_tick(dt)
	if not story():return
	if stage=="passage37" and not apartment.prepared:
		# Generate while the passage is still fading in, before the door opens.
		if g.mode=="dialogue" or g.transition>.31 or g.mode=="play":
			apartment.generate_part(g.room.lib,g.opts.quality)
	if not in_flat():return
	if apartment.detail!=g.opts.quality:apartment.set_quality(g.opts.quality)
	var word:=""
	var shift:=dt if g.mode=="play" else .0
	if g.mode=="dialogue" and not g.lines.is_empty() and not replaying:
		word=g.lines[g.line_index][3]
		shift=clampf(g.line_elapsed-(last_mark if last_word==word else .0),.0,.077)
		last_mark=g.line_elapsed
	if word=="tracefingers" and word!=last_word:apartment.ink_on_water=4.68
	if word=="flatguide":
		if word!=last_word:
			g.line_from=g.player.head.global_transform
			var towards:Vector3=Flat.ROOT+Vector3(2.431,1.337,6.53)
			g.line_target=Transform3D(Basis.looking_at(g.line_from.origin.direction_to(towards)),g.line_from.origin)
		var blend:=1. if g.opts.reduced else smoothstep(.0,2.1,g.line_elapsed)
		g.player.head.global_transform=g.line_from.interpolate_with(g.line_target,blend)
	last_word=word
	var stare:=[.0,.0,.0]
	if word in ["flathello","flatstay","flatdoor","flatwash"]:stare[0]=.713
	if word in ["flatwho","flatstay","flatstare"]:stare[1]=1.
	if word in ["flatgame","flatnews","flatnote","flatsmart"]:stare[2]=.852
	if stage=="verify37":stare[1]=1.
	if stage=="seat37" and not facts.get("door_game",false):stare[1]=1.
	flash_home=maxf(.0,flash_home-shift*2.84)
	var finger_dt:=dt if g.mode=="work" and work=="rhythm" else shift
	apartment.tick_room(shift,g.player.eye(),facts,stage,watch,stare,false,g.opts.reduced,flash_home,finger_dt)
	for actor in apartment.relatives:actor.speak_curve(word,g.line_elapsed)
	if shift<=.0 or stage=="escape37":return
	music_tv-=shift
	if music_tv<=.0:
		g.sound.at("r37_launch",Flat.ROOT+Vector3(1.129,1.118,1.376),-16.,1.,7.45)
		music_tv+=6.4
	spoon_tick-=shift
	if spoon_tick<=.0:
		spoon_tick+=TAU/3.49*3.
		g.sound.at("r37_ceramic",Flat.ROOT+Flat.BOWL,-13.,1.136,6.743)

func survived()->void:
	if stage!="corridor37":super.survived();return
	if g.entity.main.visible:g.pieces.spray(g.entity.main.global_position+Vector3.UP*.926,1.691,true)
	g.player.strain=.0
	g.player.fatigue=.0
	g.blackout=.0
	g.current_zone=1
	g.saved_sanctuary=true
	g.sound.fx("release",-10.,.696)
	advance("film37")
	play_event("lostmeal","silence37")

func close_lens()->void:
	if is_instance_valid(frame_lens) and frame_lens.current:
		g.player.head.make_current()
		g.scene_refresh=maxi(g.scene_refresh,2)

func frame_view()->void:
	# Use a second lens in the same viewport, never a second world render.
	if not is_instance_valid(frame_lens):
		frame_lens=Camera3D.new()
		frame_lens.name="BehindTheGlass"
		frame_lens.cull_mask=1
		frame_lens.near=.022
		frame_lens.far=5.8
		frame_lens.fov=52.
		apartment.groups.FatherFrame.add_child(frame_lens)
		frame_lens.position=Vector3(.0,.0,.723)
	if not frame_lens.current:
		frame_lens.make_current()
		g.scene_refresh=maxi(g.scene_refresh,2)

func at_frame()->void:
	taps.queue.clear()
	taps.pin=4+taps.choice if taps.ready() else 0
	taps.recent=Vector2i(-1,-1)
	panel("rhythm","tap"+str(taps.pin))
	frame_view()

func work_tick(dt:float)->void:
	super.work_tick(dt)
	if work!="rhythm":return
	frame_view()
	if taps.step(g,dt):
		if taps.human:warn("还是同一个节奏。换其中一拍，听谁也会换。")
		else:g.sound.paper()
		save(false)
	if apartment.knock_age<.35:g.scene_refresh=maxi(g.scene_refresh,2)

func adjust(v:Vector2i)->bool:
	if work!="rhythm":return super.adjust(v)
	if not taps.queue.is_empty():return true
	if v.x!=0:
		if taps.pin>=4:taps.pin=4+posmod(taps.pin-4+v.x,2)
		else:taps.pin=posmod(taps.pin+v.x,4)
	elif v.y>0:taps.pin=4+taps.choice if taps.ready() else 3
	else:taps.pin=0
	if taps.pin>=4:taps.choice=taps.pin-4
	g.sound.fx("ui",-16.)
	return true

func turn(n:int)->bool:
	if work!="rhythm":return super.turn(n)
	return adjust(Vector2i(n,0))

func primary()->bool:
	if work!="rhythm":return super.primary()
	action("tap"+str(taps.pin))
	return true

func action(id:String)->void:
	if work!="rhythm":super.action(id);return
	if id=="hint37":prompt_hint();return
	if id=="back":
		close_lens()
		taps.queue.clear()
		resume()
		g.say_notice("敲一敲相框上的玻璃，还能再试。",3.6)
		save(false)
		return
	if not taps.queue.is_empty():return
	warning_time=.0
	if id=="reset37":
		taps.reset({})
		save(false)
		return
	if not id.begins_with("tap"):return
	var n:=int(id.substr(3))
	if n<0 or n>5:return
	taps.pick(n)
	if n<3:
		g.sound.fx("r37_door"+str(taps.beats(0,taps.selected)[n]),-11.)
	elif n==3:
		taps.play()
	elif not taps.ready():warn("先试两种不同的节奏。")
	elif n==4:
		close_lens()
		g.sound.fx("r37_shear0",-11.,.837)
		taps.choice=1
		g.player.face(Flat.ROOT+Flat.SOFA+Vector3.UP*1.247)
		speak(["flatwrong"],"again37")
	else:
		close_lens()
		add("answer37")
		apartment.knock(false)
		g.sound.fx("r37_frame0",-8.,1.06)
		g.player.face(Flat.ROOT+Flat.MANTEL)
		speak(["flatreal","flatfather"],"stolen37")
