extends "res://scripts/film37/campaign.gd"
## Chapter two. Keep the physical sets in one world to make a transition
## between the two ends of the telephone possible without a loading screen.
const Party=preload("res://scripts/film37/birthday.gd")
const Ward=preload("res://scripts/film37/ward.gd")
const PLUGS=[["一","二","三","门诊"],["16","17","18","19"],["04","21","69","86"]]
const WIRING=[2,1,3]
const MEMORY_DOOR=Vector3(1.636,.013,-1.915)
const TRIP=Vector3(1.429,.015,-2.774)
const DEPART=Vector3(1.75,1.411,1.08)
const PATIENTS=["许兰","林海棠","孟春梅","周建国"]
const UNITS=["棉纺厂","邮电所","北桥巷车行","永安照相馆"]
var party
var ward
var wires:=[0,0,0]
var line_select:=0
var timeout:=.0
var strike:=.0
var listener:=.0
var last_warning:=0
var reading_directory:=false

func in_hospital()->bool:
	return story() and stage in ["ward","bed","exchange"]

func build_ward()->void:
	if is_instance_valid(ward):return
	ward=Ward.new()
	g.view.add_child(ward)
	ward.build_ward(g.room.lib,g.opts.quality)
	ward.hide()

func before_start(data:Dictionary,retry:bool)->void:
	super.before_start(data,retry)
	if not story():return
	strike=.0
	reading_directory=false
	listener=.0
	timeout=.0
	line_select=clampi(int(facts.get("channel",0)),0,2)
	last_warning=0
	var wired:=int(facts.get("switches",0))
	wires=[wired%4,(wired/4)%4,(wired/16)%4]
	if retry:
		if stage=="birthday":facts.erase("arrangement")
		if stage=="exchange":wires=[0,0,0]
		if stage=="lights37":lamps.reset()

func state()->Dictionary:
	if story():
		if stage=="birthday":facts.arrangement=party.pack()
		if in_hospital():
			facts.switches=wires[0]+4*wires[1]+16*wires[2]
			facts.channel=line_select
	return super.state()

func after_start(data:Dictionary,retry:bool)->void:
	super.after_start(data,retry)
	if not story():return
	if stage=="flight":
		g.player.strain=.0
		g.player.fatigue=.0
		g.teach("Shift　跑向红灯　　　　左键　闪光",5.)
		return
	if not retry:
		match data.get("work",""):
			"arrange":
				if stage=="birthday":arrange()
			"lamps":
				if stage=="lights37":enter_work("lamps")
			"switchboard":
				if stage=="exchange":panel("switchboard","connect37")
			"roster","bedcard","directory":
				if in_hospital():panel(data.work,"take")
	if in_hospital():g.current_zone=0

func valid_place(values:Array)->bool:
	if stage=="flight":return false
	if in_hospital():
		var p:=Vector2(values[0],values[2])
		var local:=p-Vector2(Ward.ROOT.x,Ward.ROOT.z)
		if not Ward.CORRIDOR.has_point(local) and not Ward.ROOM.has_point(local) and not Ward.NURSE.has_point(local):return false
		for b in ward.blocks:
			if b.rect.grow(.174).has_point(p):return false
		return true
	return super.valid_place(values)

func stop()->void:
	if is_instance_valid(party):party.unmount()
	if is_instance_valid(ward):ward.hide()
	g.room.show()
	super.stop()

func anchor()->Array:
	match stage:
		"candles":return [TRIP,party.point()]
		"ward":return [Ward.ROOT+Ward.START,Ward.ROOT+Ward.VIEW]
		"bed":return [Ward.ROOT+Vector3(-.346,.014,-.39),point("bed37").pos]
		"exchange":return [Ward.ROOT+Vector3(-3.642,.014,-1.134),Ward.ROOT+Vector3(-1.47,1.526,-.54)]
		"lights37":return [MEMORY_DOOR,g.room.interactive.large_camera.pos]
		"apparition":return [MEMORY_DOOR,lamps.TARGET]
		"flight":return [TRIP,DEPART]
	return super.anchor()

func apply_stage(instant:bool)->void:
	super.apply_stage(instant)
	if not story():return
	var studio:bool=stage in ["birthday","candles"]
	if studio:
		if not is_instance_valid(party):
			party=Party.new()
			g.room.add_child(party)
			party.build(g.room)
		party.mount(facts,stage=="candles")
	elif is_instance_valid(party):party.unmount()
	if in_hospital():
		build_ward()
		if not ward.visible:ward.reset()
		ward.show()
		g.room.hide()
	else:
		if is_instance_valid(ward):ward.hide()
		g.room.show()
	if stage in ["lights37","apparition"]:
		lamps.mount(g.room)
		if stage=="apparition":
			lamps.slide=lamps.DATUM.duplicate()
			lamps.live=[false,false,false]
			prepare_shadow()
	else:lamps.unmount()
	if stage=="flight":
		g.phase=P.SECOND_BATH
		g.room.sync(g.phase,0,g.notes,true)
		g.cooldown=.0
		g.player.set_aim(false,true)
		g.player.strain=.0
		g.player.fatigue=.0
		g.entity.sync(P.SECOND_BATH,not instant)
		g.entity.wait+=.48
		g.shock=.073 if g.opts.reduced else .221
		g.preview_time=.0
		g.teach("Shift　冲回暗房　　　　对着它按左键　闪光",5.7)

func prepare_shadow()->void:
	var figure=g.entity.main
	figure.position=lamps.WITNESS
	figure.rotation=Vector3.ZERO
	figure.scale=Vector3.ONE
	figure.stagger=.0
	figure.blink=.0
	figure.load_weight=.0
	figure.pose(0.,0.,0.)

func advance(id:String)->void:
	super.advance(id)
	if id=="flight":
		# This one snapshot is the chase's start. Never overwrite it with
		# the player's last unsafe position or a frame from the death shot.
		g.store.write_dict(slot,state())

func save(feedback:=true)->void:
	if story() and (stage=="flight" or g.mode=="death"):return
	super.save(feedback)

func task_targets()->Dictionary:
	if not story():return super.task_targets()
	if in_hospital():return Ward.LABELS
	if stage=="flight" or strike>0.:return {}
	var targets:=super.task_targets()
	match stage:
		"birthday":targets.merge({"large_camera":"影棚座机　·　布置生日合影","chairs":"检查椅子"})
		"candles":targets.merge({"candles37":"点亮十二根蜡烛","chairs":"看看妈妈的位置"})
		"lights37":targets.merge({"large_camera":"逐路试灯　·　查找多出的影子","chairs":"查看幕布"})
		"apparition":targets.merge({"chairs":"检查椅背","large_camera":"检查座机"})
	if Guide.chapter(stage)>=2:targets.erase("studio")
	return targets

func point(id:String)->Dictionary:
	if in_hospital():return ward.interactive.get(id,{})
	if id=="candles37":return {"pos":party.point(),"r":.584,"reach":2.553}
	return super.point(id)

func goal_point()->Vector3:
	match stage:
		"candles":return party.point()
		"ward":return point("roster37").pos
		"bed":return point("bed37").pos
		"exchange":return point("jack37" if "directory" in journal else "ward_note").pos
		"lights37":return point("large_camera").pos
		"apparition":return lamps.TARGET
		"flight":return g.RED_LIGHT
	return super.goal_point()

func focus_target()->Vector3:
	if stage=="apparition":return lamps.TARGET
	return super.focus_target()

func activate(id:String)->void:
	if not story():
		super.activate(id)
		return
	if not task_targets().has(id):return
	match id:
		"chairs":
			var words:String={"birthday":"爸爸把构图用的小样夹在了影棚座机上。","candles":"花还在她的座位上。","lights37":"把灯都关上，还会有影子吗？"}.get(stage,"我用手背摸了一下。是热的。")
			g.say_notice(words,3.2)
		"large_camera":
			if stage=="birthday":arrange()
			elif stage=="lights37":enter_work("lamps")
			else:g.say_notice("手里这台相机，也能看见它吗？",2.7)
		"candles37":
			strike=.004
			g.player.set_aim(false,true)
			g.sound.at("lever",party.point(),-13.,1.292)
			g.sound.at("r37_charge",party.point(),-12.,.632)
			g.sound.describe("〔 火柴擦亮。隔壁的电话响了 〕",3.9)
			g.new_goal=.0
			g.guide_time=.0
		"roster37":
			add("roster")
			show_work("roster")
		"empty0","empty2":
			g.say_notice("床头写着%s。被窝还是热的。"%PATIENTS[int(id.right(1))],3.)
		"bed37":
			add("roster")
			add("bedcard")
			show_work("bedcard")
		"ward_note":
			add("directory")
			show_work("directory")
		"jack37":
			if stage!="exchange":
				g.say_notice("要先查到妈妈的床号。床头卡上应该有家属登记。",3.7)
			else:
				show_work("switchboard")
				g.ui.chosen="connect37"
				g.sound.fx("pickup",-12.)
		_:super.activate(id)

func arrange()->void:
	show_work("arrange")
	party.live_camera(g.player)
	g.scene_refresh=4

func connect_call()->void:
	if timeout>.0:return
	if not "directory" in journal:
		warn("不知道外线尾号。接线台右手边有一本值班簿。")
		return
	if wires!=WIRING:
		var fault:=0
		while wires[fault]==WIRING[fault]:fault+=1
		last_warning=fault+1
		warn(["接错病区了。再看看走廊上的住院登记。","那张床不属于林海棠。看看床头卡。","对面不是爸爸。按值班簿查照相馆的尾号。"][fault])
		g.sound.fx("lever",-10.,.843)
		g.sound.fx("focus",-16.,.524)
		return
	last_warning=0
	warning_time=.0
	g.sound.fx("pickup",-8.)
	g.sound.fx("lever",-12.,.854)
	timeout=.001

func work_tick(dt:float)->void:
	super.work_tick(dt)
	if not story():return
	match work:
		"arrange":g.scene_refresh=3
		"lamps":
			g.scene_refresh=3
			if lamps.rise>=1.:
				resume()
				g.player.face(lamps.TARGET)
				g.player.animate(.0)
				advance("apparition")
				g.say_notice("灯都灭了。那道影子站起来了。",3.8)
				g.teach("右键　取景　　　左键　拍照",6.2)
		"switchboard":
			if timeout>.0:
				timeout+=dt
				if timeout>=1.114:
					timeout=0.
					resume()
					g.player.face(Ward.ROOT+Ward.STATION)
					g.player.animate(.0)
					g.sound.describe("〔 电话接通了 〕",2.1)
					play_event("loss","studio_after")

func after_words(id:String)->void:
	match id:
		"studio_after":
			g.player.place(MEMORY_DOOR,lamps.TARGET)
			g.current_zone=2
			g.transition=1.
			g.sound.fx("blackout",-10.,.66)
			g.room.flicker=.57
			advance("lights37")
			g.say_notice("蜡烛灭了。椅子后面却还有三道影子。",4.5)
		"stand":
			g.player.place(TRIP,DEPART)
			g.current_zone=2
			g.sound.at("slam",lamps.TARGET,-8.,.783)
			advance("flight")
		"candlelight":
			g.teach("蛋糕放在右手边的小桌上。",4.)
		_:super.after_words(id)

func light_tick(dt:float)->void:
	super.light_tick(dt)
	if not story():return
	if in_hospital():
		ward.play(dt if g.mode=="play" else .0,g,stage=="exchange")
		return
	if stage in ["birthday","candles"]:
		party.tick(dt,work=="arrange",strike>.0,stage=="candles")
		if strike>=2.5:
			var dim:=1.-smoothstep(2.56,3.04,strike)
			for light in ["studio_key","studio_fill","studio_top","studio_rim","studio_chair"]:
				g.room.fixtures[light].light_energy*=dim
			party.fixtures.cake.light_energy*=dim
	if stage in ["lights37","apparition"]:
		lamps.update(g,dt,work=="lamps",stage=="apparition")
	if stage=="flight" and g.entity.active():
		var danger:float=g.entity.fear
		var lamps_now:Dictionary=g.room.fixtures
		for key in ["studio_top","studio_fill","studio_key","neon_west","shopname","photos"]:
			lamps_now[key].light_energy=lamps_now[key].get_meta("base")*(.448-.171*danger)
		lamps_now.safelight.light_energy=lamps_now.safelight.get_meta("base")*(1.618+.26*sin(sim_time*8.))

func gameplay(dt:float)->void:
	super.gameplay(dt)
	if not story():return
	if strike>0.:
		var before:=strike
		strike+=dt
		if before<1.423 and strike>=1.423:
			g.sound.at("ring",g.room.interactive.phone.pos,-6.,.97,9.)
		if before<2.67 and strike>=2.67:
			g.sound.fx("blackout",-9.,.813)
			g.transition=1.
			build_ward()
		if strike>3.27:
			strike=.0
			g.player.place(Ward.ROOT+Ward.START,Ward.ROOT+Ward.VIEW)
			g.player.lit=false
			g.current_zone=0
			g.transition=1.
			advance("ward")
			g.say_notice("电话那头，消毒水的味道。",3.2)
		return
	if in_hospital():
		listener-=dt
		if listener<=.0 and stage=="exchange":
			listener=5.27
			g.sound.at("ring",Ward.ROOT+Ward.STATION,-10.,.846,11.)
			g.sound.describe("〔 护士站的电话在响 〕",2.68)
	if stage=="apparition":
		var figure=g.entity.main
		figure.visible=g.player.aim>.451
		if figure.visible:
			figure.pose(dt,.0,.0)
			var p:Vector3=g.player.position-figure.position
			figure.rotation.y=lerp_angle(figure.rotation.y,atan2(p.x,p.z),1.-exp(-dt*.94))
			if not facts.has("breath"):
				facts.breath=true
				g.sound.at("creak",figure.position,-11.5,.704)
				g.shock=.049 if g.opts.reduced else .139

func result()->void:
	if stage!="apparition":
		super.result()
		return
	add("shape")
	g.preview_time=.0
	g.entity.main.visible=true
	g.sound.fx("r37_shear1",-12.,.73)
	g.shock=.122 if g.opts.reduced else .287
	play_event("shape","stand")

func survived()->void:
	if stage!="flight":return
	if g.entity.main.visible:g.pieces.spray(g.entity.main.global_position+Vector3.UP*.926,1.621,true)
	g.sound.fx("release",-10.,.837)
	g.player.strain=.0
	g.player.fatigue=.0
	g.blackout=.0
	g.current_zone=1
	g.saved_sanctuary=true
	advance("fragments")
	g.say_notice("红灯底下，它跟不过来。",3.51,g.COOL)

func adjust(v:Vector2i)->bool:
	if work=="arrange":
		party.adjust(v.x,v.y)
		warning_time=.0
		g.sound.fx("creak",-17.,1.22+.13*party.active_piece)
		return true
	if work=="switchboard":
		if timeout<=.0:
			if v.x:line_select=posmod(line_select+v.x,3)
			if v.y:wires[line_select]=posmod(wires[line_select]+v.y,4)
			warning_time=.0
			g.sound.fx("lockstep",-14.,.969+.092*line_select)
		return true
	return super.adjust(v)

func turn(n:int)->bool:
	if work=="arrange":
		party.active_piece=posmod(party.active_piece+n,3)
		g.sound.paper()
		return true
	if work=="switchboard":
		action("check37")
		return true
	return super.turn(n)

func primary()->bool:
	match work:
		"roster","bedcard","directory":action("take")
		"arrange":action("layout37")
		"switchboard":action("connect37")
		_:return super.primary()
	return true

func action(id:String)->void:
	if not story():
		super.action(id)
		return
	if work in ["lamps","pair"]:
		if id=="hint37":prompt_hint()
		else:trial_tools(id)
		return
	if id=="hint37":prompt_hint();return
	match work:
		"arrange":
			if id.begins_with("piece"):party.active_piece=int(id.right(1))
			if id=="lay_left":adjust(Vector2i.LEFT)
			if id=="lay_right":adjust(Vector2i.RIGHT)
			if id=="lay_near":adjust(Vector2i.DOWN)
			if id=="lay_far":adjust(Vector2i.UP)
			if id=="reset37":
				facts.erase("arrangement")
				party.mount(facts,false)
				warning_time=0.
			if id=="layout37":
				if party.solved():
					g.sound.fx("r37_release1",-8.,.86)
					resume()
					g.player.face(party.point())
					g.player.animate(.0)
					add("cake")
					advance("candles")
					play_event("cake","candlelight")
				elif party.order!=[0,1,2]:warn("对不上。先比一比小样里两把椅子的位置。")
				else:warn("左右对了。看地上那三条不同颜色的布线。")
		"roster","bedcard","directory":
			if id in ["take","back"]:
				var page:=work
				g.sound.paper()
				if reading_directory and page=="directory":
					reading_directory=false
					panel("switchboard","connect37")
					return
				resume()
				if page=="roster" and stage=="ward":advance("bed")
				elif page=="bedcard" and stage!="exchange":
					advance("exchange")
					listener=.24
				else:save(false)
			return
		"switchboard":
			if timeout>0.:return
			if id=="connect37":connect_call()
			if id=="reset37":
				wires=[0,0,0]
				last_warning=0
				warning_time=.0
			if id=="check37":
				add("directory")
				show_work("directory")
				reading_directory=true
			if id.begins_with("plug"):
				var k:=int(id.substr(4))
				line_select=k/4
				wires[line_select]=k%4
				warning_time=.0
				g.sound.fx("lockstep",-13.,.969+.092*line_select)
	super.action(id)
