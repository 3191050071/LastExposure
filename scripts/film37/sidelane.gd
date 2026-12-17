extends "res://scripts/film37/campaign.gd"
## Optional prologue. The original stage and its goal survive both ways
## through the laundry. The yard, the phone and the story use the same save.
const Yard=preload("res://scripts/film37/yard_set.gd")
const Gate=preload("res://scripts/film37/yard_gate.gd")
const NOTES37=["slots37","slip37"]
const STOPS=["main","yard37","payphone"]
var stop_index:=0
var dial=preload("res://scripts/film37/payphone.gd").new()
var yard
var laundry
var inside_yard:=false
var line_index:=0
var line_rest:=.0
var answering:=.0

func columns()->int:return int(facts.get("laundry_seen",0))&7

func before_start(data:Dictionary,retry:bool)->void:
	stop_index=0
	super.before_start(data,retry)
	inside_yard=false
	if not story() or not Guide.exterior(stage):return
	if not is_instance_valid(laundry):
		laundry=Gate.new()
		g.street.add_child(laundry)
		laundry.frame(g.room.lib)
	laundry.show()
	g.street.interactive.yard37=laundry.interactive.yard37
	line_index=clampi(int(facts.get("line37",0)),-1,1)
	line_rest=.0
	answering=.0
	if facts.get("yard37",false):occupy(true)
	else:Yard.Mounts.warm("courtyard")

func after_start(data:Dictionary,retry:bool)->void:
	super.after_start(data,retry)
	if not retry and story() and g.street.active and not inside_yard and data.get("work","")=="kiosk37":
		dial.open(self,true)
		return
	if not inside_yard:return
	g.teach("M　院内地图　　　　H　提示",6.)
	if retry:return
	var desk:String=data.get("work","")
	if desk=="rope37":crank()
	elif desk in NOTES37:panel(desk,"take")

func stop()->void:
	dial.rest(g)
	if inside_yard:occupy(false)
	if is_instance_valid(laundry):
		g.street.interactive.erase("yard37")
		laundry.hide()
	super.stop()

func valid_place(place:Array)->bool:
	if not inside_yard:return super.valid_place(place)
	return yard.plan.clear(Vector3(place[0],place[1],place[2]),.145)

func anchor()->Array:
	if inside_yard:return [Yard.ROOT+Yard.START,Yard.ROOT+Yard.VIEW]
	return super.anchor()

func occupy(want:bool)->void:
	if want and not is_instance_valid(yard):
		yard=Yard.new()
		g.view.add_child(yard)
		yard.setting(g.room.lib)
	inside_yard=want
	facts.yard37=want
	yard.visible=want
	yard.weather(g.street,want)
	if want:
		yard.align(line_index)
		yard.ringing=journal.has("loose37") and not journal.has("bridge37")
		yard.swinging=.0
		yard.update(.0,line_index,g.opts.reduced,g.opts.quality)

func through_gate(want:bool)->void:
	stop_index=0
	hold_picture(false)
	comparison=.0
	wheel_match=.0
	occupy(want)
	if want:g.player.place(Yard.ROOT+Yard.START,Yard.ROOT+Yard.VIEW)
	else:g.player.place(g.street.ROAD_ORIGIN+Gate.BACK,g.street.ROAD_ORIGIN+Gate.LOOK)
	g.player.set_aim(false,true)
	g.player.animate(.0)
	g.sound.fx("creak",-13.,1.167 if want else .875)
	g.interaction=""
	g.guide_time=.0
	g.hint_time=.0
	g.hint_level=0
	g.new_goal=7.6
	g.transition=.972
	g.scene_refresh=4
	g.notice_time=.0
	g.street.age_limit=g.street.stage_time+28.
	map_trace=false
	pencilled.clear()
	if want:
		g.teach("M　院内地图　　　　随时可以原路返回",5.8)
	elif columns()==7 and not journal.has("bridge37"):
		g.teach("电话亭在平安小食堂门口，沿洗染店这一侧往前走。",7.2)
	elif stage=="rain":g.teach("右键　举起旧照　　　M　地图",6.)
	save()

func start_dry()->bool:return not journal.has("slip37") and columns()==0

func objective()->Array:
	if not inside_yard:return super.objective()
	if columns()==7:
		return ["从信箱旁的门回北桥巷","取完衣服总从原路走。院角的木门通向信箱。","从水槽右边面向摇轮，沿墙到角上的木门。穿过走廊，推开旧信箱旁的绿门。"]
	if start_dry():
		return ["看看晾衣院里留下的字条","门口有一组旧信箱。院里的红摇轮边也夹着纸条。","跟着晾衣院的箭头拐弯。看路灯杆上的纸条，再转动红色摇轮。"]
	return ["挪开床单，看看四扇亮着的窗","摇轮可以把床单之间的缝移到三列窗户前。","站到灯下，按 E 握住摇轮，左右各停一下。把窗户当成电话的九个按键，顺序写在纸条上。"]

func chapter()->String:
	if inside_yard:return "序章　　晾衣院"
	return super.chapter()

func task_targets()->Dictionary:
	if inside_yard:return Yard.LABELS
	var result:=super.task_targets()
	if story() and g.street.active:
		result["yard37"]="推开侧门　·　晾衣院"
		result["payphone"]="拨公用电话"
	return result

func point(id:String)->Dictionary:
	if inside_yard:return yard.interactive.get(id,{})
	return super.point(id)

func goal_point()->Vector3:
	if inside_yard:return point("out37" if columns()==7 else ("slip37" if start_dry() else "rope37")).pos
	return super.goal_point()

func advance(id:String)->void:
	stop_index=0
	super.advance(id)

# An optional pencil mark never changes the live objective or checkpoint.
func choosing_stop()->bool:
	return work=="book" and section==3 and g.street.active and not inside_yard

func lane_marker()->Vector3:
	return goal_point() if stop_index==0 else point(STOPS[stop_index]).pos

func lane_approach()->Vector3:
	match STOPS[stop_index]:
		"yard37":return g.street.ROAD_ORIGIN+Gate.BACK-Vector3.BACK*.389
		"payphone":return g.street.ROAD_ORIGIN+Vector3(6.872,.015,6.159)
	return super.lane_approach()

func choose_stop(index:int)->void:
	stop_index=posmod(index,STOPS.size())
	map_trace=true
	trace_lane()
	g.sound.paper()

func trace_lane()->void:
	if not inside_yard:
		super.trace_lane()
		return
	pencilled.clear()
	if not map_trace or section!=3:return
	var destination:=Vector3(.0,.02,4.673)
	if columns()==7:destination=Yard.START
	elif start_dry():destination=Vector3(1.109,.02,4.724)
	pencilled=yard.plan.path(g.player.position,Yard.ROOT+destination)

func hold_picture(want:bool)->void:
	if not inside_yard:super.hold_picture(want)

func road_tick(dt:float)->void:
	if not inside_yard:
		super.road_tick(dt)
		return
	g.current_zone=0
	g.interaction=nearest(g.player.eye(),g.player.forward())
	yard.update(dt,line_index,g.opts.reduced,g.opts.quality)

func activate(id:String)->void:
	if not story() or not g.street.active:
		super.activate(id)
		return
	if id=="yard37" and not inside_yard:through_gate(true)
	elif id=="payphone" and not inside_yard:
		stop_index=0
		dial.open(self)
	elif not inside_yard:super.activate(id)
	elif id=="out37":through_gate(false)
	elif id in NOTES37:
		add(id)
		g.sound.paper()
		panel(id,"take")
		save(false)
	elif id=="rope37":crank()

func crank()->void:
	add("slip37")
	line_rest=.0
	answering=.0
	g.player.set_aim(false,true)
	g.interaction=""
	g.hint_time=.0
	g.new_goal=.0
	g.guide_time=.0
	g.notice_time=.0
	panel("rope37","back")
	g.transition=.512 if not g.opts.reduced else .0
	crank_view()
	save(false)

func crank_view()->void:
	g.scene_refresh=3
	g.player.head.global_position=Yard.ROOT+Yard.POSITION
	g.player.head.look_at(Yard.ROOT+Yard.AIM)
	g.player.head.fov=49.5

func move_rope(step:int)->void:
	var requested:=clampi(line_index+step,-1,1)
	if requested==line_index:
		g.sound.fx("lockstep",-15.,1.07)
		return
	g.sound.fx("lever",-13.4,1.11 if step>0 else .92)
	g.sound.fx("curtain",-13.84,.80 if step>0 else .96)
	line_index=requested
	line_rest=.0
	facts.line37=line_index
	save(false)

func work_tick(dt:float)->void:
	super.work_tick(dt)
	if work=="kiosk37":
		dial.tick(self,dt)
		return
	if work!="rope37" or not inside_yard:return
	crank_view()
	yard.update(dt,line_index,g.opts.reduced,g.opts.quality)
	g.street.present(dt)
	if not is_equal_approx(yard.drift,line_index):return
	line_rest+=dt
	answering=maxf(.0,answering-dt)
	if line_rest<.338:return
	var bit:=1<<(line_index+1)
	if (columns()&bit)==0:
		facts.laundry_seen=columns()|bit
		g.sound.fx("paper0",-18.7,1.06)
		if columns()==7:add("panes37")
		save(false)
	if columns()==7 and not journal.has("loose37") and not journal.has("bridge37") and line_index==0 and line_rest>1.191:
		yard.ringing=true
		answering=4.25
		add("loose37")
		g.sound.at("ring",Yard.ROOT+Yard.pane_center(5)+Vector3.BACK*.9,-10.,.837,13.)
		save(false)

func adjust(v:Vector2i)->bool:
	if work=="kiosk37":dial.move(g,v);return true
	if work=="rope37":move_rope(v.x+v.y);return true
	return super.adjust(v)

func turn(n:int)->bool:
	if choosing_stop():
		choose_stop(stop_index+signi(n))
		return true
	if work=="kiosk37":dial.move(g,Vector2i(0,signi(n)));return true
	if work=="rope37":move_rope(signi(n));return true
	return super.turn(n)

func primary()->bool:
	if work=="kiosk37":action(g.ui.action_id());return true
	if work in NOTES37 or work=="rope37":action("back");return true
	return super.primary()

func action(id:String)->void:
	if choosing_stop() and (id.begins_with("pin_") or id.begins_with("bay_")):
		var index:=STOPS.find(id.substr(4))
		if index>=0:choose_stop(index)
		return
	if work=="kiosk37":
		dial.action(self,id)
		return
	if not inside_yard or (work!="rope37" and work not in NOTES37):
		super.action(id)
		return
	if id=="hint37":prompt_hint()
	elif id in ["back","take"]:
		g.sound.paper()
		resume()
		g.scene_refresh=3
		g.new_goal=7.
		save(false)
	elif work=="rope37":
		if id=="reset37":move_rope(-line_index)
		elif id=="line_left":move_rope(-1)
		elif id=="line_right":move_rope(1)

func after_words(id:String)->void:
	if id==dial.CANCEL:
		dial.hangup(self)
		g.teach("刚才那通电话，可以在手册的声音回放里再听一次。",6.)
		g.new_goal=6.
		save(false)
	else:super.after_words(id)

func light_tick(dt:float)->void:
	super.light_tick(dt)
	if dial.lifted:dial.follow(g)
