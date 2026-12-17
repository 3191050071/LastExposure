extends "res://scripts/film37/last_roll.gd"
## The subplots use the same preserved pre-choice roll. Only the collection
## file changes between pressing an ending control and seeing the end card.
const Dawn=preload("res://scripts/film37/dawn_stage.gd")
const TITLES37=["补位","见光","全家福"]
const ENDS37=[
	"拆迁的人带走了一张完美的合影。镜子被留在原地，敲击声又响了一天。",
	"我把那张没修过的相片放进行李箱。出门时，天已经亮了。",
	"背面有四个字。三月七日。字下面，爸爸没有再打叉。"]
const DURATION=[24.17,21.3,26.9]
const FINAL_CALL=19.541
var last_knocks:Array=[]
const SPEECHES=[
	[[.54,"dawncount"],[8.827,"dawndemolition"],[13.613,"dawnglass"]],
	[[.49,"dawnfine"],[7.16,"dawnfade"],[14.087,"dawnempty"]],
	[[1.312,"dawnface"],[7.392,"dawntook"],[14.113,"dawndust"],[19.074,"dawnleave"]]]
const MORNING_CUES=[[5.67,"dawnrecord"],[8.392,"dawnstumble"],[10.33,"dawnha"],[12.583,"dawnwaste"],[15.138,"dawngood"]]
var dawn
var end_index:=-1
var ending_time:=.0
var cue_key:=""
var caption_until:=.0
var title_age:=.0
var award_ok:=false
var cue_history:Dictionary={}
var title_history:Dictionary={}
var morning:=false
var music_on:=false
var cover_checked:=false
var receipt=preload("res://scripts/film37/keepsake.gd").new()
var album=preload("res://scripts/film37/ending_album.gd").new()

func create_dawn()->void:
	if is_instance_valid(dawn):return
	dawn=Dawn.new()
	g.view.add_child(dawn)
	dawn.setup(g.room.lib)

func stop()->void:
	album.close()
	receipt.reset()
	receipt.orders.clear()
	stop_title()
	if is_instance_valid(dawn):dawn.restore(g)
	g.sound.score_scene=""
	g.sound.voice.stop()
	end_index=-1
	last_knocks.clear()
	ending_time=.0
	cover_checked=false
	super.stop()

func save(feedback:=true)->void:
	if album.watching:return
	super.save(feedback)

func before_start(data:Dictionary,retry:bool)->void:
	stop_title()
	super.before_start(data,retry)
	end_index=-1
	ending_time=.0
	g.sound.score_scene=""
	if last_roll():create_dawn()

func apply_stage(instant:bool)->void:
	super.apply_stage(instant)
	if not story():return
	Flat.Mounts.anticipate(stage,g.room.lib)
	if last_roll():create_dawn()
	g.sound.score_scene="kitchen" if in_flat() else ""

func begin_projection()->void:
	create_dawn()
	dawn.mount(g)
	g.sound.score_scene="transfer"
	super.begin_projection()
	g.sound.fx("r37_brass",-10.,1.112)
	soundtrack("escape",-10.8,false)
	dawn.transfer(g,negatives)

func end_projection()->void:
	super.end_projection()
	if is_instance_valid(dawn):dawn.restore(g)
	g.blackout=.0
	g.sound.score_scene=""
	g.scene_refresh=4

func commit_choice(side:int)->void:
	play_film(side,false)

func play_film(side:int,again:bool)->void:
	if not last_roll() or side<0 or side>2 or work in ["show37","cardend","slipprint"]:return
	g.sound.voice.stop()
	decision=side
	end_index=side
	ending_time=.0
	last_knocks.clear()
	cue_history.clear()
	cue_key=""
	caption_until=.0
	if album.watching:award_ok=true
	elif not again:award_ok=g.store.collect(side,album.souvenir(self))
	medals=g.store.collected()
	create_dawn()
	dawn.mount(g)
	g.sound.score_scene="final"
	soundtrack(["silver","bleach","sepia"][side],-11.639,false)
	g.sound.fx("lever" if side==1 else "r37_release2",-10.,.893)
	g.blackout=.0
	g.player.lit=false
	g.room.recorder_on=false
	panel("show37","")
	g.transition=.851
	dawn.drama(g,side,.0)

func show_card()->void:
	if end_index not in [0,1,2]:return
	g.sound.voice.stop()
	soundtrack("")
	g.sound.score_scene="quiet"
	dawn.restore(g)
	if not award_ok and not album.watching:
		award_ok=g.store.collect(end_index,album.souvenir(self))
		medals=g.store.collected()
	g.transition=.718
	panel("cardend","take37")

func seen_cue(history_set:Dictionary,id:String)->bool:
	if history_set.has(id):return true
	history_set[id]=true
	return false

func line_track(t:float,list:Array,history_set:Dictionary)->void:
	for cue in list:
		if t<cue[0] or seen_cue(history_set,cue[1]):continue
		cue_key=cue[1]
		caption_until=t+voice(cue_key)+.041

func spoken(t:float)->Array:
	if t>=caption_until or cue_key=="" or not g.opts.captions:return []
	return Dialog.LINES[cue_key]

func mirror_call(t:float)->void:
	# A knock gets the workers' attention. After their voices have died
	# away, Ning calls Dad using exactly the second word from the flat.
	if t<FINAL_CALL:
		var lead:=t-13.203
		if lead>=.0 and not seen_cue(cue_history,"muffled"):g.sound.fx("r37_frame0",-16.,.813)
		dawn.mirror_hand(lead if lead>=.0 else 2.,false,g.opts.reduced)
		return
	var when:=FINAL_CALL
	var hand_time:=2.
	var heavy:=false
	var caller:Array=taps.last_call()
	for i in caller.size():
		if t<when:break
		var beat:int=caller[i]
		heavy=beat==1
		hand_time=t-when
		if i==last_knocks.size():
			last_knocks.append(beat)
			g.sound.fx("r37_frame"+str(beat),-7.8 if heavy else -9.3)
		when+=taps.interval(heavy)
	dawn.mirror_hand(hand_time,heavy,g.opts.reduced)

func ending_cut(dt:float)->void:
	ending_time+=dt
	var t:=ending_time
	g.scene_refresh=4
	line_track(t,SPEECHES[end_index],cue_history)
	if end_index==0:
		if t>=5.761 and not seen_cue(cue_history,"camera"):
			g.sound.fx("r37_release1",-6.,1.056)
			g.flash=.114 if g.opts.reduced else .591
		mirror_call(t)
	elif end_index==1:
		if t>=3.913 and not seen_cue(cue_history,"morning"):
			g.sound.fx("creak",-10.,.718)
	elif end_index==2:
		if t>=5.493 and not seen_cue(cue_history,"remove"):
			g.sound.fx("r37_shear0",-15.,.521)
		if t>=23.871 and not seen_cue(cue_history,"shutter"):
			g.sound.fx("r37_release0",-10.,.953)
	dawn.drama(g,end_index,t)
	if t>=DURATION[end_index]:show_card()

func work_tick(dt:float)->void:
	super.work_tick(dt)
	if not last_roll():return
	if work=="show37":ending_cut(dt)
	elif work=="transfer":
		dawn.transfer(g,negatives)
		if negatives.assist:
			record_player.stream_paused=negatives.displace!=0
	elif work in ["cardend","slipprint"]:g.scene_refresh=0

func light_tick(dt:float)->void:
	super.light_tick(dt)
	if not last_roll():return
	if work=="show37":
		final_items.update(stage,ending_time,end_index,smoothstep(.24,3.8,ending_time))
	elif work=="transfer":
		if negatives.assist:record_player.stream_paused=negatives.displace!=0
		if negatives.seconds>=10. and underscoring=="escape":
			soundtrack("")
			g.sound.score_scene="quiet"
	elif not dawn.ready37 and (g.mode=="work" or g.mode=="dialogue" or g.transition>.486):
		dawn.part(g.room)

func adjust(v:Vector2i)->bool:
	if work!="slipprint":return super.adjust(v)
	if v.x!=0:receipt.choose(true,v.x)
	else:g.ui.focus_change(v.y)
	return true

func turn(n:int)->bool:
	if work!="slipprint":return super.turn(n)
	receipt.choose(false,n)
	return true

func primary()->bool:
	if work=="slipprint":
		receipt.answer(g.ui.action_id())
		return true
	if work=="show37":
		if ending_time>1.456:show_card()
		return true
	if work=="cardend":
		var answer:String=g.ui.action_id()
		action(answer if answer in ["take37","fork37","watchend","receipt37"] else "take37")
		return true
	return super.primary()

func action(id:String)->void:
	if work=="roll" and id=="album37":
		album.open(self)
		return
	if work=="archive37":
		album.select(self,id)
		return
	if work=="slipprint":
		receipt.answer(id)
		return
	if work=="show37":
		if id in ["back","skip37"] and ending_time>1.456:show_card()
		return
	if work=="cardend":
		match id:
			"receipt37":receipt.open(self)
			"take37","back":
				if album.watching:album.leave(self)
				else:g.title()
			"fork37":
				if not album.watching:request_fork()
			"watchend":
				var index:=end_index
				work=""
				play_film(index,true)
		return
	super.action(id)

func title_camera()->bool:
	if not cover_checked:
		medals=g.store.collected()
		cover_checked=true
	if (medals&4)==0:return false
	create_dawn()
	if not morning:
		morning=true
		title_age=.0
		title_history.clear()
		cue_key=""
		caption_until=.0
	dawn.morning_cover(g,title_age)
	g.sound.score_scene="dawn"
	return true

func title_tick(dt:float)->void:
	if not morning or not g.title_mode or g.mode!="title":return
	title_age+=dt
	line_track(title_age,MORNING_CUES,title_history)
	if title_age>=11.924 and not seen_cue(title_history,"click"):g.sound.fx("r37_release0",-10.73,1.087)
	if title_age>=20.863 and not music_on:
		soundtrack("piano",-9.1,true)
		music_on=true
	elif music_on and is_instance_valid(record_player) and not record_player.playing:record_player.play()

func stop_title()->void:
	if not morning:return
	morning=false
	music_on=false
	g.sound.score_scene=""
	if is_instance_valid(dawn):dawn.clear_stage()
	g.sound.voice.stop()
	if underscoring=="piano":soundtrack("")
	cover_checked=false
